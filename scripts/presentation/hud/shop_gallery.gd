extends "res://scripts/presentation/hud/shop_art.gd"
## Catalogue, aperçus et récapitulatif des apparences équipées.

const FORMAT := Vector2(1672, 941)
const SLOTS := ["luciole", "givre", "comete", "pilote", "serre", "technologie", "usine", "socle", "banque", "genetique"]
const TABS := ["Tours", "Pilotes", "Serre", "Ville"]

var _session: GameSession
var _layout: HudLayout
var _base: Dictionary
var _dialog := {}
var _panel: Rect2
var _layer := ""
var _preview := ""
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
		"socle": return "Socle"
		_ when slot in CityState.IDS: return CityView.NOMS[CityState.IDS.find(slot)]
	var tower := _session.game.level.tower(slot)
	return tower.display_name if tower else slot.capitalize()

func _name(id: String) -> String:
	if id.is_empty() or SkinCollection.is_classic(id):
		return "Classique"
	var tower := skin.tower_variant(id)
	if tower:
		return tower.resource_name if tower.resource_name else _subject(id)
	if id.get_slice("_", 0) in HudLayout.CITY_TABS:
		return CityView.COLLECTIONS[id.get_slice("_", 1)]
	return id.rsplit("_", true, 1)[1].capitalize()

func _product_name(id: String) -> String:
	if id in skin.forest:
		return _subject(id)
	return _subject(id) + " · " + _name(id)

func _coins(amount: int) -> String:
	var s := str(amount)
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, " ")
	return s

func _missing(id: String) -> String:
	var gap := SkinCollection.PRICES[id] - _session.wallet.balance
	return "Il manque %s pièce%s" % [_coins(gap), "" if gap == 1 else "s"]

func _cross(rect: Rect2, small := false) -> void:
	_box(rect, roundi(rect.size.x * 0.5), "normal", "back")
	var c := rect.get_center()
	for dir in [-1, 1]:
		var delta := Vector2(dir, 1) * (9 if small else 11)
		_line(c - delta, c + delta, MILK, 5)

func _button(rect: Rect2, key: String, text: String, mode: String, px: int) -> void:
	_box(rect, 22, mode, key)
	_text(text, rect.get_center().x, rect.get_center().y, px, INK if mode in ["active", "buy"] else MILK, rect.size.x - 26)

func _header() -> void:
	_icon("shop", Vector2(78, 44), 83)
	_text("Boutique de skins", 140, 45, 57, MILK, 820, HORIZONTAL_ALIGNMENT_LEFT, true)
	_button(_base.wardrobe, "wardrobe", "Mes skins", "normal", 32)
	_box(_base.wallet, 33, "normal", "wallet")
	_icon("coin", Vector2(1307, 44), 74)
	_text(_coins(_session.wallet.balance) + " or", 1397, 47, 42, GOLD, 130)
	var plus := Vector2(1486, 47)
	draw_circle(plus, 19, Color("7e49a9"), true, -1, true)
	draw_arc(plus, 19, 0, TAU, 48, Color("c898ef"), 2, true)
	for direction in [Vector2.RIGHT, Vector2.UP]:
		_line(plus - direction * 8, plus + direction * 8, MILK, 4)
	_cross(_base.close)
	_line(Vector2(33, 92), Vector2(1639, 92), Color("b976e6"), 3)
	for i in TABS.size():
		var key := "tab_%d" % i
		var rect: Rect2 = _base[key]
		var on := i == _layout.skin_tab
		_box(rect, 30, "active" if on else "normal", key)
		var x := rect.get_center().x - (_text_width(TABS[i], 43) + 116) * .5
		_icon(HudLayout.SKIN_TABS[i], Vector2(x + 47, 170), 100)
		_text(TABS[i], x + 116, 170, 43, INK if on else MILK, 249, HORIZONTAL_ALIGNMENT_LEFT, true)
	_line(Vector2(23, 249), Vector2(1649, 249), Color("74379d"), 2)

