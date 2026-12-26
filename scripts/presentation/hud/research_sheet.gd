class_name ResearchSheet
extends RefCounted
## La sélection change le contenu de la fiche. L’action principale reste fixe.

var ui: ResearchCanvas
var canvas: HudCanvas

func _init(view: ResearchCanvas) -> void:
	ui = view
	canvas = view.canvas

var city_view: CityView
var sheet_rect: Rect2
var button_rect: Rect2
var description_px := 23
var first_link := ""
var _progress := ""
var related_ids: Array = []
var _requirements: Array = []
var _needs_laboratory := false
var _suggested: Array = []
var description := PackedStringArray()
var mounts: Dictionary[String, String] = {}
var mount_page := 0
var mount_pages := 1
var _mount_module := ""
var hero := Rect2(1336, 246, 548, 158)
var _title_y := 432.0
var _description_y := 478.0
var sections := {}
var _related_visible: Array = []
var _building_rects: Dictionary[String, Rect2] = {}

func _include_step(id: String, path: Array[String]) -> void:
	if id in path:
		return
	for req in ui.research.missing(Research.TECH[id].req):
		_include_step(req, path)
	path.append(id)

func path(id: String) -> Array[String]:
	var path: Array[String] = []
	for req in Research.TOWERS[id].req:
		_include_step(req, path)
	return path

func _sheet_info() -> Dictionary:
	if ui.tower:
		return Research.TOWERS[ui.tower]
	if ui.active_page == "lab" and ui.selected_id not in Research.GEN:
		return {}
	return Research.entry(ui.selected_id)

