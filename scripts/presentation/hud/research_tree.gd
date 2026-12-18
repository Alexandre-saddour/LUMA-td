class_name ResearchTree
extends "res://scripts/presentation/hud/research_boards.gd"
## Les trois domaines sont visibles simultanément. Seule la session achète une recherche.

const INITIAL := {"ARM": "ARM_01", "CHI": "CHI_04", "ENE": "ENE_01"}
const CATALOG := Rect2(203, 122, 1514, 836)
const RESET := Rect2(580, 358, 760, 363)
const WINDOWS := {"catalog": CATALOG, "reset": RESET, "zoom": CATALOG}

var _layout: HudLayout
var _areas: Dictionary
var _selection := INITIAL.duplicate()
var _history: Array[String] = []
var _dialog := ""
var _notice := ""
var _new_models: Array[String] = []
var _remaining := 0.0

func _ready() -> void:
	set_process(false)

func refresh(session: GameSession, theme_data: GameSkin, layout: HudLayout, target: String) -> void:
	if not visible or _session != session:
		_dialog = ""
		_tower = ""
		_scope = 0
		_detail = false
		_from_catalog = false
		_related_page = 0
		_history.clear()
		_clear_notice()
	_session = session
	_research = session.city.research
	_layout = layout
	_page = session.modal
	_areas = layout.menu_buttons(_page)
	skin = theme_data
	_focus(target)
	visible = true
	_arrange()
	queue_redraw()

func _clear_notice() -> void:
	_remaining = 0
	_notice = ""
	_new_models.clear()
	set_process(false)

func _process(dt: float) -> void:
	var celebrating := _remaining > .7
	_remaining -= dt
	if _remaining <= 0 or not visible:
		_clear_notice()
		queue_redraw()
	elif celebrating and _remaining <= .7:
		queue_redraw()

func _announce(text: String) -> void:
	_notice = text
	_remaining = 3.1
	set_process(true)

func _arrange() -> void:
	_tree = HudLayout.MENUS.tech.duplicate()
	var nav_x := 113
	for page in PAGES:
		if page != _page and GameSession.CITY_MENUS[page] in _session.city.built:
			_tree["tech_page_" + page] = Rect2(nav_x, 18, 187, 64)
			nav_x += 197
	if _page == "lab":
		_tree.erase("back")
		_arrange_lab()
	elif _page == "workshop":
		_arrange_shop()
	else:
		_current = _tech
		_tree.tech_reset = Rect2(34, 976, 224, 64)
		for domain in TABS:
			_tree["tech_tab_" + domain] = TABS[domain]
		for id in NODES:
			var r := _ribbon(id)
			var top: float = NODES[id].y - (58 if _large(id) else 51)
			_tree["tech_select_" + id] = Rect2(r.position.x, top, r.size.x, r.end.y - top)
	_arrange_sheet()
	# Les dialogues remplacent toutes les commandes du tableau, y compris les raccourcis.
	_areas.clear()
	match _dialog:
		"zoom":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
		"catalog":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			for i in Research.TOWERS.size():
				var id: String = Research.TOWERS.keys()[i]
				_areas["tech_tower_" + id] = Rect2(247 + i % 5 * 288.4, 300 + floori(i / 5.0) * 314, 272.4, 298)
		"reset":
			_areas.tech_close = Rect2(1228, 395, 58, 58)
			_areas.tech_cancel = Rect2(764, 604, 170, 72)
			_areas.tech_confirm = Rect2(948, 604, 209, 72)
		_:
			_areas.merge(_tree)

func outside_dialog(point: Vector2) -> bool:
	return _dialog != "" and not WINDOWS[_dialog].has_point(point)

func _select(id: String, remember := true) -> void:
	var page := "tech" if id in Research.TECH else ("lab" if id in Research.GEN else "workshop")
	if GameSession.CITY_MENUS[page] not in _session.city.built:
		_announce("Construis d’abord le bâtiment · " + PAGES[page][2])
		return
	if remember and _current and _current != id:
		_history.append(_current)
		if _history.size() > 36:
			_history.pop_front()
	if page == "tech":
		_tech = id
		_selection[id.get_slice("_", 0)] = id
	elif page == "lab":
		_specimen = id
	else:
		_module = id
		_family = Research.MODULES[id].family
		if not _matches(id):
			_scope = 0
	_switch(page)

func _switch(page: String) -> void:
	_related_page = 0
	if _page != page:
		_page = page
		_areas = _layout.menu_buttons(page)
		_session.change_research_building(page)
	_tower = ""
	_from_catalog = false
	_dialog = ""

func _stop_tracking() -> void:
	_tower = ""
	_dialog = "catalog" if _from_catalog else ""
	_from_catalog = false

func _study() -> void:
	var before := _research.completed()
	if not _session.research(_current):
		return
	var names := PackedStringArray()
	for id in _research.completed():
		if id not in before:
			_new_models.append(id)
			names.append(Research.TOWERS[id].name)
	if names.is_empty():
		_announce(("Module fabriqué   •   " if _page == "workshop" else "Recherche terminée   •   ") + Research.entry(_current).name)
	else:
		_announce("Études terminées   •   " + "   ·   ".join(names))

