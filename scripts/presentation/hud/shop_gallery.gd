extends "res://scripts/presentation/hud/shop_art.gd"
## Catalogue, aperçus et récapitulatif des apparences équipées.

const FORMAT := Vector2(1920, 1080)
const SLOTS := ["luciole", "givre", "comete", "pilote", "serre"] + HudLayout.CITY_TABS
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
const NOTES := [
	"Tu peux combiner les skins de plusieurs collections.",
	"Équiper une tenue sélectionne aussi ce pilote.",
	"Ta serre apparaît sur toutes les cartes.",
	"Ce skin apparaît après la réparation du bâtiment."
]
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
		return "done" if slot in SkinCollection.VARIANTS else "selected"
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
	if id.is_empty() or SkinCollection.is_classic(id):
		return "Classique"
	var tower := skin.tower_variant(id)
	if tower:
		return tower.resource_name if tower.resource_name else _subject(id)
	if id.begins_with("serre_") or id.get_slice("_", 0) in HudLayout.CITY_TABS:
		return CityView.COLLECTIONS[id.get_slice("_", 1)]
	return id.rsplit("_", true, 1)[1].capitalize()

func _product_name(id: String) -> String:
	if id in skin.forest:
		return _subject(id)
	return _subject(id) + " · " + _name(id)

func _missing(id: String) -> String:
	var gap := SkinCollection.PRICES[id] - _session.wallet.balance
	return "Il manque %s pièce%s" % [_money(gap), "" if gap == 1 else "s"]

func _heading() -> String:
	if _layout.shows_towers:
		return _groups()[_selected()]
	return ("Pilote · " if _layout.shows_pilots else "") + _subject(_preview)

func _header() -> void:
	_mark("brand", Vector2(90, 75), 55)
	_text("Boutique de skins", 137, 76, 41, PAPER, 620, HORIZONTAL_ALIGNMENT_LEFT)
	_circle(_base.close, "back", "close")
	if hover == "wardrobe":
		_rounded(_base.wardrobe, 18, HOVER)
	_mark("hanger", Vector2(1205, 73), 36, CYAN)
	_label("Mes skins", 1239, 73, 26, PAPER, true)
	var wallet: Rect2 = _base.wallet
	_rounded(wallet, 29, HOVER if hover == "wallet" else Color("071b40"))
	_coin(Vector2(wallet.position.x + 30, 73), 39)
	_label(_money(_session.wallet.balance), wallet.get_center().x + 4, 73, 29, GOLD, false, wallet.size.x - 100)
	draw_circle(Vector2(1753, 73), 15, Color("234675"), true, -1, true)
	_mark("plus", Vector2(1753, 73), 21, GOLD)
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

func _subtabs() -> void:
	var groups := _groups()
	if not groups:
		_label("Apparences", 1183, 342, 32, PAPER, true)
		_label("%d skins" % _layout.offers.size(), 1818, 342, 22, SOFT)
	for i in groups.size():
		var key := _group_key(i)
		var r: Rect2 = _base[key]
		var c := r.get_center()
		var active := i == _selected()
		var ink := CYAN if active else SOFT
		if active or key == hover:
			_rounded(r, 18, Color("194979") if active else HOVER)
		var group: String = groups[i]
		if _layout.shows_pilots:
			_picture(_session.collection.pilot_outfit(group), Rect2(c.x - 36, c.y - 55, 72, 72), 36)
			if group == SkinCollection.pilot_id(_session.collection.current("pilote")):
				_tick(c + Vector2(25, 9), 23)
			_label(SkinCollection.PILOTS[group], c.x, c.y + 40, 23, ink)
		elif _layout.shows_buildings:
			_picture(group, Rect2(c.x - 29, c.y - 52, 58, 53), 0)
			_label(["Centre", "Usine", "Laboratoire", "Atelier"][i], c.x, c.y + 27, 21, ink, false, r.size.x - 7)
		else:
			_image(ICONS[["bois","minuit","recif"][i]], r.position.x + 36, c.y, 45)
			var words := group.split(" ", true, 1)
			for j in words.size():
				_label(words[j], r.position.x + 67, c.y - 13 + j * 26, 22, ink, true, r.size.x - 73)