func arrange() -> void:
	sheet_rect = ResearchCanvas.PANEL
	var x := ResearchCanvas.PANEL.position.x + ResearchCanvas.STAGE_MARGIN
	var width := ResearchCanvas.PANEL.size.x - ResearchCanvas.STAGE_MARGIN * 2
	button_rect = Rect2(x, 966, width, 78)
	sections.clear()
	_building_rects.clear()
	_related_visible.clear()
	related_ids.clear()
	mounts.clear()
	if not ui.selected_id and not ui.tower:
		return
	var info := _sheet_info()
	var lab := ui.active_page == "lab" and not ui.tower
	var text: String = ui.specimen.rule if lab else info.get("effect", info.get("desc", ""))
	description_px = 24
	description = ui.lines(text, description_px, width, ResearchCanvas.BODY_FONT)
	while description.size() > 4 and description_px > 20:
		description_px -= 1
		description = ui.lines(text, description_px, width, ResearchCanvas.BODY_FONT)
	var module := not ui.tower and ui.selected_id in Research.MODULES
	var module_owned := module and ui.research.owns(ui.selected_id)
	# L'illustration de l'atelier conserve le même cadre quel que soit le module.
	var hero_height := 158.0 if module or description.size() <= 3 else 126.0
	hero = Rect2(x, 246, width, hero_height)
	_title_y = hero.end.y + 35
	_description_y = _title_y + 49
	if lab and info.is_empty():
		return
	_requirements = info.get("req", [])
	_needs_laboratory = module and _requirements.any(func(id): return id in Research.TECH and not ui.session.city.tech_visible(id))
	if _needs_laboratory:
		_requirements = _requirements.filter(func(id): return id not in Research.TECH or ui.session.city.tech_visible(id))
	_suggested = info.towers.filter(ui.session.city.model_visible) if module else []
	var left := ui.research.missing(path(ui.tower) if ui.tower else _requirements)
	first_link = left[0] if left else ""
	if ui.tower:
		_progress = "%d recherches restantes" % left.size() if left else "Études terminées"
		ui.buttons.tech_untrack = Rect2(1828, 252, 50, 50)
		ui.buttons.tech_return = button_rect
	else:
		if ui.selected_id in Research.TECH:
			_suggested = ui.research.associated(ui.selected_id).filter(ui.session.city.model_visible)
		if ui.session.city.modules_revealed and ui.selected_id not in Research.MODULES:
			for id in Research.MODULES:
				if ui.selected_id in Research.MODULES[id].req and ui.research.discovered(id):
					related_ids.append(id)
		if ui.research.can_validate(ui.selected_id):
			ui.buttons.tech_validate = button_rect
		elif lab and ui.research.active_study and ui.research.active_study != ui.selected_id and not ui.research.owns(ui.selected_id):
			ui.buttons.tech_active = button_rect
		elif ui.can_purchase(ui.selected_id):
			ui.buttons.tech_study = button_rect
		elif first_link and not _needs_laboratory and not ui.research.owns(ui.selected_id):
			ui.buttons.tech_required = button_rect
	if ui.selected_id in Research.MODULES and not ui.tower and ui.research.owns(ui.selected_id):
		if _mount_module != ui.selected_id:
			_mount_module = ui.selected_id
			mount_page = 0
		for model in CityState.PLAYABLE_TOWERS:
			if ui.research.can_fit(model, ui.selected_id) and ui.session.city.can_build_tower(model):
				mounts[model] = Research.TOWERS[model].name
				if ui.session.selected and ui.session.selected.definition.id == model and ui.session.game.ongoing \
						and ui.session.city.module_slots(model) > 0:
					mounts["local"] = "Socle %d" % (ui.session.selected.slot + 1)
		mount_pages = maxi(1, ceili(mounts.size() / 4.0))
		mount_page %= mount_pages
		if mount_pages > 1:
			ui.buttons.tech_mounts = Rect2(x + width - 105, 908, 105, 44)
		var visible_models := mounts.keys().slice(mount_page * 4, mount_page * 4 + 4)
		for index in visible_models.size():
			var spacing := width / visible_models.size()
			var entry_model: String = visible_models[index]
			var tower_model := ui.session.selected.definition.id if entry_model == "local" else entry_model
			var unlocked := ui.session.city.module_slots(tower_model)
			for i in Research.SLOTS:
				var key := "%s%s_%d" % ["tech_fit_" if i < unlocked else "tech_slot_", entry_model, i]
				ui.buttons[key] = Rect2(x + (index + .5) * spacing + i * 57 - 55, 985, 53, 53)
	if ui.active_page == "workshop":
		ui.buttons.tech_zoom = hero
	# Les cartes suivent la hauteur réelle du texte. Le bouton principal reste ancré en bas.
	var y := _description_y + description.size() * (description_px + 6) + 10
	var req_height := 54.0 if module_owned else 62.0
	var req_gap := 8.0
	var req_heading := 36.0
	var tower_heading := 44.0
	var tower_limit := 62.0 if _suggested.size() > 6 else 82.0
	var tower_step := minf(tower_limit, width / maxi(1, _suggested.size()))
	if module and _suggested:
		var content_end := 904.0 if module_owned and not mounts.is_empty() else 946.0
		var projected_end := y + req_heading + _requirements.size() * (req_height + req_gap) + tower_heading + minf(75, tower_step - 6)
		if projected_end > content_end:
			# Resserre les lignes de prérequis et les cartes des tours pour garder l'équipement accessible.
			req_height = 46.0
			req_gap = 6.0
			req_heading = 32.0
			tower_heading = 38.0
			tower_step = minf(tower_step, 66.0)
	if ui.selected_id in Research.GEN and not ui.tower:
		sections.gen = y
		y += 122
	elif _requirements or (module and (ui.selected_id == Research.HARMONY or ui.selected_id in Research.CONSTELLATIONS)):
		sections.req = y
		y += req_heading
		if _requirements.is_empty():
			y += 47
		for id in _requirements:
			ui.buttons["tech_link_" + id] = Rect2(x, y, width, req_height)
			y += req_height + req_gap
	if not ui.tower and ui.selected_id in CityState.REPAIR_TECH.values():
		sections.building = y + 9
		var sites := CityState.REPAIR_TECH.keys().filter(func(id): return CityState.REPAIR_TECH[id] == ui.selected_id)
		var step := (width + 8) / sites.size()
		for i in sites.size():
			_building_rects[sites[i]] = Rect2(x + i * step, y + 45, step - 8, 68)
		y += 126
	if _suggested:
		sections.towers = y + tower_heading - 36
		y += tower_heading
		for i in _suggested.size():
			ui.buttons["tech_tower_" + _suggested[i]] = Rect2(x + i * tower_step, y, tower_step - 6, minf(75, tower_step - 6))
		y += minf(75, tower_step - 6) + 16
	if ui.tower:
		if first_link:
			sections.next = y + 10
			ui.buttons.tech_next = Rect2(x, y + 46, width, 64)
	elif related_ids:
		# Les modules excédentaires restent accessibles dans une liste dédiée.
		var top := minf(y + 8, 910)
		sections.related = top
		var column := (width + 8) * .5
		var capacity := mini(6, maxi(0, floori((945 - (top + 36)) / 76.0)) * 2)
		_related_visible = related_ids.slice(0, capacity)
		if _related_visible.size() < related_ids.size():
			ui.buttons.tech_more = Rect2(x + width - 138, top - 4, 138, 35)
		for i in _related_visible.size():
			var id: String = _related_visible[i]
			ui.buttons["tech_link_" + id] = Rect2(x + (i % 2) * column, top + 36 + floori(i / 2.0) * 76, column - 8, 68)

