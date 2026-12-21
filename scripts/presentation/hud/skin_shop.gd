class_name SkinShop
extends "res://scripts/presentation/hud/shop_gallery.gd"
## La sélection reste locale. Seule la session valide et enregistre un achat.
var _remaining := 0.0
var _modal := ""

func _ready() -> void:
	set_process(false)
	hidden.connect(_release_towers)

func bind(session: GameSession, theme_data: GameSkin, boxes: HudLayout, city: CityView) -> void:
	_session = session
	_layout = boxes
	skin = theme_data
	city_view = city
	_arrange()

func navigation() -> Array:
	return [_layer, _layout.skin_tab, _preview, _bag_tab, _bag_page]

func refresh(target: String) -> void:
	hover = target
	if not visible:
		_layer = ""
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
		# Changer de famille conserve le modèle que l’on regarde.
		_chosen[_group_id()] = _preview.get_slice("_", 0) + "_" + _layout.tower_tabs[_layout.tower_tab]
	_arrange()

func _group_id() -> Vector2i:
	return Vector2i(_layout.skin_tab, _selected())

func _arrange() -> void:
	_modal = _session.modal
	_layout.arrange_skins(_session.game.level, skin)
	var ids := _layout.offers.keys()
	_preview = _chosen.get(_group_id(), "")
	if _preview not in ids:
		_preview = ids[0] if ids else ""
		for id in ids:
			if _status(id) in ["selected", "done"]:
				_preview = id
				break
	var w := clampf(_text_width(_money(_session.wallet.balance), 29) + 108, 167, 320)
	_base = {
		"close": Rect2(36, 40, 66, 66),
		"wallet": Rect2(1860 - w, 45, w, 56),
		"wardrobe": Rect2(1176, 43, 210, 60),
	}
	for i in 4:
		_base["tab_%d" % i] = Rect2(1179 + 171.25 * i, 145, 171.25, 139)
	var count := _groups().size()
	for i in count:
		if _layout.shows_towers:
			var start := FAMILY_PANEL.position + Vector2(16, 103 + i * 109)
			_base[_group_key(i)] = Rect2(start, Vector2(FAMILY_PANEL.size.x - 32, 96))
			continue
		var step := 689.0 / count
		var h := 132 if _layout.shows_pilots else 108
		var center := 376 if _layout.shows_pilots else 363
		_base[_group_key(i)] = Rect2(1183 + i * step, center - h * .5, step - 12, h)
	var y: float = [378, 468, 402, 442][_layout.skin_tab]
	var height: float = [98, 105, 122, 111][_layout.skin_tab]
	if _layout.shows_pilots:
		height = minf(height, (910.0 - y - 5 * (ids.size() - 1)) / ids.size())
	for i in ids.size():
		var r := Rect2(1183, y + i * (height + 5), 677, height)
		if _layout.shows_towers:
			r = Rect2(1183 + i % 2 * 344, y + floori(i / 2.0) * (height + 10), 333, height)
		_layout.offers[ids[i]] = r
		_base["pick_" + ids[i]] = r
	if _preview:
		_base["preview_" + _preview] = [Rect2(TOWER_CENTER - 254, 248, 508, 448), Rect2(273, 171, 584, 584),
			Rect2(244, 205, 650, 560), Rect2(268, 139, 601, 601)][_layout.skin_tab]
		if _layout.shows_towers:
			_base.previous = Rect2(TOWER_CENTER - 196, 921, 72, 72)
			_base.next = Rect2(TOWER_CENTER + 124, 921, 72, 72)
		else:
			_base.previous = Rect2(802 - (ids.size() - 3) * 22, 943, 65, 65)
			_base.next = Rect2(989, 943, 65, 65)
		var worn := _status(_preview) in ["done", "selected"]
		_base["enlarge" if worn else "compare"] = Rect2(1183, 952, 264, 81)
		_base["skin_" + _preview] = Rect2(1464, 952, 396, 81)
	_arrange_dialog()
	var compared := _session.collection.current(_preview.get_slice("_", 0)) if _layer == "compare" else ""
	for id in _tower_pictures.keys():
		if id != _preview and id != compared:
			_tower_pictures.erase(id)
	var buttons := _layout.menu_buttons("purchase" if _modal == "purchase" else "skins")
	buttons.clear()
	buttons.merge(_dialog if _dialog else _base)
	queue_redraw()

