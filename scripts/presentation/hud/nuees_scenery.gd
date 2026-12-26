class_name NueesScenery
extends RefCounted
## Décors nuageux communs au combat, à la transition et à la boutique Nuées.

const ENTER_DURATION := 1.15
const EXIT_DURATION := 1.15
const CITY_DURATION := 1.10

const CIEL: Texture2D = preload("res://assets/boutique/nuees/ciel.svg")
const ETOILES: Texture2D = preload("res://assets/boutique/nuees/etoiles.svg")
const HALO: Texture2D = preload("res://assets/boutique/nuees/halo.svg")
const SOCLE: Texture2D = preload("res://assets/boutique/nuees/socle_nuees.svg")
const ARABESQUE: Texture2D = preload("res://assets/boutique/nuees/arabesque.svg")
const RIDEAU_VILLE: Texture2D = preload("res://assets/boutique/nuees/rideau_ville.svg")
const DEFAULT_PLANET: Texture2D = preload("res://assets/atlas/nacre/planete.svg")

const COMBAT_CLOUDS: Array[Texture2D] = [
	preload("res://assets/boutique/nuees/combat_0.svg"),
	preload("res://assets/boutique/nuees/combat_1.svg"),
	preload("res://assets/boutique/nuees/combat_2.svg"),
	preload("res://assets/boutique/nuees/combat_3.svg"),
	preload("res://assets/boutique/nuees/combat_4.svg"),
	preload("res://assets/boutique/nuees/combat_5.svg"),
]
const NUEES_CLOUDS: Array[Texture2D] = [
	preload("res://assets/boutique/nuees/nuee_0.svg"),
	preload("res://assets/boutique/nuees/nuee_1.svg"),
	preload("res://assets/boutique/nuees/nuee_2.svg"),
	preload("res://assets/boutique/nuees/nuee_3.svg"),
	preload("res://assets/boutique/nuees/nuee_4.svg"),
	preload("res://assets/boutique/nuees/nuee_5.svg"),
]
const WEST_BANKS: Array[Texture2D] = [
	preload("res://assets/boutique/nuees/rive_gauche_0.svg"),
	preload("res://assets/boutique/nuees/rive_gauche_1.svg"),
	preload("res://assets/boutique/nuees/rive_gauche_2.svg"),
	preload("res://assets/boutique/nuees/rive_gauche_3.svg"),
	preload("res://assets/boutique/nuees/rive_gauche_4.svg"),
	preload("res://assets/boutique/nuees/rive_gauche_5.svg"),
]
const EAST_BANKS: Array[Texture2D] = [
	preload("res://assets/boutique/nuees/rive_droite_0.svg"),
	preload("res://assets/boutique/nuees/rive_droite_1.svg"),
	preload("res://assets/boutique/nuees/rive_droite_2.svg"),
	preload("res://assets/boutique/nuees/rive_droite_3.svg"),
]
const FRONT_CLOUDS: Array[Texture2D] = [
	preload("res://assets/boutique/nuees/avant_0.svg"),
	preload("res://assets/boutique/nuees/avant_1.svg"),
]

const SKY_SIZES: Array[float] = [958.0, 851.0, 760.0, 583.0, 509.0, 455.0]
const BATTLE_Y: Array[float] = [340.0, 463.0, 557.0, 695.0, 759.0, 808.0]
const SHOP_Y: Array[float] = [127.0, 235.0, 368.0, 503.0, 578.0, 659.0]
const SHOP_X: Array[float] = [-68.0, -166.0, -62.0, -190.0, -82.0, -120.0]
const SHOP_SY: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 0.96]
const HORIZ_DURATIONS: Array[float] = [1.13, 1.02, 0.92, 0.92, 0.80, 0.67]

