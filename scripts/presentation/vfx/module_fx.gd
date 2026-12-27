extends RefCounted
## Les projectiles secondaires gardent leurs points d'impact. Les marques et les zones
## persistantes suivent directement la simulation, y compris après une reprise.
const Auras := preload("auras.gd")
const Motif := preload("motif.gd")
const Plan := preload("plan_atlas.gd")
const ATLAS := preload("res://assets/auras.png")
const RAYON := 22.0
const Status := preload("module_status.gd")
const NAVY := Color("091c3e")
const LIGHT := Color("fffce2")
const MAX_EFFECTS := 96
const COOLDOWNS := {"M002": ["rest", 2.0], "M071": ["push", 3.0]}
# Les deux dessins sont indépendants au-delà de la somme des demi-largeurs
# du halo du fond et de la course du reflet avec son propre halo.
const ECART := RAYON * 2.3 + RAYON + 14
# Les gerbes de 4 et 10 éclats ont la même succession de segments et disques.
static var _jets := Motif.new()
static var _eclats := Motif.new()
static var _mousse := Motif.new()
static var _flaque := Motif.new()
static var _anneau := Motif.new()
static var _liseret := Motif.new()
static var _apparition := Motif.new(true)
static var _bord := Motif.new()
static var _jauge := Motif.new()
static var _balise := Motif.new()
static var _anneaux := Motif.new()
static var _brulure := Motif.new(true)
static var _bulles := PackedVector2Array()
static var _phases := PackedFloat64Array()
static var _petits := PackedVector2Array()
static var _grands := PackedVector2Array()
static var _vagues := PackedVector2Array()

static func _static_init() -> void:
	_anneau.preparer_arc(0, TAU, 14, 2.5)
	_liseret.preparer_arc(3.2, 4.7, 6, 3)
	_bord.preparer_arc(0, TAU, 36, 3.6)
	_jauge.preparer_arc(-PI * .5, PI * 1.5, 36, 3.8)
	var arc := PackedVector2Array()
	for i in 9:
		arc.append(Vector2.from_angle(.68 * i / 8.0) * 43)
	_balise.courbe(arc, 3.5, Status.PINK)
	for i in 12:
		_bulles.append(Vector2.from_angle(i * TAU / 12 + .14))
		_phases.append(fposmod(.618 * i, 1))
	for i in 4:
		_petits.append(Vector2.from_angle(TAU * i / 4 + .28))
	for i in 10:
		_grands.append(Vector2.from_angle(TAU * i / 10 + .28))
	for i in 48:
		_vagues.append(Vector2.from_angle(TAU * i / 48))

var bursts: Array[Dictionary] = []
var _lit := {}
var _time := 0.0
var _centres := PackedVector2Array()
var _icones: Array[Texture2D] = []
var _fond := Plan.new(ATLAS, Auras.regions_badges)
var _reflet := Plan.new(ATLAS, Auras.regions_badges)

func reset() -> void:
	bursts.clear()
	_lit.clear()

func trigger(tower: TowerState, id: String, point: Vector2, origin: Vector2, radius: float, game: Simulation) -> void:
	if game.state != "wave":
		return
	var start := origin
	var end := point
	if tower and start == tower.position:
		start.y -= 63
	if tower and end == tower.position:
		end.y -= 49
	elif not radius and id != Research.THREAD:
		end.y -= 31
	if origin.is_finite() and start == origin:
		start.y -= 31
	if id == "M011":
		var temp := start
		start = end
		end = temp
	var span := .53 if radius else (.34 if origin.is_finite() else .26)
	# Sur une onde, les marques restent individuelles. Une seule étincelle par
	# cible suffit lorsque plusieurs bonus renforcent le même impact.
	if not origin.is_finite() and not radius and bursts:
		var prev := bursts.back() as Dictionary
		if prev.end == end and prev.time == game.time and prev.origin == start:
			return
	if bursts.size() >= MAX_EFFECTS:
		bursts.pop_front()
	bursts.append({"id": id, "origin": start, "end": end, "radius": radius, "time": game.time, "span": span})

