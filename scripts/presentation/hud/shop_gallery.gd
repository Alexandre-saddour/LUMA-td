extends "res://scripts/presentation/hud/shop_art.gd"
## Catalogue, aperçus et récapitulatif des apparences équipées.

const FORMAT := Vector2(1672, 941)
const SLOTS := ["luciole", "givre", "comete", "pilote", "serre", "technologie", "usine", "genetique"]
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
		_ when slot in CityState.STRATEGIC: return _session.city.sites[CityState.STRATEGIC[slot]].name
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

func _missing(id: String) -> String:
	var gap := SkinCollection.PRICES[id] - _session.wallet.balance
	return "Il manque %s pièce%s" % [_money(gap), "" if gap == 1 else "s"]

func _button(rect: Rect2, key: String, text: String, mode: String, px: int) -> void:
	_box(rect, 16, mode, key)
	_text(text, rect.get_center().x, rect.get_center().y, px, NAVY if mode in ["active", "buy"] else PAPER, rect.size.x - 26)

func _header() -> void:
	_symbol("tee", 50, 33, 56)
	_text("Boutique de skins", 128, 62, 46, PAPER, 785, HORIZONTAL_ALIGNMENT_LEFT)
	_button(_base.wardrobe, "wardrobe", "Mes skins", "normal", 30)
	_box(_base.wallet, 16, "normal", "wallet")
	_symbol("or", 1243, 39, 44)
	_text(_money(_session.wallet.balance) + " or", 1386, 62, 33, YELLOW, 174)
	_symbol("unplus", 1482, 41, 40)
	_close_button(_base.close)
	for i in TABS.size():
		var key := "tab_%d" % i
		var rect: Rect2 = _base[key]
		var on := i == _layout.skin_tab
		_box(rect, 16, "selected" if on else "normal", key)
		var c := rect.get_center()
		var x := c.x - (_text_width(TABS[i], 34) + 77) * 0.5
		_icon(HudLayout.SKIN_TABS[i], Vector2(x + 32, c.y), 68)
		_text(TABS[i], x + 77, c.y, 34, CYAN if on else PAPER, 245, HORIZONTAL_ALIGNMENT_LEFT)

func _subtabs() -> void:
	var groups := _groups()
	for i in groups.size():
		var key := _group_key(i)
		var rect: Rect2 = _base[key]
		var c := rect.get_center()
		var on := i == _selected()
		var name := ""
		_box(rect, 16, "selected" if on else "normal", key)
		if _layout.shows_buildings:
			name = _subject(groups[i])
		elif _layout.shows_towers:
			name = groups[i]
		else:
			name = SkinCollection.PILOTS[groups[i]]
		var image_width := 0 if _layout.shows_buildings else 66
		var limit := rect.size.x - 24 - image_width
		var x := c.x - (minf(_text_width(name, 28), limit) + image_width) * 0.5
		if _layout.shows_pilots:
			var id := _session.collection.pilot_outfit(groups[i])
			_picture(id, Rect2(x, c.y - 26, 52, 52), 26)
			draw_arc(Vector2(x + 26, c.y), 26, 0, TAU, 48, CYAN if on else EDGE, 2, true)
			if groups[i] == SkinCollection.pilot_id(_session.collection.current("pilote")):
				var badge := Vector2(x + 46, c.y + 16)
				draw_circle(badge, 11, CYAN, true, -1, true)
				_ticks(badge, 14)
		elif _layout.shows_towers:
			_icon(["bois", "minuit", "recif"][i], Vector2(x + 25, c.y), 62)
		_text(name, x + image_width, c.y, 28, CYAN if on else PAPER, limit, HORIZONTAL_ALIGNMENT_LEFT)

func _cost(id: String, center: Vector2, width: float, px: int) -> void:
	if _status(id) in ["locked", "buy"]:
		var price := _money(SkinCollection.PRICES[id])
		var w := _text_width(price, px)
		_coin(center - Vector2(w * 0.5 + 6, 0), px * 1.1)
		_text(price, center.x + px * 0.55 + 6, center.y, px, YELLOW, width)
	else:
		var state := "Inclus" if SkinCollection.is_classic(id) else "Débloqué"
		_text(state, center.x, center.y, px - 4, CYAN, width)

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
	_box(rect, 16, mode, "skin_" + id)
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
	var ink := NAVY if mode in ["buy", "active", "done"] else PAPER
	_text(label, c.x + extra * .5, c.y, px, ink, limit, HORIZONTAL_ALIGNMENT_CENTER)

