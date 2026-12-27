extends RefCounted
## Le combat garde les points et les dates. Le dessin ne possède aucune
## horloge, pour que pause, accélération et relecture restent synchronisées.
const Signs := preload("res://scripts/presentation/vfx/specialization.gd")
const Gerbe := preload("gerbe.gd")
const Motif := preload("motif.gd")
const Traits := preload("traits.gd")
const LIGHT := Color("fff9cf")
const NAVY := Color("11234a")
const CYAN := Color("68f6ff")

static var _souffle := Gerbe.new(true)
static var _magnetique := Gerbe.new(false)
static var _tourbillon := Motif.new()
static var _spirales := {}
static var _obus := Motif.new()
static var _etoiles := Motif.new(true)
static var _foudre := Motif.new()
static var _eclair := Motif.new()
static var _croix := PackedInt32Array()

# Les quatre repères d'une cible suivent la même projection au sol.
static func _reperes(canvas: CanvasItem, rayon: float, couleur: Color) -> void:
	if _croix.is_empty():
		for i in 4:
			for k in Traits.FACES:
				_croix.append(8 * i + k)
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()
	var teinte := Traits.couleurs(couleur)
	for v: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		points.append_array(Traits.points(v * rayon * .65, v * rayon * 1.08, 4))
		couleurs.append_array(teinte)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _croix, points, couleurs)

static func ground(canvas: CanvasItem, game: Simulation) -> void:
	var scale := Vector2(1, game.board.route.y_scale)
	for cast in game.active_abilities:
		var age: float = game.time - cast.start
		if cast.kind == TowerRank.MAGNET:
			var r: float = cast.radius
			var f := clampf((age - TowerRank.MAGNET_FLIGHT) / TowerRank.MAGNET_HOLD, 0, 1)
			canvas.draw_set_transform(cast.points[0], 0, scale)
			canvas.draw_circle(Vector2.ZERO, r, Color("43138b", .08 + f * .2), true, -1, true)
			canvas.draw_arc(Vector2.ZERO, r, 0, TAU, 88, Color(Signs.VIOLET, .72), 3, true)
			if f > 0:
				_vortex(canvas, r, f)
		else:
			var points: PackedVector2Array = cast.points
			for i in range(cast.index, mini(cast.index + 4, points.size())):
				var p := points[i]
				var remaining: float = cast.next + (i - cast.index) * TowerRank.CARPET_INTERVAL - game.time
				var a := clampf(1.05 - remaining, .14, 1)
				canvas.draw_set_transform(p, 0, scale)
				var ring: float = cast.radius * (.51 + .49 * a)
				canvas.draw_circle(Vector2.ZERO, ring, Color("ee4c24", .23 * a), true, -1, true)
				canvas.draw_arc(Vector2.ZERO, ring, 0, TAU, 48, Color("ffa045", .82 * a), 4, true)
				_reperes(canvas, ring, Color(LIGHT, a))
				if i + 1 < points.size():
					var dir := ((points[i + 1] - p) / scale).normalized()
					var tip := dir * ring * .42
					canvas.draw_polyline(PackedVector2Array([dir.orthogonal() * 15, tip, -dir.orthogonal() * 15]), Color(LIGHT, a), 6, true)
	canvas.draw_set_transform(Vector2.ZERO)

# La maîtrise peut modifier le rayon. Les six bras partagent la courbe
# et les deux épaisseurs, indépendamment de la phase de rotation.
class Spirale:
	var chemin := PackedVector2Array()
	var bras := [Motif.new(), Motif.new()]

	func _init(rayon: float) -> void:
		for j in 28:
			var u := j / 27.0
			chemin.append(Vector2.from_angle(-2.9 * u) * rayon * (.08 + .9 * u))
		for i in 2:
			bras[i].courbe(chemin, 17, Color("7636ff", .32))
			bras[i].courbe(chemin, 3, Color(Signs.VIOLET if i else CYAN, .66))

