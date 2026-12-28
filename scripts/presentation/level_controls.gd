class_name LevelControls
extends RefCounted
## Traduit clavier, souris et gestes tactiles en commandes de session.

signal feedback(cue: String)

signal restart_requested
signal main_menu_requested
signal new_game_requested
signal fullscreen_requested

var _session: GameSession
var _map: MapView
var _hud: GameHud
var _menus: MenuControls
var _pressed := {}
var _finger := -1
var _pinch := {}
var _slider_tick_ms := 0

var hover_slot: int:
	get:
		return _hud.hover.substr(3).to_int() if _hud.hover.begins_with("pad") else -1

func _init(session: GameSession, view: MapView, hud: GameHud) -> void:
	_session = session
	_map = view
	_hud = hud
	_menus = MenuControls.new(session, hud)
	_menus.action_requested.connect(_action)
	_menus.feedback.connect(feedback.emit)
	if view.zoom_enabled:
		hud.camera = TerrainCamera.new(view)
	hud.city.batiment_clique.connect(_on_building_clicked)
	session.menu_changed.connect(reset.unbind(1))

func _on_building_clicked(id: String) -> void:
	if id == CityState.SKIN_SHOP:
		_session.menu("skins")
		return
	for menu in GameSession.CITY_MENUS:
		if GameSession.CITY_MENUS[menu] == id:
			_action(menu)
			return

func reset() -> void:
	if _pressed and not _pressed.get("slider", "").is_empty():
		_session.preferences_changed.emit()
	_hud.active_slider = ""
	_hud.wave_button_pressed = false
	_hud.atlas.stop_scroll()
	_hud.achievements_panel.stop_scroll()
	_hud.towers.stop_scroll()
	_pressed = {}
	_finger = -1
	_pinch.clear()
	leave()

func leave() -> void:
	_hud.hover = ""
	_hud.keyboard_selection = false
	if _hud.camera:
		_hud.camera.pointer()
	else:
		_map.cible = Vector2.ZERO
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func focus_lost() -> void:
	reset()
	if not _session.run_in_background and _session.game.state == "wave" and _session.modal == "":
		_session.menu("pause")

