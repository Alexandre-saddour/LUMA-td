class_name ResearchTree
extends "res://scripts/presentation/hud/research_canvas.gd"
## Arbre interactif, catalogue et fiches du Centre technologique.

const WORKSHOP := preload("res://assets/recherche/Atelier.png")
const INITIAL := {"ARM": "ARM_01", "CHI": "CHI_04", "ENE": "ENE_02"}
const TABS := [Rect2(261, 166, 321, 87), Rect2(602, 166, 276, 87), Rect2(898, 166, 321, 87)]
const NODES := {
	"ARM_01": Vector2(749, 404), "ARM_02": Vector2(409, 722),
	"ARM_03": Vector2(749, 722), "ARM_04": Vector2(1088, 722),
	"CHI_01": Vector2(409, 404), "CHI_02": Vector2(749, 404), "CHI_03": Vector2(1088, 404),
	"CHI_04": Vector2(574, 722), "CHI_05": Vector2(923, 722),
	"ENE_01": Vector2(749, 404), "ENE_02": Vector2(749, 722),
}
const DETAIL := Rect2(1265, 162, 606, 859)
const STUDY := Rect2(1310, 913, 515, 85)
const CATALOG := Rect2(295, 114, 1330, 845)
const FILE := Rect2(450, 150, 1020, 780)
const SUMMARY := Rect2(480, 202, 960, 676)
const RESET := Rect2(522, 307, 876, 466)

var _session: GameSession
var _research: Research
var _areas: Dictionary
var _tree := {}
var _domain := "ARM"
var _selection := INITIAL.duplicate()
var _tech: String:
	get: return _selection[_domain]
var _dialog := ""
var _tower := ""
var _from_catalog := false
var _notice := ""
var _remaining := 0.0

func _ready() -> void:
	set_process(false)

func refresh(session: GameSession, theme_data: GameSkin, layout: HudLayout, target: String) -> void:
	if not visible or _session != session:
		_dialog = ""
		_notice = ""
		set_process(false)
	_session = session
	_research = session.city.research
	_areas = layout.menu_buttons("tech")
	skin = theme_data
	hover = target
	visible = true
	_arrange()
	queue_redraw()

func _process(dt: float) -> void:
	_remaining -= dt
	if _remaining <= 0 or not visible:
		set_process(false)
		_notice = ""
		queue_redraw()

func _announce(text: String) -> void:
	_notice = text
	_remaining = 2.4
	set_process(true)

func _status(id: String) -> String:
	if id in _research.learned:
		return "done"
	return "open" if _research.can_learn(id) else "lock"

