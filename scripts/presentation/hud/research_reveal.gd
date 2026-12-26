extends Node2D
## L'horloge de l'interface synchronise le tracé, les impacts et les zones de clic.
## Le calque additif ne couvre que les médaillons en cours d'apparition.

signal updated
signal medal_arrived(index: int)
signal comet_launched

const MODULES := {
	"ARM_06": 0.70, "ARM_08": 1.10,
	"ENE_05": 1.74, "ENE_04": 2.12, "ENE_03": 2.50,
}
const CHEMISTRY := {
	"CHI_03": 0.70, "CHI_07": 1.10, "CHI_08": 1.50,
	"CHI_06": 1.90, "CHI_05": 2.50,
}
const PULSE := 0.60
const DURATION := 2.50 + PULSE
const TRACE := 0.28

var ui: ResearchCanvas
var chemistry := false
var arrivals := MODULES
var origin := Research.WORKSHOP_UNLOCK
var elapsed := DURATION
var spread: float:
	get: return 1.0 if chemistry else smoothstep(0.04, 0.32, elapsed)
var robot_jump: float:
	get: return 1.0 if chemistry else smoothstep(0.42, 0.82, elapsed)

func _init(view: ResearchCanvas) -> void:
	ui = view
	var light := ShaderMaterial.new()
	light.shader = preload("res://scripts/presentation/hud/research_reveal.gdshader")
	material = light
	hide()

func start(from_lab := false) -> void:
	chemistry = from_lab
	arrivals = CHEMISTRY if chemistry else MODULES
	origin = "CHI_02" if chemistry else Research.WORKSHOP_UNLOCK
	# À la réouverture, laisser l'agrandissement du Centre dévoiler l'arbre compact.
	elapsed = -0.58 if chemistry else 0.0
	# Une fermeture suivie d'une réouverture peut précéder le prochain dessin du HUD.
	ui.session.flow.changed.connect(finish)
	show()
	queue_redraw()

func finish() -> void:
	if not visible:
		return
	ui.session.flow.changed.disconnect(finish)
	elapsed = DURATION
	hide()
	updated.emit()

func advance(dt: float) -> void:
	var previous := elapsed
	elapsed += dt
	var departure := _comet_start()
	if previous < departure and departure <= elapsed and elapsed < _comet_end():
		comet_launched.emit()
	var times := arrivals.values()
	for i in range(times.size() - 1, -1, -1):
		if previous < times[i] and times[i] <= elapsed:
			medal_arrived.emit(i)
			break
	if elapsed >= DURATION:
		finish()
	else:
		queue_redraw()
		updated.emit()

func arrived(id: String) -> bool:
	return id not in arrivals or elapsed >= arrivals[id]

func movement(id: String) -> float:
	if chemistry:
		if id == "CHI_04":
			return smoothstep(0.08, 0.56, elapsed)
		return smoothstep(0.04, 0.41, elapsed) if id.begins_with("CHI_") else 1.0
	if id.begins_with("CHI_"):
		return 1.0
	# Ciblage monte avant le passage de l'Optique, qui libère à son tour la colonne de droite.
	match id:
		"ARM_04": return smoothstep(0.12, 0.49, elapsed)
		Research.WORKSHOP_UNLOCK: return smoothstep(0.26, 0.57, elapsed)
	return spread

func medal_scale(id: String) -> float:
	if elapsed <= 0.0:
		return 1.0
	if id == origin:
		return 1.0 + 0.17 * sin(TAU * elapsed / 0.32) * (1.0 - smoothstep(0.0, 0.32, elapsed))
	if id not in arrivals:
		return 1.0
	var t := minf(1.0, (elapsed - arrivals[id]) / 0.34)
	return Tween.interpolate_value(0.14, 0.86, t, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)

func recoil(id: String) -> Vector2:
	if id != origin and id not in arrivals:
		return Vector2.ZERO
	var t := smoothstep(0.06, 0.29, elapsed - arrivals.get(id, 0.0))
	return Vector2(sin(t * TAU * 2.0), -sin(t * TAU)) * 3.5 * (1.0 - t)

func label_alpha(id: String) -> float:
	return smoothstep(0.09, 0.29, elapsed - arrivals[id]) if id in arrivals else 1.0

