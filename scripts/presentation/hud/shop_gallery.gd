class_name ShopGallery
extends RefCounted
## Catalogue Nuées, aperçus et récapitulatif des apparences équipées.

var art: ShopArt
var canvas: HudCanvas

func _init(illustrations: ShopArt) -> void:
	art = illustrations
	canvas = art.canvas

const FORMAT := Vector2(1920, 1080)
const SHOWCASE_CENTER := 785.0
const TOWER_CENTER := SHOWCASE_CENTER
const FAMILY_NAME_SIZE := 22
const FAMILY_NAME_INSET := 92
const FAMILY_END_INSET := 16
static var SLOTS := CityState.PLAYABLE_TOWERS + ["pilote"] + HudLayout.CITY_TABS
const TABS := ["Tours", "Pilotes", "Ville"]
const TAB_ICONS := ["tab0", "tab1", "tab3"]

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
var transition_state: NueesScenery.State
var clock := 0.0
var item_anim := 1.0
var list_anim := 1.0

func city_tabs() -> Array:
	return session.city.visible_building_skins()

func groups() -> Array:
	if layout.shows_buildings:
		return city_tabs()
	if layout.shows_pilots:
		return SkinCollection.PILOTS.keys()
	return layout.tower_tabs if layout.shows_towers else []

func group_key(i: int) -> String:
	return ["collection_", "pilot_", "building_"][layout.skin_tab] + str(i)

func selected() -> int:
	return [layout.tower_tab, layout.pilot_tab, layout.building_tab][layout.skin_tab]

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
		"serre": return "Serre de Luma"
		_ when slot in CityState.BUILDING_SKINS: return session.city.sites[CityState.BUILDING_SKINS[slot]].name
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
	if id.get_slice("_", 0) in HudLayout.CITY_TABS:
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

func draw_scenery(moving_art: ShopArt) -> void:
	if not session:
		return
	var plane := moving_art.canvas
	var full_view := layer in ["preview", "compare"]
	if transition_state == null or full_view:
		NueesScenery.draw_settled_shop(plane, plane.screen_area(), plane.screen_margin(), art.planet_texture, clock)
	if transition_state == null and not full_view and preview in layout.offers:
		_hero_image(moving_art)

func _right_header() -> void:
	if canvas.hover == "wardrobe":
		canvas.draw_rounded(base.wardrobe, 18, ShopArt.HOVER)
	art.mark("hanger", Vector2(1205, 73), 36, HudCanvas.CYAN)
	canvas.draw_label("Mes skins", 1239, 73, 26, HudCanvas.PAPER, true)
	var wallet: Rect2 = base.wallet
	canvas.draw_rounded(wallet, 29, ShopArt.HOVER if canvas.hover == "wallet" else Color("071b40"))
	canvas.draw_coin(Vector2(wallet.position.x + 30, 73), 39)
	canvas.draw_label(canvas.format_money(session.wallet.balance), wallet.get_center().x + 4, 73, 29, ShopArt.GOLD, false, wallet.size.x - 100)
	var plus := Vector2(wallet.end.x - 25, wallet.get_center().y)
	canvas.draw_circle(plus, 15, canvas._alpha(Color("234675")), true, -1, true)
	art.mark("plus", plus, 21, ShopArt.GOLD)
	canvas.draw_rect(Rect2(1179, 266, 685, 2), canvas._alpha(ShopArt.LINE))
	for i in TABS.size():
		var action := "tab_%d" % i
		var r: Rect2 = base[action]
		var x := r.get_center().x
		var active := i == layout.skin_tab
		art.mark(TAB_ICONS[i], Vector2(x, 174), 56)
		canvas.draw_label(TABS[i], x, 230, 25, HudCanvas.CYAN if active or action == canvas.hover else ShopArt.SOFT)
		if active or action == canvas.hover:
			canvas.draw_rounded(Rect2(x - 74, 263, 148, 5), 2, HudCanvas.CYAN if active else ShopArt.SOFT)

