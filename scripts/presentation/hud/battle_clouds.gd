class_name BattleClouds
extends Node
## Plans d’arrière-plan et de premier plan des transitions carte ↔ ville ↔ boutique.
## L’horizon passe derrière les îles (layer -2) et les nuages/planète devant (layer 5), sous le HUD (layer 10).

enum { IDLE, NUEES, CITY }

var _horizon_layer := CanvasLayer.new()
var _cumulus_layer := CanvasLayer.new()
var _horizon_canvas := Control.new()
var _cumulus_canvas := Control.new()

var _area := Rect2(Vector2.ZERO, HudLayout.REFERENCE_SIZE)
var _margin := Vector2.ZERO
var _mode := IDLE
var _state := NueesScenery.State.battle()
var _city_state := NueesScenery.CityTravelState.battle()
var _base_sky: Texture2D
var _from_planet: Texture2D
var _to_planet: Texture2D
var _from_rect := Rect2()
var _to_rect := Rect2()
var _ribbon_upward := false
var _clock := 0.0

func _init() -> void:
	_horizon_layer.layer = -2
	_cumulus_layer.layer = 5
	for layer_node in [_horizon_layer, _cumulus_layer]:
		add_child(layer_node)
	_horizon_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cumulus_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_horizon_canvas.draw.connect(_draw_horizon)
	_cumulus_canvas.draw.connect(_draw_cumulus)
	_horizon_layer.add_child(_horizon_canvas)
	_cumulus_layer.add_child(_cumulus_canvas)
	_horizon_layer.visible = false
	_cumulus_layer.visible = false

func resize(margin: Vector2, area: Rect2) -> void:
	_margin = margin
	_area = area
	_horizon_layer.offset = margin
	_cumulus_layer.offset = margin
	_horizon_canvas.size = HudLayout.REFERENCE_SIZE
	_cumulus_canvas.size = HudLayout.REFERENCE_SIZE
	_redraw()

func set_battle_mode(_visible_clouds: bool, _intro_bottom_shift := 0.0) -> void:
	var changed := _mode != IDLE or _horizon_layer.visible or _cumulus_layer.visible
	_mode = IDLE
	_state = NueesScenery.State.battle()
	_base_sky = null
	_ribbon_upward = false
	_horizon_layer.visible = false
	_cumulus_layer.visible = false
	if changed:
		_redraw()

func set_transition(state: NueesScenery.State, planet_tex: Texture2D, planet_rect: Rect2, clock: float,
		from_planet: Texture2D = null, base_sky: Texture2D = null) -> void:
	_mode = NUEES
	_state = state
	_to_planet = planet_tex
	_from_planet = from_planet if from_planet else planet_tex
	_from_rect = planet_rect
	_clock = clock
	_base_sky = base_sky
	_horizon_layer.visible = true
	_cumulus_layer.visible = true
	_redraw()

func set_city_transition(state: NueesScenery.CityTravelState, city_sky: Texture2D,
		battle_planet: Texture2D, city_planet: Texture2D, battle_rect: Rect2, city_rect: Rect2,
		upward := false) -> void:
	_mode = CITY
	_city_state = state
	_base_sky = city_sky
	_from_planet = battle_planet
	_to_planet = city_planet
	_from_rect = battle_rect
	_to_rect = city_rect
	_ribbon_upward = upward
	_horizon_layer.visible = true
	_cumulus_layer.visible = true
	_redraw()

func _redraw() -> void:
	if _horizon_layer.visible:
		_horizon_canvas.queue_redraw()
	if _cumulus_layer.visible:
		_cumulus_canvas.queue_redraw()

func _draw_horizon() -> void:
	if _mode == NUEES:
		if _base_sky:
			NueesScenery.draw_city_sky(_horizon_canvas, _base_sky, _area, 1.0)
		NueesScenery.draw_horizon(_horizon_canvas, _area, _margin, _state, _clock)
	elif _mode == CITY:
		_horizon_canvas.draw_rect(_area, Color("060f30"))
		NueesScenery.draw_city_sky(_horizon_canvas, _base_sky, _area, _city_state.dawn_alpha)

func _draw_cumulus() -> void:
	if _mode == NUEES:
		NueesScenery.draw_planet(_cumulus_canvas, _to_planet, _from_rect, _state, _clock, _from_planet)
		NueesScenery.draw_cumulus(_cumulus_canvas, _area, _margin, _state, 0.0)
	elif _mode == CITY:
		NueesScenery.draw_city_ribbon(_cumulus_canvas, _area, _city_state.ribbon_t, _ribbon_upward)
		if _from_rect.has_area() and _to_rect.has_area():
			NueesScenery.draw_planet_flight(_cumulus_canvas, _from_planet, _to_planet, _from_rect, _to_rect, _city_state.planet_move)
