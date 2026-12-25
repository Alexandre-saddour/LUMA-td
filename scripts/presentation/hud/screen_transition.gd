extends ColorRect
## Une seule transition à la fois, au-dessus du HUD. Aucune attente dans la session.
## Le temps de présentation reste indépendant de la pause et de la vitesse de jeu.

const COMPOSITOR := preload("res://scripts/presentation/hud/screen_transition.gdshader")
const PAUSE_FILTER := preload("res://scripts/presentation/hud/pause_filter.gdshader")
const ARENA_EDGE_CODE := """shader_type canvas_item;
render_mode unshaded;
uniform float feather = 0.0;
uniform float side_feather = 0.0;
void fragment() {
	float top = smoothstep(0.0, max(0.0001, 0.11 * feather), UV.y);
	float bottom = smoothstep(0.0, max(0.0001, 0.08 * feather), 1.0 - UV.y);
	float side = side_feather > 0.0
		? smoothstep(0.0, max(0.0001, 0.08 * side_feather), UV.x)
			* smoothstep(0.0, max(0.0001, 0.08 * side_feather), 1.0 - UV.x)
		: 1.0;
	COLOR.a *= mix(1.0, top * bottom, clamp(feather, 0.0, 1.0)) * mix(1.0, side, clamp(side_feather, 0.0, 1.0));
}
"""
const CENTER := HudLayout.REFERENCE_SIZE * 0.5
const BUTTON_HOLD := 0.085
enum { FADE, BUTTON, ATLAS, DRAWER, DIALOG, PAGE, FOCUS, SHOWCASE, NUEES, CITY, ASCENT }

var field_depth := 0.0
var _depth_from := 0.0
var _depth_to := 0.0
var _hud: GameHud
var _terrain: MapView
var _terrain_sprite: Sprite2D
var _planet: Sprite2D
var _arena_edge_material: ShaderMaterial
var _depart_edge_material: ShaderMaterial
var _saved_ile_material: Material
var _has_saved_ile_material := false
var _base_scale: float
var _capture: SubViewport
var _shader := ShaderMaterial.new()
var _veil := ColorRect.new()
var _filtered_frame := BackBufferCopy.new()
var _effect := FADE
var _returning := false
var _duration := 0.0
var _time := 0.0
var _modal := ""
var _detail := []
var _origins: Dictionary[String, HudLayout.ButtonShape] = {}
var _button_power := 2.0
var _click := Vector2.INF
var _last_field: Transform2D
var _last_city := Transform2D.IDENTITY
var _moving: Node2D
var _from: Transform2D
var _to: Transform2D
var _panel_start := 0.0
var _panel_visible := 0.0
var _drawer_city := false
var _drawer_clouds: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _drawer_clouds_from: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _dialog_box := Rect2()
var _nuees_from: NueesScenery.State
var _nuees_state: NueesScenery.State
var _nuees_from_city := false
var _nuees_arena_origin := Vector2.ZERO
var _nuees_planet_rect := Rect2()
var _nuees_clock := 0.0
var _city_from: NueesScenery.CityTravelState
var _city_state: NueesScenery.CityTravelState
var _battle_origin := Transform2D.IDENTITY
var _city_origin := Transform2D.IDENTITY
var _city_planet_rect := Rect2()
var _depart_layer: CanvasLayer
var _depart_carte: MapView
var _depart_sky: ExtendedSky
var _depart_menus: Control
var _depart_origin := Transform2D.IDENTITY
var _depart_planet_tex: Texture2D
var _depart_planet_rect := Rect2()

func _init(hud: GameHud, terrain: MapView) -> void:
	_hud = hud
	_terrain = terrain
	_terrain_sprite = terrain.get_node_or_null("Decor/Ile") as Sprite2D
	_planet = terrain.get_node_or_null("Decor/Planete") as Sprite2D
	var edge_shader := Shader.new()
	edge_shader.code = ARENA_EDGE_CODE
	_arena_edge_material = ShaderMaterial.new()
	_arena_edge_material.shader = edge_shader
	_depart_edge_material = ShaderMaterial.new()
	_depart_edge_material.shader = edge_shader
	_last_field = terrain.transform
	_base_scale = terrain.scale.x
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 5
	_shader.shader = COMPOSITOR
	material = _shader
	# Le filtre ne voit que la scène de jeu. Le volet et ses portraits restent en couleur.
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.z_index = -1
	_veil.material = ShaderMaterial.new()
	_veil.material.shader = PAUSE_FILTER
	_veil.hide()
	_hud.add_child(_veil)
	# Pendant le glissement, le compositeur lit ensuite la scène filtrée avec le HUD.
	_filtered_frame.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_filtered_frame.show_behind_parent = true
	_filtered_frame.hide()
	add_child(_filtered_frame)
	hide()