func _sidebar() -> void:
	if _layout.skin_tab == 2:
		return
	_line(Vector2(378, 263), Vector2(378, 911), Color("a05fca60"), 2)
	_text(["Collections", "Pilotes", "", "Bâtiments"][_layout.skin_tab], 36, 290, 40, Color("d39bff"), 324, HORIZONTAL_ALIGNMENT_LEFT, true)
	var groups := _groups()
	var pilot := SkinCollection.pilot_id(_session.collection.current("pilote"))
	for i in groups.size():
		var key := _group_key(i)
		var box: Rect2 = _base[key]
		var cy := box.get_center().y
		var on := i == _selected()
		var current: bool = _layout.shows_pilots and groups[i] == pilot
		if on:
			_box(box, 30, "selected", key)
		elif hover == key:
			_rounded(box, 28, Color("ffffff17"))
			_rounded(box, 28, Color("ffffff77"), 2)
		var lines: PackedStringArray
		var x := 123
		var px := 35
		if _layout.shows_towers:
			_icon(["bois", "minuit", "recif"][i], Vector2(83, cy), 112)
			lines = PackedStringArray([["Collection", "du bois"], ["Jardin de", "minuit"], ["Récif", "enchanté"]][i])
			x = 138
			px = 36
		else:
			var id: String = groups[i] if _layout.shows_pilots else _session.collection.current(groups[i])
			_picture(id, Rect2(33, cy - 37, 74, 74), 37)
			draw_arc(Vector2(70, cy), 37, 0, TAU, 64, MINT if on else Color("c493ed"), 3, true)
			lines = _subject(id).split(" ")
			if _layout.shows_buildings:
				px = 29
		for j in lines.size():
			var y := cy + (j - (lines.size() - 1) * 0.5) * px * 1.04
			_text(lines[j], x, y, px, MILK if on else WHITE, box.end.x - x - (40 if on or current else 18), HORIZONTAL_ALIGNMENT_LEFT, true)
		if current:
			_ticks(Vector2(335, cy), 30)
		elif on:
			draw_colored_polygon(PackedVector2Array([Vector2(334, cy - 13), Vector2(349, cy), Vector2(334, cy + 13)]), MINT)
	if _layout.shows_towers:
		for p: Vector3 in [Vector3(291,870,12), Vector3(170,775,8), Vector3(32,743,6), Vector3(58,802,10)]:
			_spark(Vector2(p.x, p.y), p.z)

func _cost(id: String, center: Vector2, width: float, px: int, right := false) -> void:
	var x := center.x
	if _status(id) in ["locked", "buy"]:
		var price := _coins(SkinCollection.PRICES[id])
		var w := _text_width(price, px)
		if right:
			x -= (w + px * 1.42) * 0.5
		_icon("coin", Vector2(x - w * .5 - px * .14, center.y - 2), px * 1.65)
		_text(price, x + px * .71, center.y, px, GOLD, width)
	else:
		var state := "Inclus" if SkinCollection.is_classic(id) else "Débloqué"
		_text(state, x, center.y, roundi(px * .80), MINT, width, HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_CENTER)

func _action_button(id: String, rect: Rect2, preview := false) -> void:
	var status := _status(id)
	var label := ""
	match status:
		"locked": label = "Retour à la boutique" if preview else _missing(id)
		"buy": label = "Acheter"
		"active": label = "Équiper"
		"done": label = "Équipé"
		"selected": label = "Remettre le classique"
	var mode := "normal" if status == "selected" or (preview and status == "locked") else status
	_box(rect, 22, mode, "skin_" + id)
	var c := rect.get_center()
	var sign := mode in ["locked", "done"]
	var narrow := rect.size.x < 300
	var px := 25 if narrow else 31
	if mode == "locked":
		px = 22 if narrow else 28
	elif status == "selected" and not preview:
		px = 26
	var limit := rect.size.x - ((54 if narrow else 71) if sign else 24)
	var extra := minf(44, rect.size.x * .127) if sign else 0.0
	if sign:
		var pos := c - Vector2(minf(_text_width(label, px), limit) * .5 + extra * .15, 0)
		if mode == "done":
			_ticks(pos, px)
		else:
			_glyph("lock", pos, px / 31.0)
	var ink := INK if status in ["buy", "active"] else (MINT if status == "done" else WHITE)
	_text(label, c.x + extra * .5, c.y, px, ink, limit, HORIZONTAL_ALIGNMENT_CENTER, true)