func _arrange_dialog() -> void:
	_dialog.clear()
	if _session.modal == "purchase":
		_panel = Rect2(575, 214, 770, 652)
		_dialog.back = Rect2(663, 748, 207, 74)
		_dialog.confirm_skin = Rect2(891, 748, 366, 74)
	elif _layer in ["preview", "compare"]:
		_panel = Rect2(Vector2.ZERO, FORMAT)
		_dialog.merge(_showcase_buttons())
		return
	elif _layer == "wardrobe":
		_arrange_bag()
	elif _layer == "wallet":
		_panel = Rect2(606, 281, 708, 518)
		_dialog.back = Rect2(748, 684, 424, 72)
	if _dialog:
		_dialog.close = Rect2(_panel.end.x - 83, _panel.position.y + 28, 55, 55)

func _arrange_bag() -> void:
	_panel = Rect2(158, 66, 1604, 948)
	for i in BAG_TABS.size():
		_dialog["bag_%d" % i] = Rect2(210 + i * 300, 186, 300, 76)
	_items.clear()
	match _bag_tab:
		0: _items.assign(SLOTS)
		1:
			for family in SkinCollection.FAMILIES:
				for tower: String in CityState.PLAYABLE_TOWERS:
					var id := tower + "_" + family
					if SkinCollection.is_classic(id) or id in _session.collection.owned:
						_items.append(id)
		2:
			for pilot in SkinCollection.PILOTS:
				_items.append(pilot)
				for variant in SkinCollection.VARIANTS.pilote:
					var id: String = pilot + variant.trim_prefix("pilote")
					if id in _session.collection.owned:
						_items.append(id)
		_:
			for slot in (["serre"] if _bag_tab == 3 else HudLayout.CITY_TABS):
				_items.append(slot)
				for id in SkinCollection.VARIANTS[slot]:
					if id in _session.collection.owned:
						_items.append(id)
	for i in mini(PAGE_SIZE, _items.size() - _bag_page * PAGE_SIZE):
		var key := ("slot_" if _bag_tab == 0 else "owned_") + _items[_bag_page * PAGE_SIZE + i]
		_dialog[key] = Rect2(219 + i % 3 * 500, 298 + floori(i / 3.0) * 182, 482, 160)
	if _items.size() > PAGE_SIZE:
		_dialog.bag_previous = Rect2(817, 843, 54, 54)
		_dialog.bag_next = Rect2(1049, 843, 54, 54)
	_dialog.back = Rect2(755, 914, 410, 69)

func hit(point: Vector2) -> String:
	if _dialog and not _panel.has_point(point):
		return "back"
	var action := ""
	if _dialog:
		action = _layout.hit(point, _session.modal, false, false)
	else:
		var margin := _screen_margin()
		for id in _base:
			var rect: Rect2 = _base[id]
			if id == "close" or id.begins_with("collection_"):
				rect.position.x -= margin.x
			elif rect.position.x >= SHOP_DIVIDER:
				rect.position.x += margin.x
			if rect.grow(4).has_point(point):
				action = "back" if id == "close" else id
				break
	if action.begins_with("skin_") and _status(_preview) in ["done", "locked"]:
		return ""
	return action

func _back() -> void:
	if _session.modal == "purchase":
		_session.back()
	elif _layer:
		_layer = ""
	else:
		_session.back()

func _jump(id: String) -> void:
	var slot := id.get_slice("_", 0)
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
		_layout.tower_tab = SkinCollection.FAMILIES.keys().find(id.get_slice("_", 1))
	_chosen[_group_id()] = id