func _snapshot() -> void:
	# Godot dessine d'abord les sous-vues, puis leur parent. Copier ainsi le
	# dernier rendu une seule fois sur le GPU, même si on interrompt un trajet.
	if not _capture:
		var viewport := get_viewport()
		_capture = SubViewport.new()
		_capture.disable_3d = true
		_capture.gui_disable_input = true
		# La taille déclarée par ViewportTexture peut être en points sur Retina.
		_capture.size = viewport.size
		add_child(_capture)
		var copy := TextureRect.new()
		copy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		copy.texture = viewport.get_texture()
		copy.size = _capture.size
		_capture.add_child(copy)
		_shader.set_shader_parameter("previous", _capture.get_texture())
	_capture.render_target_update_mode = SubViewport.UPDATE_ONCE

func _begin(effect: int, duration: float, returning := false) -> void:
	if visible and _effect == effect and _returning != returning:
		duration *= clampf(_time / _duration, 0.36, 1.0)
	material = _shader
	color = Color.WHITE
	_snapshot()
	_effect = effect
	_duration = duration
	_time = 0.0
	_returning = returning
	position = -_hud.layout.margin
	size = _hud.layout.visible_area.size
	_shader.set_shader_parameter("effect", effect)
	_shader.set_shader_parameter("returning", returning)
	_shader.set_shader_parameter("extent", size)
	_shader.set_shader_parameter("fixed_header", 0.0)
	_shader.set_shader_parameter("previous_frame", Vector3(0, 0, 1))
	show()

func _nuees(returning: bool, from_city := false) -> void:
	var reversing := visible and _effect == NUEES and _nuees_from_city == from_city and _returning != returning and _nuees_state != null
	if reversing:
		_nuees_from = _nuees_state.copy()
	else:
		_nuees_from = NueesScenery.State.shop() if returning else NueesScenery.State.battle()
		_nuees_from_city = from_city
		_nuees_clock = _hud.shop.scenery_clock
		if from_city:
			_hud.city.carte.interrompre_roue()
			_city_origin = _hud.city.carte.transform
			_city_planet_rect = _hud.city.carte.planet_screen_rect(_city_origin)
		else:
			_battle_origin = _terrain.transform
			_nuees_arena_origin = _terrain.position
			_nuees_planet_rect = _planet_screen_rect(_battle_origin)
	if _capture:
		_shader.set_shader_parameter("previous", null)
		_capture.queue_free()
		_capture = null
	_effect = NUEES
	_returning = returning
	_time = 0.0
	_duration = NueesScenery.EXIT_DURATION if returning else NueesScenery.ENTER_DURATION
	if reversing:
		_duration = maxf(0.45, _duration)
	material = null
	color = Color.TRANSPARENT
	position = -_hud.layout.margin
	size = _hud.layout.visible_area.size
	if from_city:
		_terrain.visible = false
		if _hud.extended_sky:
			_hud.extended_sky.visible = false
		_hud.city.carte.draw_sky = false
		_hud.city.carte.draw_planet = false
	else:
		if _hud.extended_sky:
			_hud.extended_sky.set_nuees_transition(true)
		if _terrain_sprite and not _has_saved_ile_material:
			_saved_ile_material = _terrain_sprite.material
			_has_saved_ile_material = true
			_terrain_sprite.material = _arena_edge_material
		if _planet:
			_planet.visible = false
	_nuees_state = _nuees_from.copy()
	_apply_nuees(_nuees_state)
	show()

func _city_travel(returning: bool) -> void:
	var reversing := visible and _effect == CITY and _returning != returning and _city_state != null
	if reversing:
		_city_from = _city_state.copy()
	else:
		_city_from = NueesScenery.CityTravelState.city() if returning else NueesScenery.CityTravelState.battle()
		_battle_origin = _terrain.transform
		_hud.city.carte.interrompre_roue()
		_city_origin = _hud.city.carte.transform
		_nuees_planet_rect = _planet_screen_rect(_battle_origin)
		_city_planet_rect = _hud.city.carte.planet_screen_rect(_city_origin)
	if _capture:
		_shader.set_shader_parameter("previous", null)
		_capture.queue_free()
		_capture = null
	_effect = CITY
	_returning = returning
	_time = 0.0
	_duration = NueesScenery.CITY_DURATION
	if reversing:
		_duration = maxf(0.45, _duration)
	material = null
	color = Color.TRANSPARENT
	position = -_hud.layout.margin
	size = _hud.layout.visible_area.size
	if _hud.extended_sky:
		_hud.extended_sky.set_nuees_transition(true)
	if _terrain_sprite and not _has_saved_ile_material:
		_saved_ile_material = _terrain_sprite.material
		_has_saved_ile_material = true
		_terrain_sprite.material = _arena_edge_material
	if _planet:
		_planet.visible = false
	_hud.city.carte.draw_sky = false
	_hud.city.carte.draw_planet = false
	_city_state = _city_from.copy()
	_apply_city(_city_state)
	show()