func _card(id: String) -> void:
	var box := _layout.offers[id]
	var slot := id.get_slice("_", 0)
	var equipped := _session.collection.current(slot) == id
	var city := _layout.shows_buildings
	var full := slot == "serre"
	var socle := slot == "socle"
	var r := 32 if city else 40
	var x := box.position.x
	var y := box.position.y
	var w := box.size.x
	var h := box.size.y
	var image_box := Rect2(x, y, w, 302 if city else (386 if full else 354))
	if socle:
		image_box = Rect2(x + 14, y + 31.75, 335, 188.5)
	_box(box, r, "worn" if equipped else "card")
	_picture(id, image_box, 21 if socle else r)
	var edge := MINT if equipped else (Color("ffe69f") if socle else Color("bc7fe0af"))
	_rounded(image_box.grow(1), 22 if socle else r, edge, 3)
	_rounded(box.grow(2), r + 2, MINT if equipped else Color("cf88f8"), 5)
	if hover == "preview_" + id:
		_rounded(image_box, 21 if socle else r, Color("ffffff19"))
		_rounded(image_box, 21 if socle else r, MILK, 2)
	if equipped:
		var c := Vector2(image_box.end.x, image_box.position.y) + Vector2(-1, 1) * (25 if socle else 34)
		var rad := 19 if socle else 22
		draw_circle(c, rad, Color("0c544f"), true, -1, true)
		draw_arc(c, rad, 0, TAU, 48, MINT, 3, true)
		_ticks(c, 25)
	if _layout.shows_towers and _layout.tower_tab != 0:
		var label := _subject(id)
		var tag := Rect2(x + 14, y + 15, _text_width(label, 22) + 34, 39)
		_rounded(tag, 15, Color("201037ed"))
		_rounded(tag, 15, Color("e6b3ff96"), 2)
		_text(label, tag.get_center().x, tag.get_center().y, 22, MINT, tag.size.x - 18, HORIZONTAL_ALIGNMENT_CENTER, true)
	if socle:
		_text(_name(id), x + 482, y + h * .221, 34, MILK, 230)
		_cost(id, Vector2(x + 482, y + h * .46), 227, 32)
	elif city:
		_text(_name(id), box.get_center().x, image_box.end.y + 33, 33, MILK, w - 34)
		_cost(id, Vector2(box.get_center().x, image_box.end.y + 83), w - 40, 31)
	else:
		var cy := image_box.end.y + (h - image_box.size.y - 105) * .5 + 7
		var reserve := w * .37
		if _status(id) in ["locked", "buy"]:
			reserve = _text_width(_coins(SkinCollection.PRICES[id]), 38) + 61
		_text(_name(id), x + 22, cy, 43 if full else 42, MILK, w - 56 - reserve, HORIZONTAL_ALIGNMENT_LEFT, true)
		_cost(id, Vector2(x + w - 22, cy), w * .36, 40 if full else 38, true)
	_action_button(id, _base["skin_" + id])

func _footer() -> void:
	if not _notice.is_empty():
		var length := minf(1570, _text_width(_notice, 29) + 88)
		var bar := Rect2(836 - length * .5, 838, length, 71)
		_rounded(bar, 33, Color("124846"))
		_rounded(bar, 33, MINT, 2)
		_ticks(bar.position + Vector2(34, 35), 26)
		_text(_notice, 853, 873, 29, MILK, length - 77)
		return
	var pilot := _session.collection.current("pilote")
	var tip: String = [
		"Mélange les collections et change de skin gratuitement après l’achat.",
		"%s porte la tenue %s. Équipe une tenue pour changer de pilote." % [_subject(pilot), _name(pilot)],
		"Ton solde d’or est conservé d’une carte à l’autre.",
		"Personnalise le socle et chaque bâtiment de ta ville.",
	][_layout.skin_tab]
	var x := 836 if _layout.skin_tab == 2 else 1018
	var length := minf(_text_width(tip, 30), 1182)
	_spark(Vector2(x - length * .5 - 27, 871), 33)
	_text(tip, x + 12, 870, 30, WHITE, 1182)

