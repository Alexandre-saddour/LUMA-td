extends "res://scripts/presentation/hud/research_sheet.gd"

const GROUPS := [
	[[4,3,1,2]], [[7,5,9],[8,11,6,13]], [[15,16,17,24],[20,18,22]],
	[[25,29,30,32,33],[27,26,34,31]], [[41,40,43],[35,39,44]], [[56,55]],
	[[67,69,71,68],[72,74,70,73]], [[75,80,83,77,81],[78,82,79,76,84]],
	[[85,88,91,94],[89,93,90,87,92]], [[100,102,101,103]]
]
const FILTERS := ["Tous", "Fabricables", "Acquis"]
var _known: Array = []
var _bestiary: Dictionary[String, Species] = {}
var _listed: Array = []
var _families: Array = []
var _family := ""
var _scope := 0
var _detail := false
var _diagram := {}
var _edges := []
var _filter_counts := []
var _specimen := ""
var _module := ""

var _studies_open := false
var _split_tree := false

func _arrange_lab() -> void:
	_known = Research.GEN.keys().filter(_research.discovered)
	# Une même sélection depuis le bestiaire, une étude ou un prérequis de l’atelier.
	_bestiary.clear()
	for species in Bestiary.species_by_id.values():
		if not _research.discovered(species.id):
			continue
		var key: String = species.id
		for id in _known:
			if Research.GEN[id].mob_id == species.id:
				key = id
				break
		_bestiary[key] = species
	if _specimen not in _bestiary:
		_specimen = _bestiary.keys()[0] if _bestiary else ""
	_current = _specimen
	_species = _bestiary.get(_specimen)
	if not _bestiary:
		_studies_open = false
		return
	var right := _stage_width() - STAGE_MARGIN
	if _known:
		_tree.tech_studies = Rect2(right - 226, 966, 226, 78)
		right -= 240
	_tree.tech_bestiary = Rect2(right - 260, 966, 260, 78)
	if _bestiary.size() > 1:
		_tree.tech_prev = Rect2(right - 498, 972, 66, 66)
		_tree.tech_next_item = Rect2(right - 340, 972, 66, 66)
	if _studies_open:
		var menu := _studies_rect()
		_tree.tech_studies_close = Rect2(_stage_width() - 108, menu.position.y + 22, 52, 52)
		for i in _known.size():
			_tree["tech_select_" + _known[i]] = Rect2(_stage_width() - 578, menu.position.y + 82 + i * 70, 526, 66)

func _studies_rect() -> Rect2:
	var menu_height := 96 + _known.size() * 70
	return Rect2(_stage_width() - 600, 938 - menu_height, 564, menu_height)

func _pod_center() -> Vector2:
	return Vector2(_stage_width() * .266, 510) if _studies_open else Vector2(_stage_width() * .5, 492)

func _pod_width() -> float:
	return 460.0 if _studies_open else 600.0

func _lab() -> void:
	if not _bestiary:
		_art("helix", Vector2(_stage_width() * .5, 422), 204)
		_label("Le laboratoire est prêt", _stage_width() * .5, 590, 44)
		_label("Rencontre un ennemi en combat pour ouvrir sa fiche dans le bestiaire.", _stage_width() * .5, 649, 27, LIGHT)
		return
	if not _studies_open:
		_image(PLANET, _stage_width() * .793, 232, 147)
	var center := _pod_center()
	var width := _pod_width()
	_art("terrarium", center, width)
	_creature(_species, center, width * .537)
	_art("flore", center, width)
	_art("astro", Vector2(46, 933), 19)
	_label("BOSS" if _species.boss else "ESPÈCE OBSERVÉE", 68, 933, 22, Color("ffe184"), true)
	var book: Rect2 = _tree.tech_bestiary
	var limit := book.position.x
	if _bestiary.size() > 1:
		var prev: Rect2 = _tree.tech_prev
		limit = prev.position.x
		_arrow(_tree.tech_prev, "tech_prev", -1, true)
		_arrow(_tree.tech_next_item, "tech_next_item", 1, true)
		_label("%d / %d" % [_bestiary.keys().find(_specimen) + 1, _bestiary.size()], prev.end.x + 46, 1005, 22, LIGHT)
	_label(_species.display_name, 36, 1000, 80, PAPER, true, limit - 56)
	_box(book, "tech_bestiary", Color("0b2856d9"), Color("6c98cc99"), 21)
	_art("livre", book.position + Vector2(32, 39), 35)
	_label("Bestiaire", book.position.x + 111, 1005, 26)
	_label("%d / %d" % [_bestiary.size(), Bestiary.species_by_id.size()], book.end.x - 47, 1005, 21, LIGHT)
	if not _known:
		return
	_box(_tree.tech_studies, "tech_studies", Color("0b2856d9"), CYAN if _studies_open else Color("6c98cc99"), 21)
	_image(STUDY_GRID, _stage_width() - 230, 1005, 30)
	_label("Études", _stage_width() - 167, 1005, 26)
	_label("%d / %d" % [_research.studies.size(), _known.size()], _stage_width() - 79, 1005, 21, LIGHT)
	if not _studies_open:
		return
	var menu := _studies_rect()
	_box(menu, "", Color("102754f7"), Color("436faa"), 28)
	_label("Études génétiques", _stage_width() - 573, menu.position.y + 43, 29, PAPER, true)
	_close_button(_tree.tech_studies_close, "tech_studies_close")
	for id in _known:
		var action: String = "tech_select_" + id
		var rect: Rect2 = _tree[action]
		var info: Dictionary = Research.GEN[id]
		_box(rect, action, Color("12517e") if id == _current else Color("193c6c99"), CYAN if id == _current else Color("193c6c99"), 15)
		var p := rect.position + Vector2(36, 33)
		_art(info.mob_id, p, 53)
		_label(info.mob, p.x + 45, p.y - 13, 24, PAPER, true, 376)
		var active: bool = id == _research.active_study
		_label(info.name, p.x + 45, p.y + 15, 20, LIGHT, true, 300 if active else 376)
		if active:
			var progress := "À valider" if _research.can_validate(id) else "%d / %d" % [_research.kills[info.mob_id], info.kills]
			_pill_count(progress, Rect2(rect.end.x - 128, p.y - 20, 116, 40), Color("10445a"), MINT, 21)
		else:
			_art(_status(id), Vector2(rect.end.x - 31, p.y), 30)