# Calques verticaux alignés sur la physique des plans horizontaux du bas :
# même élan d'entrée (genou commun à 0,18 s), premier plan sombre qui se pose en premier (0,67 s)
# tandis que les strates arrière lumineuses continuent de glisser en décalage jusqu'à 1,13 s.
const LATERAL_DURATIONS: Array[float] = [1.13, 0.98, 0.83, 0.67]
const WEST_OFFSETS: Array[float] = [-615.0, -595.0, -570.0, -535.0]
const WEST_DRIFT_Y: Array[float] = [24.0, -18.0, 12.0, -8.0]
const WEST_LOWER_DURATIONS: Array[float] = [0.80, 0.67]

const EAST_OFFSETS: Array[float] = [896.0, 885.0, 851.0, 835.0]
const EAST_DRIFT_Y: Array[float] = [-22.0, 18.0, -12.0, 8.0]

const FRONT_OFFSETS: Array[float] = [215.0, 250.0]
const FRONT_DURATION: Array[float] = [0.80, 0.67]

# Panneaux latéraux droits (Lieux, Bonheur, Fiche, Pause, Pilotes, Résultats) :
# mêmes 4 strates de nuages droits que la boutique, recalées sur la zone utile 1342..1884.
const SIDE_CLOUD_X := 1150.0
const SIDE_CLOUD_WIDTH := 800.0
const SIDE_CLOUD_OFFSETS: Array[float] = [785.0, 775.0, 745.0, 730.0]
const SIDE_CLOUD_DRIFT_Y: Array[float] = [-20.0, 16.0, -10.0, 6.0]
const SIDE_CLOUD_SPANS: Array[float] = [1.00, 0.87, 0.74, 0.62]

const STAR_GLINTS := [
	[314.0, 207.0, 14.0], [533.0, 129.0, 8.0], [41.0, 369.0, 8.0],
	[1442.0, 162.0, 10.0], [1720.0, 236.0, 16.0], [1784.0, 159.0, 7.0],
	[1210.0, 132.0, 9.0], [169.0, 752.0, 16.0], [88.0, 695.0, 7.0],
	[1310.0, 854.0, 7.0], [262.0, 516.0, 13.0], [647.0, 325.0, 15.0],
	[1006.0, 264.0, 16.0], [854.0, 824.0, 14.0], [1634.0, 360.0, 7.0],
]
const PLANET_SHOP_CENTER := Vector2(956.0, 136.0)
const PLANET_SHOP_WIDTH := 182.0

