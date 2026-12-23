class_name ResearchTree
extends "res://scripts/presentation/hud/factory_list.gd"
## La navigation et les commandes des bâtiments stratégiques passent par la session.

const INITIAL := {"ARM": "ARM_01", "CHI": "CHI_04", "ENE": "ENE_01"}
const CATALOG := Rect2(203, 122, 1514, 836)
const RESET := Rect2(580, 358, 760, 363)
const WINDOWS := {"catalog": CATALOG, "reset": RESET, "zoom": CATALOG, "related": CATALOG, "bestiary": CATALOG}

var _layout: HudLayout
var _areas: Dictionary
var _selection := INITIAL.duplicate()
var _dialog := ""
var _notice := ""
var _new_models: Array[String] = []
var _remaining := 0.0

func _ready() -> void:
	set_process(false)
	hidden.connect(_on_hidden)

func _on_hidden() -> void:
	_reset_factory_assembly()
	_release_portrait()
	_clear_notice()

func navigation() -> Array:
	return [_dialog, _wide, _current, _tower, _studies_open, _scope, _detail, _mount_page]

func refresh(session: GameSession, theme_data: GameSkin, layout: HudLayout, target: String) -> void:
	if _session != session:
		_reset_factory_assembly()
		_factory_model = "luciole"
		_factory_stats.clear()
	if not visible or _session != session:
		_dialog = ""
		_tower = ""
		_scope = 0
		_detail = false
		_studies_open = false
		if session.city.research.active_study or _session != session:
			_specimen = session.city.research.active_study
		_wide = false
		_from_catalog = false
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
	set_process(_factory_assembly_active())

func _process(dt: float) -> void:
	if not visible:
		return
	var redraw := _advance_factory_assembly(dt)
	if _remaining > 0.0:
		var celebrating := _remaining > .7
		_remaining -= dt
		if _remaining <= 0:
			_clear_notice()
			redraw = true
		elif celebrating and _remaining <= .7:
			redraw = true
	if redraw:
		queue_redraw()
	set_process(_remaining > 0.0 or _factory_assembly_active())

func _announce(text: String) -> void:
	_notice = text
	_remaining = 3.1
	set_process(true)

func _arrange() -> void:
	if _page != "factory":
		_reset_factory_assembly()
	if _page != "factory" and (_dialog != "zoom" or not _tower):
		_release_portrait()
	_tree = {
		"back": Rect2(36, 36, 66, 66),
		"tech_expand": Rect2(_stage_width() - 102, 36, 66, 66),
	}
	if not _wide:
		_tree.tech_catalog = Rect2(1336, 36, 239, 66)
		var i := 0
		for page in PAGES:
			if page != _page and GameSession.CITY_MENUS[page] in _session.city.built:
				_tree["tech_page_" + page] = _page_tab_rect(i)
			i += 1
	_diagram.clear()
	if _page == "lab":
		_arrange_lab()
	elif _page == "workshop":
		_arrange_shop()
	elif _page == "factory":
		_arrange_factory(_layout)
	else:
		_current = _tech
		_tree.tech_reset = Rect2(_stage_width() - 228, 975, 192, 66)
		for domain in TABS:
			_tree["tech_tab_" + domain] = _branch_rect(domain)
		for id in NODES:
			var r := _ribbon(id)
			var top: float = _tech_position(id).y - 48
			_tree["tech_select_" + id] = Rect2(r.position.x, top, r.size.x, r.end.y - top)
	if not _wide and _page != "factory":
		_arrange_sheet()
	# Une fenêtre modalise ses commandes, y compris au clavier.
	_areas.clear()
	match _dialog:
		"zoom":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
		"bestiary":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			var ids := Bestiary.species_by_id.keys()
			for key in _bestiary:
				_areas["tech_select_" + key] = _bestiary_cell(ids.find(_bestiary[key].id))
		"catalog":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			for i in Research.CATALOG.size():
				var id: String = Research.CATALOG[i]
				_areas["tech_tower_" + id] = Rect2(251 + i % 2 * 716, 280 + floori(i / 2.0) * 124, 702, 111)
		"related":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			for i in _related_ids.size():
				_areas["tech_link_" + _related_ids[i]] = Rect2(251 + i % 2 * 716, 280 + floori(i / 2.0) * 140, 702, 122)
		"reset":
			_areas.tech_close = Rect2(1228, 395, 58, 58)
			_areas.tech_cancel = Rect2(764, 604, 170, 72)
			_areas.tech_confirm = Rect2(948, 604, 209, 72)
		_:
			_areas.merge(_tree)
	set_process(_remaining > 0.0 or _factory_assembly_active())

