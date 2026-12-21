extends "res://scripts/presentation/hud/shop_art.gd"
## Catalogue, aperçus et récapitulatif des apparences équipées.

const FORMAT := Vector2(1920, 1080)
const FAMILY_PANEL := Rect2(54, 145, 436, 880)
const FAMILY_NAME_SIZE := 24
const FAMILY_NAME_INSET := 100
const FAMILY_END_INSET := 17
const TOWER_CENTER := (FAMILY_PANEL.end.x + SHOP_DIVIDER) * .5
static var SLOTS := CityState.PLAYABLE_TOWERS + ["pilote", "serre"] + HudLayout.CITY_TABS
const TABS := ["Tours", "Pilotes", "Serre", "Ville"]

var _session: GameSession
var _layout: HudLayout
var _base: Dictionary
var _dialog := {}
var _panel: Rect2
var _layer := ""
var _preview := ""
var _chosen := {}
var _bag_tab := 0
var _bag_page := 0
var _items: Array[String] = []
const BAG_TABS := ["Équipés"] + TABS
const PAGE_SIZE := 9
const NOTES := {
	"pilote": "Équiper une tenue sélectionne aussi ce pilote.",
	"serre": "Ta serre apparaît sur toutes les cartes.",
	"ville": "Ce skin apparaît après la réparation du bâtiment."
}
var _notice := ""

func _groups() -> Array:
	if _layout.shows_buildings:
		return HudLayout.CITY_TABS
	if _layout.shows_pilots:
		return SkinCollection.PILOTS.keys()
	return _layout.tower_tabs if _layout.shows_towers else []

func _group_key(i: int) -> String:
	return ["collection_", "pilot_", "", "building_"][_layout.skin_tab] + str(i)

func _selected() -> int:
	return [_layout.tower_tab, _layout.pilot_tab, 0, _layout.building_tab][_layout.skin_tab]

func _status(id: String) -> String:
	var slot := id.get_slice("_", 0)
	if _session.collection.current(slot) == id:
		return "done" if slot in SkinCollection.VARIANTS or SkinCollection.is_classic(id) else "selected"
	if SkinCollection.is_classic(id) or id in _session.collection.owned:
		return "active"
	return "buy" if _session.collection.can_buy(id, _session.wallet) else "locked"

func _subject(id: String) -> String:
	var slot := id.get_slice("_", 0)
	match slot:
		"pilote": return SkinCollection.PILOTS[SkinCollection.pilot_id(id)]
		"serre": return "Serre"
		_ when slot in CityState.STRATEGIC: return _session.city.sites[CityState.STRATEGIC[slot]].name
	var tower := _session.game.level.tower(slot)
	return tower.display_name if tower else slot.capitalize()

func _name(id: String) -> String:
	if id.get_slice("_", 0) in SkinCollection.TOWER_PRICES:
		return SkinCollection.FAMILIES[id.get_slice("_", 1)]
	if SkinCollection.is_classic(id):
		return "Classique"
	if id in SkinCollection.CITY_REWARDS:
		return "Émerveillement"
	if id.ends_with("_printemps_eternel"):
		return "Printemps éternel"
	if id.begins_with("serre_") or id.get_slice("_", 0) in HudLayout.CITY_TABS:
		return CityView.COLLECTIONS[id.get_slice("_", 1)]
	return id.rsplit("_", true, 1)[1].capitalize()

func _product_name(id: String) -> String:
	return _subject(id) + " · " + _name(id)

func _price(id: String) -> int:
	return _session.wallet.price(SkinCollection.PRICES[id])

func _missing(id: String) -> String:
	var gap := _price(id) - _session.wallet.balance
	return "Il manque %s pièce%s" % [_money(gap), "" if gap == 1 else "s"]

func _heading() -> String:
	if _layout.shows_towers:
		return _name(_preview)
	return ("Pilote · " if _layout.shows_pilots else "") + _subject(_preview)