static func _vortex(canvas: CanvasItem, r: float, f: float) -> void:
	if not _spirales.has(r):
		_spirales[r] = Spirale.new(r)
	var spirale: Spirale = _spirales[r]
	var angle := f * (6 + 4 * f)
	for i in 6:
		var pose := Transform2D(TAU * i / 6 + angle, Vector2.ZERO)
		spirale.bras[i % 2].placer(_tourbillon, pose)
		var k := 26 - floori(fposmod(f * 4 + .33 * i, 1) * 24)
		_tourbillon.segment(pose * spirale.chemin[k], pose * spirale.chemin[k - 1], 6, LIGHT)
	_tourbillon.dessiner(canvas)
	for i in 3:
		var u := fposmod(f * 4 + i / 3.0, 1)
		canvas.draw_arc(Vector2.ZERO, r * (1 - u), 0, TAU, 55, Color(CYAN, .54 * sin(u * PI)), 3, true)

static func draw_active(canvas, game: Simulation) -> void:
	var t := game.time
	for cast in game.active_abilities:
		if cast.kind == TowerRank.MAGNET:
			_magnet(canvas, cast, t - cast.start)
		else:
			for i in range(cast.index, mini(cast.index + 2, cast.points.size())):
				var left: float = cast.next + (i - cast.index) * TowerRank.CARPET_INTERVAL - t
				if left > TowerRank.CARPET_DELAY:
					continue
				var u := left / TowerRank.CARPET_DELAY
				var v := Vector2(-.28, 1).normalized()
				var pos: Vector2 = cast.points[i] - v * (u * (255 + 130 * (1 - u)))
				var tail := pos - v * (78 + 48 * u)
				canvas._halo(pos, 68, Color("ff8323", .87))
				canvas.draw_colored_polygon(PackedVector2Array([tail, pos + v.orthogonal() * 15, pos - v.orthogonal() * 15]), Color("ff842c", .88))
				canvas.draw_line(pos, pos.lerp(tail, .74), LIGHT, 6, true)
				_shell(canvas, pos, v, 1.16)
	for mob in game.mobs:
		if not mob.targetable or mob.marks.is_empty():
			continue
		var m := mob.marks
		var center: Vector2 = canvas._centre(mob)
		if mob.is_stunned(t):
			_stars(canvas, center - Vector2(0, 55), t)
		if m.has("shells"):
			for i in m.shells:
				var dir := Vector2.from_angle(.93 + i * 1.23)
				var p := center - dir * 38
				canvas._halo(p, 33, Color(Signs.SHELL, .73 + .24 * sin(t * 11)))
				_shell(canvas, p, dir, .80)
		if t < m.get("crushed", 0.0):
			var p := center - Vector2(0, 63 + sin(t * 5) * 3)
			var a := minf(1.0, (m.crushed - t) * 3)
			canvas.draw_circle(p, 21, Color(NAVY, .91 * a), true, -1, true)
			Signs.emblem(canvas, TowerRank.CRUSHER, p, 16, a)
			canvas.draw_arc(p, 23, -PI * .5, -PI * .5 + TAU * (m.crushed - t) / TowerRank.WOUND_DURATION, 35, Color(Signs.CRUSH, a), 3, true)

static func _magnet(canvas, cast: Dictionary, age: float) -> void:
	var flight := clampf(age / TowerRank.MAGNET_FLIGHT, 0, 1)
	var f := clampf((age - TowerRank.MAGNET_FLIGHT) / TowerRank.MAGNET_HOLD, 0, 1)
	var start: Vector2 = cast.origin - Vector2(0, 97)
	var end: Vector2 = cast.points[0] - Vector2(0, 119 + 6 * sin(10 * age))
	var p := start.lerp(end, flight) - Vector2(0, 116 * sin(flight * PI))
	var ink := Signs.VIOLET.lerp(Color("ff5299"), smoothstep(.70, 1.0, f))
	if f > 0:
		canvas.draw_line(p, cast.points[0], Color(ink, .25), 27, true)
		canvas.draw_line(p, cast.points[0], Color(CYAN, .65), 3, true)
	var size := 25 + flight * 7 + 4 * sin(age * (7 + f * 3))
	canvas._halo(p, size * 2.8, Color(ink, .85))
	canvas.draw_circle(p, size, NAVY, true, -1, true)
	canvas.draw_arc(p, size, 0, TAU, 48, ink, 4, true)
	canvas.draw_arc(p, size + 8, -PI * .5, -PI * .5 + TAU * (1 - f), 48, LIGHT, 4, true)
	canvas.draw_set_transform(p, 4 * age + f * 6)
	Signs.emblem(canvas, TowerRank.MAGNET, Vector2.ZERO, size * .82)
	canvas.draw_set_transform(Vector2.ZERO)

