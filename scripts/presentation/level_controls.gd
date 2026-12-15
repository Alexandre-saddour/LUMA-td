class_name LevelControls
extends RefCounted
## Traduit clavier, souris et premier doigt en commandes de session.

signal restart_requested
signal fullscreen_requested

var _session: GameSession
var _map: MapView
var _hud: GameHud
var _pressed := {}
var _finger := -1

var hover_slot: int:
	get:
		return _hud.hover.substr(3).to_int() if _hud.hover.begins_with("pad") else -1

func _init(session: GameSession, view: MapView, hud: GameHud) -> void:
	_session = session
	_map = view
	_hud = hud
	session.menu_changed.connect(reset.unbind(1))

func reset() -> void:
	_pressed = {}
	_finger = -1
	leave()

func leave() -> void:
	_hud.hover = ""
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
		_key(code if code >= KEY_1 and code <= KEY_9 else event.keycode)
	elif event is InputEventScreenTouch:
		if event.pressed and _finger < 0:
			_finger = event.index
		if _finger == event.index:
			if event.canceled:
				reset()
				_session.cancel()
			else:
				_click(event.position, event.pressed, true)
			if not event.pressed:
				_finger = -1
	elif event is InputEventScreenDrag and event.index == _finger:
		_hover(event.position, true)
	elif event is InputEventMouseButton and _finger < 0:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_click(event.position, event.pressed, false)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and _session.modal.is_empty():
			_session.cancel()
	elif event is InputEventMouseMotion and _finger < 0:
		_hover(event.position, false)

func _target(point: Vector2) -> String:
	var action := _hud.hit(point)
	if action != "" or _session.modal != "":
		return action
	var slot := _map.slot_at(point, _session.game)
	return "pad%d" % slot if slot >= 0 else ""

func _hover(point: Vector2, touch: bool) -> void:
	_hud.hover = _target(point)
	if not touch:
		if _session.modal == "":
			_map.cible = (Vector2.ONE - point / Vector2(960, 540)) * Vector2(5, 3)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW if _hud.hover.is_empty() else Input.CURSOR_POINTING_HAND)
	if _pressed and not _pressed.drag and _session.modal == "" and _pressed.id.begins_with("buy"):
		var index: int = _pressed.id.substr(3).to_int()
		var tower := _session.game.level.towers[index]
		if point.distance_to(_pressed.point) > 22 and _session.game.gold >= tower.ranks[0].cost:
			_pressed.drag = true
			_session.select_card(index, true)

func _click(point: Vector2, pressed: bool, touch: bool) -> void:
	_hover(point, touch)
	if pressed:
		_pressed = {"point": point, "id": _hud.hover, "drag": false}
		return
	if _pressed:
		if _pressed.drag:
			if hover_slot >= 0 and not _session.game.towers[hover_slot]:
				_session.select_slot(hover_slot)
			else:
				_session.cancel()
		elif _pressed.id == _hud.hover:
			_action(_hud.hover)
	_pressed = {}
	if touch:
		leave()

func _key(key: int) -> void:
	if key in [KEY_F, KEY_M]:
		_action("full" if key == KEY_F else "sound")
		return
	if key == KEY_TAB and _session.modal in ["", "help"]:
		_action("page")
		return
	if _session.modal != "":
		if key in [KEY_ESCAPE, KEY_SPACE, KEY_P, KEY_ENTER]:
			if _session.modal == "pause":
				_action("resume")
			elif _session.modal in ["retry", "help"]:
				_action("back")
			elif key == KEY_ENTER:
				_action("restart")
		return
	if (key >= KEY_1 and key <= KEY_9) or (key >= KEY_KP_1 and key <= KEY_KP_9):
		var index := key - (KEY_KP_1 if key >= KEY_KP_1 else KEY_1)
		if index < _session.game.level.towers.size():
			_hud.show_card(index)
			_action("buy%d" % index)
		return
	match key:
		KEY_ESCAPE:
			_action("cancel" if _session.chosen >= 0 or _session.buy != "" else "pause")
		KEY_P: _action("pause")
		KEY_SPACE: _action("pause" if _session.game.state == "wave" else "start")
		KEY_V: _action("speed")
		KEY_A: _action("upgrade")
		KEY_QUESTION, KEY_F1: _action("help")
		KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN:
			var direction := 1 if key in [KEY_RIGHT, KEY_DOWN] else -1
			var count := _session.game.board.slots.size()
			_hud.hover = "pad%d" % (0 if hover_slot < 0 else posmod(hover_slot + direction, count))
		KEY_ENTER:
			if hover_slot >= 0:
				_action(_hud.hover)

func _action(id: String) -> void:
	if id != "sell":
		_session.confirm_sell = false
	match id:
		"sound": _session.toggle_sound()
		"music": _session.toggle_music()
		"full": fullscreen_requested.emit()
		"pause", "help", "retry": _session.menu(id)
		"resume": _session.menu("")
		"restart": restart_requested.emit()
		"back": _session.back()
		"page":
			if _hud.next_page() and _session.modal == "":
				_session.cancel()
		"speed": _session.speed = 2 if _session.speed == 1 else 1
		_:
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