class State:
	var dusk_alpha := 0.0
	var stars_move := 0.0
	var stars_alpha := 0.0
	var halo_move := 0.0
	var halo_alpha := 0.0
	var planet_move := 0.0
	var arena_move := 0.0
	var arena_alpha := 0.0
	var horiz_move: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var horiz_battle_fade := 0.0
	var horiz_shop_fade := 0.0
	var west_layers: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var east_layers: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var front_layers: Array[float] = [0.0, 0.0]
	var hud_move := 0.0
	var hud_alpha := 0.0
	var hud_wallet_alpha := 0.0
	var shop_side_move := 0.0
	var shop_side_alpha := 0.0
	var shop_center_move := 0.0
	var shop_center_alpha := 0.0

	static func battle() -> State:
		return State.new()

	static func shop() -> State:
		var s := State.new()
		s.dusk_alpha = 1.0
		s.stars_move = 1.0
		s.stars_alpha = 1.0
		s.halo_move = 1.0
		s.halo_alpha = 1.0
		s.planet_move = 1.0
		s.arena_move = 1.0
		s.arena_alpha = 1.0
		s.horiz_move = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
		s.horiz_battle_fade = 1.0
		s.horiz_shop_fade = 1.0
		s.west_layers = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
		s.east_layers = [1.0, 1.0, 1.0, 1.0]
		s.front_layers = [1.0, 1.0]
		s.hud_move = 1.0
		s.hud_alpha = 1.0
		s.hud_wallet_alpha = 1.0
		s.shop_side_move = 1.0
		s.shop_side_alpha = 1.0
		s.shop_center_move = 1.0
		s.shop_center_alpha = 1.0
		return s

	func copy() -> State:
		var s := State.new()
		s.dusk_alpha = dusk_alpha
		s.stars_move = stars_move
		s.stars_alpha = stars_alpha
		s.halo_move = halo_move
		s.halo_alpha = halo_alpha
		s.planet_move = planet_move
		s.arena_move = arena_move
		s.arena_alpha = arena_alpha
		s.horiz_move = horiz_move.duplicate()
		s.horiz_battle_fade = horiz_battle_fade
		s.horiz_shop_fade = horiz_shop_fade
		s.west_layers = west_layers.duplicate()
		s.east_layers = east_layers.duplicate()
		s.front_layers = front_layers.duplicate()
		s.hud_move = hud_move
		s.hud_alpha = hud_alpha
		s.hud_wallet_alpha = hud_wallet_alpha
		s.shop_side_move = shop_side_move
		s.shop_side_alpha = shop_side_alpha
		s.shop_center_move = shop_center_move
		s.shop_center_alpha = shop_center_alpha
		return s

	static func at(elapsed: float, returning: bool, from: State = null) -> State:
		var start := from if from else (State.shop() if returning else State.battle())
		var target := 0.0 if returning else 1.0
		var s := State.new()
		s.dusk_alpha = lerpf(start.dusk_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.94)))
		s.stars_move = lerpf(start.stars_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, 1.15)))
		s.stars_alpha = lerpf(start.stars_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.85)))
		s.halo_move = lerpf(start.halo_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, 0.97)))
		s.halo_alpha = lerpf(start.halo_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.70)))
		s.planet_move = lerpf(start.planet_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, 1.10)))
		s.arena_move = lerpf(start.arena_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.12 if returning else 0.0, 0.54 if returning else 0.52)))
		s.arena_alpha = lerpf(start.arena_alpha, target, NueesScenery.ease_in_out(NueesScenery.span(elapsed, 0.18 if returning else 0.0, 0.39 if returning else 0.36)))
		for i in 6:
			s.horiz_move[i] = lerpf(start.horiz_move[i], target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, HORIZ_DURATIONS[i])))
		s.horiz_battle_fade = lerpf(start.horiz_battle_fade, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.64)))
		s.horiz_shop_fade = lerpf(start.horiz_shop_fade, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.82)))
		for i in 4:
			var k_t := NueesScenery.lateral_glide(elapsed, LATERAL_DURATIONS[i])
			s.west_layers[i] = lerpf(start.west_layers[i], target, k_t)
			s.east_layers[i] = lerpf(start.east_layers[i], target, k_t)
		for i in 2:
			var k_low := NueesScenery.flow(NueesScenery.span(elapsed, 0.0, WEST_LOWER_DURATIONS[i]))
			s.west_layers[4 + i] = lerpf(start.west_layers[4 + i], target, k_low)
			s.front_layers[i] = lerpf(start.front_layers[i], target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, FRONT_DURATION[i])))
		s.hud_move = lerpf(start.hud_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.08 if returning else 0.0, 0.75 if returning else 0.54)))
		s.hud_alpha = lerpf(start.hud_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.20 if returning else 0.0, 0.47 if returning else 0.32)))
		s.hud_wallet_alpha = lerpf(start.hud_wallet_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.22 if returning else 0.0, 0.30 if returning else 0.15)))
		s.shop_side_move = lerpf(start.shop_side_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0 if returning else 0.09, 0.54 if returning else 0.63)))
		s.shop_side_alpha = lerpf(start.shop_side_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0 if returning else 0.22, 0.32 if returning else 0.39)))
		s.shop_center_move = lerpf(start.shop_center_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0 if returning else 0.29, 0.46 if returning else 0.54)))
		s.shop_center_alpha = lerpf(start.shop_center_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0 if returning else 0.32, 0.19 if returning else 0.36)))
		return s