func outside_dialog(point: Vector2) -> bool:
	return _dialog != "" and not WINDOWS[_dialog].has_point(point)

func stage_right() -> float:
	return _stage_width() + _screen_margin().x

func hit(point: Vector2) -> String:
	if outside_dialog(point):
		return "tech_close"
	var margin := _screen_margin()
	for id in _areas:
		var rect: Rect2 = _areas[id]
		if _dialog.is_empty():
			if id == "back":
				rect.position.x -= margin.x
			elif id == "tech_expand" or (not _wide and rect.position.x >= PANEL.position.x):
				rect.position.x += margin.x
		if rect.grow(4).has_point(point):
			return "back" if id == "close" else id
	return ""

func _select(id: String) -> void:
	var page := "workshop"
	if id in Research.TECH:
		page = "tech"
	elif id in Research.GEN or id in _bestiary:
		page = "lab"
	elif id in CityState.FACTORY_TOWERS:
		page = "factory"
	elif id not in Research.MODULES:
		return
	if GameSession.CITY_MENUS[page] not in _session.city.built:
		_announce("Construis d’abord le bâtiment · " + PAGES[page][2])
		return
	if page == "tech":
		_tech = id
		_selection[id.get_slice("_", 0)] = id
	elif page == "lab":
		_specimen = id
	elif page == "factory":
		_factory_model = id
	else:
		_module = id
		_family = Research.MODULES[id].family
		if not _matches(id):
			_scope = 0
	_switch(page)