func _pair(tower: TowerState, wave: bool) -> PackedStringArray:
	# Le montage figé omet les cases vides. Une paire incomplète doit
	# conserver les indices d'origine, même si seul le second badge brille.
	if wave and tower.fitted.size() == Research.SLOTS:
		return tower.fitted
	return tower.modules

func update(game: Simulation) -> void:
	if game.time < _time:
		reset()
	_time = game.time
	var wave := game.state == "wave"
	if not wave:
		bursts.clear()
	for i in range(bursts.size() - 1, -1, -1):
		if game.time - bursts[i].time >= bursts[i].span:
			bursts.remove_at(i)
	# Les badges restent ancrés à leur emplacement, même si l'autre s'éteint.
	for key in _lit.keys():
		var entry: Dictionary = _lit[key]
		var tower := game.towers[entry.slot]
		if not tower or tower.build_id != entry.owner or _pair(tower, wave)[entry.index] != entry.id:
			_lit.erase(key)
	for tower in game.towers:
		if not tower or (wave and tower.fitted.is_empty()):
			continue
		var pair := _pair(tower, wave)
		for i in pair.size():
			var id := pair[i]
			if not id or id == Research.HARMONY or id == "M004":
				continue
			var key := tower.slot * Research.SLOTS + i
			var fill := Status.fill(tower, id, game)
			if fill > 0.0:
				if key not in _lit or _lit[key].fill <= 0:
					_lit[key] = {"slot": tower.slot, "index": i, "id": id, "owner": tower.build_id, "start": game.time}
				_lit[key].fill = fill
			elif key in _lit:
				if _lit[key].fill > 0:
					_lit[key].fill = 0.0
					_lit[key].end = game.time
				elif game.time - _lit[key].end >= .19:
					_lit.erase(key)

func ground(canvas: Node2D, game: Simulation) -> void:
	var stars := game.constellations
	if stars.partner:
		_thread(canvas, stars.bearers[Research.THREAD], stars.partner, game.time)
	for ally in stars.relatives:
		canvas.draw_set_transform(ally.position, 0, Vector2(1, .46))
		var phase := game.time * .8
		for i in 3:
			var start := phase + TAU * i / 3
			canvas.draw_arc(Vector2.ZERO, 64, start, start + 1.56, 20, Color(Status.MINT, .78), 5, true)
			canvas.draw_circle(Vector2.from_angle(start) * 64, 5, LIGHT, true, -1, true)
		canvas.draw_set_transform(Vector2.ZERO)
	if game.state != "wave":
		return
	var projection := Vector2(1, game.board.route.y_scale)
	for pool in game.acid_zones:
		_acid(canvas, pool, projection, game.time)
	for tower in game.towers:
		if not tower or not tower.counters.has("mines"):
			continue
		for mine in tower.counters.mines:
			_mine(canvas, mine.position, projection, game.time)

func _thread(canvas: Node2D, source: TowerState, partner: TowerState, now: float) -> void:
	var a := source.position
	var b := partner.position
	var pulse := Status.pulse(source, Research.THREAD, now)
	var glow := .28 + .07 * sin(4 * now) + .38 * pulse
	canvas.draw_line(a, b, Color(NAVY, .52), 13, true)
	canvas.draw_line(a, b, Color(Status.LILAC, glow), 18 + pulse * 10, true)
	canvas.draw_line(a, b, Status.SKY, 6 + pulse * 3, true)
	canvas.draw_line(a, b, LIGHT, 2.4, true)
	var count := maxi(2, ceili(a.distance_to(b) / 95))
	for i in count:
		var f := fposmod((i + now * .9) / count, 1)
		var point := a.lerp(b, f)
		var size := 3 + 5 * sin(f * PI) + pulse * 4
		canvas.draw_circle(point, size + 3, Color(Status.SKY, glow), true, -1, true)
		canvas.draw_line(point - Vector2.UP * size, point + Vector2.UP * size, LIGHT, 3, true)
		canvas.draw_line(point - Vector2.RIGHT * size, point + Vector2.RIGHT * size, LIGHT, 3, true)