class CityTravelState:
	var dawn_alpha := 0.0
	var arena_move := 0.0
	var arena_alpha := 0.0
	var city_move := 0.0
	var city_alpha := 0.0
	var planet_move := 0.0
	var ribbon_t := 0.0
	var battle_hud_move := 0.0
	var battle_hud_alpha := 0.0
	var city_hud_move := 0.0
	var city_hud_alpha := 0.0

	static func battle() -> CityTravelState:
		return CityTravelState.new()

	static func city() -> CityTravelState:
		var s := CityTravelState.new()
		s.dawn_alpha = 1.0
		s.arena_move = 1.0
		s.arena_alpha = 1.0
		s.city_move = 1.0
		s.city_alpha = 1.0
		s.planet_move = 1.0
		s.ribbon_t = 1.0
		s.battle_hud_move = 1.0
		s.battle_hud_alpha = 1.0
		s.city_hud_move = 1.0
		s.city_hud_alpha = 1.0
		return s

	func copy() -> CityTravelState:
		var s := CityTravelState.new()
		s.dawn_alpha = dawn_alpha
		s.arena_move = arena_move
		s.arena_alpha = arena_alpha
		s.city_move = city_move
		s.city_alpha = city_alpha
		s.planet_move = planet_move
		s.ribbon_t = ribbon_t
		s.battle_hud_move = battle_hud_move
		s.battle_hud_alpha = battle_hud_alpha
		s.city_hud_move = city_hud_move
		s.city_hud_alpha = city_hud_alpha
		return s

	static func at(elapsed: float, returning: bool, from: CityTravelState = null) -> CityTravelState:
		var start := from if from else (CityTravelState.city() if returning else CityTravelState.battle())
		var target := 0.0 if returning else 1.0
		var s := CityTravelState.new()
		s.dawn_alpha = lerpf(start.dawn_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.94)))
		s.arena_move = lerpf(start.arena_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, 0.88)))
		s.arena_alpha = lerpf(start.arena_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.62)))
		s.city_move = lerpf(start.city_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, 0.88)))
		s.city_alpha = lerpf(start.city_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0, 0.62)))
		s.planet_move = lerpf(start.planet_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0, 1.10)))
		var rb := NueesScenery.cubic_bezier(NueesScenery.span(elapsed, 0.0, 0.93), 0.42, 0.0, 0.26, 1.0)
		s.ribbon_t = lerpf(start.ribbon_t, target, rb)
		s.battle_hud_move = lerpf(start.battle_hud_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.08 if returning else 0.0, 0.75 if returning else 0.54)))
		s.battle_hud_alpha = lerpf(start.battle_hud_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.20 if returning else 0.0, 0.47 if returning else 0.32)))
		s.city_hud_move = lerpf(start.city_hud_move, target, NueesScenery.flow(NueesScenery.span(elapsed, 0.0 if returning else 0.08, 0.54 if returning else 0.75)))
		s.city_hud_alpha = lerpf(start.city_hud_alpha, target, NueesScenery.ease_css(NueesScenery.span(elapsed, 0.0 if returning else 0.20, 0.32 if returning else 0.47)))
		return s

static func span(elapsed: float, delay: float, duration: float) -> float:
	if duration <= 0.0:
		return 1.0 if elapsed >= delay else 0.0
	return clampf((elapsed - delay) / duration, 0.0, 1.0)

static func _bezier_sample(u: float, p1: float, p2: float) -> float:
	var inv := 1.0 - u
	return ((3.0 * p1 * inv + 3.0 * p2 * u) * inv + u * u) * u

static func _bezier_slope(u: float, p1: float, p2: float) -> float:
	var inv := 1.0 - u
	return 3.0 * inv * inv * p1 + 6.0 * inv * u * (p2 - p1) + 3.0 * u * u * (1.0 - p2)