func _matches(id: String) -> bool:
	return _scope == 0 or (_research.can_learn(id) if _scope == 1 else _research.owns(id))

func _members(family: String) -> Array:
	return _listed.filter(func(id): return Research.MODULES[id].family == family)

func _arrange_shop() -> void:
	_listed = Research.MODULES.keys().filter(_research.discovered)
	_filter_counts = [_listed.size(), _listed.filter(_research.can_learn).size(), _listed.filter(_research.owns).size()]
	_families.clear()
	for info in Research.MODULES.values():
		if info.family not in _families:
			_families.append(info.family)
	var y := 136
	for i in _families.size():
		var parts := _members(_families[i])
		if not parts:
			continue
		if parts.any(_matches):
			_tree["tech_family_%d" % i] = Rect2(42, y, 306, 77)
		y += 90
	for i in 3:
		_tree["tech_filter_%d" % i] = Rect2(392 + (_stage_width() - 430) / 3 * i, 972, (_stage_width() - 430) / 3 - 8, 66)
	var options := _members(_family).filter(_matches)
	if not options:
		options = _listed.filter(_matches)
	if _module not in options:
		var ready := options.filter(_research.can_learn)
		_module = ready[0] if ready else (options[0] if options else "")
	_current = _module
	_diagram.clear()
	_edges.clear()
	_split_tree = false
	if not _module:
		return
	_family = Research.MODULES[_module].family
	_tree.tech_detail = Rect2(_stage_width() - 185, 128, 149, 64)
	if _detail:
		_tree.tech_prev = Rect2(_stage_width() - 335, 128, 64, 64)
		_tree.tech_next_item = Rect2(_stage_width() - 260, 128, 64, 64)
		_full_tree()
	else:
		var rows := []
		for batch in GROUPS[_families.find(_family)]:
			var row := []
			for n in batch:
				var id := "M%03d" % n
				if id in _listed and _matches(id):
					row.append(id)
			if row:
				rows.append(row)
		_split_tree = rows.size() > 1
		for i in rows.size():
			var inputs := []
			for id in rows[i]:
				for req in Research.MODULES[id].req:
					if req not in inputs:
						inputs.append(req)
			var single := rows.size() == 1
			_place_row(inputs, 360 if single else 260 + i * 360, 82 if single else 66, single and inputs.size() <= 4)
			_place_row(rows[i], 696 if single else 438 + i * 360, 120 if single else 89, true)
			_connect_row(rows[i], inputs)

func _full_tree() -> void:
	var levels := [[_module]]
	while true:
		var parents := []
		for id in levels.back():
			for req in Research.entry(id).get("req", []):
				if req not in parents:
					parents.append(req)
		if not parents:
			break
		levels.append(parents)
	levels.reverse()
	for i in levels.size():
		_place_row(levels[i], lerpf(280, 816, float(i) / maxi(1, levels.size() - 1)), 130 if i == levels.size() - 1 else 82, true)
		if i:
			_connect_row(levels[i], levels[i - 1])

func _place_row(ids: Array, y: float, size: float, caption: bool) -> void:
	var step := minf(292 if not _wide else 395, (_stage_width() - 424) / maxi(1, ids.size()))
	for i in ids.size():
		var p := Vector2(390 + (_stage_width() - 424) * .5 + (i - (ids.size() - 1) * .5) * step, y)
		var key := "tech_pin_%d" % _diagram.size()
		var width := step - 6 if caption else minf(step, size)
		var span := minf(size, width)
		_diagram[key] = {"id": ids[i], "p": p, "size": span, "caption": caption}
		_tree[key] = Rect2(p.x - width * .5, y - span * .5, width, span + (60 if caption else 0))