func _acid(canvas: Node2D, pool: Dictionary, projection: Vector2, t: float) -> void:
	var remaining := clampf((pool.until - t) / Status.Rules.ACID_DURATION, 0, 1)
	var alpha := minf(1, remaining * 9)
	var r := Status.Rules.ACID_RADIUS
	var expansion := .38 + .62 * smoothstep(0, .07, 1 - remaining)
	var edge := PackedVector2Array()
	canvas.draw_set_transform(pool.point, 0, projection)
	# Le liquide ondule à l'intérieur du périmètre exact de réaction.
	for j in 48:
		var a := TAU * j / 48
		var wave := .80 + .085 * sin(5 * a + t * 1.8) + .065 * sin(8 * a - t * 2.2)
		edge.append(_vagues[j] * r * expansion * wave)
	canvas.draw_colored_polygon(edge, Color("138878", .64 * alpha))
	edge.append(edge[0])
	canvas.draw_polyline(edge, Color("68ee81", .57 * alpha), 13, true)
	canvas.draw_polyline(edge, Color("ccff73", .85 * alpha), 3, true)
	canvas.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color("165353", alpha * .80), 5, true)
	canvas.draw_arc(Vector2.ZERO, r, -PI/2, -PI/2 + TAU * remaining, 48, Color(Status.ACID, alpha), 3.5, true)
	for j in 8:
		var phase := fposmod(t * 1.1 + j * .618, 1)
		var q := Vector2.from_angle(2.4 * j) * (20 + (j * 33) % 56) * expansion - Vector2(0, 19 * phase)
		var size := 4 + phase * 8
		var a := alpha * sin(phase * PI)
		_flaque.disque(q, size, Color("97f756", a * .45))
		_anneau.arc(_flaque, q, size, Color(Status.ACID, a))
		_liseret.arc(_flaque, q, size * .72, Color(LIGHT, a))
	_flaque.dessiner(canvas)
	canvas.draw_set_transform(Vector2.ZERO)

func _mine(canvas: Node2D, p: Vector2, projection: Vector2, t: float) -> void:
	var blink := .5 + .5 * sin(7 * t + p.x)
	canvas.draw_set_transform(p, 0, projection)
	canvas.draw_circle(Vector2.ZERO, 27, Color("183052aa"), true, -1, true)
	for j in 3:
		var a := t * .6 + j * TAU / 3
		canvas.draw_arc(Vector2.ZERO, Status.Rules.MINE_TRIGGER, a, a + 1.31, 14, Color(Status.GOLD, .5 + blink * .4), 3.5, true)
		canvas.draw_arc(Vector2.ZERO, 21, a, a + 1.75, 12, Status.GOLD, 6, true)
	canvas.draw_set_transform(Vector2.ZERO)
	p.y -= 6
	canvas.draw_circle(p, 17, NAVY, true, -1, true)
	canvas.draw_circle(p, 12, Color("ff6549"), true, -1, true)
	canvas.draw_circle(p, 4 + 5 * blink, LIGHT, true, -1, true)

func draw(canvas, game: Simulation) -> void:
	if game.state == "wave":
		# La flaque reste au sol. Quand un brasier la recouvre, ses bulles
		# passent devant les flammes jusqu'à la pulsation qui la consomme.
		for pool in game.acid_zones:
			for fire in game.ground_zones:
				if game.board.route.distance(pool.point, fire.point) <= Status.Rules.ACID_RADIUS:
					var age: float = game.time + Status.Rules.ACID_DURATION - pool.until
					_bubbles(canvas, pool.point, game.board.route.y_scale, age)
					break
		for fx in bursts:
			_burst(canvas, fx, game.board.route.y_scale)
		for mob in game.mobs:
			if mob.targetable and mob.marks:
				_marks(canvas, mob)
	for key in _lit:
		var entry: Dictionary = _lit[key]
		var tower := game.towers[entry.slot]
		if tower and tower.build_id == entry.owner:
			_badge(canvas, tower, entry)
	_terminer_lot(canvas)