func _switch(page: String) -> void:
	_studies_open = false
	if _page != page:
		_wide = false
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
	if _page == "lab":
		_studies_open = false
		_announce("Étude lancée   •   " + Research.GEN[_current].name)
		return
	if _page == "workshop" and _scope == 1:
		_scope = 0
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
		"tech_expand":
			_wide = not _wide
			_studies_open = false
		"tech_studies", "tech_studies_close":
			_studies_open = not _studies_open
		"tech_bestiary":
			_studies_open = false
			_dialog = "bestiary"
		"tech_catalog": _dialog = "catalog"
		"tech_reset": _dialog = "reset"
		"tech_confirm":
			_session.reset_research()
			_selection = INITIAL.duplicate()
			_select(INITIAL.ARM)
			_announce("Recherches réinitialisées")
		"tech_study": _study()
		"tech_validate":
			if _session.validate_study(_current):
				_studies_open = false
				_announce("Étude validée   •   " + Research.GEN[_current].name)
		"tech_active": _select(_research.active_study)
		"tech_mounts": _mount_page = (_mount_page + 1) % _mount_pages
		_ when action.begins_with("tech_fit_"):
			var model := action.get_slice("_", 2)
			var local := model == "local"
			if local:
				model = _session.selected.definition.id
			if not _session.equip_module(model, action.get_slice("_", 3).to_int(), _current, local):
				_announce("Ce module occupe déjà l’autre emplacement.")
		"tech_more": _dialog = "related"
		"tech_zoom": _dialog = "zoom"
		"tech_detail": _detail = not _detail
		"tech_prev", "tech_next_item":
			var options: Array = CityState.FACTORY_TOWERS if _page == "factory" else (_bestiary.keys() if _page == "lab" else _members(_family).filter(_matches))
			_select(options[posmod(options.find(_current) + (-1 if action == "tech_prev" else 1), options.size())])
		_ when action.begins_with("tech_page_"):
			if action == "tech_page_lab" and _research.active_study:
				_specimen = _research.active_study
			_switch(action.trim_prefix("tech_page_"))
		_ when action.begins_with("tech_model_"):
			_select(action.trim_prefix("tech_model_"))
		_ when action.begins_with("tech_stat_"):
			_factory_stats[_factory_model] = action.trim_prefix("tech_stat_")
		_ when action.begins_with("model_"):
			if _session.buy_model(action.trim_prefix("model_")):
				_announce("Modèle acquis   •   " + Research.TOWERS[_factory_model].name)
		_ when action.begins_with("improve_"):
			var stat := action.get_slice("_", 2)
			if _session.upgrade_model(_factory_model, stat):
				_announce(Research.TOWERS[_factory_model].name + "   •   Palier acquis : " + FACTORY_STAT_LABELS[stat])
		_ when action in _diagram:
			_select(_diagram[action].id)
		_ when action.begins_with("tech_family_"):
			_family = _families[action.get_slice("_", 2).to_int()]
			_tower = ""
			_detail = false
		_ when action.begins_with("tech_filter_"):
			_scope = action.get_slice("_", 2).to_int()
			_tower = ""
		"back":
			_session.back()
			_session.feedback.emit("ui")
			return
		"tech_return", "tech_untrack": _stop_tracking()
		"tech_required", "tech_next": _select(_first_link)
		_ when action.begins_with("tech_tower_"):
			var id := action.trim_prefix("tech_tower_")
			if _page == "factory":
				_select(id)
			else:
				_tower = id
				_from_catalog = _dialog == "catalog"
				_dialog = ""
		_ when action.begins_with("tech_tab_"):
			_select(_selection[action.trim_prefix("tech_tab_")])
		_ when action.begins_with("tech_select_") or action.begins_with("tech_link_"):
			_select(action.trim_prefix("tech_select_").trim_prefix("tech_link_"))
	if action not in ["tech_study", "tech_validate"] and not action.begins_with("model_") and not action.begins_with("improve_"):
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
		elif _wide:
			activate("tech_expand")
		elif _page == "lab" and _studies_open:
			activate("tech_studies_close")
		else:
			activate("tech_return" if _tower and _page != "lab" else "back")
		return ""
	if code == KEY_C:
		_session.back()
		return ""
	var directions := {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_DOWN: Vector2.DOWN, KEY_UP: Vector2.UP}
	if not _dialog:
		if code == KEY_T and not _wide:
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
		if _page == "factory":
			if code in [KEY_LEFT, KEY_RIGHT]:
				activate("tech_prev" if code == KEY_LEFT else "tech_next_item")
				return "tech_model_" + _factory_model
			if code in [KEY_UP, KEY_DOWN] and _factory_owned() and not _wide:
				var stats := CityState.UPGRADE_LIMITS.keys()
				var stat: String = stats[posmod(stats.find(_factory_stat()) + (-1 if code == KEY_UP else 1), stats.size())]
				activate("tech_stat_" + stat)
				return "tech_stat_" + stat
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
	_move_draw(Vector2.ZERO)
	var margin := _screen_margin()
	draw_rect(_screen_area(), Color("091b3e"))
	if _page != "factory":
		var extent := Vector2(1920 if _wide else 1348, 1080)
		var scenery := Rect2(-margin, extent + margin * 2.0)
		if margin == Vector2.ZERO:
			draw_texture_rect(SCENERY[_page], scenery, false)
		else:
			_screen_cover(SCENERY[_page], scenery)
	if _page == "factory":
		_factory()
	elif _page == "lab":
		_lab()
	elif _page == "workshop":
		_shop()
	else:
		_box(_tree.tech_reset, "tech_reset", Color("09245266"), Color("09245266"), 20)
		_art("relancer", Vector2(_tree.tech_reset.position.x + 24, 1008), 29)
		_label("Réinitialiser", _tree.tech_reset.get_center().x + 8, 1008, 23)
		_art("bravo" if _remaining > .7 else "robot", Vector2(377 * _stage_width() / STAGE_WIDTH, 870), 150)
		var target := _tower
		if not target and not _dialog and hover.begins_with("tech_tower_"):
			target = hover.trim_prefix("tech_tower_")
		var path: Array = _path(target) if target else []
		var direct: Array = Research.TOWERS[target].req if target else Research.TECH[_tech].req
		for domain in TABS:
			var chosen := _tech.begins_with(domain)
			if _tower:
				chosen = path.any(func(id): return id.begins_with(domain))
			_tab(domain, _branch_rect(domain), chosen)
		_links("" if target else _tech)
		for id in NODES:
			_node(id, not _tower and _tech == id, direct, path)
	if not _wide:
		var panel := Rect2(PANEL.position + Vector2(margin.x, -margin.y), PANEL.size + Vector2(0, margin.y * 2.0))
		draw_texture_rect(PANEL_ART, panel, false)
	_header(_tree, _session.wallet.balance, _page, _wide)
	if not _wide:
		if _page == "factory":
			_factory_sheet()
		else:
			_sheet()
		if _tower and not _dialog:
			_close_button(_tree.tech_untrack, "tech_untrack")
	_move_draw(Vector2.ZERO)
	if _notice:
		_draw_notice()
	if _dialog:
		draw_rect(_screen_area(), Color("000f32bc"))
		_surface(WINDOWS[_dialog], 32)
		_close_button(_areas.tech_close, "tech_close")
		match _dialog:
			"zoom": _zoom()
			"catalog": _catalog()
			"reset": _reset()
			"related": _related()
			"bestiary": _bestiary_view()