func _planet_screen_rect(origin_xform: Transform2D) -> Rect2:
	if not _planet or not _planet.texture:
		return Rect2()
	var local_to_terrain := _terrain.global_transform.affine_inverse() * _planet.global_transform
	var xform := origin_xform * local_to_terrain
	var rect := _planet.get_rect()
	return Rect2(xform * rect.position, xform.basis_xform(rect.size).abs())

func _apply_nuees(state: NueesScenery.State) -> void:
	_nuees_state = state
	var drop := 112.0 * state.arena_move
	if _nuees_from_city:
		_hud.city.carte.transform = _city_origin
		_hud.city.carte.position = _city_origin.origin + Vector2(0.0, drop)
		_hud.city.carte.modulate.a = 1.0 - state.arena_alpha
		_hud.city.carte.queue_redraw()
		_hud.city.set_transition(1.0 - state.hud_move, 1.0 - state.hud_alpha, false)
	else:
		var feather := clampf(state.arena_move * 2.5, 0.0, 1.0)
		_terrain.position = _nuees_arena_origin + Vector2(0.0, drop)
		_terrain.modulate.a = 1.0 - state.arena_alpha
		if _arena_edge_material:
			_arena_edge_material.set_shader_parameter("feather", feather)
			_arena_edge_material.set_shader_parameter("side_feather", 0.0)
		if _hud.extended_sky:
			_hud.extended_sky.set_nuees_motion(drop, 1.0 - state.arena_alpha, feather)
		_hud.set_shop_transition(state)
	_hud.shop.scenery_clock = _nuees_clock
	_hud.shop.set_transition(state, _returning)
	if _hud.clouds:
		var shop_planet := _hud.shop.art.planet_texture if _hud.shop.art.planet_texture else (_planet.texture if _planet else null)
		if _nuees_from_city:
			_hud.clouds.set_transition(state, shop_planet, _city_planet_rect, _nuees_clock,
					_hud.city.carte.planet_texture(), _hud.city.carte.sky_texture())
		else:
			_nuees_planet_rect = _planet_screen_rect(_battle_origin)
			_hud.clouds.set_transition(state, shop_planet, _nuees_planet_rect, _nuees_clock)

func _apply_city(state: NueesScenery.CityTravelState) -> void:
	_city_state = state
	var arena_offset := Vector2(-180.0, -1060.0) * state.arena_move
	var arena_scale := lerpf(1.0, 0.7, state.arena_move)
	var feather := clampf(state.arena_move * 3.0, 0.0, 1.0)
	_terrain.transform = NueesScenery.around_center(_battle_origin, arena_offset, arena_scale)
	_terrain.modulate.a = 1.0 - state.arena_alpha
	if _arena_edge_material:
		_arena_edge_material.set_shader_parameter("feather", feather)
		var island_side := 0.0 if (_hud.extended_sky and _hud.extended_sky.has_background()) else feather
		_arena_edge_material.set_shader_parameter("side_feather", island_side)
	if _hud.extended_sky:
		_hud.extended_sky.set_city_transform(NueesScenery.around_center(Transform2D.IDENTITY, arena_offset, arena_scale),
				1.0 - state.arena_alpha, feather)
	var city_offset := Vector2(80.0, 830.0) * (1.0 - state.city_move)
	var city_scale := lerpf(0.65, 1.0, state.city_move)
	_hud.city.carte.transform = NueesScenery.around_center(_city_origin, city_offset, city_scale)
	_hud.city.carte.modulate.a = state.city_alpha
	_hud.city.carte.queue_redraw()
	_hud.set_city_transition(state)
	_hud.city.set_transition(state.city_hud_move, state.city_hud_alpha, _returning)
	if _hud.clouds:
		var battle_planet := _planet.texture if _planet else null
		_nuees_planet_rect = _planet_screen_rect(_battle_origin)
		_hud.clouds.set_city_transition(state, _hud.city.carte.sky_texture(), battle_planet,
				_hud.city.carte.planet_texture(), _nuees_planet_rect, _city_planet_rect)

func _clear_depart() -> void:
	if _depart_layer:
		_depart_layer.queue_free()
		_depart_layer = null
	if _depart_menus:
		_depart_menus.queue_free()
		_depart_menus = null
	_depart_carte = null
	_depart_sky = null
	_depart_planet_tex = null
	_depart_planet_rect = Rect2()