func _ribbon(id: String) -> Rect2:
	var width := skin.font.get_string_size(Research.TECH[id].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 46
	width = clampf(width, 247, 444 if _domain == "ENE" else 330)
	return Rect2(NODES[id] + Vector2(-width * 0.5, 80), Vector2(width, 60))

func _arrange() -> void:
	_tree = HudLayout.MENUS.tech.duplicate()
	_tree.tech_summary = Rect2(152, 38, 244, 68)
	_tree.tech_catalog = Rect2(1575, 31, 288, 81)
	for i in Research.DOMAINS.size():
		_tree["tech_tab_" + Research.DOMAINS.keys()[i]] = TABS[i]
	for id in NODES:
		if id.begins_with(_domain):
			_tree["tech_select_" + id] = _ribbon(id).grow_side(SIDE_TOP, 172)
	for req in Research.TECH[_tech].req:
		_tree["tech_link_" + req] = Rect2(1310, 522, 515, 56)
	var towers := _research.associated(_tech)
	for i in towers.size():
		_tree["tech_tower_" + towers[i]] = Rect2(1304, (644 if towers.size() == 3 else 655) + 85 * i, 527, 77)
	if towers.is_empty():
		_tree.tech_link_ENE_02 = Rect2(1304, 655, 527, 84)
	if _research.can_learn(_tech) and _session.game.gold >= Research.COST:
		_tree.tech_study = STUDY
	# Une fenêtre ouverte remplace toutes les zones cliquables de l’arbre.
	_areas.clear()
	match _dialog:
		"catalog":
			_add_close(CATALOG)
			for i in Research.TOWERS.size():
				var id: String = Research.TOWERS.keys()[i]
				_areas["tech_tower_" + id] = Rect2(348 + i % 5 * 249, 284 + floori(i / 5.0) * 314, 225, 290)
		"tower":
			_add_close(FILE)
			_areas.tech_catalog = Rect2(492, 192, 230, 64)
			var req: Array = Research.TOWERS[_tower].req
			for i in req.size():
				_areas["tech_link_" + req[i]] = Rect2(555, 622 + i * 81, 810, 68)
		"summary":
			_add_close(SUMMARY)
			for i in Research.DOMAINS.size():
				_areas["tech_tab_" + Research.DOMAINS.keys()[i]] = Rect2(554, 378 + i * 98, 812, 82)
			_areas.tech_reset = Rect2(680, 752, 560, 78)
		"reset":
			_areas.tech_close = Rect2(594, 605, 334, 82)
			_areas.tech_confirm = Rect2(960, 605, 366, 82)
		_:
			_areas.merge(_tree)

func _add_close(rect: Rect2) -> void:
	_areas.tech_close = Rect2(rect.end.x - 113, rect.position.y + 43, 62, 62)

func activate(action: String) -> void:
	if action not in _areas or _session.modal != "tech":
		return
	_notice = ""
	match action:
		"tech_close":
			if _dialog == "tower" and _from_catalog:
				_dialog = "catalog"
			elif _dialog == "reset":
				_dialog = "summary"
			else:
				_dialog = ""
		"tech_catalog": _dialog = "catalog"
		"tech_summary": _dialog = "summary"
		"tech_reset": _dialog = "reset"
		"tech_confirm":
			_session.reset_research()
			_selection = INITIAL.duplicate()
			_domain = "ARM"
			_dialog = ""
			_announce("Recherches réinitialisées")
		"tech_study":
			var before := _research.completed()
			if _session.research(_tech):
				var added := PackedStringArray()
				for id in _research.completed():
					if id not in before:
						added.append(Research.TOWERS[id].name)
				_announce("Recherche acquise   •   " + Research.TECH[_tech].name if added.is_empty()
						else "Étude terminée   •   " + ", ".join(added))
		_ when action.begins_with("tech_tower_"):
			_tower = action.trim_prefix("tech_tower_")
			_from_catalog = _dialog == "catalog"
			_dialog = "tower"
		_ when action.begins_with("tech_tab_"):
			_domain = action.trim_prefix("tech_tab_")
			_dialog = ""
		_:
			var id := action.trim_prefix("tech_select_").trim_prefix("tech_link_")
			_domain = id.get_slice("_", 0)
			_selection[_domain] = id
			_dialog = ""
	if action != "tech_study":
		_session.feedback.emit("ui")
	hover = ""
	_arrange()
	queue_redraw()

func _draw() -> void:
	if not _research:
		return
	draw_texture_rect(WORKSHOP, Rect2(0, 0, 1920, 1080), false)
	_header()
	_links()
	for id in NODES:
		if id.begins_with(_domain):
			_node(id)
	_legend()
	_detail()
	if not _dialog.is_empty():
		draw_rect(Rect2(0, 0, 1920, 1080), Color("100525bd"))
		match _dialog:
			"catalog": _catalog()
			"tower": _file()
			"summary": _summary()
			"reset": _reset()
		if _dialog != "reset":
			_box(_areas.tech_close, 20, "tab", hover == "tech_close")
			_glyph("x", _areas.tech_close.get_center(), 1.15)

func _count(x: float, y: float, value: String, active := false, width := 65) -> void:
	_rounded(Rect2(x - width * 0.5, y - 19, width, 38), 19, Color("a45112") if active else Color("26113fba"))
	_label(value, x, y, 23, CREAM if active else PALE, false, width - 10)

func _header() -> void:
	_box(_tree.back, 28, "tab", hover == "back")
	var p: Vector2 = _tree.back.get_center()
	_line(p + Vector2(-12, 0), p + Vector2(17, 0), CREAM, 15)
	for dir in [-1, 1]:
		_line(p + Vector2(-18, 0), p + Vector2(-1, dir * 16), CREAM, 12)
	_box(_tree.tech_summary, 26, "tab", hover == "tech_summary")
	_label("Vue d’ensemble", 274, 72, 26, CREAM, false, 218)
	_title("Centre technologique", Vector2(834, 69), 64, 680)
	for dir in [-1, 1]:
		_diamond(Vector2(834 + dir * 357, 73), 10)
		_line(Vector2(834 + dir * 379, 73), Vector2(834 + dir * 411, 73), GOLD, 3)
	_gold_balance(Vector2(1268, 34), _session.game.gold)
	_box(_tree.tech_catalog, 29, "tab", hover == "tech_catalog")
	_art(10, Vector2(1624, 71), 90, TOWER_ART)
	_label("Tours", 1720, 71, 33)
	_count(1809, 71, "%d / %d" % [_research.completed().size(), Research.TOWERS.size()], false, 87)
	for i in TABS.size():
		var key: String = Research.DOMAINS.keys()[i]
		var rect: Rect2 = TABS[i]
		var active := key == _domain
		_box(rect, 29, "gold" if active else "tab", hover == "tech_tab_" + key)
		if active:
			var tip := rect.get_center() + Vector2(0, 44)
			draw_colored_polygon(PackedVector2Array([tip - Vector2(14, 2), tip + Vector2(14, -2), tip + Vector2(0, 13)]), Color("ffac2d"))
		_art(i + 12, Vector2(rect.position.x + 45, 208), 77)
		_label(Research.DOMAINS[key], rect.get_center().x - 3, 210, 29, HONEY if active else CREAM, false, rect.size.x - 174)
		_count(rect.end.x - 48, 210, _research.progress(key), active)

func _links() -> void:
	if _domain == "CHI":
		return
	var ready := (_domain + "_01") in _research.learned
	var colors := [Color("301641"), Color("3c659a"), Color("7ffffe")] if ready else [PLUM, Color("98728d"), Color("ffdab0")]
	for i in 3:
		var w: float = [21.0, 13.0, 6.0][i]
		var ink: Color = colors[i]
		_line(Vector2(749, 532), Vector2(749, 649), ink, w)
		if _domain == "ARM":
			_line(Vector2(435, 589), Vector2(1062, 589), ink, w)
			draw_arc(Vector2(435, 615), 26, PI, 1.5 * PI, 20, ink, w, true)
			draw_arc(Vector2(1062, 615), 26, -0.5 * PI, 0, 20, ink, w, true)
			for x in [409, 1088]:
				_line(Vector2(x, 615), Vector2(x, 653), ink, w)
	_diamond(Vector2(749, 589), 13)

func _node(id: String) -> void:
	var p: Vector2 = NODES[id]
	var selected := _tech == id
	var lit := hover == "tech_select_" + id
	var state := _status(id)
	var acquired := state == "done"
	var rim := TURQUOISE if acquired else VIOLET
	var scheme := "acquired" if acquired else "violet"
	if selected:
		for i in 4:
			draw_circle(p, 126 - i * 7, Color("ffae3410"), true, -1, true)
		draw_arc(p, 97, 0, TAU, 96, GOLD, 5, true)
		_shine(p + Vector2(-119, -42), 34)
		_shine(p + Vector2(98, -76), 28)
		_shine(p + Vector2(116, 10), 18)
		rim = GOLD
		scheme = "gold"
	draw_circle(p, 93, PLUM, true, -1, true)
	draw_circle(p, 89, CREAM if lit else rim, true, -1, true)
	draw_arc(p, 87, PI, TAU, 60, Color("fff7e780"), 4, true)
	draw_circle(p, 81, Color("362146"), true, -1, true)
	var fill := Color("255a67") if acquired else Color("4c3074")
	if selected:
		fill = Color("7a393e")
	if lit:
		fill = fill.lightened(0.13)
	draw_circle(p, 76, fill, true, -1, true)
	draw_arc(p, 71, 0, TAU, 64, Color("f7deff27"), 2, true)
	for i in 5:
		draw_circle(p + Vector2(0, 7), 64.0 - i * 8, Color(rim, 0.06), true, -1, true)
	_art(Research.TECH[id].icon, p, 147)
	var ribbon := _ribbon(id)
	_box(ribbon, 19, scheme, lit, 4)
	_label(Research.TECH[id].name, p.x, ribbon.get_center().y, 27, HONEY if selected else CREAM, false, ribbon.size.x - 26)
	_badge(p + Vector2(72, 58), state, 26)

func _legend() -> void:
	var box := Rect2(431, 964, 634, 68)
	_rounded(box, 34, Color("29163efb"))
	_rounded(box, 34, Color("9668b8"), 2)
	if _notice:
		_badge(Vector2(472, 998), "done", 19)
		_label(_notice, 769, 998, 24, TURQUOISE, false, 548)
		return
	for x in [609, 814]:
		_line(Vector2(x, 984), Vector2(x, 1012), Color("866299"), 2)
	for i in 3:
		var x: int = [479, 654, 860][i]
		_badge(Vector2(x, 998), ["done", "open", "lock"][i], 18)
		_label(["Acquise", "Disponible", "Verrouillée"][i], x + 30, 998, 23, CREAM, true)

func _divider(title: String, y: float) -> void:
	var half := skin.font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x * 0.5 + 21
	for dir in [-1, 1]:
		_line(Vector2(1567 + dir * half, y), Vector2(1567 + dir * 234, y), Color(GOLD, 0.6), 2)
	_label(title, 1567, y, 25, GOLD)

func _detail() -> void:
	_panel(DETAIL)
	_burst(Vector2(1567, 259))
	var info: Dictionary = Research.TECH[_tech]
	_art(info.icon, Vector2(1567, 258), 178)
	_title(info.name, Vector2(1567, 368), 44, 535)
	_paragraph(info.desc, Vector2(1567, 434), 520)
	_divider("Prérequis de recherche", 503)
	if info.req.is_empty():
		_label("Aucun prérequis", 1567, 550, 24, PALE)
	else:
		for id in info.req:
			var action: String = "tech_link_" + id
			if action == hover:
				_rounded(_tree[action], 21, Color("fff1cb20"))
			_badge(Vector2(1390, 550), _status(id), 18)
			_label(Research.TECH[id].name, 1575, 550, 24, CREAM, false, 310)
			_arrow_right(Vector2(1751, 550))
	var linked := _research.associated(_tech)
	if linked.is_empty():
		_divider("Recherche associée", 612)
		_requirement("ENE_02", _tree.tech_link_ENE_02)
	else:
		_divider("Tours associées" if linked.size() > 1 else "Tour associée", 612)
		for id in linked:
			_related(id)
		if linked.size() == 1:
			_paragraph(Research.TOWERS[linked[0]].desc, Vector2(1567, 805), 486)
	_study()

func _related(id: String) -> void:
	var action := "tech_tower_" + id
	var rect: Rect2 = _tree[action]
	var y := rect.get_center().y
	var info: Dictionary = Research.TOWERS[id]
	_rounded(rect, 20, Color("553773") if action == hover else Color("361b55"))
	_rounded(rect, 20, GOLD if action == hover else Color("8456a8"), 2)
	_tower_portrait(id, Vector2(1347, y), 70)
	_label(info.name, 1392, y - 15, 25, CREAM, true, 390)
	var missing := _research.missing_for(id)
	var note := "Étude terminée" if missing.is_empty() else "Dès la fin de cette recherche"
	if id == "luciole":
		note = "Disponible dès le départ"
	missing.erase(_tech)
	if not missing.is_empty():
		var names := PackedStringArray()
		for req in missing:
			names.append(Research.TECH[req].name)
		note = ("Il faut " if _tech in _research.learned else "Il faut aussi ") + " et ".join(names)
	_label(note, 1392, y + 15, 20, TURQUOISE if missing.is_empty() else PALE, true, 393)
	_arrow_right(Vector2(1803, y))

func _study() -> void:
	var state := _status(_tech)
	if state == "open":
		var affordable := _tree.has("tech_study")
		_box(STUDY, 31, "green" if affordable else "dim", affordable and hover == "tech_study")
		_art(11, Vector2(1369, 956), 73, TOWER_ART)
		var title := "Rechercher" if affordable else "Or insuffisant"
		_label(title, 1532, 957, 37, Color("3b7622") if affordable else PLUM, false, 248)
		_label(title, 1532, 954, 37, Color.WHITE if affordable else PALE, false, 248)
		_line(Vector2(1678, 933), Vector2(1678, 977), Color("ffffff68"), 3)
		_coin(Vector2(1724, 955), 48)
		_label(Research.COST, 1778, 955, 38, Color.WHITE if affordable else Color("ffb9ad"))
	else:
		var done := state == "done"
		_box(STUDY, 31, "acquired" if done else "dim")
		_badge(Vector2(1443 if done else 1383, 955), state, 24)
		_label("Acquise" if done else "Recherche verrouillée", 1597, 955, 34, TURQUOISE if done else PALE, false, 351)

func _catalog() -> void:
	_panel(CATALOG)
	var ready := _research.completed()
	_title("Tours étudiées   •   %d / %d" % [ready.size(), Research.TOWERS.size()], Vector2(960, 199), 53, 980)
	for id in Research.TOWERS:
		var info: Dictionary = Research.TOWERS[id]
		var complete: bool = id in ready
		var action: String = "tech_tower_" + id
		var rect: Rect2 = _areas[action]
		var p := rect.get_center()
		_box(rect, 27, "violet", hover == action, 0)
		if complete:
			_rounded(rect, 27, GOLD if hover == action else TURQUOISE, 3)
		_tower_portrait(id, p - Vector2(0, 40), 168)
		_badge(p + Vector2(76, -109), "done" if complete else "lock", 20)
		_label(info.name, p.x, p.y + 68, 24, CREAM, false, 201)
		var total: int = info.req.size()
		var status := "Étude terminée" if complete else "%d / %d prérequis" % [total - _research.missing_for(id).size(), total]
		_label(status, p.x, p.y + 108, 22, TURQUOISE if complete else PALE)
	_label("Tours jouables sur la carte   •   Luciole, Givre et Comète", 960, 920, 23, PALE)

func _requirement(id: String, rect: Rect2) -> void:
	var p := rect.get_center()
	_box(rect, 20, "violet", hover == "tech_link_" + id, 0)
	_badge(Vector2(rect.position.x + 43, p.y), _status(id), 19)
	_art(Research.TECH[id].icon, Vector2(rect.position.x + 112, p.y), 67)
	_label(Research.TECH[id].name, rect.position.x + 166, p.y, 26, CREAM, true, rect.size.x - 222)
	_arrow_right(Vector2(rect.end.x - 31, p.y))

func _file() -> void:
	_panel(FILE)
	_box(_areas.tech_catalog, 23, "tab", hover == "tech_catalog")
	_art(10, Vector2(530, 223), 61, TOWER_ART)
	_label("Catalogue", 629, 224, 25)
	_burst(Vector2(960, 286))
	_tower_portrait(_tower, Vector2(960, 282), 210)
	var info: Dictionary = Research.TOWERS[_tower]
	_title(info.name, Vector2(960, 421), 52, 740)
	_label(info.cat, 960, 478, 26, GOLD)
	_paragraph(info.desc, Vector2(960, 540), 768, 26)
	if info.req.is_empty():
		_label("Aucun prérequis", 960, 680, 29, TURQUOISE)
	for id in info.req:
		_requirement(id, _areas["tech_link_" + id])
	var status: String
	if _tower == "luciole":
		status = "Jouable dès le début de la partie"
	elif _session.city.owns_model(_tower):
		status = "Modèle acquis" if not _session.city.can_build_tower(_tower) else "Modèle disponible sur la carte"
	elif _session.city.needs_research(_tower):
		status = "Termine les recherches pour acheter ce modèle à l’usine."
	else:
		status = "Modèle disponible à l’usine pour %d or" % CityState.MODEL_COST
	if _tower not in CityState.PLAYABLE_TOWERS:
		status += "   •   Pas encore jouable"
	_label(status, 960, 889, 23, PALE, false, 918)

func _summary() -> void:
	_panel(SUMMARY)
	_title("Vue d’ensemble", Vector2(960, 287), 49, 640)
	_label("%d / %d recherches acquises" % [_research.learned.size(), Research.TECH.size()], 960, 342, 26, TURQUOISE)
	for i in Research.DOMAINS.size():
		var key: String = Research.DOMAINS.keys()[i]
		var action := "tech_tab_" + key
		var rect: Rect2 = _areas[action]
		var y := rect.get_center().y
		_box(rect, 25, "violet", hover == action, 3)
		_art(i + 12, Vector2(611, y), 74)
		_label(Research.DOMAINS[key], 678, y, 30, CREAM, true)
		_count(1256, y, _research.progress(key), false, 100)
		_arrow_right(Vector2(1332, y))
	_label("%d pièce d’or par recherche" % Research.COST, 960, 703, 26, GOLD)
	_box(_areas.tech_reset, 26, "tab", hover == "tech_reset")
	_label("Réinitialiser les recherches", 960, 791, 29)

func _reset() -> void:
	_panel(RESET)
	_title("Réinitialiser les recherches ?", Vector2(960, 406), 42, 786)
	_paragraph("Les recherches seront effacées sans remboursement. Tu garderas tes modèles et leurs améliorations.", Vector2(960, 512), 736, 26)
	_box(_areas.tech_close, 27, "tab", hover == "tech_close")
	_label("Annuler", 761, 646, 31)
	_pill(_areas.tech_confirm, 27, "red", hover == "tech_confirm")
	_label("Réinitialiser", 1143, 646, 31)