func _peek(id: String, confirm: bool) -> void:
	var y := _panel.position.y
	var w := _panel.size.x
	var wide := id.get_slice("_", 0) == "socle"
	var iw := (450 if confirm else 797) if wide else (257 if confirm else 433)
	var ih := iw * (941.0 / 1672 if wide else (.878 if id in skin.forest else 1.0))
	var box := Rect2(836 - iw * .5, y + (107 if confirm else (101 if wide else 109)), iw, ih)
	var state := _status(id)
	var price: int = SkinCollection.PRICES.get(id, 0)
	var balance := _session.wallet.balance
	_picture(id, box, 33)
	_rounded(box.grow(2), 35, MINT if state in ["done", "selected"] else Color("c98feb"), 4)
	if confirm:
		_text("Confirmer l’achat", 836, y + 54, 37, MILK, w - 142)
		_text(_product_name(id), 836, y + 412, 38, MILK, w - 75)
		_icon("coin", Vector2(774, y + 471), 62)
		_text(_coins(price) + " or", 862, y + 474, 36, GOLD, 310)
		var after := balance - price
		var budget := "Après l’achat, il te restera %s or." % _coins(after)
		if after < 0:
			budget = _missing(id)
		elif not _session.game.level.can_afford_tower(after):
			budget = "Il te restera %s or, trop peu pour acheter une tour." % _coins(after)
		_text(budget, 836, y + 534, 27, WHITE if after >= 0 else GOLD, w - 66)
		var slot := id.get_slice("_", 0)
		if skin.tower_variant(id) and not _session.city.can_build_tower(slot):
			_text("Ce skin ne débloque pas la tour à l’usine.", 836, y + 570, 23, GOLD, w - 66)
		_button(_dialog.back, "back", "Annuler", "normal", 29)
		_button(_dialog.confirm_skin, "confirm_skin", "Acheter et équiper", "buy" if after >= 0 else "locked", 31)
		return
	var title := _subject(id)
	if _layout.shows_towers:
		title = _layout.tower_tabs[_layout.tower_tab] + " · " + title
	_text(title, 836, y + 54, 30, MINT, w - 142)
	for key in ["previous", "next"]:
		var rect: Rect2 = _dialog[key]
		_box(rect, 33, "normal", key)
		_chevron(rect.get_center(), 1 if key == "next" else -1, 27)
	_text(_name(id), 836, y + 594, 46, MILK, w - 48)
	if state in ["buy", "locked"]:
		var extra := _missing(id) if state == "locked" else "Solde de %s or" % _coins(balance)
		_text("%s or   ·   %s" % [_coins(price), extra], 836, y + 655, 30, GOLD, w - 65)
	else:
		var info := "Débloqué" if price else "Inclus"
		if state in ["done", "selected"]:
			info += "   ·   Équipé"
		_text(info, 836, y + 654, 30, MINT, w - 48)
	_action_button(id, _dialog["skin_" + id], true)

func _wardrobe() -> void:
	_text("Mes skins", 836, 117, 52)
	_text("Apparences équipées", 836, 172, 28, MINT)
	for slot: String in SLOTS:
		var key := "slot_" + slot
		var rect: Rect2 = _dialog[key]
		var id := _session.collection.current(slot)
		var p := rect.position
		_rounded(rect, 22, Color("1b103c99"))
		_rounded(rect, 22, MINT if hover == key else Color("b390d077"), 2)
		if not id.is_empty():
			_picture(id, Rect2(p + Vector2(9, 7), Vector2(80, 80)), 16)
		else:
			var tower := _session.game.level.tower(slot)
			if tower:
				_preview_tower(skin.towers[slot], p + Vector2(49, 73), .47)
		var label := "Pilote" if slot == "pilote" else _subject(slot)
		var outfit := _product_name(id) if slot == "pilote" else _name(id)
		_text(label, p.x + 105, p.y + 29, 24, Color("dabbff"), 342, HORIZONTAL_ALIGNMENT_LEFT)
		_text(outfit, p.x + 105, p.y + 64, 27, MILK, 342, HORIZONTAL_ALIGNMENT_LEFT)
		_chevron(Vector2(rect.end.x - 27, rect.get_center().y), 1, 21, MINT)
	_button(_dialog.back, "back", "Retour à la boutique", "active", 32)

func _wallet() -> void:
	_icon("coin", Vector2(836, 295), 124)
	_text("Ton solde d’or", 836, 384, 44)
	_text(_coins(_session.wallet.balance) + " or", 836, 448, 38, GOLD, 580)
	_text("Gagne de l’or en terminant des vagues.", 836, 511, 28, WHITE, 650)
	_text("Tes commerces rapportent aussi de l’or à chaque vague.", 836, 553, 25, WHITE, 644)
	_button(_dialog.back, "back", "Retour à la boutique", "active", 31)

func _draw() -> void:
	if not _session or not visible:
		return
	draw_texture_rect(SKY, Rect2(Vector2.ZERO, FORMAT), false)
	if _layer != "wardrobe":
		_header()
		_sidebar()
		for id in _layout.offers:
			_card(id)
		if _layout.offers.is_empty():
			_text("Aucun skin disponible dans cette catégorie.", 1018, 532, 35)
		_footer()
	if _dialog:
		if _layer != "wardrobe":
			draw_rect(Rect2(Vector2.ZERO, FORMAT), Color("09051bcf"))
		_box(_panel, 45, "dialog")
		_cross(_dialog.close, true)
		if _session.modal == "purchase":
			_peek(_session.pending_skin, true)
		elif _layer == "preview":
			_peek(_preview, false)
		elif _layer == "wardrobe":
			_wardrobe()
		elif _layer == "wallet":
			_wallet()