func arrive_upward(voyage: Dictionary) -> void:
	_clear_depart()
	if _capture:
		_shader.set_shader_parameter("previous", null)
		_capture.queue_free()
		_capture = null
	_effect = ASCENT
	_returning = false
	_time = 0.0
	_duration = NueesScenery.CITY_DURATION
	material = null
	color = Color.TRANSPARENT
	position = -_hud.layout.margin
	size = _hud.layout.visible_area.size
	_battle_origin = _terrain.transform
	_nuees_planet_rect = _planet_screen_rect(_battle_origin)
	_depart_origin = voyage.get("origin", Transform2D.IDENTITY)
	_depart_planet_tex = voyage.get("planet_tex")
	_depart_planet_rect = voyage.get("planet_rect", Rect2())
	_depart_layer = CanvasLayer.new()
	_depart_layer.layer = -1
	_depart_layer.offset = _hud.layout.margin
	_depart_layer.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_depart_layer)
	_depart_sky = voyage.get("sky")
	if _depart_sky:
		_depart_layer.add_child(_depart_sky)
		_depart_sky.set_nuees_transition(true)
	_depart_carte = voyage.get("carte")
	if _depart_carte:
		_depart_layer.add_child(_depart_carte)
		_depart_carte.transform = _depart_origin
		var depart_ile := _depart_carte.get_node_or_null("Decor/Ile") as Sprite2D
		if depart_ile:
			depart_ile.material = _depart_edge_material
		var depart_planet := _depart_carte.get_node_or_null("Decor/Planete") as Sprite2D
		if depart_planet:
			depart_planet.visible = false
	_depart_menus = voyage.get("menus")
	if _depart_menus:
		_depart_menus.name = "MenusDepart"
		_depart_menus.z_index = 2
		_depart_menus.process_mode = Node.PROCESS_MODE_DISABLED
		_depart_menus.set_process(false)
		_hud.add_child(_depart_menus)
	if _hud.extended_sky:
		_hud.extended_sky.set_nuees_transition(true)
	if _terrain_sprite and not _has_saved_ile_material:
		_saved_ile_material = _terrain_sprite.material
		_has_saved_ile_material = true
		_terrain_sprite.material = _arena_edge_material
	if _planet:
		_planet.visible = false
	_city_from = NueesScenery.CityTravelState.battle()
	_city_state = _city_from.copy()
	_apply_ascent(_city_state)
	show()

func _apply_ascent(state: NueesScenery.CityTravelState) -> void:
	_city_state = state
	var depart_offset := Vector2(-180.0, 1060.0) * state.arena_move
	var depart_scale := lerpf(1.0, 0.7, state.arena_move)
	var depart_feather := clampf(state.arena_move * 3.0, 0.0, 1.0)
	if _depart_carte:
		_depart_carte.transform = NueesScenery.around_center(_depart_origin, depart_offset, depart_scale)
		_depart_carte.modulate.a = 1.0 - state.arena_alpha
	if _depart_edge_material:
		_depart_edge_material.set_shader_parameter("feather", depart_feather)
		var depart_side := 0.0 if (_depart_sky and _depart_sky.has_background()) else depart_feather
		_depart_edge_material.set_shader_parameter("side_feather", depart_side)
	if _depart_sky:
		_depart_sky.set_city_transform(NueesScenery.around_center(Transform2D.IDENTITY, depart_offset, depart_scale),
				1.0 - state.arena_alpha, depart_feather)
	if _depart_menus:
		_depart_menus.set_travel_exit(560.0 * state.battle_hud_move, -130.0 * state.battle_hud_move,
				225.0 * state.battle_hud_move, 1.0 - state.battle_hud_alpha)
	var arrive_offset := Vector2(180.0, -1060.0) * (1.0 - state.city_move)
	var arrive_scale := lerpf(0.7, 1.0, state.city_move)
	var arrive_feather := clampf((1.0 - state.city_move) * 3.0, 0.0, 1.0)
	_terrain.transform = NueesScenery.around_center(_battle_origin, arrive_offset, arrive_scale)
	_terrain.modulate.a = state.city_alpha
	if _arena_edge_material:
		_arena_edge_material.set_shader_parameter("feather", arrive_feather)
		var arrive_side := 0.0 if (_hud.extended_sky and _hud.extended_sky.has_background()) else arrive_feather
		_arena_edge_material.set_shader_parameter("side_feather", arrive_side)
	if _hud.extended_sky:
		_hud.extended_sky.set_city_transform(NueesScenery.around_center(Transform2D.IDENTITY, arrive_offset, arrive_scale),
				state.city_alpha, arrive_feather)
	var hud_state := NueesScenery.CityTravelState.new()
	hud_state.battle_hud_move = 1.0 - state.city_hud_move
	hud_state.battle_hud_alpha = 1.0 - state.city_hud_alpha
	_hud.set_city_transition(hud_state)
	if _hud.clouds:
		var battle_planet := _planet.texture if _planet else null
		_nuees_planet_rect = _planet_screen_rect(_battle_origin)
		_hud.clouds.set_city_transition(state, null, _depart_planet_tex, battle_planet,
				_depart_planet_rect, _nuees_planet_rect, true)

