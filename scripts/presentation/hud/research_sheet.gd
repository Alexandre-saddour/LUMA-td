extends "res://scripts/presentation/hud/research_canvas.gd"
## La sélection change le contenu de la fiche. L’action principale reste fixe.

const TECH_PANEL := Rect2(1406, 139, 486, 909)
const WIDE_PANEL := Rect2(1342, 139, 550, 909)
var city_view: CityView
var _sheet_rect: Rect2
var _button_rect: Rect2
var _description_px := 23
var _session: GameSession
var _tech := "ARM_01"
var _tower := ""
var _from_catalog := false
var _tree := {}
var _first_link := ""
var _progress := ""
var _related_page := 0
var _related_ids: Array = []
var _current := ""
var _page := ""
var _requirements: Array = []
var _suggested: Array = []
var _following: Array = []
var _description := PackedStringArray()

func _include_step(id: String, path: Array[String]) -> void:
	if id in path:
		return
	for req in _research.missing(Research.TECH[id].req):
		_include_step(req, path)
	path.append(id)

func _path(id: String) -> Array[String]:
	var path: Array[String] = []
	for req in Research.TOWERS[id].req:
		_include_step(req, path)
	return path

func _arrange_sheet() -> void:
	_sheet_rect = TECH_PANEL if _page == "tech" else WIDE_PANEL
	var margin := 25 if _page == "tech" else 30
	var x := _sheet_rect.position.x + margin
	var width := _sheet_rect.size.x - 2 * margin
	_button_rect = Rect2(x, 934, width, 86)
	if not _current and not _tower:
		return
	var info: Dictionary = Research.TOWERS[_tower] if _tower else Research.entry(_current)
	var description: String = info.get("effect", info.get("desc", ""))
	_description_px = 23
	_description = _lines(description, _description_px, width - 2)
	while _page == "tech" and _description.size() > 4 and _description_px > 19:
		_description_px -= 1
		_description = _lines(description, _description_px, width - 2)
	_requirements = info.get("req", [])
	_suggested = info.get("towers", [])
	_related_ids = []
	_following = []
	var left := _research.missing(_path(_tower) if _tower else _requirements)
	_first_link = left[0] if left else ""
	if _tower:
		_progress = "%d recherches restantes" % left.size() if left else "Études terminées"
		_tree.tech_untrack = Rect2(980, 908, 44, 44)
		_tree.tech_return = _button_rect
		if left:
			_tree.tech_next = Rect2(x, 778, width, 73)
	else:
		if _current in Research.TECH:
			_suggested = _research.associated(_current)
			if not _suggested and _current != Research.FACTORY_UNLOCK:
				_following = Research.TECH.keys().filter(func(id): return _current in Research.TECH[id].req)
		if _current not in Research.MODULES:
			for id in Research.MODULES:
				if _current in Research.MODULES[id].req and _research.discovered(id):
					_related_ids.append(id)
		if _research.can_learn(_current) and _session.wallet.balance >= info.gold:
			_tree.tech_study = _button_rect
		elif _first_link and not _research.owns(_current):
			_tree.tech_required = _button_rect
	if _page != "tech":
		_tree.tech_zoom = Rect2(_sheet_rect.position.x + 5, 147, _sheet_rect.size.x - 10, 140)
	var y := 506
	for id in _requirements:
		_tree["tech_link_" + id] = Rect2(x, y, width, 61)
		y += 66
	y = maxi(y, 573)
	if _suggested:
		y += 42
		var step := minf(88, width / _suggested.size())
		for i in _suggested.size():
			_tree["tech_tower_" + _suggested[i]] = Rect2(x + i * step, y, step - 2, 72)
		y += 80
	if not _tower and _current == Research.FACTORY_UNLOCK:
		y += 122
	if _following:
		y += 39
		for id in _following:
			_tree["tech_link_" + id] = Rect2(x, y, width, 51)
			y += 56
	if _related_ids.size() > 6:
		_tree.tech_more = Rect2(_button_rect.end.x - 104, y, 104, 40)
	y += 45
	var column := (width + 4) * .5
	for i in mini(6, _related_ids.size() - _related_page * 6):
		var id: String = _related_ids[_related_page * 6 + i]
		_tree["tech_link_" + id] = Rect2(x + i % 2 * column, y + floori(i / 2.0) * 61, column - 4, 58)

func _section(title: String, top: int) -> void:
	var px := 22 if _page == "tech" else 24
	_label(title, _button_rect.position.x, top + 18, px, CYAN, true)
	var x := _button_rect.position.x + _width(title, px) + 15
	draw_rect(Rect2(x, top + 18, _button_rect.end.x - x, 2), Color("204578"))

func _row(key: String, id: String) -> void:
	var r: Rect2 = _tree[key]
	var y := r.get_center().y
	_box(r, key)
	_art(id, r.position + Vector2(30, r.size.y * .5), 46)
	var info := Research.entry(id)
	if id in Research.MODULES:
		var lines := _lines(info.name, 18, r.size.x - 62)
		for i in lines.size():
			_label(lines[i], r.position.x + 57, y + (i - (lines.size() - 1) * .5) * 19, 18, MINT if _research.owns(id) else PAPER, true, r.size.x - 62)
	else:
		_label(info.name, r.position.x + 63, y, 23, MINT if _research.owns(id) else PAPER, true, r.size.x - 116)
		_art(_status(id), Vector2(r.end.x - 32, y), 34)