func _header() -> void:
	var margin := _screen_margin()
	_move_draw(Vector2(-margin.x, 0))
	_circle(_base.close, "back", "back")
	_move_draw(Vector2(margin.x, 0))
	if hover == "wardrobe":
		_rounded(_base.wardrobe, 18, HOVER)
	_mark("hanger", Vector2(1205, 73), 36, CYAN)
	_label("Mes skins", 1239, 73, 26, PAPER, true)
	var wallet: Rect2 = _base.wallet
	_rounded(wallet, 29, HOVER if hover == "wallet" else Color("071b40"))
	_coin(Vector2(wallet.position.x + 30, 73), 39)
	_label(_money(_session.wallet.balance), wallet.get_center().x + 4, 73, 29, GOLD, false, wallet.size.x - 100)
	var plus := Vector2(wallet.end.x - 25, wallet.get_center().y)
	draw_circle(plus, 15, Color("234675"), true, -1, true)
	_mark("plus", plus, 21, GOLD)
	draw_rect(Rect2(1179, 282, 685, 2), LINE)
	for i in 4:
		var action := "tab_%d" % i
		var r: Rect2 = _base[action]
		var x := r.get_center().x
		var active := i == _layout.skin_tab
		_mark("tab%d" % i, Vector2(x, 179), 56)
		_label(TABS[i], x, 234, 27, CYAN if active or action == hover else SOFT)
		if active or action == hover:
			_rounded(Rect2(x - 68, 280, 136, 5), 2, CYAN if active else SOFT)

