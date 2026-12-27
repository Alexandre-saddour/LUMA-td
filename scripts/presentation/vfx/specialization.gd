extends RefCounted
## Les mêmes motifs accompagnent le choix, l'achat et la tour en jeu.
const Auras := preload("res://scripts/presentation/vfx/auras.gd")
const MINT := Color("62ffdc")
const PINK := Color("ff95c8")
const WIND := Color("76f2ff")
const ICE := Color("b0baff")
const EMBER := Color("ff9965")
const SUN := Color("ffda63")
const SKY := Color("88dcff")
const HUNT := Color("ffad70")
const POWER := Color("85ffc2")
const REVERSE := Color("ff809e")
const VIOLET := Color("cda2ff")
const VOLT := Color("80f6ff")
const CRUSH := Color("ff907c")
const SALVO := Color("ffcf64")
const SHELL := Color("ffab65")
const WALL := Color("79ffce")
const BOUNCE := Color("ffae64")
const GUIDE := Color("64f9ff")
const LIGHT := Color("fff7cf")

# Trianguler à l'origine avant d'appliquer les petits rayons des fins d'explosion.
static var _star := _unit_star()
static var _triangles := Geometry2D.triangulate_polygon(_star)

static func tint(choice: String) -> Color:
	match choice:
		TowerRank.BLIZZARD: return WIND
		TowerRank.ICE_PRISON: return ICE
		TowerRank.TEAMWORK: return PINK
		TowerRank.BLAZE: return EMBER
		TowerRank.FIRE_RING: return SUN
		TowerRank.SKY_EYE: return SKY
		TowerRank.HEADHUNTER: return HUNT
		TowerRank.TRANSFER: return POWER
		TowerRank.INVERSION: return REVERSE
		TowerRank.MAGNET: return VIOLET
		TowerRank.SHORT_CIRCUIT: return VOLT
		TowerRank.CRUSHER: return CRUSH
		TowerRank.CARPET: return SALVO
		TowerRank.IMPALE: return SHELL
		TowerRank.ROADBLOCK: return WALL
		TowerRank.WALL_BOUNCE: return BOUNCE
		TowerRank.GUIDED_SHOT: return GUIDE
		_: return MINT

static func _unit_star() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 8:
		points.append(Vector2.from_angle(i * PI / 4) * (0.32 if i % 2 else 1.0))
	return points

static func _spark(canvas: CanvasItem, p: Vector2, radius: float, ink: Color, plan: Auras = null) -> void:
	if radius <= 0.0:
		return
	var pose := Transform2D(0, Vector2.ONE * radius, 0, p)
	if plan:
		plan.polygone(pose * _star, ink, _triangles)
	else:
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _triangles,
				pose * _star, PackedColorArray([ink]))

static func _polygon(canvas: CanvasItem, points: PackedVector2Array, ink: Color, plan: Auras) -> void:
	if plan:
		plan.polygone(points, ink, Geometry2D.triangulate_polygon(points))
	else:
		canvas.draw_colored_polygon(points, ink)

static func _flame(canvas: CanvasItem, p: Vector2, r: float, ink: Color, plan: Auras) -> void:
	var points := PackedVector2Array()
	for v: Vector2 in [Vector2(-.04,-1.06),Vector2(.33,-.57),Vector2(.39,-.08),Vector2(.61,-.37),
			Vector2(.78,.15),Vector2(.69,.56),Vector2(.4,.83),Vector2(0,.94),Vector2(-.43,.83),
			Vector2(-.7,.54),Vector2(-.78,.11),Vector2(-.58,-.38),Vector2(-.46,-.07),Vector2(-.15,-.52)]:
		points.append(p + v * r)
	_polygon(canvas, points, ink, plan)
	for i in points.size():
		points[i] = p + (points[i] - p) * .53 + Vector2.DOWN * r * .42
	_polygon(canvas, points, Color(LIGHT, ink.a), plan)

# Les polygones nets sont calculés au rayon unité pour la tour et dessinés
# directement pour les icônes de l'interface et les effets d'achat.
static func _contours(canvas: CanvasItem, choice: String, p: Vector2, r: float, alpha: float, plan: Auras = null) -> void:
	var core := Color(LIGHT, alpha)
	match choice:
		TowerRank.WALL_BOUNCE:
			_spark(canvas, p + Vector2(.76, 0) * r, .48 * r, core, plan)
		TowerRank.GUIDED_SHOT:
			_spark(canvas, p + Vector2(-.67 * cos(PI * 1.65), -.77) * r, .42 * r, core, plan)
		TowerRank.SHORT_CIRCUIT:
			var bolt := PackedVector2Array()
			for v: Vector2 in [Vector2(.23, -1.05), Vector2(-.55, .10), Vector2(-.04, .10),
					Vector2(-.25, 1.03), Vector2(.59, -.17), Vector2(.06, -.17)]:
				bolt.append(p + r * v)
			_polygon(canvas, bolt, core, plan)
		TowerRank.IMPALE:
			_spark(canvas, p + Vector2.DOWN * .57 * r, .42 * r, core, plan)
		TowerRank.BLAZE:
			_flame(canvas, p, r, Color(EMBER, alpha), plan)
		TowerRank.FIRE_RING:
			_flame(canvas, p, r * .52, Color(EMBER, alpha), plan)
			_spark(canvas, p + Vector2(.64, -.58) * r, .34 * r, core, plan)
		TowerRank.SKY_EYE:
			_spark(canvas, p, .34 * r, core, plan)
		TowerRank.TRANSFER:
			_spark(canvas, p, .68 * r, core, plan)