func _card(id: String) -> void:
	var box := _layout.offers[id]
	var slot := id.get_slice("_", 0)
	var equipped := _session.collection.current(slot) == id
	var city := _layout.shows_buildings
	var center := box.get_center()
	var compact := _layout.shows_pilots or _layout.shows_towers
	var height := box.size.y - (169 if compact else 213)
	var picture := Rect2(box.position + Vector2(10, 10), Vector2(box.size.x - 20, height))
	_box(box, 22, "worn" if equipped else "card", "preview_" + id)
	_picture(id, picture, 16)
	if hover == "preview_" + id:
		_highlight(picture, hover)
	if _layout.shows_towers and _layout.tower_tab != 0:
		var label := _subject(id)
		var tag := Rect2(picture.position + Vector2(12, 12), Vector2(_text_width(label, 22) + 32, 38))
		_frame(tag, 12, NAVY, EDGE)
		_text(label, tag.get_center().x, tag.get_center().y, 22, CYAN)
	var width := box.size.x - 34
	if compact:
		var y := box.end.y - 125
		_text(_name(id), box.position.x + 23, y, 31, PAPER, width - 122, HORIZONTAL_ALIGNMENT_LEFT)
		_cost(id, Vector2(box.end.x - 79, y), 111, 28)
	else:
		_text(_name(id), center.x, box.end.y - 169, 33 if city else 35, PAPER, width)
		_cost(id, Vector2(center.x, box.end.y - 124), width, 29)
	_action_button(id, _base["skin_" + id])

func _footer() -> void:
	if not _notice.is_empty():
		var width := minf(1540, _text_width(_notice, 28) + 90)
		var bar := Rect2(836 - width * 0.5, 850, width, 67)
		_frame(bar, 16, CYAN, CYAN)
		_ticks(bar.position + Vector2(37, 33), 25)
		_text(_notice, 854, 884, 28, NAVY, width - 78)
		return
	var pilot := _session.collection.current("pilote")
	var tip: String = [
		"Mélange les collections et change de skin gratuitement après l’achat.",
		"%s porte la tenue %s. Équipe une tenue pour changer de pilote." % [_subject(pilot), _name(pilot)],
		"Ton solde d’or est conservé d’une carte à l’autre.",
		"Chaque skin apparaît sur son bâtiment une fois réparé.",
	][_layout.skin_tab]
	var length := minf(_text_width(tip, 27), 1420)
	_symbol("astro", 806 - length * 0.5, 866, 34)
	_text(tip, 860, 883, 27, Color("f9e895"), 1420)

func _peek(id: String, confirm: bool) -> void:
	var y := _panel.position.y
	var w := _panel.size.x
	var iw := 257 if confirm else 433
	var ih := iw * (.878 if id in skin.forest else 1.0)
	var box := Rect2(836 - iw * .5, y + (107 if confirm else 109), iw, ih)
	var state := _status(id)
	var price: int = SkinCollection.PRICES.get(id, 0)
	var balance := _session.wallet.balance
	_picture(id, box, 33)
	_rounded(box.grow(2), 35, CYAN if state in ["done", "selected"] else EDGE, 4)
	if confirm:
		_text("Confirmer l’achat", 836, y + 54, 37, PAPER, w - 142)
		_text(_product_name(id), 836, y + 412, 38, PAPER, w - 75)
		_icon("coin", Vector2(774, y + 471), 62)
		_text(_money(price) + " or", 862, y + 474, 36, YELLOW, 310)
		var after := balance - price
		var budget := "Après l’achat, il te restera %s or." % _money(after)
		if after < 0:
			budget = _missing(id)
		elif not _session.game.level.can_afford_tower(after):
			budget = "Il te restera %s or, trop peu pour acheter une tour." % _money(after)
		_text(budget, 836, y + 534, 27, PAPER if after >= 0 else YELLOW, w - 66)
		var slot := id.get_slice("_", 0)
		if skin.tower_variant(id) and not _session.city.can_build_tower(slot):
			_text("Ce skin ne débloque pas la tour à l’usine.", 836, y + 570, 23, YELLOW, w - 66)
		_button(_dialog.back, "back", "Annuler", "normal", 29)
		_button(_dialog.confirm_skin, "confirm_skin", "Acheter et équiper", "buy" if after >= 0 else "locked", 31)
		return
	var title := _subject(id)
	if _layout.shows_towers:
		title = _layout.tower_tabs[_layout.tower_tab] + " · " + title
	_text(title, 836, y + 54, 30, CYAN, w - 142)
	for key in ["previous", "next"]:
		var rect: Rect2 = _dialog[key]
		_box(rect, 33, "normal", key)
		_chevron(rect.get_center(), 1 if key == "next" else -1, 27)
	_text(_name(id), 836, y + 594, 46, PAPER, w - 48)
	if state in ["buy", "locked"]:
		var extra := _missing(id) if state == "locked" else "Solde de %s or" % _money(balance)
		_text("%s or   ·   %s" % [_money(price), extra], 836, y + 655, 30, YELLOW, w - 65)
	else:
		var info := "Débloqué" if price else "Inclus"
		if state in ["done", "selected"]:
			info += "   ·   Équipé"
		_text(info, 836, y + 654, 30, CYAN, w - 48)
	_action_button(id, _dialog["skin_" + id], true)