func _hero() -> void:
	var ids := _layout.offers.keys()
	var index := ids.find(_preview)
	var r: Rect2 = _base["preview_" + _preview]
	if _layout.skin_tab < 2:
		var radius := 150 if _layout.shows_towers else 292
		_rounded(r.grow(21), radius + 21, Color("ffffff77"), 2, false)
		var orbit := _contour(r.grow(46), radius + 46)
		orbit.append(orbit[0])
		for i in orbit.size() - 1:
			draw_dashed_line(orbit[i], orbit[i + 1], Color("ffffff60"), 2, 6, true, true)
		_rounded(r, radius, PAPER)
		_picture(_preview, r.grow(-8), radius - 8)
		_mark("dot", r.position + (Vector2(26, 47) if _layout.shows_towers else Vector2(61, 99)), 53)
		_mark("dot", r.end - (Vector2(22, 68) if _layout.shows_towers else Vector2(73, 93)), 68, GOLD)
	else:
		_picture(_preview, r, 0)
	_mark("dot", Vector2(86, 865), 27, GOLD)
	_label(_heading().to_upper(), 111, 865, 23, GOLD, true, 655)
	_label(_name(_preview), 73, 929, 72 if _layout.shows_towers else 81, PAPER, true, 673)
	_label(NOTES[_layout.skin_tab], 73, 1005, 25, Color("d9ecff"), true, 681)
	_circle(_base.previous, "previous", "left")
	_circle(_base.next, "next", "right")
	var x: float = _base.previous.end.x + 26
	for i in ids.size():
		var w := 26 if i == index else 10
		_rounded(Rect2(x, 970, w, 10), 5, PAPER if i == index else Color("d9e8ff68"))
		x += w + 12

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
			_cost(SkinCollection.PRICES[id], c)

func _card(id: String) -> void:
	var r: Rect2 = _layout.offers[id]
	var y := r.get_center().y
	if id == _preview:
		_frame(r.grow(-1), 21, Color("114979"), Color("5debff"))
	elif hover == "pick_" + id:
		_rounded(r, 21, HOVER)
	var size := minf(110, r.size.y - 14)
	_picture(id, Rect2(1259 - size * .5, y - size * .5, size, size), 56 if _layout.shows_pilots else 17)
	var two := _layout.shows_towers and _selected() != 0
	_label(_name(id), 1344, y - (15 if two else 0), 31, PAPER, true, 340)
	if two:
		_label("Tour " + _subject(id), 1344, y + 22, 22, SOFT, true)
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
			var poor := state == "locked"
			_rounded(r, 20, Color("233f67") if poor else (Color("94f5ff") if hover == key else Color("5be9f9")))
			var ink := SOFT if poor else NAVY
			_label("Acheter", c.x - 54, c.y, 28, ink)
			_coin(c + Vector2(29, 0), 35)
			_label(SkinCollection.PRICES[_preview], c.x + 86, c.y, 28, ink)
			if poor:
				_text(_missing(_preview), r.end.x - 3, r.position.y - 26, 22, GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)

func _look(id: String, slot: String, x: float, duo: bool) -> void:
	var size := Vector2(740, 647) if duo else Vector2(858, 758)
	if _layout.shows_pilots:
		size = Vector2.ONE * (583 if duo else 650)
	elif _layout.shows_towers:
		size = Vector2(622, 600) if duo else Vector2(726, 698)
	var center := Vector2(x, 497 if duo else 466)
	var name := _name(id)
	if not id:
		_tower_portrait(slot, center, size.y)
		name = _subject(slot) + " · Classique"
	else:
		_picture(id, Rect2(center - size * .5, size), 27)
		if _layout.shows_pilots:
			name = _product_name(id)
		elif _layout.shows_towers:
			name += " · " + ("Bois" if id in skin.forest else _subject(id))
	_label(name, x, 859, 32, PAPER, false, 710)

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
		_look(_session.collection.current(slot), slot, 524, true)
	_look(_preview, slot, 1396 if duo else 960, duo)
	_circle(_dialog.previous, "previous", "left")
	_circle(_dialog.next, "next", "right")
	if _status(_preview) in ["buy", "locked"]:
		_label("Solde", 513, 990, 25, SOFT)
		_cost(_session.wallet.balance, Vector2(642, 990))
	else:
		_state(_preview, Vector2(590, 990))
	_actions(_dialog)

