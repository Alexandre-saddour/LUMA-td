class_name ResearchTree
extends HudCanvas
## La navigation et les commandes des bâtiments stratégiques passent par la session.

signal feedback(cue: String)

var ui := ResearchCanvas.new(self)
var sheet := ResearchSheet.new(ui)
var lab := LaboratoryPanel.new(ui)
var workshop := WorkshopPanel.new(ui)
var factory := FactoryList.new(ui, sheet)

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
	ui.reveal = ResearchCanvas.ResearchReveal.new(ui)
	add_child(ui.reveal)
	ui.reveal.updated.connect(_sync_reveal)
	set_process(false)
	hidden.connect(_on_hidden)

func _on_hidden() -> void:
	ui.reveal.finish()
	factory.reset_assembly()
	_release_portrait()
	_clear_notice()

func navigation() -> Array:
	return [_dialog, ui.expanded, ui.selected_id, ui.tower, lab.studies_open, workshop.scope, workshop.detail, sheet.mount_page]

func refresh(session: GameSession, theme_data: GameSkin, layout: HudLayout, target: String) -> void:
	if ui.session != session:
		factory.reset_assembly()
		factory.model = "luciole"
		factory.displayed_model = "luciole"
		factory.stats.clear()
		_selection = INITIAL.duplicate()
		ui.tech = INITIAL.ARM
	if not visible or ui.session != session:
		ui.reveal.finish()
		_dialog = ""
		ui.tower = ""
		workshop.scope = 0
		workshop.detail = false
		lab.studies_open = false
		if session.city.research.active_study or ui.session != session:
			lab.specimen = session.city.research.active_study
		ui.expanded = false
		ui.from_catalog = false
		_clear_notice()
	ui.session = session
	_layout = layout
	ui.active_page = session.modal
	_areas = layout.menu_buttons(ui.active_page)
	skin = theme_data
	ui.focus(target)
	visible = true
	_arrange()
	queue_redraw()

func _clear_notice() -> void:
	_remaining = 0
	_notice = ""
	_new_models.clear()
	_update_processing()

func _update_processing() -> void:
	set_process(_remaining > 0.0 or factory.assembly_active() or ui.reveal.visible)

func _process(dt: float) -> void:
	if not visible:
		return
	var redraw := factory.advance_assembly(dt)
	if ui.reveal.visible:
		ui.reveal.advance(dt)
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
	_update_processing()

func _announce(text: String, duration := 3.1) -> void:
	_notice = text
	_remaining = duration
	set_process(true)

func _arrange() -> void:
	if ui.reveal.visible and (ui.active_page != "tech" or _dialog or not ui.reveal.arrivals.keys().all(ui.session.city.tech_visible)):
		ui.reveal.finish()
	if ui.active_page != "factory":
		factory.reset_assembly()
	if ui.active_page != "factory" and (_dialog != "zoom" or not ui.tower):
		_release_portrait()
	ui.buttons = {
		"back": Rect2(36, 36, 66, 66),
		"tech_expand": Rect2(ui.stage_width() - 102, 36, 66, 66),
	}
	if not ui.expanded:
		ui.buttons.tech_catalog = Rect2(1336, 36, 239, 66)
		var i := 0
		for page in ui.pages():
			if page != ui.active_page:
				ui.buttons["tech_page_" + page] = ui.page_tab_rect(i)
			i += 1
	workshop.diagram.clear()
	if ui.active_page == "lab":
		lab.arrange()
	elif ui.active_page == "workshop":
		workshop.arrange()
	elif ui.active_page == "factory":
		factory.arrange(_layout)
	else:
		if not ui.session.city.tech_visible(ui.tech):
			ui.tech = INITIAL.ARM
		if ui.session.take_chemistry_reveal():
			ui.reveal.start(true)
			_announce("Laboratoire   •   %d nouvelles recherches en Chimie" % ui.reveal.arrivals.size(),
					ResearchCanvas.ResearchReveal.DURATION - ui.reveal.elapsed)
		ui.selected_id = ui.tech
		ui.buttons.tech_reset = Rect2(ui.stage_width() - 228, 975, 192, 66)
		for domain in ResearchCanvas.TABS:
			ui.buttons["tech_tab_" + domain] = ui.branch_rect(domain)
		_position_research()
	if not ui.expanded and ui.active_page != "factory":
		sheet.arrange()
	# Une fenêtre modalise ses commandes, y compris au clavier.
	_areas.clear()
	match _dialog:
		"zoom":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
		"bestiary":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			var ids := ui.session.campaign.species.keys()
			for key in lab.bestiary:
				_areas["tech_select_" + key] = _bestiary_cell(ids.find(lab.bestiary[key].id))
		"catalog":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			var catalog := ui.catalog()
			for i in catalog.size():
				var id: String = catalog[i]
				_areas["tech_tower_" + id] = Rect2(251 + i % 2 * 716, 280 + floori(i / 2.0) * 124, 702, 111)
		"related":
			_areas.tech_close = Rect2(1615, 160, 58, 58)
			for i in sheet.related_ids.size():
				_areas["tech_link_" + sheet.related_ids[i]] = Rect2(251 + i % 2 * 716, 280 + floori(i / 2.0) * 140, 702, 122)
		"reset":
			_areas.tech_close = Rect2(1228, 395, 58, 58)
			_areas.tech_cancel = Rect2(764, 604, 170, 72)
			_areas.tech_confirm = Rect2(948, 604, 209, 72)
		_:
			_areas.merge(ui.buttons)
	_update_processing()

