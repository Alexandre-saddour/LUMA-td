class_name WorkshopPanel
extends RefCounted
## Modules de l’atelier, filtres et montage sur une tour.

var ui: ResearchCanvas
var canvas: HudCanvas

func _init(view: ResearchCanvas) -> void:
	ui = view
	canvas = view.canvas

const GROUPS := [
	[[4,3,1,2]], [[7,5,9],[8,11,6,13]], [[15,16,17,24],[20,18,22]],
	[[25,29,30,32,33],[27,26,34,31]], [[41,40,43],[35,39,44]], [[56,55]],
	[[67,69,71,68],[72,74,70,73]], [[75,80,83,77,81],[78,82,79,76,84]],
	[[85,88,91,94],[89,93,90,87,92]], [[100,102,101,103]]
]
const FILTERS := ["Tous", "Fabricables", "Acquis"]
## Montage, filtres et schéma des prérequis des modules.
var _listed: Array = []
var families: Array = []
var family := ""
var scope := 0
var detail := false
var diagram := {}
var _edges := []
var _filter_counts := []
var selected_module := ""
var _split_tree := false

func matches(id: String) -> bool:
	return scope == 0 or (ui.research.can_learn(id) if scope == 1 else ui.research.owns(id))

func members(group: String) -> Array:
	return _listed.filter(func(id): return Research.MODULES[id].family == group)

func arrange() -> void:
	_listed = Research.MODULES.keys().filter(ui.research.discovered)
	_filter_counts = [_listed.size(), _listed.filter(ui.research.can_learn).size(), _listed.filter(ui.research.owns).size()]
	families.clear()
	for info in Research.MODULES.values():
		if info.family not in families:
			families.append(info.family)
	var y := 136
	for i in families.size():
		var parts := members(families[i])
		if not parts:
			continue
		if parts.any(matches):
			ui.buttons["tech_family_%d" % i] = Rect2(42, y, 306, 77)
		y += 90
	for i in 3:
		ui.buttons["tech_filter_%d" % i] = Rect2(392 + (ui.stage_width() - 430) / 3 * i, 972, (ui.stage_width() - 430) / 3 - 8, 66)
	var options := members(family).filter(matches)
	if not options:
		options = _listed.filter(matches)
	if selected_module not in options:
		var ready := options.filter(ui.research.can_learn)
		selected_module = ready[0] if ready else (options[0] if options else "")
	ui.selected_id = selected_module
	diagram.clear()
	_edges.clear()
	_split_tree = false
	if not selected_module:
		return
	family = Research.MODULES[selected_module].family
	ui.buttons.tech_detail = Rect2(ui.stage_width() - 185, 128, 149, 64)
	if detail:
		ui.buttons.tech_prev = Rect2(ui.stage_width() - 335, 128, 64, 64)
		ui.buttons.tech_next_item = Rect2(ui.stage_width() - 260, 128, 64, 64)
		_full_tree()
	else:
		var rows := []
		for batch in GROUPS[families.find(family)]:
			var row := []
			for n in batch:
				var id := "M%03d" % n
				if id in _listed and matches(id):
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
	var levels := [[selected_module]]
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
	var step := minf(292 if not ui.expanded else 395, (ui.stage_width() - 424) / maxi(1, ids.size()))
	for i in ids.size():
		var p := Vector2(390 + (ui.stage_width() - 424) * .5 + (i - (ids.size() - 1) * .5) * step, y)
		var key := "tech_pin_%d" % diagram.size()
		var width := step - 6 if caption else minf(step, size)
		var span := minf(size, width)
		diagram[key] = {"id": ids[i], "p": p, "size": span, "caption": caption}
		ui.buttons[key] = Rect2(p.x - width * .5, y - span * .5, width, span + (60 if caption else 0))

func _connect_row(row: Array, inputs: Array) -> void:
	var nodes := diagram.values()
	for i in row.size():
		for req in Research.entry(row[i]).get("req", []):
			var index := inputs.find(req)
			if index >= 0:
				_edges.append([nodes[nodes.size() - row.size() - inputs.size() + index], nodes[nodes.size() - row.size() + i]])