func _draw_notice() -> void:
	var icons := _new_models.size() * 52
	var w := minf(1118, _width(_notice, 23) + 56 + icons)
	var center := _stage_width() * .5
	var y := 100.0 if _page == "factory" else (863.0 if _page == "lab" else 1000.0)
	_box(Rect2(center - w * .5, y, w, 52), "", NAVY, Color("26caad"), 19)
	for i in _new_models.size():
		_tower_portrait(_new_models[i], Vector2(center + 44 - w * .5 + i * 52, y + 26), 49)
	_label(_notice, center + icons * .5, y + 26, 23, MINT, false, w - icons - 40)

func _dialog_title(icon: String, title: String, y: int) -> void:
	var w := _width(title, 41)
	_art(icon, Vector2(952 - w * .5, y), 55)
	_label(title, 995, y, 41)

func _catalog() -> void:
	var ready := _research.completed()
	_dialog_title("livre", "Tours débloquées · %d / %d" % [ready.size(), Research.CATALOG.size()], 191)
	_label("Choisis une tour pour consulter ses recherches requises.", 960, 247, 24, LIGHT)
	for id in Research.CATALOG:
		var info: Dictionary = Research.TOWERS[id]
		var complete: bool = id in ready
		var action: String = "tech_tower_" + id
		var r: Rect2 = _areas[action]
		_box(r, action, Color("193c6c99"), Color("37dca7") if complete else Color("193c6c99"), 18)
		_tower_portrait(id, r.position + Vector2(70, 55), 84)
		_label(info.name, r.position.x + 136, r.position.y + 38, 29, PAPER, true, 430)
		_label(info.cat, r.position.x + 136, r.position.y + 78, 22, LIGHT, true, 400)
		_art("acquis" if complete else "attente", Vector2(r.end.x - 39, r.get_center().y), 36)

func _related() -> void:
	_dialog_title("ARM_07", "Modules associés · %d" % _related_ids.size(), 191)
	for id in _related_ids:
		var key: String = "tech_link_" + id
		var rect: Rect2 = _areas[key]
		var info: Dictionary = Research.MODULES[id]
		_box(rect, key, Color("193c6c99"), Color("193c6c99"), 18)
		_art(id, rect.position + Vector2(68, 61), 81)
		_label(info.name, rect.position.x + 133, rect.position.y + 43, 27, PAPER, true, 510)
		_label(info.family, rect.position.x + 133, rect.position.y + 82, 22, LIGHT, true, 475)
		_art(_status(id), Vector2(rect.end.x - 39, rect.get_center().y), 36)