func _position_research() -> void:
	for id in ui.shown_nodes():
		var r := ui.ribbon(id)
		var top := ui.tech_position(id).y - 48
		ui.buttons["tech_select_" + id] = Rect2(r.position.x, top, r.size.x, r.end.y - top)

func _sync_reveal() -> void:
	if visible and ui.active_page == "tech" and not _dialog:
		_position_research()
		_areas.merge(ui.buttons, true)
		queue_redraw()

func outside_dialog(point: Vector2) -> bool:
	return _dialog != "" and not WINDOWS[_dialog].has_point(point)

func stage_right() -> float:
	return ui.stage_width() + screen_margin().x

func hit(point: Vector2) -> String:
	if outside_dialog(point):
		return "tech_close"
	var margin := screen_margin()
	for id in _areas:
		var rect: Rect2 = _areas[id]
		if _dialog.is_empty():
			if id == "back":
				rect.position.x -= margin.x
			elif id == "tech_expand" or (not ui.expanded and rect.position.x >= ResearchCanvas.PANEL.position.x):
				rect.position.x += margin.x
		if rect.grow(4).has_point(point):
			return "back" if id == "close" else id
	return ""

func _select(id: String) -> void:
	var page := "workshop"
	if id in Research.TECH:
		if not ui.session.city.tech_visible(id):
			return
		page = "tech"
	elif id in Research.GEN or id in lab.bestiary:
		page = "lab"
	elif id in factory.models():
		page = "factory"
	elif id not in Research.MODULES:
		return
	if GameSession.CITY_MENUS[page] not in ui.session.city.built:
		_announce("Construis d’abord le bâtiment · " + ResearchCanvas.PAGES[page][2])
		return
	if page == "tech":
		ui.tech = id
		_selection[id.get_slice("_", 0)] = id
	elif page == "lab":
		lab.specimen = id
	elif page == "factory":
		factory.model = id
		if not factory.owns_model():
			ui.expanded = false
	else:
		workshop.selected_module = id
		workshop.family = Research.MODULES[id].family
		if not workshop.matches(id):
			workshop.scope = 0
	_switch(page)

func _switch(page: String) -> void:
	lab.studies_open = false
	if ui.active_page != page:
		ui.expanded = false
		ui.active_page = page
		_areas = _layout.menu_buttons(page)
		ui.session.change_research_building(page)
	ui.tower = ""
	ui.from_catalog = false
	_dialog = ""

func _stop_tracking() -> void:
	ui.tower = ""
	_dialog = "catalog" if ui.from_catalog else ""
	ui.from_catalog = false

