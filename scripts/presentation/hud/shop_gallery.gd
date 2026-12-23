class_name ShopGallery
extends RefCounted
## Catalogue, aperçus et récapitulatif des apparences équipées.

var art: ShopArt
var canvas: HudCanvas

func _init(illustrations: ShopArt) -> void:
	art = illustrations
	canvas = art.canvas

const FORMAT := Vector2(1920, 1080)
const FAMILY_PANEL := Rect2(54, 145, 436, 880)
const FAMILY_NAME_SIZE := 24
const FAMILY_NAME_INSET := 100
const FAMILY_END_INSET := 17
const TOWER_CENTER := (FAMILY_PANEL.end.x + ShopArt.SHOP_DIVIDER) * .5
static var SLOTS := CityState.PLAYABLE_TOWERS + ["pilote", "serre"] + HudLayout.CITY_TABS
const TABS := ["Tours", "Pilotes", "Serre", "Ville"]

var session: GameSession
var layout: HudLayout
var base: Dictionary
var dialog := {}
var panel: Rect2
var layer := ""
var preview := ""
var chosen := {}
var bag_tab := 0
var bag_page := 0
var items: Array[String] = []
const BAG_TABS := ["Équipés"] + TABS
const PAGE_SIZE := 9
const NOTES := {
	"pilote": "Équiper une tenue sélectionne aussi ce pilote.",
	"serre": "Ta serre apparaît sur toutes les cartes.",
	"ville": "Ce skin apparaît après la réparation du bâtiment."
}
var notice := ""

func groups() -> Array:
	if layout.shows_buildings:
		return HudLayout.CITY_TABS
	if layout.shows_pilots:
		return SkinCollection.PILOTS.keys()
	return layout.tower_tabs if layout.shows_towers else []

func group_key(i: int) -> String:
	return ["collection_", "pilot_", "", "building_"][layout.skin_tab] + str(i)

func selected() -> int:
	return [layout.tower_tab, layout.pilot_tab, 0, layout.building_tab][layout.skin_tab]

func status(id: String) -> String:
	var slot := id.get_slice("_", 0)
	if session.collection.current(slot) == id:
		return "done" if slot in SkinCollection.VARIANTS or SkinCollection.is_classic(id) else "selected"
	if SkinCollection.is_classic(id) or id in session.collection.owned:
		return "active"
	return "buy" if session.collection.can_buy(id, session.wallet) else "locked"

func _subject(id: String) -> String:
	var slot := id.get_slice("_", 0)
	match slot:
		"pilote": return SkinCollection.PILOTS[SkinCollection.pilot_id(id)]
		"serre": return "Serre"
		_ when slot in CityState.STRATEGIC: return session.city.sites[CityState.STRATEGIC[slot]].name
	var tower := session.game.level.tower(slot)
	return tower.display_name if tower else slot.capitalize()

func display_name(id: String) -> String:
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

func product_name(id: String) -> String:
	return _subject(id) + " · " + display_name(id)

func _price(id: String) -> int:
	return session.wallet.price(SkinCollection.PRICES[id])

func missing(id: String) -> String:
	var gap := _price(id) - session.wallet.balance
	return "Il manque %s pièce%s" % [canvas.format_money(gap), "" if gap == 1 else "s"]

func heading() -> String:
	if layout.shows_towers:
		return display_name(preview)
	return ("Pilote · " if layout.shows_pilots else "") + _subject(preview)

func _header() -> void:
	var margin := canvas.screen_margin()
	canvas.move_draw(Vector2(-margin.x, 0))
	art.circle(base.close, "back", "back")
	canvas.move_draw(Vector2(margin.x, 0))
	if canvas.hover == "wardrobe":
		canvas.draw_rounded(base.wardrobe, 18, ShopArt.HOVER)
	art.mark("hanger", Vector2(1205, 73), 36, HudCanvas.CYAN)
	canvas.draw_label("Mes skins", 1239, 73, 26, HudCanvas.PAPER, true)
	var wallet: Rect2 = base.wallet
	canvas.draw_rounded(wallet, 29, ShopArt.HOVER if canvas.hover == "wallet" else Color("071b40"))
	canvas.draw_coin(Vector2(wallet.position.x + 30, 73), 39)
	canvas.draw_label(canvas.format_money(session.wallet.balance), wallet.get_center().x + 4, 73, 29, ShopArt.GOLD, false, wallet.size.x - 100)
	var plus := Vector2(wallet.end.x - 25, wallet.get_center().y)
	canvas.draw_circle(plus, 15, Color("234675"), true, -1, true)
	art.mark("plus", plus, 21, ShopArt.GOLD)
	canvas.draw_rect(Rect2(1179, 282, 685, 2), ShopArt.LINE)
	for i in 4:
		var action := "tab_%d" % i
		var r: Rect2 = base[action]
		var x := r.get_center().x
		var active := i == layout.skin_tab
		art.mark("tab%d" % i, Vector2(x, 179), 56)
		canvas.draw_label(TABS[i], x, 234, 27, HudCanvas.CYAN if active or action == canvas.hover else ShopArt.SOFT)
		if active or action == canvas.hover:
			canvas.draw_rounded(Rect2(x - 68, 280, 136, 5), 2, HudCanvas.CYAN if active else ShopArt.SOFT)