func _source(screen: String) -> HudLayout.ButtonShape:
	if screen == "lab" and _modal.is_empty():
		return HudLayout.ButtonShape.new(HudLayout.STUDY, HudLayout.NAV_RADIUS, -Vector2.ONE)
	if screen in GameSession.CITY_MENUS:
		var panel: String = _detail[0] if _modal == "city" else ""
		return _hud.city.building_shape(GameSession.CITY_MENUS[screen], _click, panel)
	if _modal == "city" and screen == "skins":
		var shortcut := HudLayout.ButtonShape.new(_hud.city.skins_button, HudLayout.NAV_RADIUS, Vector2.LEFT)
		if not _click.is_finite() or shortcut.bounds(_hud.layout.margin).has_point(_click):
			return shortcut
		return _hud.city.building_shape(CityState.SKIN_SHOP, _click, _detail[0])
	var layout := _hud.layout
	var button := layout.menu_shape(_modal, screen)
	if screen == "city" and _click.is_finite() and button and not button.bounds(layout.margin).grow(4).has_point(_click):
		var shortcut := layout.menu_shape(_modal, "skins")
		if shortcut and shortcut.bounds(layout.margin).has_point(_click):
			return shortcut
		# La croix de victoire et la serre ouvrent aussi la ville.
		return layout.menu_shape(_modal, "close") if _modal == "won" else null
	return button

func _button(screen: String, returning: bool) -> void:
	var key := "building" if screen in GameSession.CITY_MENUS else screen
	var source: HudLayout.ButtonShape = _origins.get(key) if returning else _source(screen)
	if not source:
		# Seuls les clics dans le décor n’ont pas de contour d’interface.
		var point := _click if _click.is_finite() else CENTER
		source = HudLayout.ButtonShape.new(Rect2(point - Vector2.ONE * 28, Vector2.ONE * 56), 28)
	if not returning:
		_origins[key] = source
	elif key in ["building", "skins"] and source.rect == HudLayout.PANEL_PRIMARY and _hud.city.panneau.is_empty():
		# La fiche s’est refermée, « Ouvrir » se trouve désormais en bas.
		source = _hud.city.open_button_shape("")
	_expand(source, returning, key in ["city", "building"])

func _expand(source: HudLayout.ButtonShape, returning: bool, city := false) -> void:
	_begin(BUTTON, 0.46 if returning else 0.58, returning)
	# Avec un exposant de 2, _slide reproduit le smoothstep des autres boutons.
	_button_power = 2.5 if city else 2.0
	var box := source.bounds(_hud.layout.margin)
	_shader.set_shader_parameter("button", Rect2(box.position - position, box.size))
	_shader.set_shader_parameter("corner_radius", source.radius)

func _atlas(picture: Rect2, opening: bool) -> void:
	if not picture.has_area():
		_page(opening)
		return
	_begin(ATLAS, 0.50 if opening else 0.60, opening)
	var field := _last_field if opening else _terrain.transform
	var zoom := minf(1.0, field.get_scale().x / _base_scale)
	var corner := field.origin if field.get_scale().x <= _base_scale else Vector2.ZERO
	_shader.set_shader_parameter("card", Rect2(picture.position - position, picture.size))
	_shader.set_shader_parameter("field", Rect2(corner - position, HudLayout.REFERENCE_SIZE * zoom))

func arrive(picture: Rect2, source: HudLayout.ButtonShape = null) -> void:
	if picture.has_area():
		_atlas(picture, false)
	elif source:
		_expand(source, false)
	else:
		_page(false)
	_animate(0.0)

func _page(returning: bool) -> void:
	_begin(PAGE, 0.31, returning)

func _dialog(box := Rect2()) -> void:
	# Recalculer les marges si la fenêtre a changé de taille entre-temps.
	_begin(DIALOG, 0.19 if not box.has_area() else 0.26, not box.has_area())
	if box.has_area():
		_dialog_box = box
	_shader.set_shader_parameter("window_box", Rect2(_dialog_box.position - position, _dialog_box.size))

func _showcase(before: String, after: String) -> void:
	_begin(SHOWCASE, 0.34)
	var start := _hud.shop.gallery.subject_rect(before)
	var end := _hud.shop.gallery.subject_rect(after)
	_shader.set_shader_parameter("card", Rect2(start.position - position, start.size))
	_shader.set_shader_parameter("field", Rect2(end.position - position, end.size))

func _travel(node: Node2D, start: Transform2D) -> void:
	_moving = node
	_from = start
	_to = node.transform

func _drawer(returning: bool, city: bool) -> void:
	var reversing := visible and _effect == DRAWER and _drawer_city == city and _returning != returning
	_panel_start = _panel_visible if reversing else (1.0 if returning else 0.0)
	if reversing:
		_drawer_clouds_from = _drawer_clouds.duplicate()
	elif returning:
		_drawer_clouds_from = [1.0, 1.0, 1.0, 1.0]
	else:
		_drawer_clouds_from = [0.0, 0.0, 0.0, 0.0]
	_drawer_clouds = _drawer_clouds_from.duplicate()
	_drawer_city = city
	var duration := 0.36 if returning else 0.44
	var layered := _depth_from != _depth_to
	if layered:
		duration += 0.08
	_begin(DRAWER, duration, returning)
	_shader.set_shader_parameter("layered", layered)
	_shader.set_shader_parameter("panel_width", 0.0)
	if returning:
		if city:
			_hud.city.start_drawer_exit()
		else:
			_hud.get_node("Menus").start_drawer_exit()
	else:
		if city:
			_hud.city._exiting_panel = ""
		else:
			_hud.get_node("Menus")._exiting_side = ""
	if city:
		_travel(_hud.city.carte, _last_city)
	elif _hud.camera:
		_travel(_terrain, _last_field)

