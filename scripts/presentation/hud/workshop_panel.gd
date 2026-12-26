class_name WorkshopPanel
extends RefCounted
## Modules de l’atelier, filtres et montage sur une tour.

var ui: ResearchCanvas
var canvas: HudCanvas

func _init(view: ResearchCanvas) -> void:
	ui = view
	canvas = view.canvas

const GROUPS := [
	[[4,3,1,2]], [[7,5,9],[8,11,6,13]], [[15,16,17],[20,22,24]],
	[[25,29,30],[26,32,33]], [[41,40,35],[44,55]],
	[[68,71,73]], [[75,80,83,77,81],[78,79,82,76]],
	[[85,93,91,90],[87,92,94,89]], [[100,102,101,103]], [[104,105,106,107]]
]
const FAMILY_ICONS := {
	"Fondamentaux": "cat0",
	"Rythme de tir": "cat1",
	"Santé et vulnérabilité": "cat2",
	"Foules et projectiles": "cat3",
	"Tracé et placement": "cat4",
	"Mouvement et poursuite": "cat6",
	"Combinaisons de tours": "cat7",
	"Soutien et neutralisation": "cat8",
	"Construction": "cat9",
	"Constellations": "cat10",
}
const FILTERS := ["Tous", "Fabricables", "Acquis"]
const LIST_WIDTH := 324.0
const LIST_GAP := 26.0
# Bord gauche de l’icône de l’Atelier dans l’en-tête (centre 144, largeur 49).
const ICON_LEFT := 120.0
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
	return scope == 0 or (ui.can_purchase(id) if scope == 1 else ui.research.owns(id))

func members(group: String) -> Array:
	return _listed.filter(func(id): return Research.MODULES[id].family == group)

func _list_left() -> float:
	return ICON_LEFT - canvas.screen_margin().x

func _stage_left() -> float:
	return _list_left() + LIST_WIDTH + LIST_GAP

func _stage_right() -> float:
	return ui.stage_width() - ResearchCanvas.STAGE_MARGIN

func arrange() -> void:
	_listed = Research.MODULES.keys().filter(ui.research.discovered)
	_filter_counts = [_listed.size(), _listed.filter(ui.can_purchase).size(), _listed.filter(ui.research.owns).size()]
	families.clear()
	for info in Research.MODULES.values():
		if info.family not in families:
			families.append(info.family)
	var list_x := _list_left()
	var y := 136
	for i in families.size():
		var parts := members(families[i])
		if not parts:
			continue
		if parts.any(matches):
			ui.buttons["tech_family_%d" % i] = Rect2(list_x + 10.0, y, LIST_WIDTH - 20.0, 77)
		y += 90
	var stage_x := _stage_left()
	var pill_gap := 8.0
	var pill_w := (_stage_right() - stage_x - 12.0 - pill_gap * 2.0) / 3.0
	for i in 3:
		ui.buttons["tech_filter_%d" % i] = Rect2(stage_x + 6.0 + (pill_w + pill_gap) * i, 972, pill_w, 66)
	var options := members(family).filter(matches)
	if not options:
		options = _listed.filter(matches)
	if selected_module not in options:
		var ready := options.filter(ui.can_purchase)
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
	if selected_module in Research.CONSTELLATIONS:
		_place_row([selected_module] if detail else members(family).filter(matches), 527, 152 if detail else 124, true, {})
		return
	if detail:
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
					if req not in inputs and (req not in Research.TECH or ui.session.city.tech_visible(req)):
						inputs.append(req)
			var single := rows.size() == 1
			var nodes := {}
			_place_row(inputs, 360 if single else 260 + i * 360, 82 if single else 66, single and inputs.size() <= 4, nodes)
			_place_row(rows[i], 696 if single else 438 + i * 360, 120 if single else 89, true, nodes)
			_connect_row(rows[i], nodes)

func _full_tree() -> void:
	var levels := [[selected_module]]
	while true:
		var parents := []
		for id in levels.back():
			for req in Research.entry(id).get("req", []):
				if req not in parents and (req not in Research.TECH or ui.session.city.tech_visible(req)):
					parents.append(req)
		if not parents:
			break
		levels.append(parents)
	levels.reverse()
	# Une étape commune apparaît à sa plus grande profondeur, même si
	# une branche plus courte la rejoint en sautant une ligne.
	var nodes := {}
	for i in levels.size():
		_place_row(levels[i], lerpf(280, 816, float(i) / maxi(1, levels.size() - 1)), 130 if i == levels.size() - 1 else 82, true, nodes)
	_connect_row(nodes.keys(), nodes)

func _place_row(ids: Array, y: float, size: float, caption: bool, nodes: Dictionary) -> void:
	var left := _stage_left() + 4.0
	var span_w := _stage_right() - left
	var step := minf(292.0 if not ui.expanded else 395.0, span_w / maxi(1, ids.size()))
	for i in ids.size():
		if ids[i] in nodes:
			continue
		var p := Vector2(left + span_w * .5 + (i - (ids.size() - 1) * .5) * step, y)
		var key := "tech_pin_%d" % diagram.size()
		var width := step - 6 if caption else minf(step, size)
		var span := minf(size, width)
		diagram[key] = {"id": ids[i], "p": p, "size": span, "caption": caption}
		nodes[ids[i]] = diagram[key]
		ui.buttons[key] = Rect2(p.x - width * .5, y - span * .5, width, span + (60 if caption else 0))