func _study() -> void:
	var before := ui.research.completed()
	var reveal := ui.selected_id == Research.WORKSHOP_UNLOCK and not ui.session.city.modules_revealed
	if not ui.session.research(ui.selected_id):
		return
	if reveal:
		ui.reveal.start()
	if ui.active_page == "lab":
		lab.studies_open = false
		_announce("Étude lancée   •   " + Research.GEN[ui.selected_id].name)
		return
	if ui.active_page == "workshop" and workshop.scope == 1:
		workshop.scope = 0
	var names := PackedStringArray()
	for id in ui.research.completed():
		if id not in before:
			_new_models.append(id)
			names.append(Research.TOWERS[id].name)
	if names.is_empty():
		_announce(("Module fabriqué   •   " if ui.active_page == "workshop" else "Recherche terminée   •   ") + Research.entry(ui.selected_id).name)
	else:
		_announce("Études terminées   •   " + "   ·   ".join(names))

func activate(action: String) -> void:
	if action not in _areas or ui.session.modal != ui.active_page:
		return
	_clear_notice()
	match action:
		"tech_close", "tech_cancel":
			_dialog = ""
		"tech_expand":
			ui.expanded = not ui.expanded
			lab.studies_open = false
		"tech_studies", "tech_studies_close":
			lab.studies_open = not lab.studies_open
		"tech_bestiary":
			lab.studies_open = false
			_dialog = "bestiary"
		"tech_catalog": _dialog = "catalog"
		"tech_reset": _dialog = "reset"
		"tech_confirm":
			ui.session.reset_research()
			_selection = INITIAL.duplicate()
			_select(INITIAL.ARM)
			_announce("Recherches réinitialisées")
		"tech_study": _study()
		"tech_validate":
			if ui.session.validate_study(ui.selected_id):
				lab.studies_open = false
				_announce("Étude validée   •   " + Research.GEN[ui.selected_id].name)
		"tech_active": _select(ui.research.active_study)
		"tech_mounts": sheet.mount_page = (sheet.mount_page + 1) % sheet.mount_pages
		_ when action.begins_with("tech_slot_"):
			var model := action.get_slice("_", 2)
			if model == "local":
				model = ui.session.selected.definition.id
			if GameSession.CITY_MENUS.factory in ui.session.city.built:
				factory.stats[model] = "modules"
			_select(model)
		_ when action.begins_with("tech_fit_"):
			var model := action.get_slice("_", 2)
			var local := model == "local"
			if local:
				model = ui.session.selected.definition.id
			var slot := action.get_slice("_", 3).to_int()
			if not ui.session.equip_module(model, slot, ui.selected_id, local):
				if slot >= ui.session.city.module_slots(model):
					_announce("Débloque cet emplacement à l’usine.")
				else:
					_announce("Ce module occupe déjà l’autre emplacement.")
		"tech_more": _dialog = "related"
		"tech_zoom": _dialog = "zoom"
		"tech_detail": workshop.detail = not workshop.detail
		"tech_prev", "tech_next_item":
			var options: Array = factory.models() if ui.active_page == "factory" else (lab.bestiary.keys() if ui.active_page == "lab" else workshop.members(workshop.family).filter(workshop.matches))
			_select(options[posmod(options.find(ui.selected_id) + (-1 if action == "tech_prev" else 1), options.size())])
		_ when action.begins_with("tech_page_"):
			if action == "tech_page_lab" and ui.research.active_study:
				lab.specimen = ui.research.active_study
			_switch(action.trim_prefix("tech_page_"))
		_ when action.begins_with("tech_model_"):
			_select(action.trim_prefix("tech_model_"))
		_ when action.begins_with("tech_stat_"):
			factory.stats[factory.model] = action.trim_prefix("tech_stat_")
		_ when action.begins_with("model_"):
			if ui.session.buy_model(action.trim_prefix("model_")):
				_announce("Modèle acquis   •   " + Research.TOWERS[factory.model].name)
		_ when action.begins_with("improve_"):
			var stat := action.get_slice("_", 2)
			if ui.session.upgrade_model(factory.model, stat):
				_announce(Research.TOWERS[factory.model].name + "   •   Palier acquis : " + FactoryList.FACTORY_STAT_LABELS[stat])
		_ when action in workshop.diagram:
			_select(workshop.diagram[action].id)
		_ when action.begins_with("tech_family_"):
			workshop.family = workshop.families[action.get_slice("_", 2).to_int()]
			ui.tower = ""
			workshop.detail = false
		_ when action.begins_with("tech_filter_"):
			workshop.scope = action.get_slice("_", 2).to_int()
			ui.tower = ""
		"back":
			ui.session.back()
			feedback.emit("ui")
			return
		"tech_return", "tech_untrack": _stop_tracking()
		"tech_required", "tech_next": _select(sheet.first_link)
		_ when action.begins_with("tech_tower_"):
			var id := action.trim_prefix("tech_tower_")
			if ui.active_page == "factory":
				_select(id)
			else:
				ui.tower = id
				ui.from_catalog = _dialog == "catalog"
				_dialog = ""
		_ when action.begins_with("tech_tab_"):
			_select(_selection[action.trim_prefix("tech_tab_")])
		_ when action.begins_with("tech_select_") or action.begins_with("tech_link_"):
			_select(action.trim_prefix("tech_select_").trim_prefix("tech_link_"))
	if action not in ["tech_study", "tech_validate"] and not action.begins_with("model_") and not action.begins_with("improve_"):
		feedback.emit("ui")
	hover = ""
	_arrange()
	queue_redraw()