func _bubbles(canvas: Node2D, center: Vector2, projection: float, age: float, burst := false) -> void:
	for i in 12:
		var phase := _phases[i]
		var f := age if burst else fposmod(age * 1.65 + phase, 1)
		var alpha := 1.0 - f * f if burst else sin(f * PI) * smoothstep(0, .18, age)
		var reach := (52 + 85 * f if burst else 69 + 22 * phase) * Status.Rules.ACID_RADIUS / 120.0
		var p := center + _bulles[i] * Vector2(1, projection) * reach
		p.y -= sin(f * PI) * (32 + 43 * phase) if burst else 30 * f
		var r := (7 + 5 * phase) * (.65 + alpha * .35)
		_mousse.disque(p, r + 2, Color("135b50", alpha))
		_mousse.disque(p, r, Color(Status.ACID, alpha))
		_mousse.disque(p + Vector2(0, r * .17), r * .73, Color("52ce63", alpha))
		_mousse.disque(p - Vector2.ONE * r * .33, r * .27, Color(LIGHT, alpha))
	_mousse.dessiner(canvas)

func _badge(canvas, tower: TowerState, entry: Dictionary) -> void:
	var id: String = entry.id
	var ink := Status.color(id)
	var side: float = 2.0 * entry.index - 1.0
	var p := tower.position + Vector2(side * 28, 38)
	if entry.fill <= 0.0:
		_terminer_lot(canvas)
		# La disparition de l'icône marque la fin exacte. Le contour se dissipe.
		var age := clampf((_time - entry.end) / .19, 0, 1)
		canvas.draw_arc(p, RAYON + age * 10, 0, TAU, 28, Color(ink, (1 - age) * .8), 3.2, true)
		return
	var pop := 1.0 - smoothstep(0.0, .21, _time - entry.start)
	var flash := Status.pulse(tower, id, _time)
	if pop == 0.0 and flash == 0.0 and entry.fill == 1.0:
		_plein(canvas, p, id, ink, side)
	else:
		_terminer_lot(canvas)
		var r := RAYON + 5 * pop + 2.4 * flash
		_apparition.halo(p, r * 2.3, Color(ink, .44 + flash * .32))
		_apparition.disque(p, r + 3, NAVY)
		_bord.arc(_apparition, p, r, Color(ink, .29))
		if entry.fill == 1.0:
			_jauge.arc(_apparition, p, r, ink)
		_apparition.dessiner(canvas)
		if entry.fill != 1.0:
			var a := -PI * .5
			canvas.draw_arc(p, r, a, a + TAU * maxf(.012, entry.fill), 36, ink, 3.8, true)
		canvas._image(ResearchCanvas.ART[id], p, 1.74 * r)
		if entry.fill >= .99 or pop > 0:
			var point := p + Vector2.from_angle(_time * 2.4 + side) * r
			canvas.draw_circle(point, 3.7, LIGHT, true, -1, true)
			canvas._halo(point, 14, ink)
	if id in ["M007", "M008", "M011", "M100", "M101"]:
		_terminer_lot(canvas)
		var x := tower.position.x + side * 62
		for i in 2:
			var f := fposmod(_time * 1.45 + i * .5, 1)
			var tip := Vector2(x, p.y - 20 - 51 * f)
			canvas.draw_polyline(PackedVector2Array([tip + Vector2(-9, 8), tip, tip + Vector2(9, 8)]),
					Color(ink, sin(f * PI)), 4.5, true)