func _building(site: String, rect: Rect2) -> void:
	var service: String = CityState.STRATEGIC.find_key(site)
	var icon := city_view.texture_apparence(ui.session.collection.current(service))
	var title := "Laboratoire" if site == CityState.STRATEGIC.genetique else service.capitalize()
	var repaired := site in ui.session.city.built
	var status := "En service" if repaired else ("À réparer en ville" if ui.research.owns(ui.selected_id) else "À débloquer")
	var ink := ResearchCanvas.MINT if repaired else ResearchCanvas.LIGHT
	var mid := rect.get_center().y
	ui.box(rect, "", Color("193c6c99"), Color("193c6c99"), 18)
	if _building_rects.size() > 1:
		canvas.draw_image(icon, rect.position.x + 36, mid, 56)
		canvas.draw_label(title, rect.position.x + 72, mid - 13, 23, HudCanvas.PAPER, true)
		canvas.draw_label(status, rect.position.x + 72, mid + 14, 20, ink, true, rect.size.x - 82)
	else:
		canvas.draw_image(icon, rect.position.x + 43, mid, 64)
		canvas.draw_label(title, rect.position.x + 89, mid, 24, HudCanvas.PAPER, true)
		canvas.draw_label(status, rect.end.x - 107, mid, 21, ink, false, 210)

func section(title: String, top: float, right_margin := 0.0, count_width := 0.0) -> void:
	var px := 24
	canvas.draw_label(title, button_rect.position.x, top + 15, px, HudCanvas.CYAN, true)
	var x := button_rect.position.x + ui.width(title, px) + 14 + count_width
	var end := button_rect.end.x - right_margin
	if end > x:
		canvas.draw_line(Vector2(x, top + 15), Vector2(end, top + 15), Color("47699599"), 1.5, true)

func row(key: String, id: String) -> void:
	var r: Rect2 = ui.buttons[key]
	var y := r.get_center().y
	ui.box(r, key, Color("193c6c99"), Color("193c6c99"), 18)
	ui.art(id, r.position + Vector2(32, r.size.y * .5), minf(46, r.size.y - 12))
	var info := Research.entry(id)
	var compact := r.size.x < 400
	var show_status := not compact or ui.research.owns(id)
	var width := r.size.x - 71 - (37 if show_status else 0)
	var px := 21 if compact else 23
	var lines := ui.lines(info.name, px, width)
	for i in lines.size():
		canvas.draw_label(lines[i], r.position.x + 65, y + (i - (lines.size() - 1) * .5) * (px + 1), px, ResearchCanvas.MINT if ui.research.owns(id) else HudCanvas.PAPER, true, width)
	if show_status:
		ui.art(ui.status(id), Vector2(r.end.x - 25, y), 30)

func _mount_hint() -> String:
	var city := ui.session.city
	if CityState.STRATEGIC.usine not in city.built:
		return "Usine à réparer"
	var hint := "Modèle à acquérir"
	for model in _suggested:
		if city.owns_model(model):
			if city.module_slots(model) > 0:
				return ""
			hint = "Emplacement à ouvrir"
	return hint