func _cycle(step: int) -> void:
	var ids := _layout.offers.keys()
	if _layer == "compare":
		var slot := _preview.get_slice("_", 0)
		if _layout.shows_towers:
			ids.clear()
			for family in SkinCollection.FAMILIES:
				ids.append(slot + "_" + family)
		ids.erase(_session.collection.current(slot))
	if ids:
		_jump(ids[posmod(ids.find(_preview) + step, ids.size())])

func _choose(id: String) -> void:
	var state := _status(id)
	if state in ["done", "locked"]:
		return
	_chosen[_group_id()] = id
	_session.select_skin(id)
	if state == "selected":
		_announce("Apparence d’origine rétablie")
	elif state == "active":
		_announce("Skin équipé" if _layout.shows_towers else "Skin équipé   ·   " + _product_name(id))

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
				_announce("Skin acheté et équipé" if _layout.shows_towers else "Achat réussi   ·   " + _product_name(id) + " équipé")
		_arrange()
		return
	elif action not in _layout.menu_buttons("skins"):
		return
	elif action in ["wallet", "wardrobe"]:
		_layer = action
		_bag_tab = 0
		_bag_page = 0
	elif action in ["bag_previous", "bag_next"]:
		_bag_page = posmod(_bag_page + (1 if action == "bag_next" else -1), ceili(float(_items.size()) / PAGE_SIZE))
	elif action.begins_with("bag_"):
		_bag_tab = action.get_slice("_", 1).to_int()
		_bag_page = 0
	elif action.begins_with("slot_"):
		var slot := action.trim_prefix("slot_")
		_layer = ""
		_jump(_session.collection.current(slot))
	elif action.begins_with("owned_"):
		_layer = ""
		_jump(action.trim_prefix("owned_"))
	elif action in ["next", "previous"]:
		_cycle(1 if action == "next" else -1)
	elif action.begins_with("pick_"):
		var id := action.trim_prefix("pick_")
		if _preview == id:
			_layer = "preview"
		_chosen[_group_id()] = id
	elif action == "enlarge" or action.begins_with("preview_"):
		_layer = "preview"
	elif action == "compare":
		_layer = "compare"
	elif action.begins_with("skin_"):
		_choose(_preview)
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
	if code == KEY_I and _session.modal == "skins":
		_layer = "" if _layer == "wardrobe" else "wardrobe"
		_bag_tab = 0
		_bag_page = 0
		_arrange()
		return ""
	if code == KEY_C and _session.modal == "skins" and _layer in ["", "preview", "compare"]:
		activate("enlarge" if _layer == "compare" else "compare")
		return ""
	if _dialog:
		if _session.modal == "skins" and _layer in ["preview", "compare"] and arrow:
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
			elif _layer in ["preview", "compare"]:
				activate("skin_" + _preview)
			else:
				activate("back")
		return ""
	if code in [KEY_LEFT, KEY_RIGHT, KEY_TAB]:
		activate("tab_%d" % posmod(_layout.skin_tab + step, HudLayout.SKIN_TABS.size()))
	elif code in [KEY_PAGEUP, KEY_PAGEDOWN] or (code in [KEY_UP, KEY_DOWN] and (shift or not _groups())):
		activate("previous" if code in [KEY_PAGEUP, KEY_UP] else "next")
	elif code in [KEY_UP, KEY_DOWN] and _groups():
		activate(_group_key(posmod(_selected() + step, _groups().size())))
	elif code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		activate(focus if focus in _base else "preview_" + _preview)
	elif (code >= KEY_0 and code <= KEY_9) or (code >= KEY_KP_0 and code <= KEY_KP_9):
		var index := posmod(code - (KEY_KP_1 if code >= KEY_KP_0 else KEY_1), 10)
		if index < _layout.offers.size():
			var id: String = _layout.offers.keys()[index]
			if shift:
				_chosen[_group_id()] = id
				_layer = "preview"
				_arrange()
			elif _status(id) == "locked":
				_session.feedback.emit("invalid")
			else:
				_choose(id)
				_arrange()
	return ""