func _family_progress(family: String) -> void:
	canvas.draw_label("Skins de la famille", 1183, 331, 31, HudCanvas.PAPER, true)
	if family == SkinCollection.DEFAULT_FAMILY:
		art.text("Tous inclus", 1858, 331, 23, ShopArt.MINT, 220, HORIZONTAL_ALIGNMENT_RIGHT)
		return
	var count := 0
	for id in layout.offers:
		if id in session.collection.owned:
			count += 1
	var total := layout.offers.size()
	art.text("%d / %d" % [count, total], 1858, 331, 23, HudCanvas.PAPER, 96, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in total:
		canvas.draw_rounded(Rect2(1760 - (total - i) * 17, 326, 13, 10), 4, ShopArt.FAMILY_INK[family] if i < count else ShopArt.LINE)

func _families() -> void:
	var family := layout.tower_tabs[selected()]
	var model := preview.get_slice("_", 0)
	var worn := session.collection.current(model)
	_family_progress(family)
	canvas.move_draw(Vector2(-canvas.screen_margin().x, 0))
	canvas.draw_frame(FAMILY_PANEL, 34, Color("0b2148e8"), Color("769dd65c"))
	canvas.draw_label("Familles", 96, 193, 31, HudCanvas.PAPER, true)
	canvas.draw_rect(Rect2(96, 226, 352, 2), ShopArt.LINE)
	for i in layout.tower_tabs.size():
		var group := layout.tower_tabs[i]
		var key := group_key(i)
		var r: Rect2 = base[key]
		var y := r.get_center().y
		var active := group == family
		var accent: Color = ShopArt.FAMILY_INK[group]
		if active:
			canvas.draw_frame(r, 22, Color("174475"), accent)
		elif key == canvas.hover:
			canvas.draw_rounded(r, 22, ShopArt.HOVER)
		if not model.is_empty():
			var id := model + "_" + group
			art.picture(id, Rect2(r.position.x + 10, y - 38, 76, 76), 0)
			if id == worn:
				art.tick(Vector2(r.position.x + 76, y + 24), 24)
		var width := r.size.x - FAMILY_NAME_INSET - FAMILY_END_INSET
		canvas.draw_label(SkinCollection.FAMILIES[group], r.position.x + FAMILY_NAME_INSET, y,
				FAMILY_NAME_SIZE, accent if active else HudCanvas.PAPER, true, width)

func _subtabs() -> void:
	if layout.shows_towers:
		_families()
		return
	var groups := groups()
	if not groups:
		canvas.draw_label("Apparences", 1183, 342, 32, HudCanvas.PAPER, true)
		canvas.draw_label("%d skins" % layout.offers.size(), 1818, 342, 22, ShopArt.SOFT)
	for i in groups.size():
		var key := group_key(i)
		var r: Rect2 = base[key]
		var c := r.get_center()
		var active := i == selected()
		var group: String = groups[i]
		var ink := HudCanvas.CYAN if active else ShopArt.SOFT
		if active or key == canvas.hover:
			canvas.draw_rounded(r, 18, Color("194979") if active else ShopArt.HOVER)
		if layout.shows_pilots:
			art.picture(session.collection.pilot_outfit(group), Rect2(c.x - 36, c.y - 55, 72, 72), 36)
			if group == SkinCollection.pilot_id(session.collection.current("pilote")):
				art.tick(c + Vector2(25, 9), 23)
			canvas.draw_label(SkinCollection.PILOTS[group], c.x, c.y + 40, 23, ink)
		elif layout.shows_buildings:
			art.picture(group, Rect2(c.x - 29, c.y - 52, 58, 53), 0)
			canvas.draw_label(["Centre", "Usine", "Laboratoire", "Atelier"][i], c.x, c.y + 27, 21, ink, false, r.size.x - 7)

func _hero() -> void:
	var ids := layout.offers.keys()
	var index := ids.find(preview)
	var r: Rect2 = base["preview_" + preview]
	if layout.shows_pilots:
		var radius := 292
		canvas.draw_rounded(r.grow(21), radius + 21, Color("ffffff77"), 2, false)
		var orbit := canvas.rounded_contour(r.grow(46), radius + 46)
		orbit.append(orbit[0])
		for i in orbit.size() - 1:
			canvas.draw_dashed_line(orbit[i], orbit[i + 1], Color("ffffff60"), 2, 6, true, true)
		canvas.draw_rounded(r, radius, HudCanvas.PAPER)
		art.picture(preview, r.grow(-8), radius - 8)
		art.mark("dot", r.position + Vector2(61, 99), 53)
		art.mark("dot", r.end - Vector2(73, 93), 68, ShopArt.GOLD)
	else:
		art.picture(preview, r, 0)
	if layout.shows_towers:
		var accent: Color = ShopArt.FAMILY_INK[layout.tower_tabs[selected()]]
		canvas.draw_label(heading().to_upper(), TOWER_CENTER, 764, 23, accent, false, 530)
		canvas.draw_label(_subject(preview), TOWER_CENTER, 832, 66, HudCanvas.PAPER, false, 542)
	else:
		canvas.move_draw(Vector2(-canvas.screen_margin().x, 0))
		art.mark("dot", Vector2(86, 865), 27, ShopArt.GOLD)
		canvas.draw_label(heading().to_upper(), 111, 865, 23, ShopArt.GOLD, true, 655)
		canvas.draw_label(display_name(preview), 73, 929, 81, HudCanvas.PAPER, true, 650)
		canvas.draw_label(NOTES[HudLayout.SKIN_TABS[layout.skin_tab]], 73, 1005, 25, Color("d9ecff"), true, 681)
		canvas.move_draw(Vector2.ZERO)
	art.circle(base.previous, "previous", "left")
	art.circle(base.next, "next", "right")
	var gap := 9 if layout.shows_towers else 12
	var x: float = (base.previous.end.x + base.next.position.x - (ids.size() * (10 + gap) + 16 - gap)) * .5
	for i in ids.size():
		var w := 26 if i == index else 10
		canvas.draw_rounded(Rect2(x, base.previous.get_center().y - 5, w, 10), 5, HudCanvas.PAPER if i == index else Color("d9e8ff68"))
		x += w + gap

func _cost(amount: int, center: Vector2, px := 28) -> void:
	var value := canvas.format_money(amount)
	var half := art.text_width(value, px) * .5
	canvas.draw_coin(center - Vector2(half + 5, 0), px * 1.16)
	canvas.draw_label(value, center.x + px * .58 + 5, center.y, px, ShopArt.GOLD)

func _state(id: String, c: Vector2) -> void:
	match status(id):
		"done", "selected":
			art.tick(c - Vector2(53, 0))
			canvas.draw_label("Équipé", c.x + 17, c.y, 23, ShopArt.MINT)
		"active":
			canvas.draw_label("Inclus" if SkinCollection.is_classic(id) else "Possédé", c.x, c.y, 23, ShopArt.SOFT)
		_:
			if id in SkinCollection.CITY_REWARDS:
				canvas.draw_label("100 bonheur", c.x, c.y, 23, ShopArt.GOLD)
			else:
				_cost(_price(id), c)

func _card(id: String) -> void:
	var r: Rect2 = layout.offers[id]
	var y := r.get_center().y
	if layout.shows_towers:
		var x := r.position.x
		var active := id == preview
		var fill := Color("114979") if active else (ShopArt.HOVER if canvas.hover == "pick_" + id else Color("0d2850"))
		canvas.draw_frame(r, 17, fill, HudCanvas.CYAN if active else (ShopArt.SOFT if canvas.hover == "pick_" + id else ShopArt.LINE))
		art.picture(id, Rect2(x + 10, y - 37, 74, 74), 0)
		canvas.draw_label(_subject(id), x + 98, y - 16, 25, HudCanvas.PAPER, true, 222)
		match status(id):
			"done", "selected":
				art.tick(Vector2(x + 110, y + 18), 22)
				canvas.draw_label("Équipé", x + 130, y + 18, 21, ShopArt.MINT, true)
			"active":
				canvas.draw_label("Inclus" if SkinCollection.is_classic(id) else "Possédé", x + 98, y + 18, 21, ShopArt.SOFT, true)
			_:
				canvas.draw_coin(Vector2(x + 110, y + 18), 25)
				canvas.draw_label(_price(id), x + 132, y + 18, 22, ShopArt.GOLD, true)
		return
	if id == preview:
		canvas.draw_frame(r.grow(-1), 21, Color("114979"), Color("5debff"))
	elif canvas.hover == "pick_" + id:
		canvas.draw_rounded(r, 21, ShopArt.HOVER)
	var size := minf(110, r.size.y - 14)
	art.picture(id, Rect2(1259 - size * .5, y - size * .5, size, size), 56 if layout.shows_pilots else 17)
	canvas.draw_label(display_name(id), 1344, y, 31, HudCanvas.PAPER, true, 340)
	_state(id, Vector2(1770, y))

func _actions(areas: Dictionary) -> void:
	if "compare" in areas:
		art.button(areas.compare, "compare", "Comparer", "compare")
	if "enlarge" in areas:
		art.button(areas.enlarge, "enlarge", "Agrandir", "zoom")
	var key := "skin_" + preview
	var r: Rect2 = areas[key]
	var c := r.get_center()
	var state := status(preview)
	match state:
		"done":
			canvas.draw_rounded(r, 20, Color("10445a"))
			art.mark("check", c - Vector2(60, 0), 31, ShopArt.MINT)
			canvas.draw_label("Équipé", c.x + 20, c.y, 28, ShopArt.MINT)
		"selected": art.button(r, key, "Retirer le skin", "undo")
		"active": art.button(r, key, "Équiper", "shirt", true)
		_:
			if preview in SkinCollection.CITY_REWARDS:
				canvas.draw_rounded(r, 20, Color("233f67"))
				canvas.draw_label("Ville entièrement reconstruite", c.x, c.y, 26, ShopArt.SOFT, false, r.size.x - 24)
				art.text("Bonheur : %d / %d" % [session.city.happiness.total, SkinCollection.CITY_REWARD_HAPPINESS],
					r.end.x - 3, r.position.y - 26, 22, ShopArt.GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)
				return
			var poor := state == "locked"
			canvas.draw_rounded(r, 20, Color("233f67") if poor else (Color("94f5ff") if canvas.hover == key else Color("5be9f9")))
			var ink := ShopArt.SOFT if poor else HudCanvas.NAVY
			canvas.draw_label("Acheter", c.x - 54, c.y, 28, ink)
			canvas.draw_coin(c + Vector2(29, 0), 35)
			canvas.draw_label(_price(preview), c.x + 86, c.y, 28, ink)
			if poor:
				art.text(missing(preview), r.end.x - 3, r.position.y - 26, 22, ShopArt.GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)

func _look_rect(x: float, duo: bool) -> Rect2:
	var size := Vector2(740, 647) if duo else Vector2(858, 758)
	if layout.shows_pilots:
		size = Vector2.ONE * (583 if duo else 650)
	elif layout.shows_towers:
		size = Vector2(622, 600) if duo else Vector2(726, 698)
	var center := Vector2(x, 497 if duo else 466)
	return Rect2(center - size * .5, size)

func subject_rect(layer: String) -> Rect2:
	if layer == "compare":
		return _look_rect(1396, true)
	if layer == "preview":
		return _look_rect(960, false)
	var box: Rect2 = base["preview_" + preview]
	return box.grow(-8) if layout.shows_pilots else box

func _look(id: String, x: float, duo: bool) -> void:
	var name := product_name(id) if layout.shows_pilots or layout.shows_towers else display_name(id)
	art.picture(id, _look_rect(x, duo), 27)
	canvas.draw_label(name, x, 859, 32, HudCanvas.PAPER, false, 710)

func showcase_buttons() -> Dictionary:
	var areas := {
		"previous": Rect2(46, 462, 68, 68), "next": Rect2(1806, 462, 68, 68),
	}
	if status(preview) not in ["done", "selected"]:
		areas["enlarge" if layer == "compare" else "compare"] = Rect2(780, 951, 260, 78)
	areas["skin_" + preview] = Rect2(1065, 951, 361, 78)
	areas.close = Rect2(FORMAT.x - 83, 28, 55, 55)
	return areas

func _showcase() -> void:
	var duo := layer == "compare"
	var title := "Comparaison" if duo else heading()
	var half := art.text_width(title, 36) * .5
	art.mark("dot", Vector2(928 - half, 57), 26, ShopArt.GOLD)
	art.mark("dot", Vector2(992 + half, 57), 26, ShopArt.GOLD)
	canvas.draw_label(title, 960, 57, 36)
	var slot := preview.get_slice("_", 0)
	if duo:
		canvas.draw_line(Vector2(960, 204), Vector2(960, 788), Color("bbe4ff77"), 2)
		canvas.draw_label("EN JEU", 524, 131, 23, ShopArt.SOFT)
		canvas.draw_label("SÉLECTION", 1396, 131, 23, ShopArt.SOFT)
		_look(session.collection.current(slot), 524, true)
	_look(preview, 1396 if duo else 960, duo)
	var areas := showcase_buttons()
	art.circle(areas.previous, "previous", "left")
	art.circle(areas.next, "next", "right")
	art.circle(areas.close, "back", "close")
	if status(preview) in ["buy", "locked"] and preview not in SkinCollection.CITY_REWARDS:
		canvas.draw_label("Solde", 513, 990, 25, ShopArt.SOFT)
		_cost(session.wallet.balance, Vector2(642, 990))
	else:
		_state(preview, Vector2(590, 990))
	_actions(areas)

func _confirmation() -> void:
	var id := session.pending_skin
	canvas.draw_label("Acheter et équiper", 960, 293, 41)
	art.picture(id, Rect2(860, 345, 200, 200), 24, true)
	canvas.draw_label(product_name(id), 960, 585, 34, HudCanvas.PAPER, false, 680)
	var price := _price(id)
	_cost(price, Vector2(960, 645))
	var left := session.wallet.balance - price
	canvas.draw_label("Après cet achat, il te restera %s pièce%s d’or." % [canvas.format_money(left), "" if left == 1 else "s"], 960, 700, 25, ShopArt.SOFT)
	art.button(dialog.back, "back", "Annuler")
	art.button(dialog.confirm_skin, "confirm_skin", "Confirmer l’achat", "", true)

func _wardrobe() -> void:
	art.mark("hanger", Vector2(790, 131), 46, HudCanvas.CYAN)
	canvas.draw_label("Mes skins", 948, 131, 43)
	var free := CityState.PLAYABLE_TOWERS.size() + SkinCollection.PILOTS.size() + 1 + HudLayout.CITY_TABS.size()
	var owned := 0
	var total := 0
	for id: String in SkinCollection.PRICES:
		if SkinCollection.is_visible(id):
			total += 1
			owned += int(id in session.collection.owned)
	for id in SkinCollection.CITY_REWARDS:
		total += 1
		owned += int(id in session.collection.owned)
	canvas.draw_label("%d sur %d" % [free + owned, free + total], 1157, 136, 24, ShopArt.SOFT)
	canvas.draw_rect(Rect2(210, 261, 1500, 2), ShopArt.LINE)
	for i in BAG_TABS.size():
		var key := "bag_%d" % i
		var r: Rect2 = dialog[key]
		var active := i == bag_tab
		canvas.draw_label(BAG_TABS[i], r.get_center().x, 223, 28, HudCanvas.CYAN if active or key == canvas.hover else ShopArt.SOFT)
		if active:
			canvas.draw_rounded(Rect2(r.position.x + 37, 259, 226, 5), 2, HudCanvas.CYAN)
	for item in items.slice(bag_page * PAGE_SIZE, (bag_page + 1) * PAGE_SIZE):
		var key: String = ("slot_" if bag_tab == 0 else "owned_") + item
		var r: Rect2 = dialog[key]
		var slot: String = item.get_slice("_", 0)
		var worn := session.collection.current(slot)
		var id: String = item if bag_tab else worn
		var p := r.position + Vector2(76, 80)
		canvas.draw_frame(r, 22, Color("194979") if key == canvas.hover else Color("173663"), HudCanvas.CYAN if key == canvas.hover else ShopArt.LINE)
		art.picture(id, Rect2(p - Vector2.ONE * 52, Vector2.ONE * 104), 19)
		if id == worn:
			art.tick(p + Vector2(44, 44), 31)
		var subject := _subject(id)
		var name := display_name(id)
		canvas.draw_label(subject, p.x + 76, p.y - 21, 22, ShopArt.SOFT, true, 276)
		canvas.draw_label(name, p.x + 76, p.y + 20, 29, HudCanvas.PAPER, true, 276)
		art.mark("right", Vector2(r.end.x - 30, p.y), 25, HudCanvas.CYAN)
	if items.size() > PAGE_SIZE:
		art.circle(dialog.bag_previous, "bag_previous", "left")
		art.circle(dialog.bag_next, "bag_next", "right")
		canvas.draw_label("%d / %d" % [bag_page + 1, ceili(float(items.size()) / PAGE_SIZE)], 960, 870, 24)
	art.button(dialog.back, "back", "Retour à la boutique")

func _wallet() -> void:
	canvas.draw_coin(Vector2(960, 364), 87)
	canvas.draw_label("Ton solde d’or", 960, 459, 44)
	canvas.draw_label(canvas.format_money(session.wallet.balance) + " or", 960, 518, 38, ShopArt.GOLD)
	var city := session.city
	if city.income_per_wave > 0:
		canvas.draw_label("Ville   ·   +%d or par vague réussie" % city.income_per_wave, 960, 581, 28)
		canvas.draw_label("Lieux +%d or   ·   Bonheur +%d or" % [city.site_income, city.happiness_income], 960, 623, 25, HudCanvas.CYAN)
	else:
		canvas.draw_label("Gagne de l’or en terminant des vagues.", 960, 581, 28)
		canvas.draw_label("Répare des lieux pour augmenter tes revenus.", 960, 623, 25, ShopArt.SOFT)
	art.button(dialog.back, "back", "Retour à la boutique", "", true)

func render() -> void:
	if not session or not canvas.visible:
		return
	canvas.move_draw(Vector2.ZERO)
	if layer in ["preview", "compare"]:
		art.scene(9)
		_showcase()
		if session.modal == "purchase":
			_popup()
		return
	var index := layout.offers.keys().find(preview)
	var scene := maxi(0, index)
	if layout.shows_towers:
		scene = ShopArt.FAMILY_SCENES[layout.tower_tabs[selected()]]
	elif layout.shows_pilots:
		scene = [4, 7, 8, 6, 6][scene]
	art.scene(scene)
	if layout.shows_towers:
		# La légende reste lisible sur les décors clairs comme la plage.
		var area := canvas.screen_area()
		var w := ShopArt.SHOP_DIVIDER + canvas.screen_margin().x * 2
		canvas.draw_hud_gradient(Rect2(area.position.x, 577, w, 208), Color("06173500"), Color("061735d9"))
		canvas.draw_hud_gradient(Rect2(area.position.x, 785, w, area.end.y - 785), Color("061735d9"), Color("06173544"))
	_header()
	_subtabs()
	canvas.move_draw(Vector2.ZERO)
	if index >= 0:
		_hero()
		canvas.move_draw(Vector2(canvas.screen_margin().x, 0))
		for id in layout.offers:
			_card(id)
		_actions(base)
	else:
		canvas.move_draw(Vector2(canvas.screen_margin().x, 0))
		canvas.draw_label("Aucun skin disponible", 1521, 620, 29, ShopArt.SOFT)
	canvas.move_draw(Vector2.ZERO)
	if notice and layout.shows_towers:
		var w := art.text_width(notice, 25) + 99
		var r := Rect2(TOWER_CENTER - w * .5, 48, w, 64)
		canvas.draw_frame(r, 32, HudCanvas.NAVY, ShopArt.MINT)
		art.tick(Vector2(r.position.x + 38, 80))
		canvas.draw_label(notice, TOWER_CENTER + 18, 80, 25, HudCanvas.PAPER)
	elif notice:
		var w := minf(926, art.text_width(notice, 24) + 70)
		canvas.draw_frame(Rect2(565 - w * .5, 751, w, 62), 25, HudCanvas.NAVY, ShopArt.MINT)
		canvas.draw_label(notice, 565, 782, 24, ShopArt.MINT, false, w - 24)
	if dialog:
		_popup()

func _popup() -> void:
	canvas.draw_rect(canvas.screen_area(), Color("031635db"))
	canvas.draw_frame(panel, 34, Color("102754"), ShopArt.LINE)
	art.circle(dialog.close, "back", "close")
	if session.modal == "purchase":
		_confirmation()
	elif layer == "wardrobe":
		_wardrobe()
	elif layer == "wallet":
		_wallet()