func _equipment() -> void:
	var factory_ready := CityState.STRATEGIC.usine in ui.session.city.built
	if not mounts:
		var next_step := "Achète un modèle compatible à l’Usine" if factory_ready else "Répare l’Usine pour acheter une tour"
		canvas.draw_label(next_step, 1610, 1005, 24, HudCanvas.CYAN, false, 484)
		return
	var visible_models := mounts.keys().slice(mount_page * 4, mount_page * 4 + 4)
	var any_unlocked := false
	for model: String in visible_models:
		var tower_model := ui.session.selected.definition.id if model == "local" else model
		if ui.session.city.module_slots(tower_model) > 0:
			any_unlocked = true
			break
	var title := "Équiper ou retirer · 2 modules max." if any_unlocked else "Débloque un emplacement à l’usine"
	if not factory_ready:
		title = "Répare l’Usine pour ouvrir les emplacements"
	var title_ink := ResearchCanvas.MINT if any_unlocked else Color("ffe184")
	for model: String in visible_models:
		var tower_model := ui.session.selected.definition.id if model == "local" else model
		var unlocked := ui.session.city.module_slots(tower_model)
		var pair := ui.session.selected.modules if model == "local" else ui.research.loadout(model)
		for i in Research.SLOTS:
			var open := i < unlocked
			var key := "%s%s_%d" % ["tech_fit_" if open else "tech_slot_", model, i]
			var r: Rect2 = ui.buttons[key]
			if i == 0:
				canvas.draw_label(mounts[model], r.end.x + 2, 964, 21, HudCanvas.PAPER, false, 118)
			if not open:
				ui.box(r, key, Color("0b254a"), Color("284870"), 13)
				canvas.draw_glyph("lock", r.get_center(), 0.72)
				if factory_ready and canvas.hover == key:
					title = "Débloquer à l’usine · " + Research.TOWERS[tower_model].name
					title_ink = Color("ffe184")
				continue
			var active := pair[i] == ui.selected_id
			ui.box(r, key, Color("105080"), ResearchCanvas.MINT if active else HudCanvas.CYAN, 13)
			if pair[i]:
				ui.art(pair[i], r.get_center(), 42)
				if active:
					ui.art("ok", r.end - Vector2(6, 6), 24)
				if canvas.hover == key:
					title = ("Retirer · " if active else "Remplacer · ") + Research.MODULES[pair[i]].name
					title_ink = ResearchCanvas.MINT
			else:
				canvas.draw_label("+", r.get_center().x, r.get_center().y, 32, HudCanvas.CYAN)
	if mount_pages > 1:
		ui.box(ui.buttons.tech_mounts, "tech_mounts")
		canvas.draw_label("%d / %d   ›" % [mount_page+1, mount_pages], ui.buttons.tech_mounts.get_center().x, 930, 21)
		canvas.draw_label(title, 1547, 930, 22, title_ink, false, 370)
	else:
		canvas.draw_label(title, 1610, 930, 23, title_ink, false, 490)

func _action_button() -> void:
	var c := button_rect.get_center()
	var module := ui.selected_id in Research.MODULES
	var genetic := ui.selected_id in Research.GEN
	if module and ui.research.owns(ui.selected_id) and not ui.tower:
		_equipment()
		return
	if ui.selected_id == Research.HARMONY and not ui.tower:
		canvas.draw_rounded(button_rect, 21, Color("233f67"))
		canvas.draw_label("Offert à 100 de bonheur", c.x, c.y, 27, Color("ffe184"))
		return
	if "tech_validate" in ui.buttons:
		ui.box(button_rect, "tech_validate", ResearchCanvas.MINT, ResearchCanvas.MINT, 21)
		canvas.draw_label("Valider l’étude", c.x, c.y, 29, HudCanvas.NAVY)
		return
	if "tech_active" in ui.buttons:
		ui.box(button_rect, "tech_active", Color("193c6c"), HudCanvas.CYAN, 21)
		canvas.draw_label("Voir l’étude en cours · " + Research.GEN[ui.research.active_study].mob, c.x, c.y, 26, HudCanvas.CYAN, false, button_rect.size.x - 24)
		return
	if "tech_study" in ui.buttons:
		ui.box(button_rect, "tech_study", ResearchCanvas.ACTION_COLOR, ResearchCanvas.ACTION_COLOR, 21)
		if module and Research.entry(ui.selected_id).gold == 0:
			var label := "Fabriquer gratuitement"
			ui.art("wrench", Vector2(c.x - ui.width(label, 28) * .5 - 24, c.y), 36)
			canvas.draw_label(label, c.x + 18, c.y, 28, HudCanvas.NAVY)
			return
		var title := "Fabriquer" if module else ("Lancer l’étude" if genetic else "Rechercher")
		var price := canvas.format_money(ui.session.wallet.price(Research.entry(ui.selected_id).gold))
		var total := 40 + ui.width(title, 28) + 42 + ui.width(price, 28) + 18
		var x := c.x - total * .5
		ui.art("wrench" if module else "fiole", Vector2(x + 18, c.y), 36)
		canvas.draw_label(title, x + 43, c.y, 28, HudCanvas.NAVY, true)
		x += ui.width(title, 28) + 62
		canvas.draw_coin(Vector2(x, c.y), 31)
		canvas.draw_label(price, x + 22, c.y, 28, HudCanvas.NAVY, true)
		return
	var title := "Il faut %d or" % Research.entry(ui.selected_id).gold if not ui.tower else ""
	var action := ""
	if ui.tower:
		action = "tech_return"
		title = "Retour à la recherche"
	elif ui.research.owns(ui.selected_id):
		canvas.draw_rounded(button_rect, 21, Color("10445a"))
		var status := "Fabriqué" if module else ("Étude terminée" if genetic else "Terminée")
		ui.art("ok", Vector2(c.x - ui.width(status, 28) * .5 - 24, c.y), 33)
		canvas.draw_label(status, c.x + 18, c.y, 28, ResearchCanvas.MINT)
		return
	elif _needs_laboratory:
		title = "Répare le Laboratoire en ville"
	elif first_link:
		action = "tech_required"
		title = "Voir le prérequis manquant"
	elif genetic and ui.selected_id == ui.research.active_study:
		title = "Étude en cours"
	ui.box(button_rect, action, ResearchCanvas.ACTION_COLOR if action else Color("233f67"), ResearchCanvas.ACTION_COLOR if action else Color("233f67"), 21)
	canvas.draw_label(title, c.x, c.y, 27, HudCanvas.NAVY if action else ResearchCanvas.LIGHT, false, button_rect.size.x - 24)