func handle(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
			return
		if event.echo:
			if _session.modal == "settings" and event.keycode in [KEY_LEFT, KEY_RIGHT] and _hud.hover in HudLayout.SETTINGS_SLIDERS:
				_menus.handle_key(event.keycode, event.shift_pressed, not _pressed.is_empty())
			return
		# La rangée des chiffres doit aussi répondre sur un clavier AZERTY.
		var code: int = event.physical_keycode
		_key(code if code >= KEY_0 and code <= KEY_9 else event.keycode, event.shift_pressed)
	elif event is InputEventScreenTouch:
		if _zoom_touch(event):
			return
		if event.pressed and _finger < 0:
			_finger = event.index
		if _finger == event.index:
			if event.canceled:
				reset()
				if _session.modal == "":
					_session.cancel()
			else:
				_click(event.position, event.pressed, true)
			if not event.pressed:
				_finger = -1
	elif event is InputEventScreenDrag:
		if _pinch and _pinch.points.has(event.index):
			_pinch.points[event.index] = event.position
			var points: Array = _pinch.points.values()
			var factor: float = _pinch.zoom * points[0].distance_to(points[1]) / _pinch.distance
			_apply_zoom(factor, (points[0] + points[1]) * 0.5, _pinch.anchor)
		elif event.index == _finger and _pressed:
			_pressed.latest = event.position
			_hover(event.position, true)
	elif event is InputEventMagnifyGesture and _can_zoom(event.position):
		_zoom_at(event.position, _zoom() * event.factor)
	elif event is InputEventPanGesture and not _pressed:
		if _session.modal == "achievements":
			_hud.hover = ""
			_hud.achievements_panel.pan(event.delta.y * 28.0)
			return
		if _session.modal == "city" and _terrain(event.position):
			var city_map := _hud.city.carte
			city_map.placer(city_map.centre + event.delta * 25.0 / city_map.scale, city_map.zoom)
			_hud.city.queue_redraw()
			_hover(event.position, false)
			return
		var row = _row_at(event.position)
		if row:
			_hud.hover = ""
			var delta: Vector2 = event.delta
			row.pan((delta.x if absf(delta.x) > absf(delta.y) else delta.y) * 0.2)
	elif event is InputEventMouseButton and _finger < 0:
		var row = _row_at(event.position)
		if event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE]:
			_click(event.position, event.pressed, false, event.button_index == MOUSE_BUTTON_MIDDLE)
		elif event.pressed and not _pressed and row:
			match event.button_index:
				MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT: _wheel_row(row, -1, event.factor)
				MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT: _wheel_row(row, 1, event.factor)
		elif event.pressed and not _pressed and _session.modal == "settings" and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var target := _hud.hit(event.position)
			var slider := target.trim_suffix("_mute")
			if slider in HudLayout.SETTINGS_SLIDERS:
				var delta := GameSession.VOLUME_STEP if event.button_index == MOUSE_BUTTON_WHEEL_UP else -GameSession.VOLUME_STEP
				if slider == "sound":
					_session.step_sound_volume(delta)
					if _session.sound:
						feedback.emit("focus")
				else:
					_session.step_music_volume(delta)
		elif event.pressed and not _pressed and _session.modal == "achievements":
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_hud.achievements_panel.scroll(-140.0 * maxf(event.factor, 0.25))
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_hud.achievements_panel.scroll(140.0 * maxf(event.factor, 0.25))
		elif event.pressed and not _pressed and _session.modal == "city" and _hud.city.panneau == "lieux" and _hud.city.panel_area().has_point(event.position):
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
				_action("page_prev")
			elif event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
				_action("page_next")
		elif event.pressed and not _pressed and _session.modal == "factory" and event.position.x < _hud.research_tree.stage_right():
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
				_action("tech_prev")
			elif event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
				_action("tech_next_item")
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and _can_zoom(event.position):
			var step := maxf(event.factor, 0.1) * (_zoom() * 0.2 if _session.modal == "city" else TerrainCamera.PAS)
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				step = -step
			if _session.modal == "city":
				_hud.city.carte.molette(_zoom() + step, event.position)
				_hover(event.position, false)
			else:
				_zoom_at(event.position, _hud.camera.palier(step))
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if _session.modal in ["targeting", "specialization"]:
				_action("back")
			elif _session.modal.is_empty():
				_session.cancel()
	elif event is InputEventMouseMotion and _finger < 0:
		_hover(event.position, false)

func _row_at(point: Vector2, dragging := false):
	match _session.modal:
		"atlas":
			return _hud.atlas if not dragging or _hud.atlas.can_drag(point) else null
		"":
			# Un balayage horizontal ne doit jamais poser une tour, même si toutes sont visibles.
			if not _session.selected and not _session.selected_broken and _hud.layout.tower_row_area().has_point(point) and (dragging or _hud.layout.scrollable):
				return _hud.towers
	return null

func _wheel_row(row, direction: int, factor: float) -> void:
	_hud.hover = ""
	if factor > 0 and factor < 1:
		row.pan(direction * factor * 0.2)
	else:
		row.scroll(direction)

func _terrain(point: Vector2) -> bool:
	if _session.modal == "city":
		return _hud.city.navigable(point)
	return _hud.camera != null and _session.modal == "" and _hud.camera.terrain_area().has_point(point) and _hud.hit(point) == ""

func _can_zoom(point: Vector2) -> bool:
	return _finger < 0 and not _pressed and _terrain(point)

func _zoom() -> float:
	return _hud.city.carte.zoom if _session.modal == "city" else _hud.camera.zoom

func _anchor(point: Vector2) -> Vector2:
	return _hud.city.carte.monde(point) if _session.modal == "city" else _map.to_local(point)

func _apply_zoom(factor: float, point: Vector2, anchor: Vector2) -> void:
	if _session.modal == "city":
		_hud.city.carte.zoomer(factor, point, anchor)
		_hud.city.queue_redraw()
	else:
		var before := _zoom()
		_hud.camera.agrandir(factor, point, anchor)
		if not is_equal_approx(before, _zoom()):
			feedback.emit("zoom")

func _zoom_at(point: Vector2, factor: float) -> void:
	_apply_zoom(factor, point, _anchor(point))
	_hover(point, false)