func draw_link(id: String, path: PackedVector2Array, color: Color, width: float) -> void:
	var canvas := ui.canvas
	var source := id == origin
	var arrival: float = MODULES.ARM_06 - TRACE if source else arrivals[id]
	var age := elapsed - arrival
	if source and age < 0:
		# L'impulsion remonte le câble existant avant d'alimenter le premier embranchement.
		canvas.draw_polyline(path, Color("092952"), 7, true)
		canvas.draw_polyline(path, color, width, true)
		path.reverse()
	if age <= -TRACE:
		return
	if age < 0:
		# Découper à longueur parcourue, indépendamment du nombre de points dans les coudes.
		var length := 0.0
		for i in range(1, path.size()):
			length += path[i - 1].distance_to(path[i])
		var left := length * smoothstep(-TRACE, 0.0, age)
		for i in range(1, path.size()):
			var segment := path[i - 1].distance_to(path[i])
			if left <= segment:
				path[i] = path[i - 1].move_toward(path[i], left)
				path.resize(i + 1)
				break
			left -= segment
	var power := 1.0 - smoothstep(0.0, 0.30, age)
	canvas.draw_polyline(path, Color("092952"), 7, true)
	if power > 0.0:
		canvas.draw_polyline(path, Color(HudCanvas.HUD_MINT if chemistry else HudCanvas.HUD_SKY, 0.26 * power), 12, true)
	canvas.draw_polyline(path, color.lerp(Color("c3ffdc") if chemistry else Color("fffbd4"), power), width + power, true)
	if age < 0:
		NueesScenery.draw_star_gleam(canvas, path[-1], 13.0, Color("fff3a3"))

func _comet_start() -> float:
	return (CHEMISTRY.CHI_06 if chemistry else MODULES.ARM_08) + 0.08

func _comet_end() -> float:
	return CHEMISTRY.CHI_05 if chemistry else MODULES.ENE_05

func draw_comet() -> void:
	# Deux trajets dans les espaces libres, sans créer de faux prérequis.
	var t := inverse_lerp(_comet_start(), _comet_end(), elapsed)
	if t <= 0.0 or t >= 1.0:
		return
	var a := ui.tech_position("CHI_04" if chemistry else "ARM_08")
	var b := ui.tech_position("CHI_05" if chemistry else "ENE_05")
	var tint := HudCanvas.HUD_MINT if chemistry else HudCanvas.HUD_SKY
	var canvas := ui.canvas
	var path := PackedVector2Array()
	var colors := PackedColorArray()
	var fade := smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.88, 1.0, t))
	for i in 33:
		var u := i / 32.0
		var f := maxf(0.0, t - (1.0 - u) * 0.34)
		var height := 94.0 if chemistry else lerpf(74, 138, smoothstep(0.30, 0.55, f))
		var p := a.lerp(b, f) + Vector2.UP * sin(PI * f) * height
		path.append(p)
		colors.append(Color(tint.lerp(Color.WHITE, u * u), fade * u * u))
		if i % 4 == 0:
			NueesScenery.draw_star_gleam(canvas, p + Vector2.UP * sin(i * 5.0) * 22.0,
					u * 9.0, Color(HudCanvas.HUD_GOLD, fade * u))
	canvas.draw_polyline_colors(path, colors, 5.0, true)
	for side in [-1, 1]:
		var trail := PackedVector2Array()
		for i in path.size():
			var tail := 1.0 - i / 32.0
			trail.append(path[i] + Vector2.UP * side * 22.0 * tail * sin(7.0 * tail + 14.0 * t))
		canvas.draw_polyline_colors(trail, colors, 2.0, true)
	for i in range(1, 4):
		canvas.draw_circle(path[-1], i * 10, Color(tint, 0.16 * fade), true, -1, true)
	NueesScenery.draw_star_gleam(canvas, path[-1], 32.0, Color(HudCanvas.HUD_GOLD, fade))
	NueesScenery.draw_star_gleam(canvas, path[-1], 22.0, Color(Color.WHITE, fade))

func _draw() -> void:
	_pulse(origin, elapsed)
	for id in arrivals:
		_pulse(id, elapsed - arrivals[id])

func _pulse(id: String, age: float) -> void:
	if age < 0.0 or age >= PULSE:
		return
	var p := ui.tech_position(id)
	var radius := 118.0 if id == Research.WORKSHOP_UNLOCK else 100.0
	var uv := PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
	var vertices := PackedVector2Array()
	for v in uv:
		vertices.append(p + v * radius)
	draw_colored_polygon(vertices, Color(age / PULSE, float(id.begins_with("ENE")), float(chemistry)), uv)