func _action_button() -> void:
	var c := _button_rect.get_center()
	var module := _current in Research.MODULES
	if "tech_study" in _tree:
		_box(_button_rect, "tech_study", YELLOW, Color("fff396"), 18)
		_art("wrench" if module else "fiole", Vector2(_button_rect.position.x + 36, c.y), 39)
		_label("Fabriquer" if module else "Rechercher", _button_rect.position.x + 70, c.y, 32, NAVY, true, _button_rect.size.x - 205)
		draw_rect(Rect2(_button_rect.end.x - 120, 953, 3, 48), Color("6d571c75"))
		_coin(Vector2(_button_rect.end.x - 76, c.y), 40)
		_label(Research.entry(_current).gold, _button_rect.end.x - 35, c.y, 32, NAVY)
		return
	var title := "Or insuffisant"
	var action := ""
	if _tower:
		action = "tech_return"
		title = "Voir les tours" if _from_catalog else "Retour à la recherche"
	elif _research.owns(_current):
		_rounded(_button_rect, 18, Color("0c424e"))
		_art("ok", Vector2(c.x - 156, c.y), 39)
		_label("Module fabriqué" if module else "Recherche terminée", c.x + 23, c.y, 28, MINT, false, _button_rect.size.x - 66)
		return
	elif _first_link:
		action = "tech_required"
		title = "Voir le prérequis manquant"
	elif _current in Research.GEN and not _research.can_learn(_current):
		title = "En observation"
	_box(_button_rect, action, Color("124276"), Color("286399"), 18)
	_label(title, c.x, c.y, 28, CYAN, false, _button_rect.size.x - 20)

func _sheet() -> void:
	_box(_sheet_rect, "", NAVY, Color("396d9f"), 30)
	if not _current and not _tower:
		_art("helix" if _page == "lab" else "ARM_07", Vector2(1617, 425), 190)
		_paragraph("En attente d’une première rencontre." if _page == "lab" else "Change de filtre pour consulter un module.", Vector2(1617, 610), 420, 28)
		return
	var info: Dictionary = Research.TOWERS[_tower] if _tower else Research.entry(_current)
	var module := _current in Research.MODULES and not _tower
	var photo := Rect2(_sheet_rect.position.x + 2, 141, _sheet_rect.size.x - 4, 150)
	var outline := _contour(photo, 28)
	outline.resize(outline.size() / 2)
	outline.append(photo.end)
	outline.append(Vector2(photo.position.x, photo.end.y))
	var uv := PackedVector2Array()
	for p in outline:
		uv.append((p - photo.position) / photo.size)
	draw_colored_polygon(outline, Color.WHITE, uv, ART.assemblage if module else ART.fiche)
	if _tower:
		_tower_portrait(_tower, photo.get_center(), 142)
	else:
		_art(_current, photo.get_center(), 145 if "tech_zoom" in _tree and hover == "tech_zoom" else 133)
	if "tech_zoom" in _tree:
		draw_arc(Vector2(1840, 237), 13, 0, TAU, 30, CYAN if hover == "tech_zoom" else PAPER, 4, true)
		draw_line(Vector2(1850, 247), Vector2(1862, 259), PAPER, 4, true)
	_label(info.name, photo.get_center().x, 322, 35, PAPER, false, _button_rect.size.x)
	for i in _description.size():
		_label(_description[i], photo.get_center().x, 356 + i * (_description_px + 3), _description_px, LIGHT, false, _button_rect.size.x)
	var y := 506
	if _current in Research.GEN and not _tower:
		_section("Éliminations · " + info.mob, 463)
		var count: int = _research.kills[info.mob_id]
		_meter(Rect2(1373, 531, 350, 15), float(count) / info.kills, MINT)
		_label("%d / %d" % [count, info.kills], 1791, 537, 26, MINT)
	else:
		_section("Recherches requises", 463)
		if not _requirements:
			_art("ok", Vector2(_button_rect.position.x + 18, 535), 33)
			_label("Aucun prérequis", _button_rect.position.x + 50, 535, 24, LIGHT, true)
		for id in _requirements:
			_row("tech_link_" + id, id)
			y += 66
	y = maxi(y, 573)
	if _suggested:
		_section("Tours suggérées" if module else "Tours associées", y)
		for id in _suggested:
			var key: String = "tech_tower_" + id
			var rect: Rect2 = _tree[key]
			_box(rect, key)
			_tower_portrait(id, rect.get_center(), minf(70, rect.size.x))
		y += 122
	if not _tower and _current == Research.FACTORY_UNLOCK:
		_section("Bâtiment associé", y)
		var r := Rect2(_button_rect.position.x, y + 42, _button_rect.size.x, 72)
		_box(r, "")
		var icon := city_view.texture_apparence(_session.collection.current("usine"))
		_image(icon, r.position.x + 43, r.get_center().y, 64)
		_label("Usine", r.position.x + 89, r.get_center().y, 24, PAPER, true)
		var status := "À débloquer"
		if CityState.STRATEGIC.usine in _session.city.built:
			status = "Réparée"
		elif _research.owns(_current):
			status = "À réparer en ville"
		_label(status, r.end.x - 117, r.get_center().y, 21, CYAN, false, 210)
		y += 122
	if _following:
		_section("Recherches suivantes", y)
		for id in _following:
			_row("tech_link_" + id, id)
		y += 39 + 56 * _following.size()
	if _tower:
		_section("Prochaine recherche" if _first_link else "Études terminées", 738)
		if _first_link:
			_row("tech_next", _first_link)
	elif _related_ids:
		_section("Modules associés · %d" % _related_ids.size(), y)
		if "tech_more" in _tree:
			_box(_tree.tech_more, "tech_more")
			_label("%d / %d   ›" % [_related_page + 1, ceili(_related_ids.size() / 6.0)], _tree.tech_more.get_center().x, y + 20, 21)
		for id in _related_ids:
			if "tech_link_" + id in _tree:
				_row("tech_link_" + id, id)
	_action_button()