static func prepare_atlas(texture: Texture2D, choice: String) -> Auras:
	var plan := Auras.new(texture, choice, tint(choice))
	if choice in Auras.ANNEAUX:
		_spark(null, Vector2.ZERO, 1.0, tint(choice), plan)
		_spark(null, Vector2.ZERO, .63, LIGHT, plan)
	elif choice == TowerRank.ICE_PRISON:
		plan.polygone(PackedVector2Array([Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]),
				ICE, PackedInt32Array([0, 1, 2, 0, 2, 3]))
		plan.polygone(PackedVector2Array([Vector2.UP, Vector2.LEFT, Vector2.DOWN]),
				Color("edffff"), PackedInt32Array([0, 1, 2]))
	elif choice == TowerRank.ROADBLOCK or choice == TowerRank.INVERSION:
		_insigne(null, choice, Vector2.ZERO, 1.0, tint(choice), LIGHT, plan)
	else:
		_contours(null, choice, Vector2.ZERO, 1.0, 1.0, plan)
	return plan

# Même construction pour l'interface et pour le gabarit à rayon unité.
static func _barre(canvas: CanvasItem, plan: Auras, a: Vector2, b: Vector2, r: float,
		encre: Color, epaisseur := 1.0) -> void:
	if plan:
		plan.segment(a, b, encre, epaisseur)
	else:
		canvas.draw_line(a, b, encre, maxf(2, r * .14) * epaisseur, true)

static func _insigne(canvas: CanvasItem, choice: String, p: Vector2, r: float,
		ink: Color, core: Color, plan: Auras = null) -> void:
	if choice == TowerRank.INVERSION:
		var heart := PackedVector2Array()
		for i in 48:
			var a := i * TAU / 48
			var y := 13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)
			heart.append(p + Vector2(sin(a) ** 3, -y / 16.0 - .09) * r)
		_polygon(canvas, heart, ink, plan)
		_barre(canvas, plan, p - Vector2.RIGHT * .54 * r, p + Vector2.RIGHT * .54 * r, r, core, 1.5)
		return
	for i in [-1, 1]:
		_barre(canvas, plan, p + Vector2(i * .7, -.75) * r, p + Vector2(i * .7, .85) * r, r, core)
	var panneau := Rect2(p - Vector2(.98, .46) * r, Vector2(1.96, .91) * r)
	if plan:
		plan.polygone(Auras._coins(panneau), ink, PackedInt32Array(Auras.FACES))
	else:
		canvas.draw_rect(panneau, ink)
	for i in range(-1, 2):
		var offset := Vector2(.56 * i, 0) * r
		_barre(canvas, plan, p + offset - Vector2(.16, -.32) * r, p + offset + Vector2(.16, -.32) * r,
				r, Color("113755", ink.a))