func _zoom_touch(event: InputEventScreenTouch) -> bool:
	if _pinch:
		if _pinch.points.has(event.index) and (not event.pressed or event.canceled):
			reset()
		return true
	if event.pressed and _finger >= 0 and event.index != _finger and _pressed and _terrain(_pressed.point) and _terrain(event.position):
		var first: Vector2 = _pressed.latest
		_pinch = {
			"points": {_finger: first, event.index: event.position}, "zoom": _zoom(),
			"distance": maxf(1, first.distance_to(event.position)),
			"anchor": _anchor((first + event.position) * 0.5),
		}
		_pressed = {}
		leave()
		return true
	return false

func _target(point: Vector2) -> String:
	var action := _hud.hit(point)
	if action != "" or _session.modal != "" or (_hud.camera and not _hud.camera.terrain_area().has_point(point)):
		return action
	var slot := _map.slot_at(point, _session.game)
	if slot >= 0:
		return "pad%d" % slot
	return "city" if _session.can_visit_city and _map.greenhouse_at(point) else ""

func _update_slider(slider: String, point: Vector2, commit: bool) -> void:
	var value := HudLayout.settings_slider_value(slider, point.x)
	var before := _session.sound_volume if slider == "sound" else _session.music_volume
	if slider == "sound":
		_session.set_sound_volume(value, commit)
	else:
		_session.set_music_volume(value, commit)
	if slider == "sound" and _session.sound:
		var now := Time.get_ticks_msec()
		var changed := not is_equal_approx(before, value)
		if (changed and now - _slider_tick_ms >= 110) or (commit and now - _slider_tick_ms >= 90):
			_slider_tick_ms = now
			feedback.emit("focus")

func _hover(point: Vector2, touch: bool) -> void:
	_hud.keyboard_selection = false
	if _pressed and not _pressed.get("slider", "").is_empty():
		var slider: String = _pressed.slider
		_hud.hover = slider
		_update_slider(slider, point, false)
		if not touch:
			Input.set_default_cursor_shape(Input.CURSOR_HSIZE)
		return
	if _pressed and _session.modal == "factory" and point.distance_to(_pressed.point) > 22:
		_pressed["cancelled"] = true
	if _pressed and not _pressed.drag and (_pressed.movable or _pressed.row or _pressed.get("ach_drag", false)):
		var delta: Vector2 = point - _pressed.point
		var distance := absf(delta.y) if _pressed.get("ach_drag", false) else (delta.length() if _pressed.movable else absf(delta.x))
		var scrolling := distance > (18.0 if touch else 10.0)
		if _pressed.row == _hud.towers:
			# Un geste vers le terrain emporte la tour. Une fois le défilement
			# engagé, le même geste ne peut plus déclencher une construction.
			scrolling = scrolling and point.y >= _hud.layout.tower_row_area().position.y and absf(delta.x) > absf(delta.y) * 1.6
		if _pressed.pan or scrolling:
			_pressed.pan = true
			_hud.hover = ""
			if _pressed.get("ach_drag", false):
				_hud.achievements_panel.drag(_pressed.ach_start, delta.y, _pressed.ach_bar)
			elif _pressed.row:
				_pressed.row.drag(_pressed.start, delta.x, _pressed.scrollbar)
			elif _session.modal == "city":
				var city_map := _hud.city.carte
				var center: Vector2 = _pressed.origin - delta / city_map.scale
				if _pressed.id == "mini":
					center = city_map.depuis_apercu(point, _hud.city.mini_area().grow(-12))
				city_map.placer(center, city_map.zoom)
				_hud.city.queue_redraw()
			else:
				_hud.camera.deplacer(_pressed.origin + delta)
			if not touch:
				Input.set_default_cursor_shape(Input.CURSOR_DRAG)
			return
	_hud.hover = _target(point)
	if not touch:
		if _hud.camera and _session.modal == "":
			_hud.camera.pointer(point)
		elif _session.modal == "":
			_map.cible = (Vector2.ONE - point / Vector2(960, 540)) * Vector2(5, 3)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW if _hud.hover.is_empty() else Input.CURSOR_POINTING_HAND)
	if _pressed and not _pressed.drag and _session.modal == "" and _pressed.id.begins_with("buy"):
		var index: int = _pressed.id.substr(3).to_int()
		var tower := _session.game.catalog[index]
		if point.distance_to(_pressed.point) > 22 and _session.game.can_build(tower):
			_pressed.drag = true
			_session.select_card(index, true)