func _family_progress(family: String) -> void:
	_label("Skins de la famille", 1183, 331, 31, PAPER, true)
	if family == SkinCollection.DEFAULT_FAMILY:
		_text("Tous inclus", 1858, 331, 23, MINT, 220, HORIZONTAL_ALIGNMENT_RIGHT)
		return
	var count := 0
	for id in _layout.offers:
		if id in _session.collection.owned:
			count += 1
	var total := _layout.offers.size()
	_text("%d / %d" % [count, total], 1858, 331, 23, PAPER, 96, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in total:
		_rounded(Rect2(1760 - (total - i) * 17, 326, 13, 10), 4, FAMILY_INK[family] if i < count else LINE)

func _families() -> void:
	var family := _layout.tower_tabs[_selected()]
	var model := _preview.get_slice("_", 0)
	var worn := _session.collection.current(model)
	_family_progress(family)
	_move_draw(Vector2(-_screen_margin().x, 0))
	_frame(FAMILY_PANEL, 34, Color("0b2148e8"), Color("769dd65c"))
	_label("Familles", 96, 193, 31, PAPER, true)
	draw_rect(Rect2(96, 226, 352, 2), LINE)
	for i in _layout.tower_tabs.size():
		var group := _layout.tower_tabs[i]
		var key := _group_key(i)
		var r: Rect2 = _base[key]
		var y := r.get_center().y
		var active := group == family
		var accent: Color = FAMILY_INK[group]
		if active:
			_frame(r, 22, Color("174475"), accent)
		elif key == hover:
			_rounded(r, 22, HOVER)
		if not model.is_empty():
			var id := model + "_" + group
			_picture(id, Rect2(r.position.x + 10, y - 38, 76, 76), 0)
			if id == worn:
				_tick(Vector2(r.position.x + 76, y + 24), 24)
		var width := r.size.x - FAMILY_NAME_INSET - FAMILY_END_INSET
		_label(SkinCollection.FAMILIES[group], r.position.x + FAMILY_NAME_INSET, y,
				FAMILY_NAME_SIZE, accent if active else PAPER, true, width)

func _subtabs() -> void:
	if _layout.shows_towers:
		_families()
		return
	var groups := _groups()
	if not groups:
		_label("Apparences", 1183, 342, 32, PAPER, true)
		_label("%d skins" % _layout.offers.size(), 1818, 342, 22, SOFT)
	for i in groups.size():
		var key := _group_key(i)
		var r: Rect2 = _base[key]
		var c := r.get_center()
		var active := i == _selected()
		var group: String = groups[i]
		var ink := CYAN if active else SOFT
		if active or key == hover:
			_rounded(r, 18, Color("194979") if active else HOVER)
		if _layout.shows_pilots:
			_picture(_session.collection.pilot_outfit(group), Rect2(c.x - 36, c.y - 55, 72, 72), 36)
			if group == SkinCollection.pilot_id(_session.collection.current("pilote")):
				_tick(c + Vector2(25, 9), 23)
			_label(SkinCollection.PILOTS[group], c.x, c.y + 40, 23, ink)
		elif _layout.shows_buildings:
			_picture(group, Rect2(c.x - 29, c.y - 52, 58, 53), 0)
			_label(["Centre", "Usine", "Laboratoire", "Atelier"][i], c.x, c.y + 27, 21, ink, false, r.size.x - 7)

func _hero() -> void:
	var ids := _layout.offers.keys()
	var index := ids.find(_preview)
	var r: Rect2 = _base["preview_" + _preview]
	if _layout.shows_pilots:
		var radius := 292
		_rounded(r.grow(21), radius + 21, Color("ffffff77"), 2, false)
		var orbit := _contour(r.grow(46), radius + 46)
		orbit.append(orbit[0])
		for i in orbit.size() - 1:
			draw_dashed_line(orbit[i], orbit[i + 1], Color("ffffff60"), 2, 6, true, true)
		_rounded(r, radius, PAPER)
		_picture(_preview, r.grow(-8), radius - 8)
		_mark("dot", r.position + Vector2(61, 99), 53)
		_mark("dot", r.end - Vector2(73, 93), 68, GOLD)
	else:
		_picture(_preview, r, 0)
	if _layout.shows_towers:
		var accent: Color = FAMILY_INK[_layout.tower_tabs[_selected()]]
		_label(_heading().to_upper(), TOWER_CENTER, 764, 23, accent, false, 530)
		_label(_subject(_preview), TOWER_CENTER, 832, 66, PAPER, false, 542)
	else:
		_move_draw(Vector2(-_screen_margin().x, 0))
		_mark("dot", Vector2(86, 865), 27, GOLD)
		_label(_heading().to_upper(), 111, 865, 23, GOLD, true, 655)
		_label(_name(_preview), 73, 929, 81, PAPER, true, 650)
		_label(NOTES[HudLayout.SKIN_TABS[_layout.skin_tab]], 73, 1005, 25, Color("d9ecff"), true, 681)
		_move_draw(Vector2.ZERO)
	_circle(_base.previous, "previous", "left")
	_circle(_base.next, "next", "right")
	var gap := 9 if _layout.shows_towers else 12
	var x: float = (_base.previous.end.x + _base.next.position.x - (ids.size() * (10 + gap) + 16 - gap)) * .5
	for i in ids.size():
		var w := 26 if i == index else 10
		_rounded(Rect2(x, _base.previous.get_center().y - 5, w, 10), 5, PAPER if i == index else Color("d9e8ff68"))
		x += w + gap

func _cost(amount: int, center: Vector2, px := 28) -> void:
	var value := _money(amount)
	var half := _text_width(value, px) * .5
	_coin(center - Vector2(half + 5, 0), px * 1.16)
	_label(value, center.x + px * .58 + 5, center.y, px, GOLD)

func _state(id: String, c: Vector2) -> void:
	match _status(id):
		"done", "selected":
			_tick(c - Vector2(53, 0))
			_label("Équipé", c.x + 17, c.y, 23, MINT)
		"active":
			_label("Inclus" if SkinCollection.is_classic(id) else "Possédé", c.x, c.y, 23, SOFT)
		_:
			if id in SkinCollection.CITY_REWARDS:
				_label("100 bonheur", c.x, c.y, 23, GOLD)
			else:
				_cost(_price(id), c)

func _card(id: String) -> void:
	var r: Rect2 = _layout.offers[id]
	var y := r.get_center().y
	if _layout.shows_towers:
		var x := r.position.x
		var active := id == _preview
		var fill := Color("114979") if active else (HOVER if hover == "pick_" + id else Color("0d2850"))
		_frame(r, 17, fill, CYAN if active else (SOFT if hover == "pick_" + id else LINE))
		_picture(id, Rect2(x + 10, y - 37, 74, 74), 0)
		_label(_subject(id), x + 98, y - 16, 25, PAPER, true, 222)
		match _status(id):
			"done", "selected":
				_tick(Vector2(x + 110, y + 18), 22)
				_label("Équipé", x + 130, y + 18, 21, MINT, true)
			"active":
				_label("Inclus" if SkinCollection.is_classic(id) else "Possédé", x + 98, y + 18, 21, SOFT, true)
			_:
				_coin(Vector2(x + 110, y + 18), 25)
				_label(_price(id), x + 132, y + 18, 22, GOLD, true)
		return
	if id == _preview:
		_frame(r.grow(-1), 21, Color("114979"), Color("5debff"))
	elif hover == "pick_" + id:
		_rounded(r, 21, HOVER)
	var size := minf(110, r.size.y - 14)
	_picture(id, Rect2(1259 - size * .5, y - size * .5, size, size), 56 if _layout.shows_pilots else 17)
	_label(_name(id), 1344, y, 31, PAPER, true, 340)
	_state(id, Vector2(1770, y))

func _actions(areas: Dictionary) -> void:
	if "compare" in areas:
		_button(areas.compare, "compare", "Comparer", "compare")
	if "enlarge" in areas:
		_button(areas.enlarge, "enlarge", "Agrandir", "zoom")
	var key := "skin_" + _preview
	var r: Rect2 = areas[key]
	var c := r.get_center()
	var state := _status(_preview)
	match state:
		"done":
			_rounded(r, 20, Color("10445a"))
			_mark("check", c - Vector2(60, 0), 31, MINT)
			_label("Équipé", c.x + 20, c.y, 28, MINT)
		"selected": _button(r, key, "Retirer le skin", "undo")
		"active": _button(r, key, "Équiper", "shirt", true)
		_:
			if _preview in SkinCollection.CITY_REWARDS:
				_rounded(r, 20, Color("233f67"))
				_label("Ville entièrement reconstruite", c.x, c.y, 26, SOFT, false, r.size.x - 24)
				_text("Bonheur : %d / %d" % [_session.city.happiness.total, SkinCollection.CITY_REWARD_HAPPINESS],
					r.end.x - 3, r.position.y - 26, 22, GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)
				return
			var poor := state == "locked"
			_rounded(r, 20, Color("233f67") if poor else (Color("94f5ff") if hover == key else Color("5be9f9")))
			var ink := SOFT if poor else NAVY
			_label("Acheter", c.x - 54, c.y, 28, ink)
			_coin(c + Vector2(29, 0), 35)
			_label(_price(_preview), c.x + 86, c.y, 28, ink)
			if poor:
				_text(_missing(_preview), r.end.x - 3, r.position.y - 26, 22, GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)

func _look_rect(x: float, duo: bool) -> Rect2:
	var size := Vector2(740, 647) if duo else Vector2(858, 758)
	if _layout.shows_pilots:
		size = Vector2.ONE * (583 if duo else 650)
	elif _layout.shows_towers:
		size = Vector2(622, 600) if duo else Vector2(726, 698)
	var center := Vector2(x, 497 if duo else 466)
	return Rect2(center - size * .5, size)

func subject_rect(layer: String) -> Rect2:
	if layer == "compare":
		return _look_rect(1396, true)
	if layer == "preview":
		return _look_rect(960, false)
	var box: Rect2 = _base["preview_" + _preview]
	return box.grow(-8) if _layout.shows_pilots else box

func _look(id: String, x: float, duo: bool) -> void:
	var name := _product_name(id) if _layout.shows_pilots or _layout.shows_towers else _name(id)
	_picture(id, _look_rect(x, duo), 27)
	_label(name, x, 859, 32, PAPER, false, 710)

func _showcase_buttons() -> Dictionary:
	var areas := {
		"previous": Rect2(46, 462, 68, 68), "next": Rect2(1806, 462, 68, 68),
	}
	if _status(_preview) not in ["done", "selected"]:
		areas["enlarge" if _layer == "compare" else "compare"] = Rect2(780, 951, 260, 78)
	areas["skin_" + _preview] = Rect2(1065, 951, 361, 78)
	areas.close = Rect2(FORMAT.x - 83, 28, 55, 55)
	return areas

func _showcase() -> void:
	var duo := _layer == "compare"
	var title := "Comparaison" if duo else _heading()
	var half := _text_width(title, 36) * .5
	_mark("dot", Vector2(928 - half, 57), 26, GOLD)
	_mark("dot", Vector2(992 + half, 57), 26, GOLD)
	_label(title, 960, 57, 36)
	var slot := _preview.get_slice("_", 0)
	if duo:
		draw_line(Vector2(960, 204), Vector2(960, 788), Color("bbe4ff77"), 2)
		_label("EN JEU", 524, 131, 23, SOFT)
		_label("SÉLECTION", 1396, 131, 23, SOFT)
		_look(_session.collection.current(slot), 524, true)
	_look(_preview, 1396 if duo else 960, duo)
	var areas := _showcase_buttons()
	_circle(areas.previous, "previous", "left")
	_circle(areas.next, "next", "right")
	_circle(areas.close, "back", "close")
	if _status(_preview) in ["buy", "locked"] and _preview not in SkinCollection.CITY_REWARDS:
		_label("Solde", 513, 990, 25, SOFT)
		_cost(_session.wallet.balance, Vector2(642, 990))
	else:
		_state(_preview, Vector2(590, 990))
	_actions(areas)

func _confirmation() -> void:
	var id := _session.pending_skin
	_label("Acheter et équiper", 960, 293, 41)
	_picture(id, Rect2(860, 345, 200, 200), 24, true)
	_label(_product_name(id), 960, 585, 34, PAPER, false, 680)
	var price := _price(id)
	_cost(price, Vector2(960, 645))
	var left := _session.wallet.balance - price
	_label("Après cet achat, il te restera %s pièce%s d’or." % [_money(left), "" if left == 1 else "s"], 960, 700, 25, SOFT)
	_button(_dialog.back, "back", "Annuler")
	_button(_dialog.confirm_skin, "confirm_skin", "Confirmer l’achat", "", true)

func _wardrobe() -> void:
	_mark("hanger", Vector2(790, 131), 46, CYAN)
	_label("Mes skins", 948, 131, 43)
	var free := CityState.PLAYABLE_TOWERS.size() + SkinCollection.PILOTS.size() + 1 + HudLayout.CITY_TABS.size()
	var owned := 0
	var total := 0
	for id: String in SkinCollection.PRICES:
		if SkinCollection.is_visible(id):
			total += 1
			owned += int(id in _session.collection.owned)
	for id in SkinCollection.CITY_REWARDS:
		total += 1
		owned += int(id in _session.collection.owned)
	_label("%d sur %d" % [free + owned, free + total], 1157, 136, 24, SOFT)
	draw_rect(Rect2(210, 261, 1500, 2), LINE)
	for i in BAG_TABS.size():
		var key := "bag_%d" % i
		var r: Rect2 = _dialog[key]
		var active := i == _bag_tab
		_label(BAG_TABS[i], r.get_center().x, 223, 28, CYAN if active or key == hover else SOFT)
		if active:
			_rounded(Rect2(r.position.x + 37, 259, 226, 5), 2, CYAN)
	for item in _items.slice(_bag_page * PAGE_SIZE, (_bag_page + 1) * PAGE_SIZE):
		var key: String = ("slot_" if _bag_tab == 0 else "owned_") + item
		var r: Rect2 = _dialog[key]
		var slot: String = item.get_slice("_", 0)
		var worn := _session.collection.current(slot)
		var id: String = item if _bag_tab else worn
		var p := r.position + Vector2(76, 80)
		_frame(r, 22, Color("194979") if key == hover else Color("173663"), CYAN if key == hover else LINE)
		_picture(id, Rect2(p - Vector2.ONE * 52, Vector2.ONE * 104), 19)
		if id == worn:
			_tick(p + Vector2(44, 44), 31)
		var subject := _subject(id)
		var name := _name(id)
		_label(subject, p.x + 76, p.y - 21, 22, SOFT, true, 276)
		_label(name, p.x + 76, p.y + 20, 29, PAPER, true, 276)
		_mark("right", Vector2(r.end.x - 30, p.y), 25, CYAN)
	if _items.size() > PAGE_SIZE:
		_circle(_dialog.bag_previous, "bag_previous", "left")
		_circle(_dialog.bag_next, "bag_next", "right")
		_label("%d / %d" % [_bag_page + 1, ceili(float(_items.size()) / PAGE_SIZE)], 960, 870, 24)
	_button(_dialog.back, "back", "Retour à la boutique")

func _wallet() -> void:
	_coin(Vector2(960, 364), 87)
	_label("Ton solde d’or", 960, 459, 44)
	_label(_money(_session.wallet.balance) + " or", 960, 518, 38, GOLD)
	var city := _session.city
	if city.income_per_wave > 0:
		_label("Ville   ·   +%d or par vague réussie" % city.income_per_wave, 960, 581, 28)
		_label("Lieux +%d or   ·   Bonheur +%d or" % [city.site_income, city.happiness_income], 960, 623, 25, CYAN)
	else:
		_label("Gagne de l’or en terminant des vagues.", 960, 581, 28)
		_label("Répare des lieux pour augmenter tes revenus.", 960, 623, 25, SOFT)
	_button(_dialog.back, "back", "Retour à la boutique", "", true)

func _draw() -> void:
	if not _session or not visible:
		return
	_move_draw(Vector2.ZERO)
	if _layer in ["preview", "compare"]:
		_scene(9)
		_showcase()
		if _session.modal == "purchase":
			_popup()
		return
	var index := _layout.offers.keys().find(_preview)
	var scene := maxi(0, index)
	if _layout.shows_towers:
		scene = FAMILY_SCENES[_layout.tower_tabs[_selected()]]
	elif _layout.shows_pilots:
		scene = [4, 7, 8, 6, 6][scene]
	_scene(scene)
	if _layout.shows_towers:
		# La légende reste lisible sur les décors clairs comme la plage.
		var area := _screen_area()
		var w := SHOP_DIVIDER + _screen_margin().x * 2
		_hud_gradient(Rect2(area.position.x, 577, w, 208), Color("06173500"), Color("061735d9"))
		_hud_gradient(Rect2(area.position.x, 785, w, area.end.y - 785), Color("061735d9"), Color("06173544"))
	_header()
	_subtabs()
	_move_draw(Vector2.ZERO)
	if index >= 0:
		_hero()
		_move_draw(Vector2(_screen_margin().x, 0))
		for id in _layout.offers:
			_card(id)
		_actions(_base)
	else:
		_move_draw(Vector2(_screen_margin().x, 0))
		_label("Aucun skin disponible", 1521, 620, 29, SOFT)
	_move_draw(Vector2.ZERO)
	if _notice and _layout.shows_towers:
		var w := _text_width(_notice, 25) + 99
		var r := Rect2(TOWER_CENTER - w * .5, 48, w, 64)
		_frame(r, 32, NAVY, MINT)
		_tick(Vector2(r.position.x + 38, 80))
		_label(_notice, TOWER_CENTER + 18, 80, 25, PAPER)
	elif _notice:
		var w := minf(926, _text_width(_notice, 24) + 70)
		_frame(Rect2(565 - w * .5, 751, w, 62), 25, NAVY, MINT)
		_label(_notice, 565, 782, 24, MINT, false, w - 24)
	if _dialog:
		_popup()

func _popup() -> void:
	draw_rect(_screen_area(), Color("031635db"))
	_frame(_panel, 34, Color("102754"), LINE)
	_circle(_dialog.close, "back", "close")
	if _session.modal == "purchase":
		_confirmation()
	elif _layer == "wardrobe":
		_wardrobe()
	elif _layer == "wallet":
		_wallet()