func _bestiary_cell(i: int) -> Rect2:
	return Rect2(251 + i % 6 * 238, 241 + floori(i / 6.0) * 112, 228, 102)

func _bestiary_view() -> void:
	_dialog_title("livre", "Bestiaire · %d / %d" % [_bestiary.size(), Bestiary.species_by_id.size()], 184)
	var ids := Bestiary.species_by_id.keys()
	for i in ids.size():
		if not _research.discovered(ids[i]):
			var cell := _bestiary_cell(i)
			_rounded(cell, 18, Color("102b51"))
			_label("?", cell.get_center().x, cell.get_center().y, 34, Color("4c6b92"))
	for id in _bestiary:
		var species := _bestiary[id]
		var action := "tech_select_" + id
		var rect: Rect2 = _areas[action]
		var center := rect.get_center()
		var outline := MINT if id == _research.active_study else Color("28568b")
		_box(rect, action, Color("193c6c"), CYAN if id == _current else outline, 18)
		_creature(species, center - Vector2(0, 15), 60)
		_label(species.display_name, center.x, center.y + 30, 21, YELLOW if species.boss else PAPER, false, rect.size.x - 12)
		if id in Research.GEN:
			_art(_status(id), rect.position + Vector2(rect.size.x - 25, 23), 28)

func _reset() -> void:
	_label("Réinitialiser le centre ?", 960, 426, 36)
	_paragraph("Les recherches techniques seront effacées sans remboursement. Tu garderas tes bâtiments, tes études génétiques, tes modules et tes tours.", Vector2(960, 525), 650, 26)
	_box(_areas.tech_cancel, "tech_cancel")
	_label("Annuler", 849, 640, 26)
	_box(_areas.tech_confirm, "tech_confirm", ACTION_COLOR, ACTION_COLOR, 18)
	_label("Réinitialiser", 1053, 640, 27, NAVY)


func _zoom_sections(info: Dictionary) -> Array[Dictionary]:
	const WIDTH := 700.0
	const HEADING_PX := 30
	const BODY_PX := 25
	const LINE_STEP := BODY_PX + 5
	const HEADING_GAP := 48.0
	const SECTION_GAP := 54.0
	const TOP := 272.0
	const BOTTOM := 918.0
	var raw := [
		["Effet détaillé", info.detail, PAPER],
		["Exemple", info.example, PALE],
		["Limites", info.limit, PALE],
	]
	var blocks: Array[Dictionary] = []
	var total := 0.0
	for item in raw:
		var lines := _paragraph_lines(item[1], WIDTH, BODY_PX)
		var body_h := BODY_PX + maxf(0, lines.size() - 1) * LINE_STEP
		var height := HEADING_GAP + body_h
		blocks.append({"title": item[0], "text": item[1], "ink": item[2], "lines": lines, "body_h": body_h, "height": height})
		total += height
	var gap := minf(SECTION_GAP, maxf(24.0, (BOTTOM - TOP - total) / maxf(1, blocks.size() - 1)))
	var stack_h := total + gap * maxf(0, blocks.size() - 1)
	var y := TOP + maxf(0.0, (BOTTOM - TOP - stack_h) * 0.5)
	for block in blocks:
		block.top = y
		block.title_y = y + HEADING_PX * 0.5
		block.body_y = y + HEADING_GAP + block.body_h * 0.5
		block.bottom = y + block.height
		block.width = WIDTH
		block.heading_px = HEADING_PX
		block.body_px = BODY_PX
		y += block.height + gap
	return blocks

func _zoom() -> void:
	var info: Dictionary = Research.TOWERS[_tower] if _tower else Research.entry(_current)
	_label(info.name, 960, 204, 42)
	if _tower:
		_tower_portrait(_tower, Vector2(960, 578), 570)
	else:
		_art(_current, Vector2(565, 551), 486)
		for block in _zoom_sections(info):
			_label(block.title, 1230, block.title_y, block.heading_px, CYAN)
			_paragraph(block.text, Vector2(1230, block.body_y), block.width, block.body_px, block.ink)