static func emblem(canvas: CanvasItem, choice: String, p: Vector2, r: float, alpha := 1.0, lines_only := false) -> void:
	var ink := Color(tint(choice), alpha)
	var core := Color(LIGHT, alpha)
	var width := maxf(2, r * 0.14)
	if choice == TowerRank.WALL_BOUNCE:
		var contact := p + Vector2(.76, 0) * r
		var tip := p + Vector2(-.82, -.77) * r
		canvas.draw_line(contact - Vector2.DOWN * r, contact + Vector2.DOWN * r, ink, width, true)
		canvas.draw_polyline(PackedVector2Array([p + Vector2(-.9, .8) * r, contact, tip]), ink, width, true)
		canvas.draw_polyline(PackedVector2Array([tip + Vector2(.14, .54) * r, tip,
				tip + Vector2(.55, -.13) * r]), ink, width, true)
	elif choice == TowerRank.GUIDED_SHOT:
		var curve := PackedVector2Array()
		for i in 25:
			var t := i / 24.0
			curve.append(p + Vector2(-.67 * cos(t * PI * 1.65), .86 - 1.63 * t) * r)
		canvas.draw_polyline(curve, ink, width * 1.22, true)
		for i in [3, 10, 17]:
			canvas.draw_circle(curve[i], .15 * r, core, true, -1, true)
	elif choice == TowerRank.MAGNET:
		for i in 3:
			var a := i * TAU / 3
			var orbit := PackedVector2Array()
			for j in 17:
				var f := j / 16.0
				orbit.append(p + Vector2.from_angle(a + f * 2.45) * r * (1.0 - .65 * f))
			canvas.draw_polyline(orbit, ink, width, true)
		canvas.draw_circle(p, .22 * r, core, true, -1, true)
	elif choice == TowerRank.SHORT_CIRCUIT:
		for side in [0, PI]:
			canvas.draw_arc(p, .85 * r, side - .79, side + .79, 10, ink, width, true)
	elif choice == TowerRank.CRUSHER:
		var shield := PackedVector2Array()
		for v: Vector2 in [Vector2(0, -.92), Vector2(.81, -.61), Vector2(.69, .31),
				Vector2(0, .94), Vector2(-.69, .31), Vector2(-.81, -.61), Vector2(0, -.92)]:
			shield.append(p + r * v)
		canvas.draw_polyline(shield, ink, width, true)
		canvas.draw_polyline(PackedVector2Array([p + Vector2(.40,-1)*r, p + Vector2(-.19,.02)*r,
				p + Vector2(.19,-.02)*r, p + Vector2(-.33,.94)*r]), core, width * 1.2, true)
	elif choice == TowerRank.CARPET:
		for i in 3:
			var tip := p + Vector2(-.81 + i * .61, .26 + .29 * i) * r
			canvas.draw_line(tip, tip + Vector2(.47, -1.17) * r, ink, width, true)
			canvas.draw_circle(tip, .21 * r, core, true, -1, true)
	elif choice == TowerRank.IMPALE:
		for i in range(-1, 2):
			var d := Vector2.UP.rotated(i * .49)
			var top := p + Vector2.DOWN * .68 * r + d * 1.47 * r
			canvas.draw_line(top, top - d * .83 * r, ink, width * 1.88, true)
			canvas.draw_circle(top, .13 * r, core, true, -1, true)
	elif choice == TowerRank.ROADBLOCK or choice == TowerRank.INVERSION:
		_insigne(canvas, choice, p, r, ink, core)
	elif choice == TowerRank.FIRE_RING:
		canvas.draw_arc(p, r * .85, 0, TAU, 44, ink, width, true)
	elif choice == TowerRank.SKY_EYE:
		for side: int in [-1, 1]:
			var arc := PackedVector2Array()
			for i in 25:
				var x := i / 12.0 - 1
				arc.append(p + Vector2(x, side * .65 * (1 - x * x)) * r)
			canvas.draw_polyline(arc, ink, width, true)
		canvas.draw_circle(p, .42 * r, ink, true, -1, true)
	elif choice == TowerRank.HEADHUNTER:
		for i in 4:
			var a := PI * .5 * i
			canvas.draw_arc(p, .86 * r, a + .24, a + PI * .5 - .24, 10, ink, width, true)
			canvas.draw_line(p + Vector2.from_angle(a) * r * .59, p + Vector2.from_angle(a) * r * 1.06, ink, width, true)
		for y: float in [-.15, .16]:
			var tip := p + Vector2.UP * r * y
			var arm := Vector2(.36, .24) * r
			canvas.draw_polyline(PackedVector2Array([tip + arm, tip, tip + Vector2(-arm.x, arm.y)]), core, width, true)
	elif choice == TowerRank.TRANSFER:
		for side: int in [-1, 1]:
			var tip := p + Vector2(side * .97, 0) * r
			var d := Vector2(side * .42, .39) * r
			canvas.draw_polyline(PackedVector2Array([tip - d, tip, tip - Vector2(d.x, -d.y)]), ink, width, true)
	elif choice == TowerRank.BLIZZARD:
		for i in 3:
			var y := (i - 1) * 0.39
			var end := p + Vector2(0.66 if i == 1 else 0.11, y) * r
			var sign_y := -1.0 if i == 2 else 1.0
			var size := (.28 if i == 1 else .23) * r
			var color := Color(Color.WHITE, alpha) if i == 1 else ink
			canvas.draw_line(p + Vector2(-1.0 if i == 1 else -.71, y) * r, end, color, width, true)
			var start := sign_y * PI * .5
			canvas.draw_arc(end - Vector2.DOWN * size * sign_y, size, start, start - sign_y * PI * 1.4, 18, color, width, true)
	elif choice == TowerRank.ICE_PRISON:
		var points := PackedVector2Array()
		for i in 6:
			points.append(p + Vector2.from_angle(PI / 3 * i - PI / 2) * r)
		canvas.draw_colored_polygon(points, Color(ink, alpha * .32))
		points.append(points[0])
		canvas.draw_polyline(points, ink, width, true)
		for i in [1, 3, 5]:
			canvas.draw_line(p, points[i], ink, width, true)
		_spark(canvas, points[1], r * .42, Color(Color.WHITE, alpha))
	elif choice == TowerRank.DOUBLE_SHOT:
		var origin := p + Vector2.DOWN * r * 0.62
		for side in [-1, 1]:
			var tip := p + Vector2(side * 0.63, -0.5) * r
			canvas.draw_line(origin, tip, ink, width, true)
			_spark(canvas, tip, r * 0.43, ink)
			_spark(canvas, tip, r * 0.24, core)
		canvas.draw_circle(origin, r * 0.21, core, true, -1, true)
	elif choice != TowerRank.BLAZE:
		for side in [-1, 1]:
			canvas.draw_arc(p + Vector2(0.39, -0.23) * side * r, r * 0.54, 0, TAU, 40, ink, width, true)
		_spark(canvas, p, r * 0.48, core)
	if not lines_only:
		_contours(canvas, choice, p, r, alpha)