func _neighbor(direction: Vector2) -> String:
	var best := ui.tech
	var distance := INF
	for id in ui.shown_nodes():
		var delta := ui.tech_position(id) - ui.tech_position(ui.tech)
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
		elif ui.expanded:
			activate("tech_expand")
		elif ui.active_page == "lab" and lab.studies_open:
			activate("tech_studies_close")
		else:
			activate("tech_return" if ui.tower and ui.active_page != "lab" else "back")
		return ""
	if code == KEY_C:
		ui.session.back()
		return ""
	var directions := {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_DOWN: Vector2.DOWN, KEY_UP: Vector2.UP}
	if not _dialog:
		if code == KEY_T and not ui.expanded:
			activate("tech_catalog")
			return ""
		var number := code - (KEY_KP_1 if code >= KEY_KP_1 else KEY_1)
		if ui.active_page == "tech" and number in [0, 1, 2]:
			var domain: String = ResearchCanvas.TABS.keys()[number]
			activate("tech_tab_" + domain)
			return "tech_select_" + ui.tech
		if ui.active_page == "tech" and code in directions:
			var next := _neighbor(directions[code])
			activate("tech_select_" + next)
			return "tech_select_" + next
		if ui.active_page == "factory":
			if code in [KEY_LEFT, KEY_RIGHT]:
				activate("tech_prev" if code == KEY_LEFT else "tech_next_item")
				return "tech_model_" + factory.model
			if code in [KEY_UP, KEY_DOWN] and factory.owns_model() and not ui.expanded:
				var stats := factory.available_stats()
				var stat: String = stats[posmod(stats.find(factory.stat_key()) + (-1 if code == KEY_UP else 1), stats.size())]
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
	if not ui.research:
		return
	move_draw(Vector2.ZERO)
	var margin := screen_margin()
	draw_rect(screen_area(), Color("091b3e"))
	if ui.active_page != "factory":
		var extent := Vector2(1920 if ui.expanded else 1348, 1080)
		var scenery := Rect2(-margin, extent + margin * 2.0)
		if margin == Vector2.ZERO:
			draw_texture_rect(ResearchCanvas.SCENERY[ui.active_page], scenery, false)
		else:
			draw_screen_cover(ResearchCanvas.SCENERY[ui.active_page], scenery)
	if ui.active_page == "factory":
		factory.render()
	elif ui.active_page == "lab":
		lab.render()
	elif ui.active_page == "workshop":
		workshop.render()
	else:
		ui.box(ui.buttons.tech_reset, "tech_reset", Color("09245266"), Color("09245266"), 20)
		ui.art("relancer", Vector2(ui.buttons.tech_reset.position.x + 24, 1008), 29)
		draw_label("Réinitialiser", ui.buttons.tech_reset.get_center().x + 8, 1008, 23)
		# L’arbre compact laisse la place entre Calcul balistique et Assemblage modulaire.
		var jump := ui.reveal.robot_jump if ui.session.city.modules_revealed else 0.0
		var robot_x := lerpf(262, 377, jump)
		var robot_center := Vector2(robot_x * ui.stage_width() / ResearchCanvas.STAGE_WIDTH, 870 - 28 * sin(PI * jump))
		ui.art("bravo" if _remaining > .7 else "robot", robot_center, 150)
		var target := ui.tower
		if not target and not _dialog and hover.begins_with("tech_tower_"):
			target = hover.trim_prefix("tech_tower_")
		var path: Array = sheet.path(target) if target else []
		var direct: Array = Research.TOWERS[target].req if target else Research.TECH[ui.tech].req
		for domain in ResearchCanvas.TABS:
			var chosen := ui.tech.begins_with(domain)
			if ui.tower:
				chosen = path.any(func(id): return id.begins_with(domain))
			ui.tab(domain, ui.branch_rect(domain), chosen)
		ui.links("" if target else ui.tech)
		for id in ui.shown_nodes():
			ui.node(id, not ui.tower and ui.tech == id, direct, path)
		if ui.reveal.visible:
			ui.reveal.draw_comet()
	if not ui.expanded:
		var panel := Rect2(ResearchCanvas.PANEL.position + Vector2(margin.x, -margin.y), ResearchCanvas.PANEL.size + Vector2(0, margin.y * 2.0))
		draw_texture_rect(ResearchCanvas.PANEL_ART, panel, false)
	ui.header(ui.buttons, ui.session.wallet.balance, ui.active_page, ui.expanded)
	if not ui.expanded:
		if ui.active_page == "factory":
			factory.render_sheet()
		else:
			sheet.render()
		if ui.tower and not _dialog:
			draw_close_button(ui.buttons.tech_untrack, "tech_untrack")
	move_draw(Vector2.ZERO)
	if _notice:
		_draw_notice()
	if _dialog:
		draw_rect(screen_area(), Color("000f32bc"))
		_surface(WINDOWS[_dialog], 32)
		draw_close_button(_areas.tech_close, "tech_close")
		match _dialog:
			"zoom": _zoom()
			"catalog": _catalog()
			"reset": _reset()
			"related": _related()
			"bestiary": _bestiary_view()