func _wardrobe() -> void:
	_text("Mes skins", 836, 117, 52)
	_text("Apparences équipées", 836, 172, 28, CYAN)
	for slot: String in SLOTS:
		var key := "slot_" + slot
		var rect: Rect2 = _dialog[key]
		var id := _session.collection.current(slot)
		var p := rect.position
		_rounded(rect, 22, Color("103563"))
		_rounded(rect, 22, CYAN if hover == key else EDGE, 2)
		if not id.is_empty():
			_picture(id, Rect2(p + Vector2(9, 7), Vector2(80, 80)), 16)
		else:
			var tower := _session.game.level.tower(slot)
			if tower:
				_preview_tower(skin.towers[slot], p + Vector2(49, 73), .47)
		var label := "Pilote" if slot == "pilote" else _subject(slot)
		var outfit := _product_name(id) if slot == "pilote" else _name(id)
		_text(label, p.x + 105, p.y + 29, 24, PALE, 342, HORIZONTAL_ALIGNMENT_LEFT)
		_text(outfit, p.x + 105, p.y + 64, 27, PAPER, 342, HORIZONTAL_ALIGNMENT_LEFT)
		_chevron(Vector2(rect.end.x - 27, rect.get_center().y), 1, 21, CYAN)
	_button(_dialog.back, "back", "Retour à la boutique", "active", 32)

func _wallet() -> void:
	_icon("coin", Vector2(836, 295), 124)
	_text("Ton solde d’or", 836, 384, 44)
	_text(_money(_session.wallet.balance) + " or", 836, 448, 38, YELLOW, 580)
	_text("Gagne de l’or en terminant des vagues.", 836, 511, 28, PAPER, 650)
	_text("Chaque lieu réparé rapporte de l’or par vague réussie.", 836, 553, 25, PAPER, 644)
	_button(_dialog.back, "back", "Retour à la boutique", "active", 31)

func _draw() -> void:
	if not _session or not visible:
		return
	draw_rect(Rect2(-position / scale, Vector2(1920, 1080) / scale), SHADE)
	if _layer != "wardrobe":
		_surface(Rect2(Vector2.ZERO, FORMAT))
		_header()
		_subtabs()
		for id in _layout.offers:
			_card(id)
		if _layout.offers.is_empty():
			_text("Aucun skin disponible dans cette catégorie.", 836, 532, 35)
		_footer()
	if _dialog:
		if _layer != "wardrobe":
			draw_rect(Rect2(Vector2.ZERO, FORMAT), SHADE)
		_box(_panel, 45, "dialog")
		_close_button(_dialog.close)
		if _session.modal == "purchase":
			_peek(_session.pending_skin, true)
		elif _layer == "preview":
			_peek(_preview, false)
		elif _layer == "wardrobe":
			_wardrobe()
		elif _layer == "wallet":
			_wallet()
