class_name SkinShop
extends HudCanvas
## La sélection reste locale. Seule la session valide et enregistre un achat.

signal feedback(cue: String)

var art := ShopArt.new(self)
var gallery := ShopGallery.new(art)
var scenery_clock := 0.0
var transitioning_out := false

var _remaining := 0.0
var _modal := ""
var _transition_state: NueesScenery.State
var _item_anim := 1.0
var _list_anim := 1.0
var _last_group_sig := ""
var _last_preview := ""
@onready var _scenery := HudCanvas.new()
@onready var _moving_art := ShopArt.new(_scenery, art)

func _ready() -> void:
	_scenery.name = "Nuages"
	_scenery.show_behind_parent = true
	_scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scenery.draw.connect(gallery.draw_scenery.bind(_moving_art))
	add_child(_scenery)
	set_process(false)
	hidden.connect(_on_hidden, CONNECT_DEFERRED)

func _on_hidden() -> void:
	if not visible:
		art.release_towers()
		art.pilots.clear()

func bind(session: GameSession, theme_data: GameSkin, boxes: HudLayout, city: CityView) -> void:
	gallery.session = session
	gallery.layout = boxes
	skin = theme_data
	_scenery.skin = theme_data
	_moving_art.city_view = city
	art.city_view = city
	_arrange()

func navigation() -> Array:
	return [gallery.layer, gallery.layout.skin_tab, gallery.preview, gallery.bag_tab, gallery.bag_page]

func set_transition(state: NueesScenery.State, exiting: bool) -> void:
	_transition_state = state
	transitioning_out = state != null and exiting
	gallery.transition_state = state
	gallery.clock = scenery_clock
	_scenery.queue_redraw()
	if state != null:
		if not visible:
			show()
		set_process(false)
		queue_redraw()
	else:
		if gallery.session and gallery.session.modal in ["skins", "purchase"]:
			set_process(true)
			queue_redraw()
		else:
			set_process(false)
			hide()

func refresh(target: String) -> void:
	hover = target
	if not visible:
		gallery.layer = ""
		gallery.notice = ""
		_remaining = 0.0
		_item_anim = 1.0
		_list_anim = 1.0
		gallery.item_anim = 1.0
		gallery.list_anim = 1.0
		_last_group_sig = ""
		_last_preview = ""
		show()
		_arrange()
		set_process(_transition_state == null)
	elif _modal != gallery.session.modal:
		_arrange()
	else:
		queue_redraw()