func returning_from_city() -> bool:
	return visible and _effect == CITY and _returning

func _city_route(before: String, after: String) -> bool:
	return (before == "city" and after in ["", "lost"]) or (after == "city" and before in ["", "lost"])

func _navigate(before: String, after: String, level: int) -> void:
	if after in HudLayout.DIALOGS:
		var box: Rect2 = HudLayout.DIALOGS[after]
		_dialog(box.grow_individual(0, 60, 0, 0) if after == "new_game" else box)
	elif after == "purchase":
		_dialog(_hud.shop.gallery.panel)
	elif before in HudLayout.DIALOGS or before == "purchase":
		_dialog()
	elif before == "atlas" or after == "atlas":
		_atlas(_hud.atlas.picture_rect(level), after == "atlas")
	elif before == "achievements" or after == "achievements":
		_button("achievements", before == "achievements")
	elif _city_route(before, after):
		_city_travel(before == "city")
	elif (before == "" and after == "skins") or (before == "skins" and after == ""):
		_nuees(before == "skins", false)
	elif (before == "city" and after == "skins") or (before == "skins" and after == "city"):
		_nuees(before == "skins", true)
	elif before == "skins" or after == "skins":
		_button("skins", before == "skins")
	elif before in GameSession.CITY_MENUS and after in GameSession.CITY_MENUS:
		var pages := GameSession.CITY_MENUS.keys()
		_page(pages.find(before) > pages.find(after))
	elif before in GameSession.CITY_MENUS or after in GameSession.CITY_MENUS:
		var returning := before in GameSession.CITY_MENUS
		_button(before if returning else after, returning)
	elif before == "city" or after == "city":
		_button("city", before == "city")
	elif before in HudLayout.SIDE_MENUS or after in HudLayout.SIDE_MENUS:
		_drawer(after == "", false)
	else:
		_begin(FADE, 0.16)

func _details(modal: String) -> Array:
	match modal:
		"city": return _hud.city.navigation()
		"skins": return _hud.shop.navigation()
		"atlas": return _hud.atlas.navigation()
		"achievements": return _hud.achievements_panel.navigation()
		_ when modal in GameSession.CITY_MENUS: return _hud.research_tree.navigation()
	return []

func _browse(next: Array) -> void:
	if _modal == "atlas" and _detail[1] != next[1]:
		_page(next[0] < _detail[0])
		return
	if _modal == "city":
		if _hud.city.carte.chantier:
			_hud.city.carte.rapprocher()
		if _detail[0].is_empty() != next[0].is_empty():
			_drawer(next[0].is_empty(), true)
			return
		if _last_city != _hud.city.carte.transform:
			_travel(_hud.city.carte, _last_city)
			_begin(FOCUS, 0.43)
			_shader.set_shader_parameter("panel_width", 770.0 if next[0] else 0.0)
			return
	elif _modal == "skins" or _modal in GameSession.CITY_MENUS:
		if _detail[0] != next[0]:
			if _modal == "skins":
				var views := ["", "preview", "compare"]
				if _detail[0] in views and next[0] in views and _detail[2] == next[2]:
					_showcase(_detail[0], next[0])
				else:
					_dialog(_hud.shop.gallery.panel if next[0] else Rect2())
			else:
				_dialog(ResearchTree.WINDOWS.get(next[0], Rect2()))
			return
		if _modal == "skins" and _detail[1] != next[1]:
			_page(next[1] < _detail[1])
			return
	_begin(FADE, 0.16)
	if _modal == "atlas":
		_shader.set_shader_parameter("fixed_header", MapAtlas.SCROLLBAR.end.y - position.y)
	elif _modal == "achievements":
		_shader.set_shader_parameter("fixed_header", AchievementsPanel.GRID_AREA.position.y - position.y)