func _connect_row(row: Array, nodes: Dictionary) -> void:
	for id in row:
		for req in Research.entry(id).get("req", []):
			if req in nodes:
				_edges.append([nodes[req], nodes[id]])

func _constellations(left: float, width: float) -> void:
	var x := left + width * .5
	var count := ui.session.collection.tower_count()
	var next := ui.research.next_constellation()
	var hint := "Prochain module à %d achats" % next if next else "Les quatre modules sont découverts"
	canvas.draw_label("%d skins de tours achetés" % count, x, 314, 32, HudCanvas.PAPER)
	canvas.draw_label(hint, x, 361, 24, ResearchCanvas.MINT)
	var previous: Vector2
	for node in diagram.values():
		if previous:
			canvas.draw_line(previous, node.p, Color("7edcff55"), 9, true)
			canvas.draw_line(previous, node.p, Color("b4efff"), 2, true)
		previous = node.p
		canvas.draw_label("%d skins" % Research.CONSTELLATIONS[node.id], node.p.x, 682, 22, Color("ffe184"))
	var tip_width := minf(614, width - 24)
	canvas.draw_rounded(Rect2(x - tip_width * .5, 770, tip_width, 108), 24, Color("071e45bd"))
	canvas.draw_label("Par défaut, la première tour du modèle l’équipe.", x, 804, 23, HudCanvas.PAPER, false, tip_width - 32)
	canvas.draw_label("Les autres tours contribuent même sans module.", x, 844, 21, ResearchCanvas.LIGHT, false, tip_width - 32)

func render() -> void:
	var list_x := _list_left()
	var stage_x := _stage_left()
	var stage_right := _stage_right()
	var stage_w := stage_right - stage_x
	var visible_rows := 0
	for group in families:
		if not members(group).is_empty():
			visible_rows += 1
	if visible_rows > 0:
		canvas.draw_rounded(Rect2(list_x, 126, LIST_WIDTH, visible_rows * 90 + 7), 27, Color("071e45bd"))
	var y := 136
	for i in families.size():
		var parts := members(families[i])
		if not parts:
			continue
		var key := "tech_family_%d" % i
		var chosen: bool = family == families[i] and not selected_module.is_empty()
		if chosen or canvas.hover == key:
			ui.box(Rect2(list_x + 10.0, y, LIST_WIDTH - 20.0, 77), key, Color("12517e"), HudCanvas.CYAN, 17)
		ui.art(FAMILY_ICONS[families[i]], Vector2(list_x + 43.0, y + 38), 43, 1.0 if key in ui.buttons else .5)
		var lines := ui.lines(families[i], 21, 180)
		for j in lines.size():
			canvas.draw_label(lines[j], list_x + 77.0, y + 38 + (j - (lines.size() - 1) * .5) * 23, 21, HudCanvas.PAPER if key in ui.buttons else ResearchCanvas.LIGHT, true, 180)
		var count := "%d/%d" % [parts.filter(ui.research.owns).size(), parts.size()]
		canvas.draw_label(count, list_x + 291.0, y + 38, 21, Color("9be4e9"), false, 52)
		y += 90
	canvas.draw_rounded(Rect2(stage_x, 966, stage_w, 78), 27, Color("091f47df"))
	for i in 3:
		var key := "tech_filter_%d" % i
		var r: Rect2 = ui.buttons[key]
		if i == scope or canvas.hover == key:
			canvas.draw_rounded(r, 20, Color("164f7e"))
		ui.art(["plan", "disponible", "acquis"][i], r.position + Vector2(37, 33), 31)
		canvas.draw_label("%s  %d" % [FILTERS[i], _filter_counts[i]], r.get_center().x + 14, 1005, 23, HudCanvas.CYAN if i == scope else HudCanvas.PAPER, false, r.size.x - 64)
	if not selected_module:
		var stage_center := stage_x + stage_w * .5
		ui.art("ARM_07", Vector2(stage_center, 460), 165)
		canvas.draw_label("Aucun module à fabriquer" if scope == 1 else "Aucun module acquis", stage_center, 615, 33)
		return
	ui.art(FAMILY_ICONS[family], Vector2(stage_x + 22.0, 160), 43)
	var title_limit: float = (ui.buttons.tech_prev.position.x if detail else ui.buttons.tech_detail.position.x) - (stage_x + 79.0)
	canvas.draw_label(Research.MODULES[selected_module].name if detail else family, stage_x + 63.0, 160, 30, HudCanvas.PAPER, true, title_limit)
	ui.box(ui.buttons.tech_detail, "tech_detail", Color("143f77"), Color("38709c"), 19)
	canvas.draw_label("Arbre" if detail else "Détail", ui.buttons.tech_detail.get_center().x, 160, 25, ResearchCanvas.LIGHT)
	if detail:
		canvas.draw_arrow(ui.buttons.tech_prev, "tech_prev", -1, true)
		canvas.draw_arrow(ui.buttons.tech_next_item, "tech_next_item", 1, true)
	if selected_module in Research.CONSTELLATIONS:
		_constellations(stage_x, stage_w)
	if _split_tree:
		canvas.draw_dashed_line(Vector2(stage_x + 14.0, 559), Vector2(stage_right - 9.0, 559), Color("b6d6ff42"), 1.5, 5)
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
		var x := clampf(node.p.x, stage_x + 170.0, stage_right - 170.0)
		ui.pill_count(Research.entry(node.id).name, Rect2(x - 170, node.p.y - 77, 340, 37), HudCanvas.NAVY, HudCanvas.PAPER, 21)
