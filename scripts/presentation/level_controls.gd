class_name LevelControls
extends RefCounted
## Traduit clavier, souris et gestes tactiles en commandes de session.

signal restart_requested
signal new_game_requested
signal level_requested(number: int)
signal fullscreen_requested

var _session: GameSession
var _map: MapView
var _hud: GameHud
var _pressed := {}
var _finger := -1
var _pinch := {}

var hover_slot: int:
	get:
		return _hud.hover.substr(3).to_int() if _hud.hover.begins_with("pad") else -1

func _init(session: GameSession, view: MapView, hud: GameHud) -> void:
	_session = session
	_map = view
	_hud = hud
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
	_hud.atlas.stop_scroll()
	_hud.towers.stop_scroll()
	_pressed = {}
	_finger = -1
	_pinch.clear()
	leave()

func leave() -> void:
	_hud.hover = ""
	if _hud.camera:
		_hud.camera.pointer()
	else:
		_map.cible = Vector2.ZERO
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func focus_lost() -> void:
	reset()
	if _session.game.state == "wave" and _session.modal == "":
		_session.menu("pause")

func handle(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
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
			var factor := _zoom() + (step if event.button_index == MOUSE_BUTTON_WHEEL_UP else -step)
			if _session.modal == "city":
				_hud.city.carte.molette(factor, event.position)
				_hover(event.position, false)
			else:
				_zoom_at(event.position, factor)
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
			if not _session.selected and _hud.layout.tower_row_area().has_point(point) and (dragging or _hud.layout.scrollable):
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
		_hud.camera.agrandir(factor, point, anchor)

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

func _hover(point: Vector2, touch: bool) -> void:
	if _pressed and _session.modal == "factory" and point.distance_to(_pressed.point) > 22:
		_pressed["cancelled"] = true
	if _pressed and not _pressed.drag and (_pressed.movable or _pressed.row):
		var delta: Vector2 = point - _pressed.point
		var distance := delta.length() if _pressed.movable else absf(delta.x)
		var scrolling := distance > (18.0 if touch else 10.0)
		if _pressed.row == _hud.towers:
			# Un geste vers le terrain emporte la tour. Une fois le défilement
			# engagé, le même geste ne peut plus déclencher une construction.
			scrolling = scrolling and point.y >= HudLayout.TOWER_ROW.position.y and absf(delta.x) > absf(delta.y) * 1.6
		if _pressed.pan or scrolling:
			_pressed.pan = true
			_hud.hover = ""
			if _pressed.row:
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
	var movable := mini or (_terrain(point) and (city or _zoom() > 1))
	var row = _row_at(point, true)
	if middle and pressed and not (movable or row):
		return
	_hover(point, touch)
	if pressed:
		if _hud.hover.is_empty() and _hud.over_study(point):
			return
		# Un clic sur le cadenas ou « Toute la zone » conserve la sélection.
		if _session.modal == "" and _session.selected and not _session.selected.can_configure_targeting and HudLayout.MANAGE.targeting.has_point(point - Vector2(0, _hud.layout.margin.y)):
			return
		# Une flèche grisée ne doit pas annuler le socle ou la tour sélectionnés.
		if _hud.hover.is_empty() and _session.modal == "" and not _session.selected and _hud.layout.tower_arrow_at(point) != "":
			return
		var scrollbar := _hud.hover == "atlas_scroll"
		_pressed = {
			"point": point, "latest": point, "id": _hud.hover, "drag": false,
			"origin": _hud.city.carte.centre if city else _map.position, "movable": movable, "middle": middle,
			"pan": middle or scrollbar or mini, "scrollbar": scrollbar, "row": row,
			"start": row.begin_drag(point) if row else 0.0,
		}
		return
	if _pressed:
		if _pressed.row and (_pressed.pan or _pressed.row is CardRow):
			_pressed.row.end_drag()
		if _pressed.pan:
			if _pressed.row:
				leave()
			else:
				_pressed = {}
				_hover(point, touch)
		elif _pressed.drag:
			if hover_slot >= 0 and not _session.game.towers[hover_slot]:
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

func _target_key(key: int, shift: bool) -> void:
	if key in [KEY_ESCAPE, KEY_T]:
		_action("back")
		return
	if _pressed:
		return
	var modes := TowerState.PRIORITIES
	var fixed := _session.selected.strategic_priority_fixed
	var actions := modes + (["target_all"] if fixed else ["target_strategic", "target_all"])
	var index := actions.find(_hud.hover)
	var active := modes.find(_session.selected.priority)
	if index < 0:
		index = active
	match key:
		KEY_LEFT, KEY_RIGHT, KEY_TAB:
			var step := -1 if key == KEY_LEFT or (key == KEY_TAB and shift) else 1
			_hud.hover = actions[posmod(index + step, actions.size())]
		KEY_UP, KEY_DOWN:
			if _hud.hover == "target_strategic":
				_hud.hover = modes[2 + active % 2] if key == KEY_UP else "target_all"
			elif _hud.hover == "target_all":
				if key == KEY_DOWN:
					_hud.hover = modes[active % 2]
				else:
					_hud.hover = modes[2 + active % 2] if fixed else "target_strategic"
			elif key == KEY_DOWN:
				_hud.hover = modes[index + 2] if index < 2 else actions[modes.size()]
			else:
				_hud.hover = modes[index - 2] if index >= 2 else "target_all"
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _hud.hover == "back":
				_action("back")
			elif _hud.hover in modes:
				_action(_hud.hover)
				if shift:
					_action("target_all")
			elif shift or _hud.hover == "target_all":
				_action("target_all")
			else:
				_action("target_strategic" if _hud.hover == "target_strategic" else "back")
		KEY_5, KEY_KP_5:
			if not fixed:
				_action("target_strategic")
				_hud.hover = ""
		_ when (key >= KEY_1 and key <= KEY_4) or (key >= KEY_KP_1 and key <= KEY_KP_4):
			_action(modes[key - (KEY_KP_1 if key >= KEY_KP_1 else KEY_1)])
			_hud.hover = ""

func _key(key: int, shift: bool) -> void:
	if key in [KEY_F, KEY_M]:
		_action("full" if key == KEY_F else "sound")
		return
	if _session.modal == "targeting":
		_target_key(key, shift)
		return
	if _session.modal == "specialization":
		_specialization_key(key, shift)
		return
	if _session.modal in ["skins", "purchase"]:
		_hud.hover = _hud.shop.key(key, shift, _hud.hover)
		return
	if _session.modal in ["pause", "settings", "admin"]:
		var actions := _hud.layout.menu_buttons(_session.modal).keys()
		actions.erase("close")
		actions.append("back")
		if key in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_TAB]:
			var step := -1 if key in [KEY_LEFT, KEY_UP] or (key == KEY_TAB and shift) else 1
			var index := actions.find(_hud.hover)
			_hud.hover = actions[posmod(index + step, actions.size()) if index >= 0 else 0]
			return
		if key in [KEY_ENTER, KEY_KP_ENTER] or (key == KEY_SPACE and _session.modal != "pause"):
			var default_action := "resume" if _session.modal == "pause" else "back"
			_action(_hud.hover if _hud.hover in actions else default_action)
			return
	if _session.modal == "pilots":
		var pilots := SkinCollection.PILOTS.keys()
		match key:
			KEY_ESCAPE, KEY_P: _action("back")
			KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_TAB:
				var index := pilots.find(_hud.hover)
				if index < 0:
					index = pilots.find(_hud.layout.pilot_choice)
				var step := HudLayout.PILOT_COLUMNS if key in [KEY_UP, KEY_DOWN] else 1
				if key in [KEY_LEFT, KEY_UP] or (key == KEY_TAB and shift):
					step = -step
				_hud.hover = pilots[posmod(index + step, pilots.size())]
				_hud.layout.pilot_choice = _hud.hover
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_action("apply_pilot")
			_ when key >= KEY_1 and key < KEY_1 + pilots.size():
				_hud.layout.pilot_choice = pilots[key - KEY_1]
			_ when key >= KEY_KP_1 and key < KEY_KP_1 + pilots.size():
				_hud.layout.pilot_choice = pilots[key - KEY_KP_1]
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
	if _session.modal == "atlas":
		var atlas := _hud.atlas
		match key:
			KEY_ESCAPE, KEY_SPACE, KEY_P: _action("back")
			KEY_HOME: atlas.select_map(0)
			KEY_END: atlas.select_map(-1)
			KEY_LEFT, KEY_RIGHT:
				var step := -1 if key == KEY_LEFT else 1
				if shift:
					atlas.step_biome(step)
				else:
					atlas.step_selection(step)
			KEY_UP: atlas.select_enemy(atlas.enemy_index - 1)
			KEY_DOWN, KEY_TAB: atlas.select_enemy(atlas.enemy_index + 1)
			KEY_V: atlas.next_portrait()
			KEY_S: atlas.toggle_strategies()
			KEY_PAGEUP: atlas.cycle_wave(-1)
			KEY_PAGEDOWN: atlas.cycle_wave(1)
			KEY_ENTER, KEY_KP_ENTER: _action("visit")
			_ when key >= KEY_1 and key <= KEY_9: atlas.select_number(key - KEY_1 + (10 if shift else 1))
			_ when key >= KEY_KP_1 and key <= KEY_KP_9: atlas.select_number(key - KEY_KP_1 + (10 if shift else 1))
		return
	if _session.modal == "switch" and key in [KEY_ENTER, KEY_KP_ENTER]:
		_action("change")
		return
	if key == KEY_TAB and _session.modal == "":
		# Sur les niveaux à plus de trois tours, Tab fait défiler la rangée.
		if _hud.layout.scrollable and not _session.selected:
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
	if key == KEY_S and _session.modal in ["", "pause", "won", "lost"]:
		_action("skins")
		return
	if (key >= KEY_1 and key <= KEY_9) or (key >= KEY_KP_1 and key <= KEY_KP_9):
		var index := key - (KEY_KP_1 if key >= KEY_KP_1 else KEY_1)
		if _session.modal == "" and index < _session.game.catalog.size():
			_hud.towers.show_card(index)
			_action("buy%d" % index)
		return
	if _session.modal == "won" and key in [KEY_ENTER, KEY_KP_ENTER]:
		_action("continue" if _hud.layout.next_level > 0 else "restart")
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
		KEY_A: _action("upgrade")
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
		KEY_ENTER, KEY_KP_ENTER:
			if not _pressed and (hover_slot >= 0 or _hud.hover in _hud.combat_actions()):
				_action(_hud.hover)