func render() -> void:
	canvas.draw_rounded(Rect2(36, 126, 324, 918), 27, Color("071e45bd"))
	var y := 136
	for i in families.size():
		var parts := members(families[i])
		if not parts:
			continue
		var key := "tech_family_%d" % i
		var chosen: bool = family == families[i] and not selected_module.is_empty()
		if chosen or canvas.hover == key:
			ui.box(Rect2(42, y, 306, 77), key, Color("12517e"), HudCanvas.CYAN, 17)
		ui.art("cat%d" % i, Vector2(77, y + 38), 43, 1.0 if key in ui.buttons else .5)
		var lines := ui.lines(families[i], 21, 184)
		for j in lines.size():
			canvas.draw_label(lines[j], 111, y + 38 + (j - (lines.size() - 1) * .5) * 23, 21, HudCanvas.PAPER if key in ui.buttons else ResearchCanvas.LIGHT, true, 184)
		var count := "%d/%d" % [parts.filter(ui.research.owns).size(), parts.size()]
		canvas.draw_label(count, 325, y + 38, 21, Color("9be4e9"), false, 52)
		y += 90
	canvas.draw_rounded(Rect2(386, 966, ui.stage_width() - 422, 78), 27, Color("091f47df"))
	for i in 3:
		var key := "tech_filter_%d" % i
		var r: Rect2 = ui.buttons[key]
		if i == scope or canvas.hover == key:
			canvas.draw_rounded(r, 20, Color("164f7e"))
		ui.art(["plan", "disponible", "acquis"][i], r.position + Vector2(37, 33), 31)
		canvas.draw_label("%s  %d" % [FILTERS[i], _filter_counts[i]], r.get_center().x + 14, 1005, 23, HudCanvas.CYAN if i == scope else HudCanvas.PAPER, false, 214)
	if not selected_module:
		ui.art("ARM_07", Vector2(390 + (ui.stage_width() - 424) * .5, 460), 165)
		canvas.draw_label("Aucun module à fabriquer" if scope == 1 else "Aucun module acquis", 390 + (ui.stage_width() - 424) * .5, 615, 33)
		return
	ui.art("cat%d" % families.find(family), Vector2(408, 160), 43)
	canvas.draw_label(Research.MODULES[selected_module].name if detail else family, 449, 160, 30, HudCanvas.PAPER, true, 490 if detail else 650)
	ui.box(ui.buttons.tech_detail, "tech_detail", Color("143f77"), Color("38709c"), 19)
	canvas.draw_label("Arbre" if detail else "Détail", ui.buttons.tech_detail.get_center().x, 160, 25, ResearchCanvas.LIGHT)
	if detail:
		canvas.draw_arrow(ui.buttons.tech_prev, "tech_prev", -1, true)
		canvas.draw_arrow(ui.buttons.tech_next_item, "tech_next_item", 1, true)
	if _split_tree:
		canvas.draw_dashed_line(Vector2(400, 559), Vector2(ui.stage_width() - 45, 559), Color("b6d6ff42"), 1.5, 5)
	var focus_id: String = diagram[canvas.hover].id if canvas.hover in diagram else selected_module
	for edge in _edges:
		var a: Vector2 = edge[0].p + Vector2(0, edge[0].size * .5 + (48 if edge[0].caption else 0))
		var b: Vector2 = edge[1].p - Vector2(0, edge[1].size * .5)
		var hot: bool = detail or edge[1].id == focus_id or edge[0].id == focus_id
		var path := PackedVector2Array()
		var mid := (a.y + b.y) * .5
		for j in 33:
			path.append(a.bezier_interpolate(Vector2(a.x, mid), Vector2(b.x, mid), b, j / 32.0))
		canvas.draw_polyline(path, Color("092952"), 7, true)
		canvas.draw_polyline(path, (ResearchCanvas.MINT if ui.research.owns(edge[0].id) else Color("ffe184")) if hot else Color("81aeda"), 3.8 if hot else 2.8, true)
	for key in diagram:
		var node: Dictionary = diagram[key]
		var p: Vector2 = node.p
		var id: String = node.id
		var active: bool = id == selected_module or canvas.hover == key
		ui.medal(id, p, node.size, active, id in Research.MODULES[selected_module].req)
		if node.caption:
			var w: float = ui.buttons[key].size.x
			var px := 21
			var lines := ui.lines(Research.entry(id).name, px, w - 12)
			while lines.size() > 2 and px > 17:
				px -= 1
				lines = ui.lines(Research.entry(id).name, px, w - 12)
			var height := minf(53, lines.size() * 23 + 9)
			var rect := Rect2(p.x - w * .5, p.y + node.size * .5 + 6, w, height)
			if active or id in Research.MODULES:
				canvas.draw_rounded(rect.grow(-2), 11, ResearchCanvas.ACTION_COLOR if active else Color("071e47ac"))
			for i in lines.size():
				canvas.draw_label(lines[i], p.x, rect.get_center().y + (i - (lines.size() - 1) * .5) * (px + 1), px, HudCanvas.NAVY if active else HudCanvas.PAPER, false, w - 10)
	if canvas.hover in diagram and not diagram[canvas.hover].caption:
		var node: Dictionary = diagram[canvas.hover]
		var x := clampf(node.p.x, 560, ui.stage_width() - 206)
		ui.pill_count(Research.entry(node.id).name, Rect2(x - 170, node.p.y - 77, 340, 37), HudCanvas.NAVY, HudCanvas.PAPER, 21)