func _click(point: Vector2, pressed: bool, touch: bool, middle := false) -> void:
	if _pressed and (pressed or _pressed.middle != middle):
		return
	var city := _session.modal == "city"
	if pressed and city:
		_hud.city.carte.interrompre_roue()
	var mini := city and _hud.city.hit(point) == "mini"
	var movable := mini or (_terrain(point) and (city or _zoom() > TerrainCamera.INITIAL))
	var row = _row_at(point, true)
	if middle and pressed and not (movable or row):
		return
	_hover(point, touch)
	_hud.wave_button_pressed = pressed and _hud.hover in ["start", "pause_wave"]
	if pressed:
		if not middle and _session.modal == "settings" and _hud.hover in HudLayout.SETTINGS_SLIDERS:
			var slider := _hud.hover
			_pressed = {
				"point": point, "latest": point, "id": slider, "drag": false,
				"movable": false, "middle": false, "pan": false, "row": null, "slider": slider,
			}
			_hud.active_slider = slider
			_update_slider(slider, point, false)
			if not touch:
				Input.set_default_cursor_shape(Input.CURSOR_HSIZE)
			return
		if _hud.hover.is_empty() and _hud.over_study(point):
			return
		# Un clic sur le cadenas ou « Toute la zone » conserve la sélection.
		if _session.modal == "" and _session.selected and (
				(not _session.selected.can_configure_targeting and HudLayout.MANAGE.targeting.has_point(point - Vector2(0, _hud.layout.margin.y)))
				or (not _session.game.can_sell and HudLayout.MANAGE.sell.has_point(point - Vector2(0, _hud.layout.margin.y)))):
			return
		# Une flèche grisée ne doit pas annuler le socle ou la tour sélectionnés.
		if _hud.hover.is_empty() and _session.modal == "" and not _session.selected and not _session.selected_broken and _hud.layout.tower_arrow_at(point) != "":
			return
		var scrollbar := _hud.hover == "atlas_scroll"
		var ach_drag := _session.modal == "achievements" and _hud.achievements_panel.can_drag(point)
		var ach_bar := ach_drag and _hud.achievements_panel.is_scrollbar(point)
		_pressed = {
			"point": point, "latest": point, "id": _hud.hover, "drag": false,
			"origin": _hud.city.carte.centre if city else _map.position, "movable": movable, "middle": middle,
			"pan": middle or scrollbar or mini or ach_bar, "scrollbar": scrollbar, "row": row,
			"start": row.begin_drag(point) if row else 0.0,
			"ach_drag": ach_drag, "ach_bar": ach_bar,
			"ach_start": _hud.achievements_panel.begin_drag(point) if ach_drag else 0.0,
		}
		return
	if _pressed:
		var slider: String = _pressed.get("slider", "")
		if not slider.is_empty():
			_hud.active_slider = ""
			_update_slider(slider, point, true)
			_pressed = {}
			if touch:
				leave()
			else:
				_hover(point, false)
			return
		if _pressed.row and (_pressed.pan or _pressed.row is CardRow):
			_pressed.row.end_drag()
		if _pressed.pan:
			if _pressed.row:
				leave()
			else:
				_pressed = {}
				_hover(point, touch)
		elif _pressed.drag:
			if hover_slot >= 0 and not _session.game.towers[hover_slot] and not _session.game.is_broken(hover_slot):
				_session.select_slot(hover_slot)
			else:
				_session.cancel()
		elif _pressed.row == _hud.atlas and (_pressed.id != _hud.hover or _hud.hover == ""):
			_hud.atlas.stop_scroll()
		elif _pressed.id == _hud.hover and not _pressed.get("cancelled", false):
			_action(_hud.hover)
	_pressed = {}
	if touch:
		leave()