func _section_header() -> void:
	var title: String = ["Skins de la famille", "Tenues", "Apparences"][layout.skin_tab]
	canvas.draw_label(title, 1183, 314, 28, HudCanvas.PAPER, true)
	if layout.shows_towers:
		var family := layout.tower_tabs[selected()]
		if family == SkinCollection.DEFAULT_FAMILY:
			art.text("Tous inclus", 1860, 314, 22, ShopArt.MINT, 220, HORIZONTAL_ALIGNMENT_RIGHT)
			return
		var count := 0
		for id in layout.offers:
			if id in session.collection.owned:
				count += 1
		var total := layout.offers.size()
		art.text("%d / %d" % [count, total], 1860, 314, 22, HudCanvas.PAPER, 96, HORIZONTAL_ALIGNMENT_RIGHT)
		for i in total:
			canvas.draw_rounded(Rect2(1762 - (total - i) * 17, 309, 13, 10), 4, ShopArt.FAMILY_INK[family] if i < count else ShopArt.LINE)
		return
	var owned := 0
	for id in layout.offers:
		if SkinCollection.is_classic(id) or id in session.collection.owned:
			owned += 1
	var total := layout.offers.size()
	if owned == total:
		art.text("Toutes incluses", 1860, 314, 22, ShopArt.MINT, 240, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		art.text("%d / %d" % [owned, total], 1860, 314, 22, ShopArt.SOFT, 120, HORIZONTAL_ALIGNMENT_RIGHT)

func _collection_progress() -> void:
	var count := session.collection.tower_count()
	var next := session.city.research.next_constellation()
	var label := "%d / %d skins de tours achetés" % [count, next] if next else "Tous les modules découverts"
	canvas.draw_rounded(Rect2(36, 918, 384, 116), 24, Color("071b40dc"))
	canvas.draw_image(ResearchCanvas.ART.cat10, 78, 960, 50)
	canvas.draw_label("Constellations", 117, 946, 24, ShopArt.GOLD, true)
	canvas.draw_label(label, 117, 979, 19, HudCanvas.PAPER, true, 290)
	canvas.draw_meter(Rect2(59, 1007, 338, 8), float(count) / next if next else 1.0, ShopArt.MINT)

func _left_column() -> void:
	if layout.shows_towers:
		var family := layout.tower_tabs[selected()]
		var model := preview.get_slice("_", 0)
		var worn := session.collection.current(model)
		canvas.draw_label("Familles", 48, 148, 34, HudCanvas.PAPER, true)
		_collection_progress()
		for i in layout.tower_tabs.size():
			var group := layout.tower_tabs[i]
			var key := group_key(i)
			var r: Rect2 = base[key]
			var y := r.get_center().y
			var active := group == family
			if active:
				art.draw_active_card(r, 24)
			elif key == canvas.hover:
				canvas.draw_rounded(r, 24, ShopArt.HOVER)
			if not model.is_empty():
				var id := model + "_" + group
				art.picture(id, Rect2(r.position.x + 10, y - 36, 72, 72), 0)
				if id == worn:
					art.tick(Vector2(r.position.x + 72, y + 23), 23)
			var width := r.size.x - FAMILY_NAME_INSET - FAMILY_END_INSET
			canvas.draw_label(SkinCollection.FAMILIES[group], r.position.x + FAMILY_NAME_INSET, y,
					FAMILY_NAME_SIZE, ShopArt.GOLD if active else HudCanvas.PAPER, true, width)
		return
	if layout.shows_pilots:
		canvas.draw_label("Pilotes", 48, 162, 36, HudCanvas.PAPER, true)
		var equipped_pilot := SkinCollection.pilot_id(session.collection.current("pilote"))
		var list := groups()
		for i in list.size():
			var group: String = list[i]
			var key := group_key(i)
			var r: Rect2 = base[key]
			var y := r.get_center().y
			var active := i == selected()
			if active:
				art.draw_active_card(r, 24)
			elif key == canvas.hover:
				canvas.draw_rounded(r, 24, ShopArt.HOVER)
			art.picture(session.collection.pilot_outfit(group), Rect2(r.position.x + 14, y - 37, 74, 74), 37)
			if group == equipped_pilot:
				art.tick(Vector2(r.position.x + 76, y + 25), 24)
			canvas.draw_label(SkinCollection.PILOTS[group], r.position.x + 104, y, 24, ShopArt.GOLD if active else HudCanvas.PAPER, true, r.size.x - 122)
		return
	if layout.shows_buildings:
		canvas.draw_label("Bâtiments", 48, 148, 34, HudCanvas.PAPER, true)
		var list := groups()
		for i in list.size():
			var group: String = list[i]
			var key := group_key(i)
			var r: Rect2 = base[key]
			var y := r.get_center().y
			var active := i == selected()
			if active:
				art.draw_active_card(r, 24)
			elif key == canvas.hover:
				canvas.draw_rounded(r, 24, ShopArt.HOVER)
			art.picture(session.collection.current(group), Rect2(r.position.x + 12, y - 36, 72, 72), 0)
			canvas.draw_label(_subject(group), r.position.x + 98, y, 22, ShopArt.GOLD if active else HudCanvas.PAPER, true, r.size.x - 114)
		return

func _hero_image(illustrations: ShopArt) -> void:
	var plane := illustrations.canvas
	var r: Rect2 = base["preview_" + preview]
	var center_move := transition_state.shop_center_move if transition_state else 1.0
	var bob_y := -13.0 * (0.5 - 0.5 * cos(clock * PI / 4.2)) * center_move
	plane.draw_texture_rect(NueesScenery.SOCLE, Rect2(SHOWCASE_CENTER - 302.5, 198.0 + bob_y, 605.0, 549.0), false, plane._alpha(Color.WHITE))
	var arr_p := NueesScenery.spring(item_anim)
	var arr_dy := 26.0 * (1.0 - arr_p)
	var arr_scale := lerpf(0.88, 1.0, arr_p)
	var arr_a := clampf(item_anim / 0.55, 0.0, 1.0)
	var prev_alpha := plane._draw_alpha
	plane._draw_alpha = prev_alpha * arr_a
	var hero_center := r.get_center() + Vector2(0.0, bob_y + arr_dy)
	var hero_size := r.size * arr_scale
	var hero_box := Rect2(hero_center - hero_size * 0.5, hero_size)
	if layout.shows_pilots:
		illustrations.draw_pilot_medallion(preview, hero_box)
	else:
		illustrations.picture(preview, hero_box, 0)
	plane._draw_alpha = prev_alpha

func _hero() -> void:
	var ids := layout.offers.keys()
	var index := ids.find(preview)
	# Pendant le voyage, le portrait et les colonnes glissent l'un sur l'autre.
	if transition_state:
		_hero_image(art)
	var overline := display_name(preview).to_upper()
	var title := _subject(preview)
	canvas.draw_label(overline, SHOWCASE_CENTER, 790, 22, ShopArt.GOLD, false, 560)
	canvas.draw_label(title, SHOWCASE_CENTER, 856, 62, Color("15144038"), false, 580)
	canvas.draw_label(title, SHOWCASE_CENTER, 852, 62, HudCanvas.PAPER, false, 580)
	art.circle(base.previous, "previous", "left", true)
	art.circle(base.next, "next", "right", true)
	var dots_w := maxi(0, ids.size() - 1) * 22.0 + 33.0
	var x := SHOWCASE_CENTER - dots_w * 0.5
	var py: float = base.previous.get_center().y
	for i in ids.size():
		var w := 33.0 if i == index else 12.0
		canvas.draw_rounded(Rect2(x, py - 6.0, w, 12.0), 6, ShopArt.GOLD if i == index else Color("8192c7"))
		x += w + 10.0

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

func _card(id: String, order: int) -> void:
	var r: Rect2 = layout.offers[id]
	var prev_alpha := canvas._draw_alpha
	var ripple_dx := 0.0
	if list_anim < 0.999 and transition_state == null:
		var elapsed := list_anim * 0.65
		var p := NueesScenery.flow(NueesScenery.span(elapsed, 0.04 + order * 0.028, 0.44))
		ripple_dx = 48.0 * (1.0 - p)
		canvas._draw_alpha = prev_alpha * p
	if canvas._draw_alpha <= 0.004:
		canvas._draw_alpha = prev_alpha
		return
	var box := Rect2(r.position + Vector2(ripple_dx, 0.0), r.size)
	var x := box.position.x
	var y := box.get_center().y
	var active := id == preview
	if active:
		art.draw_active_card(box, 22)
	else:
		canvas.draw_rounded(box, 22, ShopArt.HOVER if canvas.hover == "pick_" + id else ShopArt.CARD_FILL)
	if layout.shows_pilots:
		art.picture(id, Rect2(x + 14, y - 35, 70, 70), 35)
	else:
		art.picture(id, Rect2(x + 12, y - 36, 72, 72), 0)
	var card_title := _subject(id) if layout.shows_towers else display_name(id)
	canvas.draw_label(card_title, x + 96, y - 15, 22, ShopArt.GOLD if active else HudCanvas.PAPER, true, 222)
	match status(id):
		"done", "selected":
			art.mark("check", Vector2(x + 104, y + 17), 18, ShopArt.MINT)
			canvas.draw_label("Équipé", x + 120, y + 17, 19, ShopArt.MINT, true)
		"active":
			canvas.draw_label("Inclus" if SkinCollection.is_classic(id) else "Possédé", x + 96, y + 17, 19, ShopArt.SOFT, true)
		_:
			if id in SkinCollection.CITY_REWARDS:
				canvas.draw_label("100 bonheur", x + 96, y + 17, 19, ShopArt.GOLD, true, 222)
			else:
				canvas.draw_coin(Vector2(x + 107, y + 17), 22)
				canvas.draw_label(canvas.format_money(_price(id)), x + 125, y + 17, 20, ShopArt.GOLD, true, 196)
	canvas._draw_alpha = prev_alpha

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
			canvas.draw_rounded(r, 20, ShopArt.EQUIPPED_FILL)
			art.mark("check", c - Vector2(56, 0), 28, ShopArt.EQUIPPED_INK)
			canvas.draw_label("Équipé", c.x + 18, c.y, 26, ShopArt.EQUIPPED_INK)
		"selected":
			art.button(r, key, "Retirer le skin", "undo")
		"active":
			art.button(r, key, "Équiper", "shirt", true)
		_:
			if preview in SkinCollection.CITY_REWARDS:
				canvas.draw_rounded(r, 20, Color("233f67"))
				canvas.draw_label("Ville entièrement reconstruite", c.x, c.y, 25, ShopArt.SOFT, false, r.size.x - 24)
				art.text("Bonheur : %d / %d" % [session.city.happiness.total, SkinCollection.CITY_REWARD_HAPPINESS],
					r.end.x - 3, r.position.y - 26, 21, ShopArt.GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)
				return
			var poor := state == "locked"
			if poor:
				canvas.draw_rounded(r, 20, Color("233f67"))
			else:
				art.draw_gold_cta(r, 20, canvas.hover == key)
			var ink := ShopArt.SOFT if poor else ShopArt.CTA_INK
			canvas.draw_label("Acheter", c.x - 54, c.y, 27, ink)
			canvas.draw_coin(c + Vector2(29, 0), 34)
			canvas.draw_label(canvas.format_money(_price(preview)), c.x + 86, c.y, 27, ink)
			if poor:
				art.text(missing(preview), r.end.x - 3, r.position.y - 26, 21, ShopArt.GOLD, 373, HORIZONTAL_ALIGNMENT_RIGHT)

func _look_rect(x: float, duo: bool) -> Rect2:
	var size := Vector2(740, 647) if duo else Vector2(858, 758)
	if layout.shows_pilots:
		size = Vector2.ONE * (560 if duo else 620)
	elif layout.shows_towers:
		size = Vector2(622, 600) if duo else Vector2(726, 698)
	var center := Vector2(x, 497 if duo else 466)
	return Rect2(center - size * .5, size)

func subject_rect(target_layer: String) -> Rect2:
	if target_layer == "compare":
		return _look_rect(1396, true)
	if target_layer == "preview":
		return _look_rect(960, false)
	return base["preview_" + preview]

func _look(id: String, x: float, duo: bool) -> void:
	var label := product_name(id) if layout.shows_pilots or layout.shows_towers else display_name(id)
	var box := _look_rect(x, duo)
	if layout.shows_pilots:
		art.draw_pilot_medallion(id, box)
	else:
		art.picture(id, box, 27, false, true)
	canvas.draw_label(label, x, 859, 32, HudCanvas.PAPER, false, 710)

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
	art.circle(areas.previous, "previous", "left", true)
	art.circle(areas.next, "next", "right", true)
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
	var free := CityState.PLAYABLE_TOWERS.size() + SkinCollection.PILOTS.size() + city_tabs().size()
	var owned := 0
	var total := 0
	for id: String in SkinCollection.PRICES:
		var slot := id.get_slice("_", 0)
		if slot in HudLayout.CITY_TABS and slot not in city_tabs():
			continue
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
			canvas.draw_rounded(Rect2(r.get_center().x - 113, 259, 226, 5), 2, HudCanvas.CYAN)
	for item in items.slice(bag_page * PAGE_SIZE, (bag_page + 1) * PAGE_SIZE):
		var key: String = ("slot_" if bag_tab == 0 else "owned_") + item
		var r: Rect2 = dialog[key]
		var slot: String = item.get_slice("_", 0)
		var worn := session.collection.current(slot)
		var id: String = item if bag_tab else worn
		var p := r.position + Vector2(76, 80)
		canvas.draw_frame(r, 22, ShopArt.HOVER if key == canvas.hover else ShopArt.CARD_FILL, HudCanvas.CYAN if key == canvas.hover else ShopArt.LINE)
		art.picture(id, Rect2(p - Vector2.ONE * 52, Vector2.ONE * 104), 19)
		if id == worn:
			art.tick(p + Vector2(44, 44), 31)
		var subject := _subject(id)
		var label := display_name(id)
		canvas.draw_label(subject, p.x + 76, p.y - 21, 22, ShopArt.SOFT, true, 276)
		canvas.draw_label(label, p.x + 76, p.y + 20, 29, HudCanvas.PAPER, true, 276)
		art.mark("right", Vector2(r.end.x - 30, p.y), 25, HudCanvas.CYAN)
	if items.size() > PAGE_SIZE:
		art.circle(dialog.bag_previous, "bag_previous", "left", true)
		art.circle(dialog.bag_next, "bag_next", "right", true)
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
	canvas._draw_alpha = 1.0
	canvas.move_draw(Vector2.ZERO)
	if layer in ["preview", "compare"]:
		canvas.draw_rect(canvas.screen_area(), Color("051335cc"))
		_showcase()
		if session.modal == "purchase":
			_popup()
		return
	var margin := canvas.screen_margin()
	var side_move := transition_state.shop_side_move if transition_state else 1.0
	var side_alpha := transition_state.shop_side_alpha if transition_state else 1.0
	var center_move := transition_state.shop_center_move if transition_state else 1.0
	var center_alpha := transition_state.shop_center_alpha if transition_state else 1.0
	var index := layout.offers.keys().find(preview)
	# 1. Bouton Retour (haut gauche, conservé)
	if side_alpha > 0.004:
		canvas._draw_alpha = side_alpha
		canvas.move_draw(Vector2(-margin.x - 280.0 * (1.0 - side_move), 0.0))
		art.circle(base.close, "back", "back")
	# 2. Colonne de gauche (Familles / Pilotes / Bâtiment / Bâtiments)
	if side_alpha > 0.004:
		canvas._draw_alpha = side_alpha
		canvas.move_draw(Vector2(-margin.x - 400.0 * (1.0 - side_move), 0.0))
		_left_column()
	# 3. Vitrine centrale (socle Nuées + aperçu + pagination)
	if index >= 0 and center_alpha > 0.004:
		canvas._draw_alpha = center_alpha
		canvas.move_draw(Vector2(0.0, 132.0 * (1.0 - center_move)))
		_hero()
	# 4. Catalogue de droite (Mes skins + Or conservés, onglets, grille 2 colonnes, actions)
	if side_alpha > 0.004:
		canvas._draw_alpha = side_alpha
		canvas.move_draw(Vector2(margin.x + 500.0 * (1.0 - side_move), 0.0))
		_right_header()
		_section_header()
		if index >= 0:
			var order := 0
			for id in layout.offers:
				_card(id, order)
				order += 1
			_actions(base)
		else:
			canvas.draw_label("Aucun skin disponible", 1521, 620, 29, ShopArt.SOFT)
	canvas._draw_alpha = 1.0
	canvas.move_draw(Vector2.ZERO)
	if notice and transition_state == null:
		var w := minf(920.0, art.text_width(notice, 24) + 96.0)
		var r := Rect2(SHOWCASE_CENTER - w * 0.5, 48.0, w, 62.0)
		canvas.draw_frame(r, 31, Color("071940ee"), ShopArt.MINT)
		art.tick(Vector2(r.position.x + 36.0, 79.0), 26.0)
		canvas.draw_label(notice, SHOWCASE_CENTER + 16.0, 79.0, 24, HudCanvas.PAPER, false, w - 78.0)
	if dialog and transition_state == null:
		_popup()

func _popup() -> void:
	canvas.draw_rect(canvas.screen_area(), Color("031030db"))
	canvas.draw_frame(panel, 34, Color("0e2550f5"), Color("76dbfb55"))
	art.circle(dialog.close, "back", "close")
	if session.modal == "purchase":
		_confirmation()
	elif layer == "wardrobe":
		_wardrobe()
	elif layer == "wallet":
		_wallet()