static func _static_init() -> void:
	var corps := PackedVector2Array([Vector2(-19, -9), Vector2(5, -9), Vector2(19, 0), Vector2(5, 9), Vector2(-19, 9)])
	_obus.polygone(corps, Geometry2D.triangulate_polygon(corps), Color("f36638"))
	corps.append(corps[0])
	_obus.courbe(corps, 3.2, NAVY)
	_obus.segment(Vector2(-12, -9), Vector2(-12, 9), 5, LIGHT)
	_obus.segment(Vector2(-5, -4), Vector2(5, -4), 4, Signs.SALVO)
	var zigzag := PackedVector2Array([Vector2.ZERO, Vector2(15, 18), Vector2(-2, 18), Vector2(9, 39)])
	_eclair.courbe(zigzag, 8, Color("438af3"))
	_eclair.courbe(zigzag, 3, CYAN)

static func _shell(canvas: CanvasItem, p: Vector2, axis: Vector2, scale: float) -> void:
	canvas.draw_set_transform(p, axis.angle(), Vector2.ONE * scale)
	_obus.dessiner_fixe(canvas, 1)
	canvas.draw_set_transform(Vector2.ZERO)

static func _stars(canvas, p: Vector2, t: float) -> void:
	canvas.draw_set_transform(p, -.16, Vector2(1, .34))
	canvas.draw_arc(Vector2.ZERO, 42, 0, TAU, 35, CYAN, 4, true)
	canvas.draw_set_transform(Vector2.ZERO)
	for i in 3:
		var v := Vector2.from_angle(t * 6.0 + TAU * i / 3)
		var q := p + (v * Vector2(42, 14)).rotated(-.16)
		_etoiles.halo(q, 31, Signs.SALVO)
		_etoiles.polygone(Transform2D(0, Vector2.ONE * 15, 0, q) * Signs._star, Signs._triangles, NAVY)
		_etoiles.polygone(Transform2D(0, Vector2.ONE * 12, 0, q) * Signs._star, Signs._triangles, LIGHT)
	_etoiles.dessiner(canvas)
	for j: int in [-1, 1]:
		var start := p + Vector2(37 * j, 19 + 6 * sin(30 * t + j))
		_eclair.placer(_foudre, Transform2D(0, Vector2(j, 1), 0, start))
	_foudre.dessiner(canvas)

static func blast(canvas, kind: String, p: Vector2, r: float, f: float) -> void:
	var ink := Signs.tint(kind)
	var magnetic := kind == TowerRank.MAGNET
	var hot := CYAN if magnetic else Color("ff5827")
	var u := 1 - f
	var radius := r * (1 - pow(u, 4))
	canvas.draw_set_transform(p, 0, Vector2(1, .77))
	canvas.draw_arc(Vector2.ZERO, maxf(1, radius), 0, TAU, 72, Color(hot, u), 15 * u + 1, true)
	canvas.draw_arc(Vector2.ZERO, maxf(1, radius * .9), 0, TAU, 72, Color(LIGHT, u), 5, true)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas._halo(p, r * 1.35, Color(ink, u))
	var gerbe := _magnetique if magnetic else _souffle
	gerbe.dessiner(canvas, p, r, radius, f, ink)
	if kind == TowerRank.IMPALE:
		for i in range(-1, 2):
			var q := p + Vector2(i * (22 + 41 * f), -42 - 95 * f + abs(i) * 18)
			canvas._halo(q, 52 * u, ink)
			Signs._spark(canvas, q, 28 * u, LIGHT)