func _key(key: int, shift: bool) -> void:
	if key in [KEY_F, KEY_M]:
		if _session.modal not in ["skins", "purchase"]:
			_action("full" if key == KEY_F else "mute")
		return
	if _session.modal in ["skins", "purchase"]:
		_hud.hover = _hud.shop.key(key, shift, _hud.hover)
		return
	var focus := _hud.hover
	if _menus.handle_key(key, shift, not _pressed.is_empty()):
		if _hud.hover and _hud.hover != focus and _session.modal != "pilots":
			_hud.keyboard_selection = true
			feedback.emit("focus")
		return
	if _session.modal in GameSession.CITY_MENUS:
		if not _pressed or key in [KEY_ESCAPE, KEY_C]:
			_hud.hover = _hud.research_tree.key(key, shift, _hud.hover)
		return
	if _session.modal == "city":
		if _pressed and key not in [KEY_ESCAPE, KEY_C]:
			return
		if key == KEY_C or (key == KEY_ESCAPE and not _hud.city.panneau):
			_action("back")
		elif key == KEY_S and not _hud.city.panneau:
			_action("skins")
		else:
			_hud.hover = ""
			_hud.city.clavier(key, shift)
		return
	if key == KEY_C and _session.can_visit_city and _session.modal in ["", "pause", "won", "lost"]:
		_action("city")
		return
	if key == KEY_B and _session.modal in ["", "pause", "won", "lost", "atlas"]:
		_action("back" if _session.modal == "atlas" else "atlas")
		return
	if key == KEY_H and _session.modal in ["", "pause", "won", "lost", "achievements"]:
		_action("back" if _session.modal == "achievements" else "achievements")
		return
	if _session.modal == "atlas":
		var before := _hud.atlas.navigation()
		var wave := _hud.atlas.wave_index
		var action := _hud.atlas.key_action(key, shift)
		if action:
			_action(action)
		elif before != _hud.atlas.navigation() or wave != _hud.atlas.wave_index:
			feedback.emit("page" if before[0] != _hud.atlas.map_index else "focus")
		return
	if _session.modal == "achievements":
		var before := _hud.achievements_panel.navigation()
		var action := _hud.achievements_panel.key_action(key, shift)
		if action:
			_action(action)
		elif before != _hud.achievements_panel.navigation():
			feedback.emit("page")
		return
	if _session.modal == "switch" and key in [KEY_ENTER, KEY_KP_ENTER]:
		_action("change")
		return
	if key == KEY_TAB and _session.modal == "":
		# Les catalogues qui dépassent la rangée défilent avec Tab.
		if _hud.layout.scrollable and not _session.selected and not _session.selected_broken:
			var possible := _hud.layout.can_scroll_left if shift else _hud.layout.can_scroll_right
			if possible:
				_hud.hover = ""
				_action("tower_prev" if shift else "tower_next")
		else:
			var actions := _hud.combat_actions()
			var index := actions.find(_hud.hover)
			var first := actions.size() - 1 if shift else 0
			_hud.hover = actions[posmod(index + (-1 if shift else 1), actions.size()) if index >= 0 else first]
		return
	if (key >= KEY_1 and key <= KEY_9) or (key >= KEY_KP_1 and key <= KEY_KP_9):
		var index := key - (KEY_KP_1 if key >= KEY_KP_1 else KEY_1)
		if _session.modal == "" and index < _session.game.catalog.size():
			_hud.towers.show_card(index)
			_action("buy%d" % index)
		return
	if _session.modal == "won" and key in [KEY_ENTER, KEY_KP_ENTER]:
		_action("continue" if _session.next_level > 0 else "restart")
		return
	if _session.modal != "":
		if key in [KEY_ESCAPE, KEY_SPACE, KEY_P, KEY_ENTER]:
			if _session.modal == "pause":
				_action("resume")
			elif _session.modal in ["settings", "admin", "switch", "new_game", "reset_error"]:
				_action("back")
			elif key == KEY_ENTER:
				_action("restart")
		return
	match key:
		KEY_ESCAPE:
			_action("cancel" if _session.chosen >= 0 or _session.buy != "" else "pause")
		KEY_P: _action("pause")
		KEY_SPACE: _action("pause" if _session.game.state == "wave" else "start")
		KEY_V: _action("speed")
		KEY_A: _action("repair" if _session.selected_broken else "upgrade")
		KEY_T:
			if not _pressed and _session.selected and _session.selected.can_configure_targeting:
				_action("targeting")
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL: _action("zoom_in")
		KEY_MINUS, KEY_KP_SUBTRACT: _action("zoom_out")
		KEY_0, KEY_KP_0, KEY_HOME: _action("overview")
		KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN:
			var direction := 1 if key in [KEY_RIGHT, KEY_DOWN] else -1
			var count := _session.game.board.slots.size()
			_hud.hover = "pad%d" % (0 if hover_slot < 0 else posmod(hover_slot + direction, count))
			if _hud.camera:
				_hud.camera.suivre(_session.game.board.slots[hover_slot])
			feedback.emit("focus")
		KEY_ENTER, KEY_KP_ENTER:
			if not _pressed and (hover_slot >= 0 or _hud.hover in _hud.combat_actions()):
				_action(_hud.hover)