func refresh(session: GameSession, delta: float) -> void:
	var modal := session.modal
	var detail := _details(modal)
	if session.story_active or _modal in GameSession.STORY_MENUS:
		finish()
		_modal = modal
		_detail = detail
		field_depth = 0.0
		_depth_from = 0.0
		_depth_to = 0.0
		_update_veil()
		_last_field = _terrain.transform
		_last_city = _hud.city.carte.transform
		return
	if modal != _modal or detail != _detail:
		_depth_from = field_depth
		_depth_to = 1.0 if MenuNavigation.backdrop(session.flow) in ["pilots", "pause"] else 0.0
		var nuees_reverse := visible and _effect == NUEES and (
			((_modal == "" and modal == "skins") or (_modal == "skins" and modal == "")) and not _nuees_from_city
			or ((_modal == "city" and modal == "skins") or (_modal == "skins" and modal == "city")) and _nuees_from_city
		)
		var city_reverse := visible and _effect == CITY and _city_route(_modal, modal)
		var drawer_reverse: bool = visible and _effect == DRAWER and (
			(_modal == "city" and modal == "city" and _drawer_city and _detail[0].is_empty() != detail[0].is_empty())
			or (not _drawer_city and ((_modal == "" and modal in HudLayout.SIDE_MENUS) or (_modal in HudLayout.SIDE_MENUS and modal == "")))
		)
		if visible and not nuees_reverse and not city_reverse and not drawer_reverse:
			_reset_nodes()
		if modal != _modal:
			_navigate(_modal, modal, session.game.level.number)
		else:
			_browse(detail)
		_modal = modal
		_detail = detail
	elif visible:
		var step := minf(delta, 0.04)
		_time += step
		if _effect == NUEES:
			_nuees_clock += step
		if _time >= _duration:
			finish()
	if visible:
		_animate(_time / _duration)
	if not visible or _effect != DRAWER:
		field_depth = _depth_to
	_update_veil()
	_last_field = _terrain.transform
	_last_city = _hud.city.carte.transform
	_click = Vector2.INF

func _update_veil() -> void:
	_veil.visible = field_depth > 0.0
	_filtered_frame.visible = _veil.visible and visible
	if not _veil.visible:
		return
	var area := _hud.layout.visible_area
	_veil.position = area.position
	_veil.size = area.size
	var fraction := _panel_visible if visible and _effect == DRAWER else 1.0
	_veil.material.set_shader_parameter("strength", field_depth)
	_veil.material.set_shader_parameter("extent", area.size)
	_veil.material.set_shader_parameter("panel_width", HudLayout.SIDE_PANEL.size.x * fraction)

func _animate(t: float) -> void:
	if _effect == NUEES:
		_apply_nuees(NueesScenery.State.at(_time, _returning, _nuees_from))
		return
	if _effect == CITY:
		_apply_city(NueesScenery.CityTravelState.at(_time, _returning, _city_from))
		return
	if _effect == ASCENT:
		_apply_ascent(NueesScenery.CityTravelState.at(_time, false, _city_from))
		return
	_shader.set_shader_parameter("progress", t)
	if _effect == BUTTON:
		# L’éclat suit le contour à taille réelle au départ et à la fin du retour.
		var start := 0.0 if _returning else BUTTON_HOLD
		var motion := clampf((t - start) / (1.0 - BUTTON_HOLD), 0.0, 1.0)
		var amount := _slide(motion, _button_power)
		_shader.set_shader_parameter("button_open", 1.0 - amount if _returning else amount)
		return
	# Le volet passe devant l’île. Le terrain finit sa course légèrement
	# après lui, y compris si on change de sens au milieu du déplacement.
	var depth_motion := _effect == DRAWER and _depth_from != _depth_to
	var accent := 1.15 if depth_motion else 1.0
	var ease := _slide(t, 4.0 * accent)
	var travel := _slide(t, 3.0 * accent) if depth_motion else ease
	if _moving:
		_moving.transform = _from.interpolate_with(_to, travel)
		# Aligner l’image de départ sur le terrain vivant pendant que ses
		# commandes s’effacent. Les socles ne doivent jamais se dédoubler.
		var ratio := _moving.scale.x / _from.get_scale().x
		var shift := _moving.position - position - (_from.origin - position) * ratio
		_shader.set_shader_parameter("previous_frame", Vector3(shift.x, shift.y, ratio))
		if _moving == _hud.city.carte:
			_moving.queue_redraw()
			_hud.city.queue_redraw()
	if _effect == DRAWER:
		# Laisser l’ancien HUD s’effacer avant de désolidariser les plans.
		var depth_time := maxf(0.0, (t - 0.10) / 0.90)
		field_depth = lerpf(_depth_from, _depth_to, _slide(depth_time, 4.0 * accent))
		_panel_visible = lerpf(_panel_start, 0.0 if _returning else 1.0, ease)
		_drawer_clouds = NueesScenery.side_cloud_state(t, _returning, _drawer_clouds_from)
		var offset := (NueesScenery.SIDE_CLOUD_OFFSETS[3] * (1.0 - _drawer_clouds[3])) if _returning else (HudLayout.SIDE_PANEL.size.x * (1.0 - _panel_visible))
		var ui_alpha := (1.0 - smoothstep(0.0, 0.38, t)) if _returning else smoothstep(0.12, 0.65, _panel_visible)
		if _drawer_city:
			if _returning:
				_hud.city.set_drawer_state(offset, _drawer_clouds, ui_alpha, smoothstep(0.16, 0.88, t))
			else:
				_hud.city.set_drawer_state(offset, _drawer_clouds, ui_alpha, 1.0)
		else:
			var menus := _hud.get_node("Menus")
			menus.set_drawer_state(offset, _drawer_clouds, ui_alpha)
			if not _returning and depth_motion:
				menus.glide = 4.0 * _panel_visible * (1.0 - _panel_visible)
			if not _returning:
				_hud.self_modulate.a = smoothstep(0.13, 0.51, t)
			else:
				var start := 0.32 if depth_motion else 0.16
				_combat_alpha(smoothstep(start, 0.88, t))
	elif _effect == ATLAS and _modal.is_empty():
		_combat_alpha(smoothstep(0.60, 0.97, t))