func activate(action: String) -> void:
	if action not in _areas or _session.modal != _page:
		return
	_clear_notice()
	match action:
		"tech_close", "tech_cancel":
			_dialog = ""
		"tech_catalog": _dialog = "catalog"
		"tech_reset": _dialog = "reset"
		"tech_confirm":
			_session.reset_research()
			_selection = INITIAL.duplicate()
			_history.clear()
			_select(INITIAL.ARM, false)
			_announce("Recherches réinitialisées")
		"tech_study": _study()
		"tech_more": _related_page = (_related_page + 1) % ceili(_related_ids.size() / 6.0)
		"tech_zoom": _dialog = "zoom"
		"tech_detail": _detail = not _detail
		"tech_prev", "tech_next_item":
			var options := _known if _page == "lab" else _listed.filter(_matches)
			_select(options[posmod(options.find(_current) + (-1 if action == "tech_prev" else 1), options.size())])
		_ when action.begins_with("tech_page_"):
			if _current:
				_history.append(_current)
			_switch(action.trim_prefix("tech_page_"))
		_ when action in _diagram:
			_select(_diagram[action].id)
		_ when action.begins_with("tech_family_"):
			_family = _families[action.get_slice("_", 2).to_int()]
			_tower = ""
			_detail = false
		_ when action.begins_with("tech_filter_"):
			_scope = action.get_slice("_", 2).to_int()
			_tower = ""
		"tech_previous", "back":
			if action == "tech_previous" and _page != "lab" and _tower:
				_stop_tracking()
			elif action == "tech_previous" and _page != "lab" and _history:
				_select(_history.pop_back(), false)
			else:
				_session.back()
				_session.feedback.emit("ui")
				return
		"tech_return", "tech_untrack": _stop_tracking()
		"tech_required", "tech_next": _select(_first_link)
		_ when action.begins_with("tech_tower_"):
			_tower = action.trim_prefix("tech_tower_")
			_from_catalog = _dialog == "catalog"
			_dialog = ""
		_ when action.begins_with("tech_tab_"):
			_select(_selection[action.trim_prefix("tech_tab_")])
		_ when action.begins_with("tech_select_") or action.begins_with("tech_link_"):
			_select(action.trim_prefix("tech_select_").trim_prefix("tech_link_"))
	if action != "tech_study":
		_session.feedback.emit("ui")
	hover = ""
	_arrange()
	queue_redraw()

func _neighbor(direction: Vector2) -> String:
	var best := _tech
	var distance := INF
	for id in NODES:
		var delta: Vector2 = NODES[id] - NODES[_tech]
		var advance := delta.dot(direction)
		var score := advance + absf(delta.cross(direction)) * 1.35
		if advance > 0 and score < distance:
			distance = score
			best = id
	return best

func key(code: int, shift: bool, focus: String) -> String:
	if code == KEY_ESCAPE:
		if _dialog:
			activate("tech_close")
		elif _page == "lab":
			activate("tech_previous")
		else:
			activate("tech_return" if _tower else "back")
		return ""
	if code == KEY_C:
		_session.back()
		return ""
	var directions := {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_DOWN: Vector2.DOWN, KEY_UP: Vector2.UP}
	if not _dialog:
		if code == KEY_T:
			activate("tech_catalog")
			return ""
		var number := code - (KEY_KP_1 if code >= KEY_KP_1 else KEY_1)
		if _page == "tech" and number >= 0 and number < TABS.size():
			activate("tech_tab_" + TABS.keys()[number])
			return "tech_select_" + _tech
		if _page == "tech" and code in directions:
			var next := _neighbor(directions[code])
			activate("tech_select_" + next)
			return "tech_select_" + next
	if code == KEY_TAB or code in directions:
		var keys := _areas.keys()
		var step := -1 if code in [KEY_LEFT, KEY_UP] or (code == KEY_TAB and shift) else 1
		var index := keys.find(focus)
		if index < 0:
			return keys[-1] if step < 0 else keys[0]
		return keys[posmod(index + step, keys.size())]
	if code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		if focus in _areas:
			activate(focus)
		return ""
	return focus