func _action(id: String) -> void:
	if _session.story_active:
		return
	if _session.modal in ["skins", "purchase"]:
		_hud.shop.activate(id)
		_hud.hover = ""
		return
	if _session.modal == "achievements" and id.begins_with(AchievementsPanel.REPLAY):
		_hud.achievement_toast.replay(id.trim_prefix(AchievementsPanel.REPLAY))
		return
	if id != "sell":
		_session.cancel_sale()
	if _session.modal == "atlas" and _hud.atlas.activate(id):
		feedback.emit("page" if id.begins_with("map_") or id.begins_with("biome_") or id.begins_with("atlas_") else "focus")
		return
	if _session.modal == "achievements" and _hud.achievements_panel.activate(id):
		feedback.emit("page")
		return
	if _menus.activate(id):
		return
	match id:
		"full": fullscreen_requested.emit()
		"main_menu" when _session.modal == "pause":
			main_menu_requested.emit()
			return
		"pause", "pause_wave", "settings", "admin", "atlas", "achievements", "city", "pilots", "targeting":
			_session.menu("pause" if id == "pause_wave" else id)
			return
		_ when id in GameSession.CITY_MENUS:
			_session.menu(id)
			return
		_ when _session.modal in GameSession.CITY_MENUS and (id.begins_with("tech_") or id.begins_with("model_") or id.begins_with("improve_")):
			_hud.research_tree.activate(id)
			_hud.hover = ""
			return
		"erase_progress":
			if _session.modal == "new_game":
				new_game_requested.emit()
			return
		"visit":
			var number := _hud.atlas.current.book.level.number
			if not _session.can_visit_map(_hud.atlas.current.book.level.id):
				return
			if number == _session.game.level.number:
				_action("resume" if _session.game.ongoing else "restart")
			else:
				_action("level%d" % number)
			return
		"resume", "restart":
			if id == "resume":
				_session.menu("")
			else:
				restart_requested.emit()
			feedback.emit("resume")
			return
		"continue":
			_session.continue_campaign()
			return
		_ when id.begins_with("level"):
			var number := id.trim_prefix("level").to_int()
			if _session.modal == "atlas":
				var level := _hud.atlas.current.book.level
				if number == level.number:
					_session.request_level(number, level.id)
			else:
				_session.request_level(number)
			return
		"change":
			_session.confirm_level()
			return
		"back":
			var page := _session.modal
			var continuing := page == "city" and _session.can_continue
			_session.back()
			if not continuing and page not in GameSession.CITY_MENUS:
				feedback.emit("back")
			return
		"tower_prev": _hud.towers.scroll(-1)
		"tower_next": _hud.towers.scroll(1)
		"speed":
			_session.cycle_speed()
			feedback.emit("speed")
			return
		"zoom_in", "zoom_out", "overview":
			if not _hud.camera or _session.modal != "":
				return
			if id == "overview":
				_hud.camera.ensemble()
			else:
				var center := TerrainCamera.ECRAN * 0.5
				var index := _session.chosen if _session.chosen >= 0 else hover_slot
				var anchor := _session.game.board.slots[index] if index >= 0 else _map.to_local(center)
				var step := TerrainCamera.PAS if id == "zoom_in" else -TerrainCamera.PAS
				_hud.camera.agrandir(_hud.camera.palier(step), center, anchor)
				if hover_slot >= 0:
					_hud.camera.suivre(_session.game.board.slots[hover_slot])
			feedback.emit("zoom")
			return
		_:
			if _session.modal == "city":
				_hud.city.activer(id)
				_hud.hover = ""
				return
			if _session.modal != "" or not _session.game.ongoing:
				return
			if id.begins_with("pad"):
				_session.select_slot(id.substr(3).to_int())
			elif id.begins_with("buy"):
				_session.select_card(id.substr(3).to_int())
			elif id == "upgrade":
				_session.improve()
			elif id == "repair":
				_session.repair()
			elif id == "sell":
				_session.sell()
			elif id == "start":
				_session.launch()
			else:
				_session.cancel()
			return
	feedback.emit("ui")
