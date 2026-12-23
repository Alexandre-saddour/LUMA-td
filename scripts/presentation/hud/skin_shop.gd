class_name SkinShop
extends HudCanvas
## La sélection reste locale. Seule la session valide et enregistre un achat.

signal feedback(cue: String)

var art := ShopArt.new(self)
var gallery := ShopGallery.new(art)

var _remaining := 0.0
var _modal := ""

func _ready() -> void:
	set_process(false)
	hidden.connect(art.release_towers)

func bind(session: GameSession, theme_data: GameSkin, boxes: HudLayout, city: CityView) -> void:
	gallery.session = session
	gallery.layout = boxes
	skin = theme_data
	art.city_view = city
	_arrange()

func navigation() -> Array:
	return [gallery.layer, gallery.layout.skin_tab, gallery.preview, gallery.bag_tab, gallery.bag_page]

func refresh(target: String) -> void:
	hover = target
	if not visible:
		gallery.layer = ""
		gallery.notice = ""
		set_process(false)
		show()
		_arrange()
	elif _modal != gallery.session.modal:
		_arrange()
	else:
		queue_redraw()

func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0 or not visible:
		gallery.notice = ""
		set_process(false)
		queue_redraw()

func _announce(message: String) -> void:
	gallery.layer = ""
	gallery.notice = message
	_remaining = 2.1
	set_process(true)

func select_tab(index: int) -> void:
	gallery.layout.skin_tab = posmod(index, HudLayout.SKIN_TABS.size())
	_arrange()

func _select_group(index: int) -> void:
	if gallery.layout.shows_buildings:
		gallery.layout.building_tab = posmod(index, HudLayout.CITY_TABS.size())
	elif gallery.layout.shows_pilots:
		gallery.layout.pilot_tab = posmod(index, SkinCollection.PILOTS.size())
	elif gallery.layout.shows_towers and gallery.layout.tower_tabs:
		gallery.layout.tower_tab = posmod(index, gallery.layout.tower_tabs.size())
		# Changer de famille conserve le modèle que l’on regarde.
		gallery.chosen[_group_id()] = gallery.preview.get_slice("_", 0) + "_" + gallery.layout.tower_tabs[gallery.layout.tower_tab]
	_arrange()

func _group_id() -> Vector2i:
	return Vector2i(gallery.layout.skin_tab, gallery.selected())