static func cubic_bezier(t: float, x1: float, y1: float, x2: float, y2: float) -> float:
	if t <= 0.0:
		return 0.0
	if t >= 1.0:
		return 1.0
	var u := t
	for i in 5:
		var dx := _bezier_sample(u, x1, x2) - t
		var slope := _bezier_slope(u, x1, x2)
		if absf(dx) < 0.0001 or absf(slope) < 0.0001:
			break
		u = clampf(u - dx / slope, 0.0, 1.0)
	if absf(_bezier_sample(u, x1, x2) - t) > 0.0005:
		var lo := 0.0
		var hi := 1.0
		for i in 12:
			u = (lo + hi) * 0.5
			if _bezier_sample(u, x1, x2) < t:
				lo = u
			else:
				hi = u
	return _bezier_sample(u, y1, y2)

static func flow(t: float) -> float:
	return cubic_bezier(t, 0.27, 0.01, 0.16, 1.0)

static func lateral_glide(elapsed: float, duration: float, knee_in := 0.18, knee_out := 0.11) -> float:
	var u := span(elapsed, 0.0, duration)
	return cubic_bezier(u, knee_in / duration, 0.01, knee_out / duration, 1.0)

static func spring(t: float) -> float:
	return cubic_bezier(t, 0.25, 1.35, 0.39, 1.0)

static func ease_css(t: float) -> float:
	return cubic_bezier(t, 0.25, 0.1, 0.25, 1.0)

static func ease_in_out(t: float) -> float:
	return cubic_bezier(t, 0.42, 0.0, 0.58, 1.0)

