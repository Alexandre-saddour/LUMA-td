extends "res://scripts/presentation/hud/research_sheet.gd"

const GROUPS := [
	[[4,3,1,2]], [[7,5,9],[8,11,6,13]], [[15,16,17,24],[20,18,22]],
	[[25,29,30,32,33],[27,26,34,31]], [[41,40,43],[35,39,44]], [[56,55]],
	[[67,69,71,68],[72,74,70,73]], [[75,80,83,77,81],[78,82,79,76,84]],
	[[85,88,91,94],[89,93,90,87,92]], [[100,102,101]]
]
const FILTERS := ["Tous", "Fabricables", "Fabriqués"]
var _known: Array = []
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

func _arrange_lab() -> void:
	_known = Research.GEN.keys().filter(_research.discovered)
	if _specimen not in _known:
		_specimen = _known[0] if _known else ""
	_current = _specimen
	if _known.size() > 1:
		_tree.tech_prev = Rect2(95, 862, 66, 66)
		_tree.tech_next_item = Rect2(521, 862, 66, 66)
	for i in _known.size():
		_tree["tech_select_" + _known[i]] = Rect2(631 + i % 2 * 350, 234 + floori(i / 2.0) * 142, 340, 128)

func _lab_legend() -> void:
	_box(Rect2(318, 973, 922, 70), "", Color("082755ed"), Color("3475b4"), 24)
	var labels := ["À étudier", "En observation", "Étudié"]
	for i in 3:
		_art(["disponible", "attente", "acquis"][i], Vector2(365 + 315 * i, 1008), 38)
		_label(labels[i], 397 + 315 * i, 1008, 24, PAPER, true)

func _lab() -> void:
	if not _known:
		_art("helix", Vector2(685, 409), 216)
		_label("Le laboratoire est prêt", 685, 598, 46)
		_label("Rencontre une espèce en combat pour commencer son étude.", 685, 660, 28, LIGHT)
		return
	var study: Dictionary = Research.GEN[_specimen]
	_art("helix", Vector2(165, 165), 52)
	_label("Espèce observée", 359, 165, 35)
	_box(Rect2(631, 130, 690, 70), "", NAVY, CYAN)
	_art("chimie", Vector2(750, 165), 51)
	_label("Études génétiques", 956, 165, 33, CYAN)
	_pill_count("%d / %d" % [_research.studies.size(), _known.size()], Rect2(1140, 144, 106, 42), Color("104477"))
	var center := Vector2(341, 533)
	_art("terrarium", center, 528)
	_art(study.mob_id, center, 293)
	_art("flore", center, 528)
	_label(study.mob, 341, 895, 43)
	if _known.size() > 1:
		_arrow(_tree.tech_prev, "tech_prev", -1, true)
		_arrow(_tree.tech_next_item, "tech_next_item", 1, true)
	for id in _known:
		var action: String = "tech_select_" + id
		var r: Rect2 = _tree[action]
		var p := r.position + Vector2(0, 64)
		var info: Dictionary = Research.GEN[id]
		_box(r, action, Color("105080") if id == _current else NAVY, CYAN if id == _current else Color("3475b4"), 21)
		_art(info.mob_id, p + Vector2(52, 0), 86)
		_art(_status(id), p + Vector2(78, 28), 32)
		_label(info.mob, p.x + 103, p.y - 20, 26, PAPER, true, 165)
		_label(info.name, p.x + 103, p.y + 21, 20, LIGHT, true, 225)
		_art(id, p + Vector2(299, -22), 49)
	_lab_legend()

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
	var y := 221
	for i in _families.size():
		var parts := _members(_families[i])
		if not parts:
			continue
		if parts.any(_matches):
			_tree["tech_family_%d" % i] = Rect2(31, y, 336, 77)
		y += 80
	for i in 3:
		_tree["tech_filter_%d" % i] = Rect2(390 + 314 * i, 958, 303, 72)
	var options := _members(_family).filter(_matches)
	if not options:
		options = _listed.filter(_matches)
	if _module not in options:
		var ready := options.filter(_research.can_learn)
		_module = ready[0] if ready else (options[0] if options else "")
	_current = _module
	_diagram.clear()
	_edges.clear()
	if not _module:
		return
	_family = Research.MODULES[_module].family
	_tree.tech_detail = Rect2(1155, 144, 164, 64)
	if _detail:
		_tree.tech_prev = Rect2(1002, 144, 64, 64)
		_tree.tech_next_item = Rect2(1075, 144, 64, 64)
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
		for i in rows.size():
			var inputs := []
			for id in rows[i]:
				for req in Research.MODULES[id].req:
					if req not in inputs:
						inputs.append(req)
			var single := rows.size() == 1
			_place_row(inputs, 374 if single else 288 + i * 350, 94 if single else 77, single and inputs.size() <= 6)
			_place_row(rows[i], 682 if single else 454 + i * 350, 154 if single else 115, true)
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
		_place_row(levels[i], lerpf(294, 809, float(i) / maxi(1, levels.size() - 1)), 135 if i == levels.size() - 1 else 90, true)
		if i:
			_connect_row(levels[i], levels[i - 1])