# Les badges indépendants partagent deux maillages de l'atlas. Entre eux,
# le moteur peut réunir les icônes qui utilisent la même texture d'origine.
func _terminer_lot(canvas) -> void:
	if _centres.is_empty():
		return
	_fond.dessiner(canvas)
	for i in _centres.size():
		canvas._image(_icones[i], _centres[i], 1.74 * RAYON)
	_reflet.dessiner(canvas)
	_centres.clear()
	_icones.clear()

func _plein(canvas, p: Vector2, id: String, ink: Color, side: float) -> void:
	# Deux modules d'une même tour se recouvrent. Garder l'ordre de peinture.
	for autre in _centres:
		if absf(p.x - autre.x) < ECART and absf(p.y - autre.y) < ECART:
			_terminer_lot(canvas)
			break
	_centres.append(p)
	_icones.append(ResearchCanvas.ART[id])
	var demi := Vector2.ONE * Auras.DEMI_BADGE
	_fond.quad(Auras.HALO, p, Vector2.ONE * (RAYON * 2.3), Color(ink, .44))
	_fond.quad(Auras.FOND, p, demi, NAVY)
	_fond.quad(Auras.BORDURE, p, demi, Color(ink, .29))
	_fond.quad(Auras.CHARGE, p, demi, ink)
	var point := p + Vector2.from_angle(_time * 2.4 + side) * RAYON
	_reflet.quad(Auras.REFLET, point, Vector2.ONE * Auras.DEMI_REFLET, LIGHT)
	_reflet.quad(Auras.HALO, point, Vector2.ONE * 14, ink)

func _marks(canvas, mob: MobState) -> void:
	var m := mob.marks
	var active: Array[String] = []
	var brake := 0.0
	if m.has("brakes"):
		brake = clampf((m.brakes.values().max() - _time) / Status.Rules.BRAKE_DURATION, 0, 1)
		if brake > 0:
			_brake(canvas, mob, brake)
	if m.has("disrupted_at") and _time < mob.disabled_until:
		var left: float = (mob.disabled_until - _time) / (mob.disabled_until - m.disrupted_at)
		var center: Vector2 = canvas._centre(mob)
		for i in 3:
			var angle := i * TAU / 3 - PI * .5
			canvas.draw_arc(center, 43, angle, angle + left * 1.85, 15, NAVY, 6, true)
			canvas.draw_arc(center, 43, angle, angle + left * 1.85, 15, Status.LILAC, 3.5, true)
	for id in Status.MARKS:
		if id == "M073" and brake > 0:
			active.append(id)
			continue
		var key: String = Status.MARKS[id][0]
		if _time >= m.get(key, 0.0) or (key == "wound" and _time < m.get("crushed", 0.0)):
			continue
		active.append(id)
	for id in COOLDOWNS:
		if _time < m.get(COOLDOWNS[id][0], 0.0):
			active.append(id)
	if not active:
		return
	var center: Vector2 = canvas._centre(mob)
	if "M001" in active:
		for i in 3:
			var f := fposmod(_time * 1.9 + .33 * i, 1)
			var pos := center + Vector2(sin(f * 6 + i * 2.1) * 24, 23 - f * 67)
			_brulure.halo(pos, 21, Color(Status.FIRE, 1 - f))
			_brulure.disque(pos, 4.6 - 3 * f, Color("ffe585", 1 - f))
		_brulure.dessiner(canvas)
	if "M079" in active or "M090" in active:
		for j in 4:
			var angle := j * PI * .5 + _time * .94
			_balise.placer(_anneaux, Transform2D(angle, center))
		_anneaux.dessiner(canvas)
	for i in active.size():
		var id := active[i]
		var mark: Array = COOLDOWNS[id] if id in COOLDOWNS else Status.MARKS[id]
		var ratio := brake if id == "M073" and brake > 0 else clampf((m[mark[0]] - _time) / mark[1], 0, 1)
		var ink := Status.GOLD if id == "M073" and not brake else Status.color(id)
		var row := floori(i / 4.0)
		var x := (i % 4 - .5 * (mini(4, active.size() - row * 4) - 1)) * 27
		var p := mob.position + Vector2(x, 10 + row * 26 - mob.jump_height)
		canvas.draw_circle(p, 14.8, NAVY, true, -1, true)
		canvas._image(ResearchCanvas.ART[id], p, 23, .54 if id in COOLDOWNS else 1.0)
		canvas.draw_arc(p, 13, -PI * .5, TAU * ratio - PI * .5, 22, ink, 2.8, true)