func _arrange() -> void:
	_modal = gallery.session.modal
	gallery.layout.arrange_skins(gallery.session.game.level, skin)
	var ids := gallery.layout.offers.keys()
	gallery.preview = gallery.chosen.get(_group_id(), "")
	if gallery.preview not in ids:
		gallery.preview = ids[0] if ids else ""
		for id in ids:
			if gallery.status(id) in ["selected", "done"]:
				gallery.preview = id
				break
	var w := clampf(art.text_width(format_money(gallery.session.wallet.balance), 29) + 108, 167, 320)
	gallery.base = {
		"close": Rect2(36, 40, 66, 66),
		"wallet": Rect2(1860 - w, 45, w, 56),
		"wardrobe": Rect2(1176, 43, 210, 60),
	}
	for i in 4:
		gallery.base["tab_%d" % i] = Rect2(1179 + 171.25 * i, 145, 171.25, 139)
	var count := gallery.groups().size()
	for i in count:
		if gallery.layout.shows_towers:
			var start := ShopGallery.FAMILY_PANEL.position + Vector2(16, 103 + i * 109)
			gallery.base[gallery.group_key(i)] = Rect2(start, Vector2(ShopGallery.FAMILY_PANEL.size.x - 32, 96))
			continue
		var step := 689.0 / count
		var h := 132 if gallery.layout.shows_pilots else 108
		var center := 376 if gallery.layout.shows_pilots else 363
		gallery.base[gallery.group_key(i)] = Rect2(1183 + i * step, center - h * .5, step - 12, h)
	var y: float = [378, 468, 402, 442][gallery.layout.skin_tab]
	var height: float = [98, 105, 122, 111][gallery.layout.skin_tab]
	if gallery.layout.shows_pilots:
		height = minf(height, (910.0 - y - 5 * (ids.size() - 1)) / ids.size())
	for i in ids.size():
		var r := Rect2(1183, y + i * (height + 5), 677, height)
		if gallery.layout.shows_towers:
			r = Rect2(1183 + i % 2 * 344, y + floori(i / 2.0) * (height + 10), 333, height)
		gallery.layout.offers[ids[i]] = r
		gallery.base["pick_" + ids[i]] = r
	if gallery.preview:
		gallery.base["preview_" + gallery.preview] = [Rect2(ShopGallery.TOWER_CENTER - 254, 248, 508, 448), Rect2(273, 171, 584, 584),
			Rect2(244, 205, 650, 560), Rect2(268, 139, 601, 601)][gallery.layout.skin_tab]
		if gallery.layout.shows_towers:
			gallery.base.previous = Rect2(ShopGallery.TOWER_CENTER - 196, 921, 72, 72)
			gallery.base.next = Rect2(ShopGallery.TOWER_CENTER + 124, 921, 72, 72)
		else:
			gallery.base.previous = Rect2(802 - (ids.size() - 3) * 22, 943, 65, 65)
			gallery.base.next = Rect2(989, 943, 65, 65)
		var worn := gallery.status(gallery.preview) in ["done", "selected"]
		gallery.base["enlarge" if worn else "compare"] = Rect2(1183, 952, 264, 81)
		gallery.base["skin_" + gallery.preview] = Rect2(1464, 952, 396, 81)
	_arrange_dialog()
	var compared := gallery.session.collection.current(gallery.preview.get_slice("_", 0)) if gallery.layer == "compare" else ""
	art.retain_portraits(gallery.preview, compared)
	var buttons := gallery.layout.menu_buttons("purchase" if _modal == "purchase" else "skins")
	buttons.clear()
	buttons.merge(gallery.dialog if gallery.dialog else gallery.base)
	queue_redraw()

func _arrange_dialog() -> void:
	gallery.dialog.clear()
	if gallery.session.modal == "purchase":
		gallery.panel = Rect2(575, 214, 770, 652)
		gallery.dialog.back = Rect2(663, 748, 207, 74)
		gallery.dialog.confirm_skin = Rect2(891, 748, 366, 74)
	elif gallery.layer in ["preview", "compare"]:
		gallery.panel = Rect2(Vector2.ZERO, ShopGallery.FORMAT)
		gallery.dialog.merge(gallery.showcase_buttons())
		return
	elif gallery.layer == "wardrobe":
		_arrange_bag()
	elif gallery.layer == "wallet":
		gallery.panel = Rect2(606, 281, 708, 518)
		gallery.dialog.back = Rect2(748, 684, 424, 72)
	if gallery.dialog:
		gallery.dialog.close = Rect2(gallery.panel.end.x - 83, gallery.panel.position.y + 28, 55, 55)

func _arrange_bag() -> void:
	gallery.panel = Rect2(158, 66, 1604, 948)
	for i in ShopGallery.BAG_TABS.size():
		gallery.dialog["bag_%d" % i] = Rect2(210 + i * 300, 186, 300, 76)
	gallery.items.clear()
	match gallery.bag_tab:
		0: gallery.items.assign(ShopGallery.SLOTS)
		1:
			for family in SkinCollection.FAMILIES:
				for tower: String in CityState.PLAYABLE_TOWERS:
					var id := tower + "_" + family
					if SkinCollection.is_classic(id) or id in gallery.session.collection.owned:
						gallery.items.append(id)
		2:
			for pilot in SkinCollection.PILOTS:
				gallery.items.append(pilot)
				for variant in SkinCollection.VARIANTS.pilote:
					var id: String = pilot + variant.trim_prefix("pilote")
					if id in gallery.session.collection.owned:
						gallery.items.append(id)
		_:
			for slot in (["serre"] if gallery.bag_tab == 3 else HudLayout.CITY_TABS):
				gallery.items.append(slot)
				for id in SkinCollection.VARIANTS[slot]:
					if id in gallery.session.collection.owned:
						gallery.items.append(id)
	for i in mini(ShopGallery.PAGE_SIZE, gallery.items.size() - gallery.bag_page * ShopGallery.PAGE_SIZE):
		var key := ("slot_" if gallery.bag_tab == 0 else "owned_") + gallery.items[gallery.bag_page * ShopGallery.PAGE_SIZE + i]
		gallery.dialog[key] = Rect2(219 + i % 3 * 500, 298 + floori(i / 3.0) * 182, 482, 160)
	if gallery.items.size() > ShopGallery.PAGE_SIZE:
		gallery.dialog.bag_previous = Rect2(817, 843, 54, 54)
		gallery.dialog.bag_next = Rect2(1049, 843, 54, 54)
	gallery.dialog.back = Rect2(755, 914, 410, 69)