# Un exposant plus grand avance le pic de vitesse et allonge le freinage.
func _slide(t: float, power: float) -> float:
	return 1.0 - pow(1.0 - t, power) * (1.0 + power * t)

func _combat_alpha(alpha: float) -> void:
	_hud.self_modulate.a = alpha
	_hud.towers.self_modulate.a = alpha

func settle_camera() -> void:
	if visible and _effect == ASCENT:
		finish()
		return
	_settle_moving()

func _settle_moving() -> void:
	if not _moving:
		return
	# Rétablir la cible avant que TerrainCamera ne mémorise le cadrage d’un
	# nouveau menu. Respecter un nouveau déplacement demandé entre deux images.
	if _moving.transform == (_last_field if _moving == _terrain else _last_city):
		_moving.transform = _to
	if _moving == _hud.city.carte:
		_moving.queue_redraw()
		_hud.city.queue_redraw()
	_moving = null

func _reset_nodes() -> void:
	_settle_moving()
	if _effect == NUEES:
		if _nuees_from_city:
			_terrain.visible = true
			if _hud.extended_sky:
				_hud.extended_sky.visible = true
			_hud.city.carte.transform = _city_origin
			_hud.city.clear_transition(_hud._session != null and MenuNavigation.visiting_city(_hud._session.flow))
		else:
			_terrain.transform = _battle_origin
			_terrain.modulate.a = 1.0
			if _terrain_sprite and _has_saved_ile_material:
				_terrain_sprite.material = _saved_ile_material
				_saved_ile_material = null
				_has_saved_ile_material = false
			if _planet:
				_planet.visible = true
			if _hud.extended_sky:
				_hud.extended_sky.set_nuees_transition(false)
			_hud.set_shop_transition(null)
		_hud.shop.scenery_clock = _nuees_clock
		_hud.shop.set_transition(null, false)
		if _hud.clouds:
			_hud.clouds.set_battle_mode(_hud._battle_clouds_visible())
		_nuees_state = null
		_nuees_from = null
		_nuees_from_city = false
		material = _shader
		color = Color.WHITE
	elif _effect == CITY:
		_terrain.transform = _battle_origin
		_terrain.modulate.a = 1.0
		if _terrain_sprite and _has_saved_ile_material:
			_terrain_sprite.material = _saved_ile_material
			_saved_ile_material = null
			_has_saved_ile_material = false
		if _planet:
			_planet.visible = true
		if _hud.extended_sky:
			_hud.extended_sky.set_nuees_transition(false)
		_hud.set_city_transition(null)
		_hud.city.carte.transform = _city_origin
		_hud.city.clear_transition(_hud._session != null and MenuNavigation.visiting_city(_hud._session.flow))
		if _hud.clouds:
			_hud.clouds.set_battle_mode(_hud._battle_clouds_visible())
		_city_state = null
		_city_from = null
		material = _shader
		color = Color.WHITE
	elif _effect == ASCENT:
		_clear_depart()
		_terrain.transform = _battle_origin
		_terrain.modulate.a = 1.0
		if _terrain_sprite and _has_saved_ile_material:
			_terrain_sprite.material = _saved_ile_material
			_saved_ile_material = null
			_has_saved_ile_material = false
		if _planet:
			_planet.visible = true
		if _hud.extended_sky:
			_hud.extended_sky.set_nuees_transition(false)
		_hud.set_city_transition(null)
		if _hud.clouds:
			_hud.clouds.set_battle_mode(_hud._battle_clouds_visible())
		_city_state = null
		_city_from = null
		_last_field = _terrain.transform
		material = _shader
		color = Color.WHITE
	if _effect == DRAWER:
		_hud.get_node("Menus").clear_drawer_state()
		_hud.city.clear_drawer_state()
		_hud.city.self_modulate.a = 1.0
	_combat_alpha(1.0)

func finish() -> void:
	if not visible:
		return
	field_depth = _depth_to
	_reset_nodes()
	hide()
	_update_veil()
	if _capture:
		_shader.set_shader_parameter("previous", null)
		_capture.queue_free()
		_capture = null

func intercept(event: InputEvent) -> bool:
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and not event.pressed:
		_click = event.position
	if not visible or (_effect == FADE and not _moving):
		return false
	# Ne pas activer un achat ou un socle encore masqué. Le clavier permet
	# toujours d’inverser le trajet, y compris dès la première image.
	if event is InputEventKey and event.pressed and (_moving or _effect == ASCENT) and _modal in ["", "city"]:
		settle_camera()
	elif event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventGesture:
		if _time < _duration * 0.72:
			return true
		if _moving or _effect == ASCENT:
			finish()
	return false