func _draw() -> void:
	if not _research:
		return
	if _page == "tech":
		# Recadrer le décor pour dégager la première colonne de l’arbre.
		var size := ART.decor.get_size()
		var crop := size.x * .11
		draw_texture_rect_region(ART.decor, Rect2(0, 0, 1920, 1080), Rect2(crop, 0, size.x - crop, size.y))
	else:
		_image(ART.decor, 960, 540, 1920)
	_header(_tree, _session.wallet.balance, _page)
	if _page == "lab":
		_lab()
	elif _page == "workshop":
		_shop()
	else:
		_box(_tree.tech_reset, "tech_reset")
		_art("relancer", Vector2(70, 1008), 32)
		_label("Réinitialiser", 164, 1008, 23)
		_art("bravo" if _remaining > .7 else "robot", Vector2(442, 816), 164)
		var target := _tower
		if not target and not _dialog and hover.begins_with("tech_tower_"):
			target = hover.trim_prefix("tech_tower_")
		var path: Array = _path(target) if target else []
		var direct: Array = Research.TOWERS[target].req if target else []
		for domain in TABS:
			var chosen := _tech.begins_with(domain)
			if _tower:
				chosen = path.any(func(id): return id.begins_with(domain))
			_tab(domain, TABS[domain], chosen)
		_links()
		for id in NODES:
			_node(id, not _tower and _tech == id, direct, path)
	_sheet()
	if _notice:
		_draw_notice()
	elif _tower:
		_tracking()
	if _dialog:
		draw_rect(Rect2(0, 0, 1920, 1080), Color("000f32bc"))
		_surface(WINDOWS[_dialog], 32)
		_close_button(_areas.tech_close, "tech_close")
		match _dialog:
			"zoom": _zoom()
			"catalog": _catalog()
			"reset": _reset()

func _tracking() -> void:
	var title: String = Research.TOWERS[_tower].name
	var width := maxf(546, _width(title, 23) + _width(_progress, 23) + 145)
	var box := Rect2(1028 - width, 906, width, 48)
	_box(box, "", Color("072756"), Color("4680bb"), 21)
	_art("viseur", Vector2(box.position.x + 30, 930), 27)
	_label(title, box.position.x + 54, 930, 23, YELLOW, true)
	_text_at(_progress, 962, 938, 23, PAPER, 283, HORIZONTAL_ALIGNMENT_RIGHT)
	_art("fermer", _tree.tech_untrack.get_center(), 34)
	_highlight(_tree.tech_untrack, "tech_untrack", 15)

func _draw_notice() -> void:
	var icons := _new_models.size() * 52
	var w := minf(1118, _width(_notice, 23) + 56 + icons)
	_box(Rect2(757 - w * .5, 904, w, 52), "", NAVY, Color("26caad"), 19)
	for i in _new_models.size():
		_tower_portrait(_new_models[i], Vector2(801 - w * .5 + i * 52, 930), 49)
	_label(_notice, 757 + icons * .5, 930, 23, MINT, false, w - icons - 40)

func _dialog_title(icon: String, title: String, y: int) -> void:
	var w := _width(title, 41)
	_art(icon, Vector2(952 - w * .5, y), 55)
	_label(title, 995, y, 41)

func _catalog() -> void:
	var ready := _research.completed()
	_dialog_title("livre", "Tours  ·  %d / %d" % [ready.size(), Research.TOWERS.size()], 191)
	_label("Choisis une tour pour repérer les recherches nécessaires dans les trois arbres.", 960, 257, 24, LIGHT)
	for id in Research.TOWERS:
		var info: Dictionary = Research.TOWERS[id]
		var complete: bool = id in ready
		var action: String = "tech_tower_" + id
		var r: Rect2 = _areas[action]
		var x := r.get_center().x
		var y := r.position.y
		if complete:
			_box(r, action, Color("0d425b"), Color("37dca7"))
		else:
			_box(r, action)
		_tower_portrait(id, Vector2(x, y + 84), 146)
		_label(info.name, x, y + 169, 26, PAPER, false, 252)
		_label(info.cat, x, y + 203, 21, LIGHT)
		var total: int = info.req.size()
		var n := total - _research.missing_for(id).size()
		var status := "%d / %d recherche%s" % [n, total, "" if total == 1 else "s"]
		if complete:
			status = "Disponible au départ" if id == "luciole" else "Études terminées"
		_label(status, x, y + 243, 21, MINT if complete else CYAN, false, 252)
		_meter(Rect2(x - 91.5, y + 267, 183, 8), 1.0 if complete else float(n) / total, MINT)

func _reset() -> void:
	_label("Réinitialiser le centre ?", 960, 426, 36)
	_paragraph("Les recherches techniques seront effacées sans remboursement. Tu garderas tes bâtiments, tes études génétiques, tes modules et tes tours.", Vector2(960, 525), 650, 26)
	_box(_areas.tech_cancel, "tech_cancel")
	_label("Annuler", 849, 640, 26)
	_box(_areas.tech_confirm, "tech_confirm", YELLOW, Color("fff396"), 18)
	_label("Réinitialiser", 1053, 640, 27, NAVY)


func _zoom() -> void:
	var info: Dictionary = Research.TOWERS[_tower] if _tower else Research.entry(_current)
	_label(info.name, 960, 204, 42)
	if _tower:
		_tower_portrait(_tower, Vector2(960, 578), 570)
	elif _current in Research.MODULES:
		_art(_current, Vector2(565, 551), 486)
		_label("Exemple", 1230, 325, 32, CYAN)
		_paragraph(info.example, Vector2(1230, 451), 700, 26)
		_label("Limites", 1230, 607, 32, CYAN)
		_paragraph(info.limit, Vector2(1230, 728), 700, 26)
	else:
		_art(_current, Vector2(960, 578), 570)