func hit(point: Vector2) -> String:
	if gallery.dialog and not gallery.panel.has_point(point):
		return "back"
	var action := ""
	if gallery.dialog:
		action = gallery.layout.hit(point, gallery.session.modal, false, false)
	else:
		var margin := screen_margin()
		for id in gallery.base:
			var rect: Rect2 = gallery.base[id]
			if id == "close" or id.begins_with("collection_"):
				rect.position.x -= margin.x
			elif rect.position.x >= ShopArt.SHOP_DIVIDER:
				rect.position.x += margin.x
			if rect.grow(4).has_point(point):
				action = "back" if id == "close" else id
				break
	if action.begins_with("skin_") and gallery.status(gallery.preview) in ["done", "locked"]:
		return ""
	return action

func _back() -> void:
	if gallery.session.modal == "purchase":
		gallery.session.back()
	elif gallery.layer:
		gallery.layer = ""
	else:
		gallery.session.back()

func _jump(id: String) -> void:
	var slot := id.get_slice("_", 0)
	if slot == "pilote":
		gallery.layout.skin_tab = 1
		gallery.layout.pilot_tab = SkinCollection.PILOTS.keys().find(SkinCollection.pilot_id(id))
	elif slot == "serre":
		gallery.layout.skin_tab = 2
	elif slot in HudLayout.CITY_TABS:
		gallery.layout.skin_tab = 3
		gallery.layout.building_tab = HudLayout.CITY_TABS.find(slot)
	else:
		gallery.layout.skin_tab = 0
		gallery.layout.tower_tab = SkinCollection.FAMILIES.keys().find(id.get_slice("_", 1))
	gallery.chosen[_group_id()] = id

func _cycle(step: int) -> void:
	var ids := gallery.layout.offers.keys()
	if gallery.layer == "compare":
		var slot := gallery.preview.get_slice("_", 0)
		if gallery.layout.shows_towers:
			ids.clear()
			for family in SkinCollection.FAMILIES:
				ids.append(slot + "_" + family)
		ids.erase(gallery.session.collection.current(slot))
	if ids:
		_jump(ids[posmod(ids.find(gallery.preview) + step, ids.size())])

func _choose(id: String) -> void:
	var state := gallery.status(id)
	if state in ["done", "locked"]:
		return
	gallery.chosen[_group_id()] = id
	gallery.session.select_skin(id)
	if state == "selected":
		_announce("Apparence d’origine rétablie")
	elif state == "active":
		_announce("Skin équipé" if gallery.layout.shows_towers else "Skin équipé   ·   " + gallery.product_name(id))

