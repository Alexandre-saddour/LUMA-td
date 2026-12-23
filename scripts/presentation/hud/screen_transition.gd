extends ColorRect
## Une seule transition à la fois, au-dessus du HUD. Aucune attente dans la session.
## Le temps de présentation reste indépendant de la pause et de la vitesse de jeu.

const COMPOSITOR := preload("res://scripts/presentation/hud/screen_transition.gdshader")
const PAUSE_FILTER := preload("res://scripts/presentation/hud/pause_filter.gdshader")
const CENTER := HudLayout.REFERENCE_SIZE * 0.5
const BUTTON_HOLD := 0.085
enum { FADE, BUTTON, ATLAS, DRAWER, DIALOG, PAGE, FOCUS, SHOWCASE }

var field_depth := 0.0
var _depth_from := 0.0
var _depth_to := 0.0
var _hud: GameHud
var _terrain: MapView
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
var _dialog_box := Rect2()

func _init(hud: GameHud, terrain: MapView) -> void:
	_hud = hud
	_terrain = terrain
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

func _source(screen: String) -> HudLayout.ButtonShape:
	if screen == "lab" and _modal.is_empty():
		return HudLayout.ButtonShape.new(HudLayout.STUDY, HudLayout.NAV_RADIUS, -Vector2.ONE)
	if screen in GameSession.CITY_MENUS:
		var panel: String = _detail[0] if _modal == "city" else ""
		return _hud.city.building_shape(GameSession.CITY_MENUS[screen], _click, panel)
	if _modal == "city" and screen == "skins":
		var shortcut := HudLayout.ButtonShape.new(CityView.SKINS, HudLayout.NAV_RADIUS, -Vector2.ONE)
		if not _click.is_finite() or shortcut.bounds(_hud.layout.margin).has_point(_click):
			return shortcut
		return _hud.city.building_shape(CityState.SKIN_SHOP, _click, _detail[0])
	var layout := _hud.layout
	var button := layout.menu_shape(_modal, screen)
	if screen == "city" and _click.is_finite() and button and not button.bounds(layout.margin).grow(4).has_point(_click):
		var shortcut := layout.menu_shape(_modal, "skins")
		if shortcut and shortcut.bounds(layout.margin).has_point(_click):
			return shortcut
		# La croix des résultats et la serre ouvrent aussi la ville.
		return layout.menu_shape(_modal, "close") if _modal in ["won", "lost"] else null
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
	_panel_start = 1.0 if returning else 0.0
	if visible and _effect == DRAWER and _returning != returning:
		_panel_start = _panel_visible
	var duration := 0.32 if returning else 0.40
	var layered := _depth_from != _depth_to
	if layered:
		duration += 0.08
	_begin(DRAWER, duration, returning)
	_shader.set_shader_parameter("layered", layered)
	_shader.set_shader_parameter("panel_width", HudLayout.SIDE_PANEL.size.x * _panel_start)
	if city:
		_travel(_hud.city.carte, _last_city)
	elif _hud.camera:
		_travel(_terrain, _last_field)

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
		_ when modal in GameSession.CITY_MENUS: return _hud.research_tree.navigation()
	return []

func _browse(next: Array) -> void:
	if _modal == "atlas" and _detail[1] != next[1]:
		_page(next[0] < _detail[0])
		return
	if _modal == "city":
		if _detail[0].is_empty() != next[0].is_empty():
			_drawer(next[0].is_empty(), true)
			return
		if _last_city != _hud.city.carte.transform:
			_travel(_hud.city.carte, _last_city)
			_begin(FOCUS, 0.43)
			_shader.set_shader_parameter("panel_width", HudLayout.SIDE_PANEL.size.x if next[0] else 0.0)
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
		if visible:
			_reset_nodes()
		if modal != _modal:
			_navigate(_modal, modal, session.game.level.number)
		else:
			_browse(detail)
		_modal = modal
		_detail = detail
	elif visible:
		_time += minf(delta, 0.04)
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
		var offset := HudLayout.SIDE_PANEL.size.x * (1.0 - _panel_visible)
		_shader.set_shader_parameter("panel_offset", HudLayout.SIDE_PANEL.size.x * (_panel_start - _panel_visible))
		if not _returning:
			if _modal == "city":
				_hud.city.panel_offset = offset
			else:
				var menus := _hud.get_node("Menus")
				menus.position.x = offset
				if depth_motion:
					menus.glide = 4.0 * _panel_visible * (1.0 - _panel_visible)
				_hud.self_modulate.a = smoothstep(0.13, 0.51, t)
		elif _modal == "city":
			_hud.city.self_modulate.a = smoothstep(0.16, 0.88, t)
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
	settle_camera()
	if _effect == DRAWER:
		_hud.get_node("Menus").position.x = 0.0
		_hud.get_node("Menus").glide = 0.0
		_hud.city.panel_offset = 0.0
		_hud.city.self_modulate.a = 1.0
	_combat_alpha(1.0)

func finish() -> void:
	if not visible:
		return
	field_depth = _depth_to
	_reset_nodes()
	hide()
	_update_veil()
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
	if event is InputEventKey and event.pressed and _moving and _modal in ["", "city"]:
		settle_camera()
	elif event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventGesture:
		if _time < _duration * 0.72:
			return true
		if _moving:
			finish()
	return false
