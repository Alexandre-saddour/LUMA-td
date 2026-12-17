class_name SkinShop
extends "res://scripts/presentation/hud/shop_gallery.gd"
## La maquette et les contrôles partagent le repère 1672 × 941.
## Seule la session valide un achat, débite l’or et équipe l’apparence.

const RATIO := 0.94
const ORIGIN := (Vector2(1920, 1080) - FORMAT * RATIO) * 0.5
const PAD := 48.0
const SPACE := 16.0
var _remaining := 0.0
var _modal := ""

func _ready() -> void:
	scale = Vector2.ONE * RATIO
	position = ORIGIN
	set_process(false)

func bind(session: GameSession, theme_data: GameSkin, boxes: HudLayout, city: CityView) -> void:
	_session = session
	_layout = boxes
	skin = theme_data
	city_view = city
	_arrange()

func refresh(target: String) -> void:
	hover = target
	if not visible:
		_layer = ""
		_preview = ""
		_notice = ""
		set_process(false)
		show()
		_arrange()
	elif _modal != _session.modal:
		_arrange()
	else:
		queue_redraw()

func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0 or not visible:
		_notice = ""
		set_process(false)
		queue_redraw()

func _announce(message: String) -> void:
	_layer = ""
	_preview = ""
	_notice = message
	_remaining = 2.1
	set_process(true)

func select_tab(index: int) -> void:
	_layout.skin_tab = posmod(index, HudLayout.SKIN_TABS.size())
	_arrange()

func _select_group(index: int) -> void:
	if _layout.shows_buildings:
		_layout.building_tab = posmod(index, HudLayout.CITY_TABS.size())
	elif _layout.shows_pilots:
		_layout.pilot_tab = posmod(index, SkinCollection.PILOTS.size())
	elif _layout.shows_towers and _layout.tower_tabs:
		_layout.tower_tab = posmod(index, _layout.tower_tabs.size())
	_arrange()

func _arrange() -> void:
	_modal = _session.modal
	_layout.arrange_skins(_session.game.level, skin)
	_base = {
		"close": Rect2(1572, 31, 60, 60),
		"wallet": Rect2(1225, 28, 314, 66),
		"wardrobe": Rect2(969, 28, 232, 66),
	}
	var tab_step := (FORMAT.x - 2 * PAD + SPACE) / HudLayout.SKIN_TABS.size()
	for i in HudLayout.SKIN_TABS.size():
		_base["tab_%d" % i] = Rect2(PAD + tab_step * i, 126, tab_step - SPACE, 80)
	var count := _groups().size()
	if count:
		var step := (FORMAT.x - 2 * PAD + SPACE) / count
		for i in count:
			_base[_group_key(i)] = Rect2(PAD + i * step, 228, step - SPACE, 73)
	var ids := _layout.offers.keys()
	var gap := 20.0
	# Les portraits et la collection du bois sont presque carrés.
	var left := 175.0 if _layout.shows_pilots or _layout.shows_towers else PAD
	var step := (FORMAT.x - 2 * left + gap) / maxi(1, ids.size())
	var y := 327.0 if count else 242.0
	for i in ids.size():
		var id: String = ids[i]
		var card := Rect2(left + step * i, y, step - gap, 830 - y)
		_layout.offers[id] = card
		# L’action est prioritaire sur le clic dans la fiche.
		_base["skin_" + id] = Rect2(card.position.x + 23, card.end.y - 91, card.size.x - 46, 67)
		_base["preview_" + id] = card
	_arrange_dialog()
	var buttons := _layout.menu_buttons("purchase" if _modal == "purchase" else "skins")
	buttons.clear()
	var actions := _dialog if _dialog else _base
	for action: String in actions:
		var area: Rect2 = actions[action]
		buttons[action] = Rect2(ORIGIN + area.position * RATIO, area.size * RATIO)
	queue_redraw()

func _arrange_dialog() -> void:
	_dialog.clear()
	if _session.modal == "purchase":
		_panel = Rect2(455.5, 109.5, 761, 722)
		_dialog.back = Rect2(498.5, 713.5, 239, 75)
		_dialog.confirm_skin = Rect2(759.5, 713.5, 414, 75)
	elif _layer == "preview":
		var w := 761
		_panel = Rect2(836 - w * .5, 60.5, w, 820)
		var y: float = _panel.position.y + (299 if _preview in skin.forest else 325.5)
		_dialog.previous = Rect2(_panel.position.x + 34, y - 33, 66, 66)
		_dialog.next = Rect2(_panel.end.x - 100, y - 33, 66, 66)
		_dialog["skin_" + _preview] = Rect2(_panel.position.x + 64, _panel.end.y - 120, w - 128, 73)
	elif _layer == "wardrobe":
		_panel = Rect2(291, 52.5, 1090, 836)
		for i in SLOTS.size():
			_dialog["slot_" + SLOTS[i]] = Rect2(328 + i % 2 * 523, 215.5 + floori(i / 2.0) * 131, 494, 94)
		_dialog.back = Rect2(594, 776.5, 484, 73)
	elif _layer == "wallet":
		_panel = Rect2(482, 211.5, 708, 518)
		_dialog.back = Rect2(624, 614, 424, 72)
	if _dialog:
		_dialog.close = Rect2(_panel.end.x - 81, _panel.position.y + 28, 54, 54)