func activate(action: String) -> void:
	if action.is_empty() or gallery.session.modal not in ["skins", "purchase"]:
		return
	gallery.notice = ""
	if action in ["back", "close"]:
		_back()
	elif gallery.session.modal == "purchase":
		if action == "confirm_skin":
			var id := gallery.session.pending_skin
			gallery.session.confirm_skin()
			if gallery.session.modal == "skins":
				_announce("Skin acheté et équipé" if gallery.layout.shows_towers else "Achat réussi   ·   " + gallery.product_name(id) + " équipé")
		_arrange()
		return
	elif action not in gallery.layout.menu_buttons("skins"):
		return
	elif action in ["wallet", "wardrobe"]:
		gallery.layer = action
		gallery.bag_tab = 0
		gallery.bag_page = 0
	elif action in ["bag_previous", "bag_next"]:
		gallery.bag_page = posmod(gallery.bag_page + (1 if action == "bag_next" else -1), ceili(float(gallery.items.size()) / ShopGallery.PAGE_SIZE))
	elif action.begins_with("bag_"):
		gallery.bag_tab = action.get_slice("_", 1).to_int()
		gallery.bag_page = 0
	elif action.begins_with("slot_"):
		var slot := action.trim_prefix("slot_")
		gallery.layer = ""
		_jump(gallery.session.collection.current(slot))
	elif action.begins_with("owned_"):
		gallery.layer = ""
		_jump(action.trim_prefix("owned_"))
	elif action in ["next", "previous"]:
		_cycle(1 if action == "next" else -1)
	elif action.begins_with("pick_"):
		var id := action.trim_prefix("pick_")
		if gallery.preview == id:
			gallery.layer = "preview"
		gallery.chosen[_group_id()] = id
	elif action == "enlarge" or action.begins_with("preview_"):
		gallery.layer = "preview"
	elif action == "compare":
		gallery.layer = "compare"
	elif action.begins_with("skin_"):
		_choose(gallery.preview)
		_arrange()
		return
	elif action.begins_with("tab_"):
		select_tab(action.get_slice("_", 1).to_int())
		return
	else:
		_select_group(action.get_slice("_", 1).to_int())
		return
	feedback.emit("ui")
	_arrange()

func key(code: int, shift: bool, focus: String) -> String:
	if code in [KEY_ESCAPE, KEY_P, KEY_S]:
		activate("back")
		return ""
	var step := -1 if code in [KEY_UP, KEY_LEFT] or (code == KEY_TAB and shift) else 1
	var arrow := code in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]
	if code == KEY_I and gallery.session.modal == "skins":
		gallery.layer = "" if gallery.layer == "wardrobe" else "wardrobe"
		gallery.bag_tab = 0
		gallery.bag_page = 0
		_arrange()
		return ""
	if code == KEY_C and gallery.session.modal == "skins" and gallery.layer in ["", "preview", "compare"]:
		activate("enlarge" if gallery.layer == "compare" else "compare")
		return ""
	if gallery.dialog:
		if gallery.session.modal == "skins" and gallery.layer in ["preview", "compare"] and arrow:
			activate("previous" if step < 0 else "next")
			return ""
		if code == KEY_TAB or arrow:
			var keys := gallery.dialog.keys()
			var ix := keys.find(focus)
			return keys[posmod(ix + step, keys.size()) if ix >= 0 else 0]
		if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			if focus in gallery.dialog:
				activate(focus)
			elif gallery.session.modal == "purchase":
				activate("confirm_skin")
			elif gallery.layer in ["preview", "compare"]:
				activate("skin_" + gallery.preview)
			else:
				activate("back")
		return ""
	if code in [KEY_LEFT, KEY_RIGHT, KEY_TAB]:
		activate("tab_%d" % posmod(gallery.layout.skin_tab + step, HudLayout.SKIN_TABS.size()))
	elif code in [KEY_PAGEUP, KEY_PAGEDOWN] or (code in [KEY_UP, KEY_DOWN] and (shift or not gallery.groups())):
		activate("previous" if code in [KEY_PAGEUP, KEY_UP] else "next")
	elif code in [KEY_UP, KEY_DOWN] and gallery.groups():
		activate(gallery.group_key(posmod(gallery.selected() + step, gallery.groups().size())))
	elif code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		activate(focus if focus in gallery.base else "preview_" + gallery.preview)
	elif (code >= KEY_0 and code <= KEY_9) or (code >= KEY_KP_0 and code <= KEY_KP_9):
		var index := posmod(code - (KEY_KP_1 if code >= KEY_KP_0 else KEY_1), 10)
		if index < gallery.layout.offers.size():
			var id: String = gallery.layout.offers.keys()[index]
			if shift:
				gallery.chosen[_group_id()] = id
				gallery.layer = "preview"
				_arrange()
			elif gallery.status(id) == "locked":
				feedback.emit("invalid")
			else:
				_choose(id)
				_arrange()
	return ""

func _draw() -> void:
	gallery.render()