func _study_status(info: Dictionary, count: int) -> String:
	if ui.research.owns(ui.selected_id):
		return "Étude validée. Consulte les modules à l’atelier."
	if ui.research.can_validate(ui.selected_id):
		return "Objectif atteint. Valide l’étude au laboratoire."
	if ui.research.active_study and ui.selected_id != ui.research.active_study:
		return "Termine l’étude en cours pour lancer celle-ci."
	var remaining: int = info.kills - count
	var target := "%d %s" % [remaining, info.mob]
	if remaining > 1 and info.mob_id != "pom":
		target += "s"
	if not ui.research.active_study:
		return "Après le lancement, élimine %s." % target
	if info.mob_id == "figue":
		return "Élimine %s avant l’éclosion." % target
	return "Élimine encore %s, puis reviens ici." % target

func render() -> void:
	if not ui.selected_id and not ui.tower:
		ui.art("helix" if ui.active_page == "lab" else "ARM_07", Vector2(1610, 445), 170)
		canvas.draw_paragraph("En attente d’une première rencontre." if ui.active_page == "lab" else "Change de filtre pour consulter un module.", Vector2(1610, 620), 460, 28)
		return
	var info := _sheet_info()
	var lab := ui.active_page == "lab" and not ui.tower
	var module := ui.selected_id in Research.MODULES and not ui.tower
	if module:
		var width := minf(hero.size.x, hero.size.y * float(ResearchCanvas.ART.assemblage.get_width()) / ResearchCanvas.ART.assemblage.get_height())
		canvas.draw_image(ResearchCanvas.ART.assemblage, hero.get_center().x, hero.get_center().y, width)
	else:
		canvas.draw_texture_rect(ResearchCanvas.ORBIT_ART, hero, false)
	if ui.tower:
		canvas.draw_tower_portrait(ui.tower, hero.get_center(), hero.size.y * .72)
	elif lab and info.is_empty():
		ui.creature(ui.specimen, hero.get_center(), hero.size.y * .85)
	else:
		var span := hero.size.y * (.62 if module else .79)
		ui.art(ui.selected_id, hero.get_center() + Vector2(0, -17 if module else 0), span * (1.06 if canvas.hover == "tech_zoom" and not module else 1.0))
	if "tech_zoom" in ui.buttons and not ui.tower:
		var point := hero.position + Vector2(hero.size.x - 27, 24)
		var ink := HudCanvas.CYAN if canvas.hover == "tech_zoom" else ResearchCanvas.LIGHT
		canvas.draw_arc(point, 11, 0, TAU, 30, ink, 3, true)
		canvas.draw_hud_line(point + Vector2(8, 8), point + Vector2(17, 17), ink, 3)
	canvas.draw_label(ui.specimen.role if lab else info.name, button_rect.position.x, _title_y, 39, HudCanvas.PAPER, true, button_rect.size.x)
	for i in description.size():
		canvas.draw_string(ResearchCanvas.BODY_FONT, Vector2(button_rect.position.x, _description_y + i * (description_px + 6) + description_px * .34), description[i], HORIZONTAL_ALIGNMENT_LEFT, -1, description_px, Color("cfe2fa"))
	if lab and info.is_empty():
		var top := _description_y + description.size() * (description_px + 6) + 18
		section("Stratégie", top)
		canvas.draw_multiline_string(ResearchCanvas.BODY_FONT, Vector2(button_rect.position.x, top + 64), ui.specimen.strategy,
				HORIZONTAL_ALIGNMENT_LEFT, button_rect.size.x, 24, -1, Color("cfe2fa"))
		return
	if "gen" in sections:
		var y: float = sections.gen
		section("Étude · " + info.name, y)
		var count: int = ui.research.kills[info.mob_id]
		var status := _study_status(info, count)
		ui.art("ok" if count >= info.kills else "attente", Vector2(button_rect.position.x + 16, y + 56), 30)
		canvas.draw_label(status, button_rect.position.x + 44, y + 56, 22, ResearchCanvas.LIGHT, true, button_rect.size.x - 44)
		canvas.draw_label("Éliminations", button_rect.position.x, y + 96, 22, ResearchCanvas.LIGHT, true)
		canvas.draw_meter(Rect2(button_rect.position.x + 166, y + 90, 294, 12), float(count) / info.kills, ResearchCanvas.MINT)
		canvas.draw_label("%d / %d" % [count, info.kills], button_rect.end.x - 38, y + 96, 24, ResearchCanvas.MINT)
	elif "req" in sections:
		if module and ui.selected_id in Research.CONSTELLATIONS:
			section("Module unique", sections.req)
			var owner: TowerState = ui.session.game.constellations.bearers.get(ui.selected_id)
			var model := ui.research.assigned_model(ui.selected_id)
			var hint := "Une seule tour peut l’équiper sur la carte."
			if owner:
				hint = "Équipé sur %s · Socle %d" % [owner.definition.display_name, owner.slot + 1]
			elif model:
				hint = "Réservé au modèle " + Research.TOWERS[model].name
			canvas.draw_label(hint, button_rect.position.x, sections.req + 57, 22, ResearchCanvas.MINT, true, button_rect.size.x)
		elif ui.selected_id == Research.HARMONY and not ui.tower:
			section("Module légendaire · Ville", sections.req)
			var acquired := ui.research.owns(ui.selected_id)
			ui.art("ok" if acquired else "attente", Vector2(button_rect.position.x + 16, sections.req + 58), 30)
			canvas.draw_label("Bonheur de la ville · %d / 100" % ui.session.city.happiness.total, button_rect.position.x + 45, sections.req + 58, 23, ResearchCanvas.MINT if acquired else ResearchCanvas.LIGHT, true)
		else:
			var heading := "Prérequis" if module else "Recherches requises"
			section(heading, sections.req, 0, 76)
			var count := _requirements.size() - ui.research.missing(_requirements).size()
			var left := button_rect.position.x + ui.width(heading, 24) + 14
			ui.pill_count("%d / %d" % [count, _requirements.size()], Rect2(left, sections.req + 1, 62, 28), Color("234877"), ResearchCanvas.LIGHT, 19)
			for id in _requirements:
				row("tech_link_" + id, id)
	if "building" in sections:
		section("Bâtiments associés" if _building_rects.size() > 1 else "Bâtiment associé", sections.building)
		for site in _building_rects:
			_building(site, _building_rects[site])
	if "towers" in sections:
		var hint := _mount_hint() if module and not ui.research.owns(ui.selected_id) else ""
		var margin := ui.width(hint, 20) + 14 if hint else 0.0
		section("Tours compatibles" if module else "Tours associées", sections.towers, margin)
		if hint:
			canvas.draw_label(hint, button_rect.end.x - margin + 14, sections.towers + 15, 20, Color("ffe184"), true)
		for id in _suggested:
			var key: String = "tech_tower_" + id
			var rect: Rect2 = ui.buttons[key]
			ui.box(rect, key, Color("183c6a"), Color("183c6a"), 17)
			canvas.draw_tower_portrait(id, rect.get_center(), minf(rect.size.y, rect.size.x) * .92)
	if "next" in sections:
		section("Prochaine recherche", sections.next)
		row("tech_next", first_link)
	if "related" in sections:
		section("Modules associés · %d" % related_ids.size(), sections.related, 148 if "tech_more" in ui.buttons else 0)
		if "tech_more" in ui.buttons:
			ui.box(ui.buttons.tech_more, "tech_more", Color("193c6c99"), Color("193c6c99"), 12)
			canvas.draw_label("Tout voir  ›", ui.buttons.tech_more.get_center().x, ui.buttons.tech_more.get_center().y, 21, HudCanvas.CYAN)
		for id in _related_visible:
			row("tech_link_" + id, id)
	_action_button()