func _specialization_key(key: int, shift: bool) -> void:
	if key == KEY_ESCAPE:
		_action("back")
		return
	if _pressed:
		return
	var actions := HudLayout.SPECIALIZATION_ACTIONS
	match key:
		KEY_LEFT, KEY_A, KEY_1, KEY_KP_1: _hud.hover = actions[0]
		KEY_RIGHT, KEY_B, KEY_2, KEY_KP_2: _hud.hover = actions[1]
		KEY_TAB:
			var items := actions + ["back"]
			var index := items.find(_hud.hover)
			_hud.hover = items[posmod((maxi(index, 0) - 1) if shift else index + 1, items.size())]
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if _session.selected.specialization or _hud.hover == "back":
				_action("back")
			elif _hud.hover in actions:
				_action(_hud.hover)

func _action(id: String) -> void:
	if _session.story_active:
		return
	if _session.modal in ["skins", "purchase"]:
		_hud.shop.activate(id)
		_hud.hover = ""
		return
	if id != "sell":
		_session.confirm_sell = false
	match id:
		"sound": _session.toggle_sound()
		"music": _session.toggle_music()
		"free_purchases": _session.toggle_admin()
		"skip_story": _session.toggle_skip_story()
		"one_wave_victory": _session.toggle_one_wave_victory()
		"unlock_all":
			_session.unlock_all_purchases()
			return
		"full": fullscreen_requested.emit()
		"pause", "settings", "admin", "atlas", "new_game", "city", "pilots", "targeting": _session.menu(id)
		_ when id in HudLayout.SPECIALIZATION_ACTIONS:
			_session.specialize(HudLayout.SPECIALIZATION_ACTIONS.find(id))
			return
		_ when id in TowerState.PRIORITIES and _session.modal == "targeting":
			_session.select_priority(id)
			return
		"target_strategic":
			_session.toggle_strategic()
			return
		"target_all":
			_session.apply_priority_to_model()
			return
		_ when id in SkinCollection.PILOTS and _session.modal == "pilots":
			_hud.layout.pilot_choice = id
			return
		"apply_pilot":
			_session.select_pilot(_hud.layout.pilot_choice)
			return
		"skins":
			if not _session.can_open_skin_shop:
				if not _session.can_visit_city:
					_session.menu(id)
					return
				if _session.modal != "city":
					_session.menu("city")
				if _session.modal == "city":
					_hud.city.reperer_boutique()
				return
			if _session.modal == "city":
				var category := _hud.city.categorie()
				if category in HudLayout.CITY_TABS:
					_hud.layout.building_tab = HudLayout.CITY_TABS.find(category)
				_hud.shop.select_tab(HudLayout.SKIN_TABS.find("ville"))
			_session.menu(id)
		_ when id in GameSession.CITY_MENUS: _session.menu(id)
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
		"portrait": _hud.atlas.next_portrait()
		"strategies": _hud.atlas.toggle_strategies()
		"atlas_prev": _hud.atlas.scroll(-1)
		"atlas_next": _hud.atlas.scroll(1)
		_ when id.begins_with("biome_"):
			_hud.atlas.select_biome(id.trim_prefix("biome_").to_int())
		_ when id.begins_with("map_"):
			_hud.atlas.pick_card(id.trim_prefix("map_").to_int())
		_ when id.begins_with("mob_"):
			_hud.atlas.select_enemy(id.trim_prefix("mob_").to_int())
		_ when id.begins_with("wave_"):
			_hud.atlas.select_wave(id.trim_prefix("wave_").to_int())
		"all_waves":
			_hud.atlas.select_wave(-1)
		"resume": _session.menu("")
		"restart": restart_requested.emit()
		"continue":
			if _session.modal == "won" and _hud.layout.next_level > 0:
				level_requested.emit(_hud.layout.next_level)
			return
		_ when id.begins_with("level"):
			var number := id.trim_prefix("level").to_int()
			if _session.modal == "atlas":
				var level := _hud.atlas.current.book.level
				if number != level.number or not _session.can_visit_map(level.id):
					return
			elif not _session.can_visit_map_number(number):
				return
			if _session.game.ongoing:
				_hud.layout.pending_level = number
				_session.menu("switch")
			else:
				level_requested.emit(number)
				return
		"change":
			level_requested.emit(_hud.layout.pending_level)
			return
		"back": _session.back()
		"tower_prev": _hud.towers.scroll(-1)
		"tower_next": _hud.towers.scroll(1)
		"speed": _session.cycle_speed()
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
				_hud.camera.agrandir(_zoom() + step, center, anchor)
				if hover_slot >= 0:
					_hud.camera.suivre(_session.game.board.slots[hover_slot])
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
			elif id == "sell":
				_session.sell()
			elif id == "start":
				_session.launch()
			else:
				_session.cancel()
			return
	_session.feedback.emit("ui")