func _confirmation() -> void:
	var id := _session.pending_skin
	_label("Acheter et équiper", 960, 293, 41)
	_picture(id, Rect2(860, 345, 200, 200), 24)
	_label(_product_name(id), 960, 585, 34, PAPER, false, 680)
	_cost(SkinCollection.PRICES[id], Vector2(960, 645))
	var left := _session.wallet.balance - SkinCollection.PRICES[id]
	_label("Après cet achat, il te restera %s pièce%s d’or." % [_money(left), "" if left == 1 else "s"], 960, 700, 25, SOFT)
	_button(_dialog.back, "back", "Annuler")
	_button(_dialog.confirm_skin, "confirm_skin", "Confirmer l’achat", "", true)

func _wardrobe() -> void:
	_mark("hanger", Vector2(790, 131), 46, CYAN)
	_label("Mes skins", 948, 131, 43)
	var free := SkinCollection.PILOTS.size() + 1 + HudLayout.CITY_TABS.size()
	_label("%d sur %d" % [free + _session.collection.owned.size(), free + SkinCollection.PRICES.size()], 1157, 136, 24, SOFT)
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
		if id:
			_picture(id, Rect2(p - Vector2.ONE * 52, Vector2.ONE * 104), 19)
		else:
			_tower_portrait(slot, p, 109)
		if id == worn:
			_tick(p + Vector2(44, 44), 31)
		var subject := _subject(id if id else slot)
		var name := _name(id)
		if slot in ["luciole", "givre", "comete"]:
			subject = "Tour " + subject
			if id in skin.forest:
				name = "Collection du bois"
		_label(subject, p.x + 76, p.y - 21, 22, SOFT, true, 276)
		_label(name, p.x + 76, p.y + 20, 29, PAPER, true, 276)
		_mark("right", Vector2(r.end.x - 30, p.y), 25, CYAN)
	if not _items:
		_label("Tu utilises les apparences classiques de tes tours.", 960, 473, 31, SOFT)
		_button(_dialog.collections, "collections", "Voir les collections")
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
	if _session.modal == "skins" and _layer in ["preview", "compare"]:
		_scene(9)
		_showcase()
		_circle(_dialog.close, "back", "close")
		return
	var index := _layout.offers.keys().find(_preview)
	var scene := maxi(0, index)
	if _layout.shows_towers:
		scene = [6, 7, 5][_selected()]
	elif _layout.shows_pilots:
		scene = [4, 7, 8][scene]
	_scene(scene)
	_header()
	_subtabs()
	if index >= 0:
		_hero()
		for id in _layout.offers:
			_card(id)
		_actions(_base)
	else:
		_label("Aucun skin disponible", 1521, 620, 29, SOFT)
	if _notice:
		var w := minf(926, _text_width(_notice, 24) + 70)
		_frame(Rect2(565 - w * .5, 751, w, 62), 25, NAVY, MINT)
		_label(_notice, 565, 782, 24, MINT, false, w - 24)
	if _dialog:
		draw_rect(Rect2(Vector2.ZERO, FORMAT), Color("031635db"))
		_frame(_panel, 34, Color("102754"), LINE)
		_circle(_dialog.close, "back", "close")
		if _session.modal == "purchase":
			_confirmation()
		elif _layer == "wardrobe":
			_wardrobe()
		elif _layer == "wallet":
			_wallet()