func _draw_notice() -> void:
	var icons := _new_models.size() * 52
	var w := minf(1118, ui.width(_notice, 23) + 56 + icons)
	var center := ui.stage_width() * .5
	var y := 100.0 if ui.active_page == "factory" else (863.0 if ui.active_page == "lab" else 1000.0)
	ui.box(Rect2(center - w * .5, y, w, 52), "", NAVY, Color("26caad"), 19)
	for i in _new_models.size():
		draw_tower_portrait(_new_models[i], Vector2(center + 44 - w * .5 + i * 52, y + 26), 49)
	draw_label(_notice, center + icons * .5, y + 26, 23, ResearchCanvas.MINT, false, w - icons - 40)

func _dialog_title(icon: String, title: String, y: int) -> void:
	var w := ui.width(title, 41)
	ui.art(icon, Vector2(952 - w * .5, y), 55)
	draw_label(title, 995, y, 41)

func _catalog() -> void:
	var ready := ui.unlocked_towers()
	var catalog := ui.catalog()
	_dialog_title("livre", "Tours débloquées · %d / %d" % [ready.size(), catalog.size()], 191)
	draw_label("Choisis une tour pour consulter ses recherches requises.", 960, 247, 24, ResearchCanvas.LIGHT)
	for id in catalog:
		var info: Dictionary = Research.TOWERS[id]
		var complete: bool = id in ready
		var action: String = "tech_tower_" + id
		var r: Rect2 = _areas[action]
		ui.box(r, action, Color("193c6c99"), Color("37dca7") if complete else Color("193c6c99"), 18)
		if ui.active_page == "factory" and not complete:
			factory.draw_locked_portrait(id, r.position + Vector2(70, 55), 84)
			draw_label(info.name, r.position.x + 136, r.get_center().y, 29, PAPER, true, 430)
			continue
		draw_tower_portrait(id, r.position + Vector2(70, 55), 84)
		draw_label(info.name, r.position.x + 136, r.position.y + 38, 29, PAPER, true, 430)
		draw_label(info.cat, r.position.x + 136, r.position.y + 78, 22, ResearchCanvas.LIGHT, true, 400)
		ui.art("acquis" if complete else "attente", Vector2(r.end.x - 39, r.get_center().y), 36)