func hit(point: Vector2) -> String:
	var area := _panel if _dialog else Rect2(Vector2.ZERO, FORMAT)
	if not area.has_point((point - ORIGIN) / RATIO):
		return "back"
	var action := _layout.hit(point, _session.modal, false, false)
	if action.begins_with("skin_") and _status(action.trim_prefix("skin_")) == "done":
		return ""
	return action

func _back() -> void:
	if _session.modal == "purchase":
		_session.back()
	elif _layer != "":
		_layer = ""
		_preview = ""
	else:
		_session.back()

func _show_slot(slot: String) -> void:
	_layer = ""
	var id := _session.collection.current(slot)
	if slot == "pilote":
		_layout.skin_tab = 1
		_layout.pilot_tab = SkinCollection.PILOTS.keys().find(SkinCollection.pilot_id(id))
	elif slot == "serre":
		_layout.skin_tab = 2
	elif slot in HudLayout.CITY_TABS:
		_layout.skin_tab = 3
		_layout.building_tab = HudLayout.CITY_TABS.find(slot)
	else:
		_layout.skin_tab = 0
		_layout.tower_tab = 0
		for i in _layout.tower_tabs.size():
			if id in skin.tower_collections()[_layout.tower_tabs[i]]:
				_layout.tower_tab = i
				break

func _choose(id: String) -> void:
	var state := _status(id)
	if state == "done":
		return
	if state == "locked":
		if _layer == "preview":
			_back()
		else:
			_preview = id
			_layer = "preview"
		return
	_session.select_skin(id)
	if state == "selected":
		_announce(_subject(id) + "   ·   Apparence classique rétablie")
	elif state == "active":
		_announce("Skin équipé   ·   " + _product_name(id))

func activate(action: String) -> void:
	if action.is_empty() or _session.modal not in ["skins", "purchase"]:
		return
	_notice = ""
	if action in ["back", "close"]:
		_back()
	elif _session.modal == "purchase":
		if action == "confirm_skin":
			var id := _session.pending_skin
			_session.confirm_skin()
			if _session.modal == "skins":
				_announce("Achat réussi   ·   " + _product_name(id) + " équipé")
		_arrange()
		return
	elif not _layout.menu_buttons("skins").has(action):
		return
	elif action in ["wallet", "wardrobe"]:
		_layer = action
	elif action.begins_with("slot_"):
		_show_slot(action.trim_prefix("slot_"))
	elif action in ["next", "previous"]:
		var ids := _layout.offers.keys()
		var step := 1 if action == "next" else -1
		_preview = ids[posmod(ids.find(_preview) + step, ids.size())]
	elif action.begins_with("preview_"):
		_preview = action.trim_prefix("preview_")
		_layer = "preview"
	elif action.begins_with("skin_"):
		_choose(action.trim_prefix("skin_"))
		_arrange()
		return
	elif action.begins_with("tab_"):
		select_tab(action.get_slice("_", 1).to_int())
		return
	else:
		_select_group(action.get_slice("_", 1).to_int())
		return
	_session.feedback.emit("ui")
	_arrange()

func key(code: int, shift: bool, focus: String) -> String:
	if code in [KEY_ESCAPE, KEY_P, KEY_S]:
		activate("back")
		return ""
	var step := -1 if code in [KEY_UP, KEY_LEFT] or (code == KEY_TAB and shift) else 1
	var arrow := code in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]
	if _dialog:
		if _session.modal == "skins" and _layer == "preview" and arrow:
			activate("previous" if step < 0 else "next")
			return ""
		if code == KEY_TAB or arrow:
			var keys := _dialog.keys()
			var ix := keys.find(focus)
			return keys[posmod(ix + step, keys.size()) if ix >= 0 else 0]
		if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			if focus in _dialog:
				activate(focus)
			elif _session.modal == "purchase":
				activate("confirm_skin")
			elif _layer == "preview":
				activate("skin_" + _preview)
			else:
				activate("back")
		return ""
	if code in [KEY_LEFT, KEY_RIGHT, KEY_TAB]:
		activate("tab_%d" % posmod(_layout.skin_tab + step, HudLayout.SKIN_TABS.size()))
	elif code in [KEY_UP, KEY_DOWN] and _groups():
		activate(_group_key(posmod(_selected() + step, _groups().size())))
	elif code == KEY_I:
		activate("wardrobe")
	elif code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		activate(focus if focus in _base else "back")
	elif code in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4]:
		var index := code - (KEY_KP_1 if code >= KEY_KP_1 else KEY_1)
		if index < _layout.offers.size():
			var id: String = _layout.offers.keys()[index]
			if shift:
				activate("preview_" + id)
			elif _status(id) == "locked":
				_session.feedback.emit("invalid")
			else:
				activate("skin_" + id)
	return ""