## Les chevrons remontent la trajectoire tant que le frein agit.
func _brake(canvas, mob: MobState, left: float) -> void:
	var back := Vector2.from_angle(mob.angle) * (1 if mob.returning else -1)
	var side := back.orthogonal()
	var center: Vector2 = canvas._centre(mob)
	var width: float = canvas.skin.creatures[mob.species.id].width
	var fade := smoothstep(0, .13, left)
	var progress := (1.0 - left) * 2.0
	for i in 3:
		var p := center + back * (width * .53 + 9 + i * 13 + 4 * sin(progress * PI))
		var shine := .5 + .5 * cos(TAU * (progress - i * .2))
		var alpha := fade * (.54 + .46 * shine)
		var tip := p + back * 6
		var base := p - back * 3
		var points := PackedVector2Array([base - side * 10, tip, base + side * 10])
		var ink := Status.SKY.lerp(LIGHT, shine * .8)
		canvas._halo(p, 23, Color(Status.SKY, alpha * .65))
		canvas.draw_polyline(points, Color(NAVY, alpha), 8, true)
		canvas.draw_polyline(points, Color(ink, alpha), 4.5, true)

func _burst(canvas, fx: Dictionary, y_scale: float) -> void:
	var f := clampf((_time - fx.time) / fx.span, 0, 1)
	var u := 1.0 - f
	var ink := Status.color(fx.id)
	var p: Vector2 = fx.end
	var start: Vector2 = fx.origin
	if start.is_finite():
		var axis := start.direction_to(p)
		var tip := start.lerp(p, minf(1.0, f * 3.4))
		var tail := start.lerp(p, smoothstep(.16, .86, f))
		if tail.distance_squared_to(tip) > .1:
			_jets.segment(tail, tip, 10, Color(NAVY, .5 * u))
			_jets.segment(tail, tip, 6.5, Color(ink, u))
			_jets.segment(tail, tip, 2.6, Color(LIGHT, u))
			_jets.dessiner(canvas)
			canvas._halo(tip, 30, Color(ink, u))
			var v := axis.orthogonal() * 5
			canvas.draw_colored_polygon(PackedVector2Array([tip + axis * 8, tip + v - axis * 6, tip - v - axis * 6]), LIGHT)
	if fx.radius > 0:
		canvas.draw_set_transform(p, 0, Vector2(1, y_scale))
		var r: float = fx.radius * (1 - u * u * .90)
		canvas.draw_circle(Vector2.ZERO, r, Color(ink, .22 * u), true, -1, true)
		canvas.draw_arc(Vector2.ZERO, r, 0, TAU, 44, Color(ink, u), 7 * u + 1, true)
		canvas.draw_arc(Vector2.ZERO, r * .83, 0, TAU, 44, Color(LIGHT, u), 2.8, true)
		canvas.draw_set_transform(Vector2.ZERO)
		if fx.id == "M076":
			_bubbles(canvas, p, y_scale, f, true)
	else:
		canvas._halo(p, 49 * u, Color(ink, u * .73))
	var extent := float(fx.radius) if fx.radius else 42.0
	var directions := _grands if fx.radius else _petits
	var distance := extent * (1 - u * u) * .85 + 9
	var projection := Vector2(1, y_scale)
	for dir in directions:
		var pos := p + dir * distance * projection
		_eclats.segment(pos, pos + dir * 16 * u, 4.8, Color(ink, u))
		_eclats.disque(pos, 2.8 * u, Color(LIGHT, u))
	_eclats.dessiner(canvas)