## Ces accents passent derrière la tour, sans modifier son apparence.
static func aura(canvas: CanvasItem, choice: String, time: float, flash: float, plan: Auras = null) -> void:
	var ink := tint(choice)
	if choice == TowerRank.BLIZZARD:
		# La tempête permanente marque déjà le pourtour du socle.
		return
	var groupe := plan != null and plan.choix == choice and canvas.modulate.a == 1.0
	if choice == TowerRank.ICE_PRISON:
		for j in 3:
			var angle := time * 1.45 + j * TAU / 3
			var p := Vector2.from_angle(angle) * Vector2(72, 26) - Vector2(0, 9 + sin(time * 4 + j) * 5)
			var h := 12.0 + 29.0 * flash
			if groupe:
				plan.cristal(p, h)
				continue
			var a := p - Vector2(0, h)
			var b := p + Vector2(0, h)
			canvas.draw_colored_polygon(PackedVector2Array([a, p + Vector2(7, 0), b, p - Vector2(7, 0)]), ink)
			canvas.draw_colored_polygon(PackedVector2Array([a, p - Vector2(7, 0), b]), Color("edffff"))
		if groupe:
			plan.envoyer(canvas)
		return
	var pulse := 0.5 + 0.5 * sin(time * 4.2)
	if choice not in Auras.ANNEAUX:
		var count := 3 if choice in [TowerRank.BLAZE, TowerRank.FIRE_RING] else 2
		var radius := 11 + 3 * pulse + 7 * flash
		# Une tour occultée applique sa transparence à chaque trait de l'emblème.
		if groupe:
			plan.dessiner(canvas, count, time, pulse, radius)
			return
		for j in count:
			var angle := time * 1.5 + TAU * j / count
			canvas.draw_set_transform(Vector2.ZERO, 0, Vector2(1, .41))
			canvas.draw_arc(Vector2.ZERO, 76, angle - 1.46, angle, 22, Color(ink, .8), 5, true)
			canvas.draw_set_transform(Vector2.ZERO)
			var pos := Vector2.from_angle(angle) * Vector2(76, 31) - Vector2(0, 7 * pulse)
			emblem(canvas, choice, pos, radius)
		return
	var double := choice == TowerRank.DOUBLE_SHOT
	for side: int in [-1, 1]:
		var center := Vector2(0 if double else side * 26, 3)
		var radius := 72.0 if double else 49.0 + 2.0 * pulse
		var tilt := 0.0 if double else 0.23 * side
		var axis := Vector2(1, 0.41)
		var angle := time * 2.4 + (PI if side < 0 else 0.0) if double else side * (time * 1.9 + 1.4)
		var p := center + (Vector2.from_angle(angle) * radius * axis).rotated(tilt)
		var r := 9 + pulse * 3 + flash * 17
		if groupe:
			var pose := Transform2D(tilt, axis, 0, center) * Transform2D(angle, Vector2.ZERO)
			if not double:
				pose = pose.scaled_local(Vector2.ONE * (radius / 50.0))
			plan.anneau(pose, p, r)
			continue
		var length := 1.76 if double else TAU
		canvas.draw_set_transform(center, tilt, axis)
		canvas.draw_arc(Vector2.ZERO, radius, angle - length, angle, 48, Color(ink, 0.27), 10, true)
		canvas.draw_arc(Vector2.ZERO, radius, angle - length, angle, 48, Color(ink, 0.93), 4, true)
		canvas.draw_set_transform(Vector2.ZERO)
		canvas.draw_circle(p, r * 1.36, Color(ink, 0.25), true, -1, true)
		_spark(canvas, p, r, ink)
		_spark(canvas, p, r * 0.63, LIGHT)
	if groupe:
		plan.envoyer(canvas)