func _connect_row(row: Array, inputs: Array) -> void:
	var nodes := _diagram.values()
	for i in row.size():
		for req in Research.entry(row[i]).get("req", []):
			var index := inputs.find(req)
			if index >= 0:
				_edges.append([nodes[nodes.size() - row.size() - inputs.size() + index], nodes[nodes.size() - row.size() + i]])

func _shop() -> void:
	_rounded(Rect2(36, 126, 324, 918), 27, Color("071e45bd"))
	var y := 136
	for i in _families.size():
		var parts := _members(_families[i])
		if not parts:
			continue
		var key := "tech_family_%d" % i
		var chosen: bool = _family == _families[i] and not _module.is_empty()
		if chosen or hover == key:
			_box(Rect2(42, y, 306, 77), key, Color("12517e"), CYAN, 17)
		_art("cat%d" % i, Vector2(77, y + 38), 43, 1.0 if key in _tree else .5)
		var lines := _lines(_families[i], 21, 184)
		for j in lines.size():
			_label(lines[j], 111, y + 38 + (j - (lines.size() - 1) * .5) * 23, 21, PAPER if key in _tree else LIGHT, true, 184)
		var count := "%d/%d" % [parts.filter(_research.owns).size(), parts.size()]
		_label(count, 325, y + 38, 21, Color("9be4e9"), false, 52)
		y += 90
	_rounded(Rect2(386, 966, _stage_width() - 422, 78), 27, Color("091f47df"))
	for i in 3:
		var key := "tech_filter_%d" % i
		var r: Rect2 = _tree[key]
		if i == _scope or hover == key:
			_rounded(r, 20, Color("164f7e"))
		_art(["plan", "disponible", "acquis"][i], r.position + Vector2(37, 33), 31)
		_label("%s  %d" % [FILTERS[i], _filter_counts[i]], r.get_center().x + 14, 1005, 23, CYAN if i == _scope else PAPER, false, 214)
	if not _module:
		_art("ARM_07", Vector2(390 + (_stage_width() - 424) * .5, 460), 165)
		_label("Aucun module à fabriquer" if _scope == 1 else "Aucun module acquis", 390 + (_stage_width() - 424) * .5, 615, 33)
		return
	_art("cat%d" % _families.find(_family), Vector2(408, 160), 43)
	_label(Research.MODULES[_module].name if _detail else _family, 449, 160, 30, PAPER, true, 490 if _detail else 650)
	_box(_tree.tech_detail, "tech_detail", Color("143f77"), Color("38709c"), 19)
	_label("Arbre" if _detail else "Détail", _tree.tech_detail.get_center().x, 160, 25, LIGHT)
	if _detail:
		_arrow(_tree.tech_prev, "tech_prev", -1, true)
		_arrow(_tree.tech_next_item, "tech_next_item", 1, true)
	if _split_tree:
		draw_dashed_line(Vector2(400, 559), Vector2(_stage_width() - 45, 559), Color("b6d6ff42"), 1.5, 5)
	var focus_id: String = _diagram[hover].id if hover in _diagram else _module
	for edge in _edges:
		var a: Vector2 = edge[0].p + Vector2(0, edge[0].size * .5 + (48 if edge[0].caption else 0))
		var b: Vector2 = edge[1].p - Vector2(0, edge[1].size * .5)
		var hot: bool = _detail or edge[1].id == focus_id or edge[0].id == focus_id
		var path := PackedVector2Array()
		var mid := (a.y + b.y) * .5
		for j in 33:
			path.append(a.bezier_interpolate(Vector2(a.x, mid), Vector2(b.x, mid), b, j / 32.0))
		draw_polyline(path, Color("092952"), 7, true)
		draw_polyline(path, (MINT if _research.owns(edge[0].id) else Color("ffe184")) if hot else Color("81aeda"), 3.8 if hot else 2.8, true)
	for key in _diagram:
		var node: Dictionary = _diagram[key]
		var p: Vector2 = node.p
		var id: String = node.id
		var active: bool = id == _module or hover == key
		_medal(id, p, node.size, active, id in Research.MODULES[_module].req)
		if node.caption:
			var w: float = _tree[key].size.x
			var px := 21
			var lines := _lines(Research.entry(id).name, px, w - 12)
			while lines.size() > 2 and px > 17:
				px -= 1
				lines = _lines(Research.entry(id).name, px, w - 12)
			var height := minf(53, lines.size() * 23 + 9)
			var rect := Rect2(p.x - w * .5, p.y + node.size * .5 + 6, w, height)
			if active or id in Research.MODULES:
				_rounded(rect.grow(-2), 11, ACTION_COLOR if active else Color("071e47ac"))
			for i in lines.size():
				_label(lines[i], p.x, rect.get_center().y + (i - (lines.size() - 1) * .5) * (px + 1), px, NAVY if active else PAPER, false, w - 10)
	if hover in _diagram and not _diagram[hover].caption:
		var node: Dictionary = _diagram[hover]
		var x := clampf(node.p.x, 560, _stage_width() - 206)
		_pill_count(Research.entry(node.id).name, Rect2(x - 170, node.p.y - 77, 340, 37), NAVY, PAPER, 21)