func _related() -> void:
	_dialog_title("ARM_07", "Modules associés · %d" % sheet.related_ids.size(), 191)
	for id in sheet.related_ids:
		var key: String = "tech_link_" + id
		var rect: Rect2 = _areas[key]
		var info: Dictionary = Research.MODULES[id]
		ui.box(rect, key, Color("193c6c99"), Color("193c6c99"), 18)
		ui.art(id, rect.position + Vector2(68, 61), 81)
		draw_label(info.name, rect.position.x + 133, rect.position.y + 43, 27, PAPER, true, 510)
		draw_label(info.family, rect.position.x + 133, rect.position.y + 82, 22, ResearchCanvas.LIGHT, true, 475)
		ui.art(ui.status(id), Vector2(rect.end.x - 39, rect.get_center().y), 36)

func _bestiary_cell(i: int) -> Rect2:
	return Rect2(251 + i % 6 * 238, 241 + floori(i / 6.0) * 112, 228, 102)

func _bestiary_view() -> void:
	_dialog_title("livre", "Bestiaire · %d / %d" % [lab.bestiary.size(), ui.session.campaign.species.size()], 184)
	var ids := ui.session.campaign.species.keys()
	for i in ids.size():
		if not ui.research.discovered(ids[i]):
			var cell := _bestiary_cell(i)
			draw_rounded(cell, 18, Color("102b51"))
			draw_label("?", cell.get_center().x, cell.get_center().y, 34, Color("4c6b92"))
	for id in lab.bestiary:
		var species := lab.bestiary[id]
		var action := "tech_select_" + id
		var rect: Rect2 = _areas[action]
		var center := rect.get_center()
		var outline := ResearchCanvas.MINT if id == ui.research.active_study else Color("28568b")
		ui.box(rect, action, Color("193c6c"), CYAN if id == ui.selected_id else outline, 18)
		ui.creature(species, center - Vector2(0, 15), 60)
		draw_label(species.display_name, center.x, center.y + 30, 21, YELLOW if species.boss else PAPER, false, rect.size.x - 12)
		if id in Research.GEN:
			ui.art(ui.status(id), rect.position + Vector2(rect.size.x - 25, 23), 28)

func _reset() -> void:
	draw_label("Réinitialiser le centre ?", 960, 426, 36)
	var kept := "tes bâtiments, tes études génétiques, tes modules et tes tours" if ui.session.city.modules_revealed else "tes bâtiments et tes tours"
	draw_paragraph("Les recherches techniques seront effacées sans remboursement. Tu garderas %s." % kept, Vector2(960, 525), 650, 26)
	ui.box(_areas.tech_cancel, "tech_cancel")
	draw_label("Annuler", 849, 640, 26)
	ui.box(_areas.tech_confirm, "tech_confirm", ResearchCanvas.ACTION_COLOR, ResearchCanvas.ACTION_COLOR, 18)
	draw_label("Réinitialiser", 1053, 640, 27, NAVY)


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
	var info: Dictionary = Research.TOWERS[ui.tower] if ui.tower else Research.entry(ui.selected_id)
	draw_label(info.name, 960, 204, 42)
	if ui.tower:
		draw_tower_portrait(ui.tower, Vector2(960, 578), 570)
	else:
		ui.art(ui.selected_id, Vector2(565, 551), 486)
		for block in _zoom_sections(info):
			draw_label(block.title, 1230, block.title_y, block.heading_px, CYAN)
			draw_paragraph(block.text, Vector2(1230, block.body_y), block.width, block.body_px, block.ink)