static func draw_star_gleam(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	if radius <= 0.2 or color.a <= 0.005:
		return
	canvas.draw_colored_polygon(gleam_points(center, radius), color)

static func gleam_points(center: Vector2, radius: float) -> PackedVector2Array:
	var rx := radius * 0.82
	var pts := PackedVector2Array()
	var steps := 5
	# Quatre pointes courbées fidèles aux étoiles de la maquette.
	var quads := [
		[Vector2(0, -radius), Vector2(0, 0), Vector2(rx, 0)],
		[Vector2(rx, 0), Vector2(0, 0), Vector2(0, radius)],
		[Vector2(0, radius), Vector2(0, 0), Vector2(-rx, 0)],
		[Vector2(-rx, 0), Vector2(0, 0), Vector2(0, -radius)],
	]
	for q in quads:
		for i in steps:
			var t := float(i) / steps
			var inv := 1.0 - t
			var p: Vector2 = inv * inv * q[0] + 2.0 * inv * t * q[1] + t * t * q[2]
			pts.append(center + p)
	return pts

static func _draw_wide_band(canvas: CanvasItem, tex: Texture2D, x: float, y: float, w: float, h: float, alpha: float, area: Rect2) -> void:
	if alpha <= 0.004:
		return
	var tint := Color(1.0, 1.0, 1.0, alpha)
	canvas.draw_texture_rect(tex, Rect2(x, y, w, h), false, tint)
	if area.position.x < x:
		canvas.draw_set_transform(Vector2(x, y), 0.0, Vector2(-1.0, 1.0))
		canvas.draw_texture_rect(tex, Rect2(0.0, 0.0, w, h), false, tint)
		canvas.draw_set_transform(Vector2.ZERO)
	if area.end.x > x + w:
		canvas.draw_set_transform(Vector2(x + w * 2.0, y), 0.0, Vector2(-1.0, 1.0))
		canvas.draw_texture_rect(tex, Rect2(0.0, 0.0, w, h), false, tint)
		canvas.draw_set_transform(Vector2.ZERO)

static func _draw_horiz_plane(canvas: CanvasItem, index: int, area: Rect2, _margin: Vector2, state: State, _bottom_shift := 0.0) -> void:
	var p := state.horiz_move[index]
	if p <= 0.002:
		return
	var vis := clampf(p / 0.16, 0.0, 1.0)
	var x := lerpf(-120.0, SHOP_X[index], p)
	var hidden_y := area.end.y + 24.0 + index * 18.0
	var y := lerpf(hidden_y, SHOP_Y[index], p)
	var sy := lerpf(1.0, SHOP_SY[index], p)
	var h := SKY_SIZES[index] * sy
	var battle_a := (1.0 - state.horiz_battle_fade) * vis
	var shop_a := state.horiz_shop_fade * vis
	if battle_a > 0.004:
		_draw_wide_band(canvas, COMBAT_CLOUDS[index], x, y, 2160.0, h, battle_a, area)
	if shop_a > 0.004:
		_draw_wide_band(canvas, NUEES_CLOUDS[index], x, y, 2160.0, h, shop_a, area)
	if index == 5 and y + h < area.end.y:
		var fill := Color("071836").lerp(Color("071431"), state.horiz_shop_fade)
		fill.a *= vis
		canvas.draw_rect(Rect2(area.position.x, y + h - 2.0, area.size.x, area.end.y - (y + h) + 4.0), fill)

static func draw_horizon(canvas: CanvasItem, area: Rect2, margin: Vector2, state: State, clock: float) -> void:
	# 1. Ciel radial Nuées (étendu aux grands écrans)
	if state.dusk_alpha > 0.004:
		canvas.draw_rect(area, Color(Color("081536"), state.dusk_alpha))
		canvas.draw_texture_rect(CIEL, Rect2(area.position.x, 0.0, area.size.x, 1080.0), false, Color(1, 1, 1, state.dusk_alpha))
	# 2. Champ d'étoiles avec léger zoom et scintillement
	var star_a := state.stars_alpha * 0.40
	if star_a > 0.004:
		var s := lerpf(1.0, 1.3, state.stars_move)
		var shift := Vector2(100.0, 28.0) * state.stars_move
		var center := HudLayout.REFERENCE_SIZE * 0.5
		canvas.draw_set_transform(center + shift * s, 0.0, Vector2.ONE * s)
		canvas.draw_texture_rect(ETOILES, Rect2(-center, HudLayout.REFERENCE_SIZE), false, Color(1, 1, 1, star_a))
		for g in STAR_GLINTS:
			var phase := fmod(g[0], 5.0)
			var pulse := 0.5 + 0.5 * cos((clock + phase) * PI / 2.0)
			var r: float = g[2] * lerpf(0.62, 1.0, pulse)
			var ga := star_a * lerpf(0.5, 1.0, pulse)
			draw_star_gleam(canvas, Vector2(g[0], g[1]) - center, r, Color(Color("fff6bd"), ga))
		canvas.draw_set_transform(Vector2.ZERO)
	# 3. Halo opale et aurores Nuées
	if state.halo_alpha > 0.004:
		var hy := 145.0 * (1.0 - state.halo_move)
		canvas.draw_texture_rect(HALO, Rect2(area.position.x, hy, area.size.x, 1080.0), false, Color(1, 1, 1, state.halo_alpha))
	# 4. Trois plans de nuages d'horizon (derrière l'île en combat)
	for i in 3:
		_draw_horiz_plane(canvas, i, area, margin, state)

static func around_center(base: Transform2D, offset: Vector2, scale_factor: float) -> Transform2D:
	var c := HudLayout.REFERENCE_SIZE * 0.5
	var xf := Transform2D(0.0, c + offset) * Transform2D(0.0, Vector2.ONE * scale_factor, 0.0, Vector2.ZERO) * Transform2D(0.0, -c)
	return xf * base

static func draw_city_sky(canvas: CanvasItem, sky_tex: Texture2D, area: Rect2, alpha: float) -> void:
	if not sky_tex or alpha <= 0.004:
		return
	var cote := maxf(area.size.x, area.size.y * 16.0 / 9.0)
	var taille := Vector2(cote, cote * 9.0 / 16.0)
	canvas.draw_texture_rect(sky_tex, Rect2(area.get_center() - taille * 0.5, taille), false, Color(1.0, 1.0, 1.0, alpha))

static func draw_city_ribbon(canvas: CanvasItem, area: Rect2, ribbon_t: float, upward := false) -> void:
	if ribbon_t <= 0.002 or ribbon_t >= 0.998:
		return
	var span_y := maxf(1080.0, area.size.y)
	var ox := 0.0
	var oy := 0.0
	if ribbon_t <= 0.43:
		var k := ribbon_t / 0.43
		ox = lerpf(0.0, -76.8, k)
		oy = lerpf(1.15 * span_y, 0.0, k)
	else:
		var k := (ribbon_t - 0.43) / 0.57
		ox = lerpf(-76.8, 0.0, k)
		oy = lerpf(0.0, -1.18 * span_y, k)
	if upward:
		oy = -oy
	_draw_wide_band(canvas, RIDEAU_VILLE, -120.0 + ox, -160.0 + oy, 2160.0, 1400.0, 1.0, area)

static func draw_planet_flight(canvas: CanvasItem, from_tex: Texture2D, to_tex: Texture2D,
		from_rect: Rect2, to_rect: Rect2, p: float, from_rot := 0.0, to_rot := 0.0,
		bob_offset := Vector2.ZERO, bob_rot := 0.0) -> void:
	var tex_a := from_tex if from_tex else DEFAULT_PLANET
	var tex_b := to_tex if to_tex else tex_a
	var center := from_rect.get_center().lerp(to_rect.get_center(), p) + bob_offset
	var size := from_rect.size.lerp(to_rect.size, p)
	var rot := lerpf(from_rot, to_rot, p) + bob_rot
	canvas.draw_set_transform(center, rot)
	if tex_a == tex_b:
		canvas.draw_texture_rect(tex_a, Rect2(-size * 0.5, size), false)
	else:
		var blend := smoothstep(0.25, 0.75, p)
		if blend < 0.996:
			canvas.draw_texture_rect(tex_a, Rect2(-size * 0.5, size), false, Color(1.0, 1.0, 1.0, 1.0 - blend))
		if blend > 0.004:
			canvas.draw_texture_rect(tex_b, Rect2(-size * 0.5, size), false, Color(1.0, 1.0, 1.0, blend))
	canvas.draw_set_transform(Vector2.ZERO)

static func draw_planet(canvas: CanvasItem, texture: Texture2D, start_rect: Rect2, state: State, clock: float, from_texture: Texture2D = null) -> void:
	if state.planet_move <= 0.001 and not start_rect.has_area():
		return
	var tex := texture if texture else DEFAULT_PLANET
	var aspect := float(tex.get_height()) / maxf(1.0, float(tex.get_width()))
	var end_size := Vector2(PLANET_SHOP_WIDTH, PLANET_SHOP_WIDTH * aspect)
	var end_rect := Rect2(PLANET_SHOP_CENTER - end_size * 0.5, end_size)
	var from_rect := start_rect if start_rect.has_area() else end_rect
	var bob_t := 0.5 - 0.5 * cos(clock * PI / 3.8)
	var p := state.planet_move
	draw_planet_flight(canvas, from_texture if from_texture else tex, tex, from_rect, end_rect, p,
			0.0, deg_to_rad(7.0), Vector2(0.0, -13.0 * bob_t) * p, deg_to_rad(3.0 * bob_t) * p)

static func draw_cumulus(canvas: CanvasItem, area: Rect2, margin: Vector2, state: State, bottom_shift := 0.0) -> void:
	# 1. Trois plans horizontaux devant l'île (visibles en combat et pendant la transition)
	for i in range(3, 6):
		_draw_horiz_plane(canvas, i, area, margin, state, bottom_shift)
	# 2. Rive verticale OUEST : 4 strates + 2 massifs bas indépendants (parallaxe)
	var y_top := minf(-120.0, area.position.y - 48.0)
	var bank_h := maxf(1320.0, area.end.y + 48.0 - y_top)
	var west_x := -margin.x
	for k in 4:
		var p := state.west_layers[k]
		if p <= 0.002:
			continue
		var inv := 1.0 - p
		var vis := clampf(p / 0.16, 0.0, 1.0)
		var dx := WEST_OFFSETS[k] * inv
		var dy := WEST_DRIFT_Y[k] * inv
		canvas.draw_texture_rect(WEST_BANKS[k], Rect2(west_x + dx, y_top + dy, 640.0, bank_h), false, Color(1.0, 1.0, 1.0, vis))
	if state.west_layers[4] > 0.002:
		var p4 := state.west_layers[4]
		var inv4 := 1.0 - p4
		var vis4 := clampf(p4 / 0.16, 0.0, 1.0)
		var r4 := Rect2(west_x - 140.0 * inv4, 740.0 + margin.y + 320.0 * inv4, 640.0, 460.0)
		canvas.draw_texture_rect(WEST_BANKS[4], r4, false, Color(1.0, 1.0, 1.0, vis4))
	if state.west_layers[5] > 0.002:
		var p5 := state.west_layers[5]
		var inv5 := 1.0 - p5
		var vis5 := clampf(p5 / 0.16, 0.0, 1.0)
		var r5 := Rect2(west_x - 170.0 * inv5, 820.0 + margin.y + 280.0 * inv5, 640.0, 380.0)
		canvas.draw_texture_rect(WEST_BANKS[5], r5, false, Color(1.0, 1.0, 1.0, vis5))
	# 3. Rive verticale EST : 4 strates indépendantes (parallaxe)
	var east_x := 1020.0 + margin.x
	for k in 4:
		var p := state.east_layers[k]
		if p <= 0.002:
			continue
		var inv := 1.0 - p
		var vis := clampf(p / 0.16, 0.0, 1.0)
		var dx := EAST_OFFSETS[k] * inv
		var dy := EAST_DRIFT_Y[k] * inv
		canvas.draw_texture_rect(EAST_BANKS[k], Rect2(east_x + dx, y_top + dy, 900.0, bank_h), false, Color(1.0, 1.0, 1.0, vis))
	# 4. Nuages de premier plan en bas du canyon (2 strates indépendantes)
	for k in 2:
		var p := state.front_layers[k]
		if p <= 0.002:
			continue
		var dy := FRONT_OFFSETS[k] * (1.0 - p)
		var vis := clampf(p / 0.16, 0.0, 1.0)
		_draw_wide_band(canvas, FRONT_CLOUDS[k], 0.0, 875.0 + margin.y + dy, 1920.0, 205.0, vis, area)

static func side_cloud_state(progress: float, returning: bool, from: Array[float]) -> Array[float]:
	var target := 0.0 if returning else 1.0
	var out: Array[float] = [0.0, 0.0, 0.0, 0.0]
	for k in 4:
		var k_t := lateral_glide(progress, SIDE_CLOUD_SPANS[k], 0.16, 0.10)
		out[k] = lerpf(from[k], target, k_t)
	return out

static func draw_side_panel_clouds(canvas: CanvasItem, margin: Vector2,
		layers: Array[float], alpha := 1.0) -> void:
	if alpha <= 0.004:
		return
	var y_top := minf(-120.0, -margin.y - 48.0)
	var bank_h := maxf(1320.0, 1080.0 + margin.y + 48.0 - y_top)
	for k in 4:
		var p := layers[k]
		if p <= 0.002:
			continue
		var inv := 1.0 - p
		var vis := clampf(p / 0.16, 0.0, 1.0) * alpha
		var dx := SIDE_CLOUD_OFFSETS[k] * inv
		var dy := SIDE_CLOUD_DRIFT_Y[k] * inv
		canvas.draw_texture_rect(EAST_BANKS[k], Rect2(SIDE_CLOUD_X + dx, y_top + dy, SIDE_CLOUD_WIDTH, bank_h), false, Color(1.0, 1.0, 1.0, vis))

static func draw_settled_shop(canvas: CanvasItem, area: Rect2, margin: Vector2, planet_tex: Texture2D, clock: float) -> void:
	var settled := State.shop()
	draw_horizon(canvas, area, margin, settled, clock)
	draw_planet(canvas, planet_tex, Rect2(), settled, clock)
	draw_cumulus(canvas, area, margin, settled)