func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	var step := minf(delta, 0.05)
	if _transition_state == null:
		# Laisser le voyage depuis la ville terminer ses premiers transferts.
		art.pilots.advance(get_tree())
		scenery_clock += step
		gallery.clock = scenery_clock
	if _remaining > 0.0:
		_remaining -= delta
		if _remaining <= 0.0:
			gallery.notice = ""
			queue_redraw()
	if _item_anim < 1.0:
		_item_anim = minf(1.0, _item_anim + step / 0.45)
		gallery.item_anim = _item_anim
	if _list_anim < 1.0:
		_list_anim = minf(1.0, _list_anim + step / 0.65)
		gallery.list_anim = _list_anim
		queue_redraw()
	_scenery.queue_redraw()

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
		gallery.layout.building_tab = posmod(index, gallery.city_tabs().size())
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
	gallery.layout.building_tab = mini(gallery.layout.building_tab, gallery.city_tabs().size() - 1)
	gallery.layout.arrange_skins(gallery.session.game.level, skin)
	var ids := gallery.layout.offers.keys()
	gallery.preview = gallery.chosen.get(_group_id(), "")
	if gallery.preview not in ids:
		gallery.preview = ids[0] if ids else ""
		for id in ids:
			if gallery.status(id) in ["selected", "done"]:
				gallery.preview = id
				break
	var group_sig := "%d:%d" % [gallery.layout.skin_tab, gallery.selected()]
	if visible and _transition_state == null:
		if not _last_group_sig.is_empty() and group_sig != _last_group_sig:
			_list_anim = 0.0
			gallery.list_anim = 0.0
		if not _last_preview.is_empty() and gallery.preview != _last_preview:
			_item_anim = 0.0
			gallery.item_anim = 0.0
	_last_group_sig = group_sig
	_last_preview = gallery.preview
	var w := clampf(art.text_width(format_money(gallery.session.wallet.balance), 29) + 108, 167, 320)
	gallery.base = {
		"close": Rect2(36, 40, 66, 66),
		"wallet": Rect2(1860 - w, 45, w, 56),
		"wardrobe": Rect2(1176, 43, 210, 60),
	}
	var tab_w := 685.0 / HudLayout.SKIN_TABS.size()
	for i in HudLayout.SKIN_TABS.size():
		gallery.base["tab_%d" % i] = Rect2(1179 + tab_w * i, 134, tab_w, 132)
	var count := gallery.groups().size()
	for i in count:
		if gallery.layout.shows_towers or gallery.layout.shows_buildings:
			gallery.base[gallery.group_key(i)] = Rect2(36, 184 + i * 102, 384, 94)
		elif gallery.layout.shows_pilots:
			gallery.base[gallery.group_key(i)] = Rect2(36, 208 + i * 112, 360, 102)
	for i in ids.size():
		var r := Rect2(1182 + (i % 2) * 345, 352 + floori(i / 2.0) * 110, 333, 98)
		gallery.layout.offers[ids[i]] = r
		gallery.base["pick_" + ids[i]] = r
	if gallery.preview:
		gallery.base["preview_" + gallery.preview] = [
			Rect2(530, 196, 510, 480),
			Rect2(585, 232, 400, 400),
			Rect2(545, 226, 480, 470) if gallery.preview.get_slice("_", 0) == "serre" else Rect2(550, 211, 470, 475),
		][gallery.layout.skin_tab]
		var dots_w := maxi(0, ids.size() - 1) * 22.0 + 33.0
		var btn_offset := dots_w * 0.5 + 35.0
		gallery.base.previous = Rect2(ShopGallery.SHOWCASE_CENTER - btn_offset - 62.0, 923, 62, 62)
		gallery.base.next = Rect2(ShopGallery.SHOWCASE_CENTER + btn_offset, 923, 62, 62)
		var worn := gallery.status(gallery.preview) in ["done", "selected"]
		gallery.base["enlarge" if worn else "compare"] = Rect2(1182, 950, 264, 82)
		gallery.base["skin_" + gallery.preview] = Rect2(1464, 950, 396, 82)
	_arrange_dialog()
	var compared := gallery.session.collection.current(gallery.preview.get_slice("_", 0)) if gallery.layer == "compare" else ""
	art.retain_portraits(gallery.preview, compared)
	if visible and _modal in ["skins", "purchase"]:
		var equipped := gallery.session.collection.current("pilote")
		var next: String = gallery.chosen.get(Vector2i(1, gallery.layout.pilot_tab), "")
		if gallery.layout.shows_pilots and ids:
			next = ids[(ids.find(gallery.preview) + 1) % ids.size()]
		art.pilots.choose(gallery.preview, compared, equipped, next)
	var buttons := gallery.layout.menu_buttons("purchase" if _modal == "purchase" else "skins")
	buttons.clear()
	buttons.merge(gallery.dialog if gallery.dialog else gallery.base)
	_scenery.queue_redraw()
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
	var bag_tab_w := 1500.0 / ShopGallery.BAG_TABS.size()
	for i in ShopGallery.BAG_TABS.size():
		gallery.dialog["bag_%d" % i] = Rect2(210 + i * bag_tab_w, 186, bag_tab_w, 76)
	gallery.items.clear()
	match gallery.bag_tab:
		0: gallery.items.assign(CityState.PLAYABLE_TOWERS + ["pilote"] + gallery.city_tabs())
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
			for slot in gallery.city_tabs():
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
			if id == "close" or id.begins_with("collection_") or id.begins_with("pilot_") or id.begins_with("building_"):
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
	elif slot in gallery.city_tabs():
		gallery.layout.skin_tab = 2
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
		if state == "locked":
			feedback.emit("invalid")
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
	var cue := "shop_select"
	if action in ["back", "close"]:
		_back()
		cue = "back"
	elif gallery.session.modal == "purchase":
		if action == "confirm_skin":
			var id := gallery.session.pending_skin
			gallery.session.confirm_skin()
			if gallery.session.modal == "skins":
				var reward: Variant = Research.CONSTELLATIONS.find_key(gallery.session.collection.tower_count())
				if gallery.layout.shows_towers and reward:
					_announce("Skin équipé   ·   " + Research.MODULES[reward].name + " découvert à l’Atelier")
				else:
					_announce("Skin acheté et équipé" if gallery.layout.shows_towers else "Achat réussi   ·   " + gallery.product_name(id) + " équipé")
		_arrange()
		return
	elif action not in gallery.layout.menu_buttons("skins"):
		return
	elif action in ["wallet", "wardrobe"]:
		cue = "shop_wallet" if action == "wallet" else "shop_bag"
		gallery.layer = action
		gallery.bag_tab = 0
		gallery.bag_page = 0
	elif action in ["bag_previous", "bag_next"]:
		cue = "page"
		gallery.bag_page = posmod(gallery.bag_page + (1 if action == "bag_next" else -1), ceili(float(gallery.items.size()) / ShopGallery.PAGE_SIZE))
	elif action.begins_with("bag_"):
		cue = "shop_tab"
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
			cue = "shop_preview"
		gallery.chosen[_group_id()] = id
	elif action == "enlarge" or action.begins_with("preview_"):
		gallery.layer = "preview"
		cue = "shop_preview"
	elif action == "compare":
		gallery.layer = "compare"
		cue = "shop_preview"
	elif action.begins_with("skin_"):
		_choose(gallery.preview)
		_arrange()
		return
	elif action.begins_with("tab_"):
		select_tab(action.get_slice("_", 1).to_int())
		feedback.emit("shop_tab")
		return
	else:
		_select_group(action.get_slice("_", 1).to_int())
		feedback.emit("shop_tab")
		return
	feedback.emit(cue)
	_arrange()

func key(code: int, shift: bool, focus: String) -> String:
	if code in [KEY_ESCAPE, KEY_P, KEY_S]:
		activate("back")
		return ""
	var step := -1 if code in [KEY_UP, KEY_LEFT] or (code == KEY_TAB and shift) else 1
	var arrow := code in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]
	if code == KEY_I and gallery.session.modal == "skins":
		gallery.layer = "" if gallery.layer == "wardrobe" else "wardrobe"
		feedback.emit("shop_bag" if gallery.layer else "back")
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
				feedback.emit("shop_preview")
				_arrange()
			elif gallery.status(id) == "locked":
				feedback.emit("invalid")
			else:
				_choose(id)
				_arrange()
	return ""

func _draw() -> void:
	gallery.render()