func _place_row(ids: Array, y: float, size: float, caption: bool) -> void:
	var step := minf(303, 930.0 / maxi(1, ids.size()))
	for i in ids.size():
		var p := Vector2(854 + (i - (ids.size() - 1) * .5) * step, y)
		var key := "tech_pin_%d" % _diagram.size()
		var width := step - 6 if caption else minf(step, size)
		_diagram[key] = {"id": ids[i], "p": p, "size": minf(size, width), "caption": caption}
		_tree[key] = Rect2(p.x - width * .5, y - size * .5, width, size + (54 if caption else 0))

func _connect_row(row: Array, inputs: Array) -> void:
	var nodes := _diagram.values()
	for i in row.size():
		for req in Research.entry(row[i]).get("req", []):
			var index := inputs.find(req)
			if index >= 0:
				_edges.append([nodes[nodes.size() - row.size() - inputs.size() + index], nodes[nodes.size() - row.size() + i]])

func _shop() -> void:
	_box(Rect2(20, 130, 358, 905), "", NAVY, Color("3475b4"), 22)
	_art("livre", Vector2(111, 174), 47)
	_label("Familles", 228, 174, 33)
	var y := 221
	for i in _families.size():
		var parts := _members(_families[i])
		if not parts:
			continue
		var key := "tech_family_%d" % i
		var chosen: bool = _family == _families[i] and not _module.is_empty()
		_box(Rect2(31, y, 336, 77), key, Color("105080") if chosen else Color("103563"), CYAN if chosen else Color("28568b"))
		_art("cat%d" % i, Vector2(70, y + 38), 56)
		var lines := _lines(_families[i], 21, 179)
		for j in lines.size():
			_label(lines[j], 108, y + 38 + (j - (lines.size() - 1) * .5) * 23, 21, PAPER if key in _tree else LIGHT, true, 180)
		var count := str(parts.filter(_matches).size()) if _scope else "%d/%d" % [parts.filter(_research.owns).size(), parts.size()]
		_pill_count(count, Rect2(293, y + 21, 65, 36), NAVY, MINT if key in _tree else LIGHT, 19)
		y += 80
	for i in 3:
		var key := "tech_filter_%d" % i
		var r: Rect2 = _tree[key]
		_box(r, key, NAVY, CYAN if i == _scope else Color("3475b4"))
		_art(["plan","disponible","acquis"][i], r.position + Vector2(38, 36), 38)
		_label(FILTERS[i], r.get_center().x - 5, 994, 23, CYAN if i == _scope else PAPER)
		_pill_count(str(_filter_counts[i]), Rect2(r.end.x - 62, 976, 52, 36), Color("104477"))
	if not _module:
		_art("ARM_07", Vector2(854, 470), 165)
		_label("Aucun module à fabriquer" if _scope == 1 else "Aucun module fabriqué", 854, 636, 36)
		return
	_art("cat%d" % _families.find(_family), Vector2(426, 175), 61)
	_label(Research.MODULES[_module].name if _detail else _family, 472, 175, 36, PAPER, true, 512 if _detail else 660)
	_box(_tree.tech_detail, "tech_detail")
	_label("Famille" if _detail else "Détail", 1237, 176, 26, CYAN)
	if _detail:
		_arrow(_tree.tech_prev, "tech_prev", -1, true)
		_arrow(_tree.tech_next_item, "tech_next_item", 1, true)
	var focus_id: String = _diagram[hover].id if hover in _diagram else _module
	for edge in _edges:
		var a: Vector2 = edge[0].p
		var b: Vector2 = edge[1].p
		var hot: bool = _detail or edge[1].id == focus_id or edge[0].id == focus_id
		var path := PackedVector2Array()
		for j in 33:
			path.append(a.bezier_interpolate(a.lerp(Vector2(a.x, b.y), .7), b.lerp(Vector2(b.x, a.y), .7), b, j / 32.0))
		draw_polyline(path, NAVY, 11, true)
		draw_polyline(path, (MINT if _research.owns(edge[0].id) else YELLOW) if hot else Color("80add9"), 5 if hot else 3, true)
	for key in _diagram:
		var node: Dictionary = _diagram[key]
		var p: Vector2 = node.p
		var id: String = node.id
		var state := _status(id)
		var active: bool = id == _module or hover == key
		_art("noeud-" + ("on" if active else {"acquis":"ok","disponible":"dispo","attente":"off"}[state]), p, node.size)
		_art(id, p, node.size * .67)
		_art(state, p + Vector2.ONE * node.size * .31, node.size * .32)
		if node.caption:
			var w: float = _tree[key].size.x
			var rect := Rect2(p.x - w * .5, p.y + node.size * .47, w, 53)
			_box(rect, key, CYAN if active else NAVY)
			var lines := _lines(Research.entry(id).name, 20, w - 15)
			for i in lines.size():
				_label(lines[i], p.x, rect.get_center().y + (i - (lines.size() - 1) * .5) * 21, 20, NAVY if active else PAPER, false, w - 10)
	if hover in _diagram and not _diagram[hover].caption:
		var node: Dictionary = _diagram[hover]
		var x := clampf(node.p.x, 560, 1150)
		_pill_count(Research.entry(node.id).name, Rect2(x - 170, node.p.y - 77, 340, 37), NAVY, PAPER, 21)
