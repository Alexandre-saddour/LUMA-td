extends "res://scripts/presentation/hud/research_canvas.gd"
## La sélection change le contenu de la fiche. L’action principale reste fixe.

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
var _related_ids: Array = []
var _current := ""
var _species: Species
var _page := ""
var _requirements: Array = []
var _suggested: Array = []
var _description := PackedStringArray()
var _mounts: Dictionary[String, String] = {}
var _mount_page := 0
var _mount_pages := 1
var _mount_module := ""
var _hero := Rect2(1336, 246, 548, 158)
var _title_y := 432.0
var _description_y := 478.0
var _sections := {}
var _related_visible: Array = []
var _factory_rect: Rect2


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

func _sheet_info() -> Dictionary:
	if _tower:
		return Research.TOWERS[_tower]
	if _page == "lab" and _current not in Research.GEN:
		return {}
	return Research.entry(_current)

func _arrange_sheet() -> void:
	_sheet_rect = PANEL
	var x := PANEL.position.x + STAGE_MARGIN
	var width := PANEL.size.x - STAGE_MARGIN * 2
	_button_rect = Rect2(x, 966, width, 78)
	_sections.clear()
	_related_visible.clear()
	_related_ids.clear()
	_mounts.clear()
	if not _current and not _tower:
		return
	var info := _sheet_info()
	var lab := _page == "lab" and not _tower
	var description: String = _species.rule if lab else info.get("effect", info.get("desc", ""))
	_description_px = 24
	_description = _lines(description, _description_px, width, BODY_FONT)
	while _description.size() > 4 and _description_px > 20:
		_description_px -= 1
		_description = _lines(description, _description_px, width, BODY_FONT)
	var module := not _tower and _current in Research.MODULES
	var module_owned := module and _research.owns(_current)
	# L'illustration de l'atelier conserve le même cadre quel que soit le module.
	var hero_height := 158.0 if module or _description.size() <= 3 else 126.0
	_hero = Rect2(x, 246, width, hero_height)
	_title_y = _hero.end.y + 35
	_description_y = _title_y + 49
	if lab and info.is_empty():
		return
	_requirements = info.get("req", [])
	_suggested = CityState.visible_towers(info.towers) if module else []
	var left := _research.missing(_path(_tower) if _tower else _requirements)
	_first_link = left[0] if left else ""
	if _tower:
		_progress = "%d recherches restantes" % left.size() if left else "Études terminées"
		_tree.tech_untrack = Rect2(1828, 252, 50, 50)
		_tree.tech_return = _button_rect
	else:
		if _current in Research.TECH:
			_suggested = _research.associated(_current)
		if _current not in Research.MODULES:
			for id in Research.MODULES:
				if _current in Research.MODULES[id].req and _research.discovered(id):
					_related_ids.append(id)
		if _research.can_validate(_current):
			_tree.tech_validate = _button_rect
		elif lab and _research.active_study and _research.active_study != _current and not _research.owns(_current):
			_tree.tech_active = _button_rect
		elif _research.can_learn(_current) and _session.wallet.can_afford(info.gold):
			_tree.tech_study = _button_rect
		elif _first_link and not _research.owns(_current):
			_tree.tech_required = _button_rect
	if _current in Research.MODULES and not _tower and _research.owns(_current):
		if _mount_module != _current:
			_mount_module = _current
			_mount_page = 0
		for model in CityState.PLAYABLE_TOWERS:
			if _research.can_fit(model, _current) and _session.city.can_build_tower(model):
				_mounts[model] = Research.TOWERS[model].name
				if _session.selected and _session.selected.definition.id == model and _session.game.ongoing:
					_mounts["local"] = "Socle %d" % (_session.selected.slot + 1)
		_mount_pages = maxi(1, ceili(_mounts.size() / 4.0))
		_mount_page %= _mount_pages
		if _mount_pages > 1:
			_tree.tech_mounts = Rect2(x + width - 105, 908, 105, 44)
		var visible_models := _mounts.keys().slice(_mount_page * 4, _mount_page * 4 + 4)
		for index in visible_models.size():
			var spacing := width / visible_models.size()
			for i in Research.SLOTS:
				var key := "tech_fit_%s_%d" % [visible_models[index], i]
				_tree[key] = Rect2(x + (index + .5) * spacing + i * 57 - 55, 985, 53, 53)
	if _page == "workshop":
		_tree.tech_zoom = _hero
	# Les cartes suivent la hauteur réelle du texte. Le bouton principal reste ancré en bas.
	var y := _description_y + _description.size() * (_description_px + 6) + 10
	var req_height := 54.0 if module_owned else 62.0
	var req_gap := 8.0
	var req_heading := 36.0
	var tower_heading := 44.0
	var tower_limit := 62.0 if _suggested.size() > 6 else 82.0
	var tower_step := minf(tower_limit, width / maxi(1, _suggested.size()))
	if module and _suggested:
		var content_end := 904.0 if module_owned and not _mounts.is_empty() else 946.0
		var projected_end := y + req_heading + _requirements.size() * (req_height + req_gap) + tower_heading + minf(75, tower_step - 6)
		if projected_end > content_end:
			# Resserre les lignes de prérequis et les cartes des tours pour garder l'équipement accessible.
			req_height = 46.0
			req_gap = 6.0
			req_heading = 32.0
			tower_heading = 38.0
			tower_step = minf(tower_step, 66.0)
	if _current in Research.GEN and not _tower:
		_sections.gen = y
		y += 122
	elif _requirements or (_current == Research.HARMONY and not _tower):
		_sections.req = y
		y += req_heading
		if _requirements.is_empty():
			y += 47
		for id in _requirements:
			_tree["tech_link_" + id] = Rect2(x, y, width, req_height)
			y += req_height + req_gap
	if not _tower and _current == Research.FACTORY_UNLOCK:
		_sections.factory = y + 9
		_factory_rect = Rect2(x, y + 45, width, 68)
		y += 126
	if _suggested:
		_sections.towers = y + tower_heading - 36
		y += tower_heading
		for i in _suggested.size():
			_tree["tech_tower_" + _suggested[i]] = Rect2(x + i * tower_step, y, tower_step - 6, minf(75, tower_step - 6))
		y += minf(75, tower_step - 6) + 16
	if _tower:
		if _first_link:
			_sections.next = y + 10
			_tree.tech_next = Rect2(x, y + 46, width, 64)
	elif _related_ids:
		# Les modules excédentaires restent accessibles dans une liste dédiée.
		var top := minf(y + 8, 910)
		_sections.related = top
		var column := (width + 8) * .5
		var capacity := mini(6, maxi(0, floori((945 - (top + 36)) / 76.0)) * 2)
		_related_visible = _related_ids.slice(0, capacity)
		if _related_visible.size() < _related_ids.size():
			_tree.tech_more = Rect2(x + width - 138, top - 4, 138, 35)
		for i in _related_visible.size():
			var id: String = _related_visible[i]
			_tree["tech_link_" + id] = Rect2(x + (i % 2) * column, top + 36 + floori(i / 2.0) * 76, column - 8, 68)

func _section(title: String, top: float, right_margin := 0.0, count_width := 0.0) -> void:
	var px := 24
	_label(title, _button_rect.position.x, top + 15, px, CYAN, true)
	var x := _button_rect.position.x + _width(title, px) + 14 + count_width
	var end := _button_rect.end.x - right_margin
	if end > x:
		draw_line(Vector2(x, top + 15), Vector2(end, top + 15), Color("47699599"), 1.5, true)

func _row(key: String, id: String) -> void:
	var r: Rect2 = _tree[key]
	var y := r.get_center().y
	_box(r, key, Color("193c6c99"), Color("193c6c99"), 18)
	_art(id, r.position + Vector2(32, r.size.y * .5), minf(46, r.size.y - 12))
	var info := Research.entry(id)
	var compact := r.size.x < 400
	var show_status := not compact or _research.owns(id)
	var width := r.size.x - 71 - (37 if show_status else 0)
	var px := 21 if compact else 23
	var lines := _lines(info.name, px, width)
	for i in lines.size():
		_label(lines[i], r.position.x + 65, y + (i - (lines.size() - 1) * .5) * (px + 1), px, MINT if _research.owns(id) else PAPER, true, width)
	if show_status:
		_art(_status(id), Vector2(r.end.x - 25, y), 30)

func _equipment() -> void:
	if not _mounts:
		_label("Achète une tour compatible à l’usine", 1610, 1005, 24, CYAN, false, 484)
		return
	var title := "Équiper ou retirer · 2 modules par tour"
	for model in _mounts.keys().slice(_mount_page * 4, _mount_page * 4 + 4):
		var pair := _session.selected.modules if model == "local" else _research.loadout(model)
		for i in Research.SLOTS:
			var key := "tech_fit_%s_%d" % [model, i]
			var r: Rect2 = _tree[key]
			if i == 0:
				_label(_mounts[model], r.end.x + 2, 964, 21, PAPER, false, 118)
			var active := pair[i] == _current
			_box(r, key, Color("105080"), MINT if active else CYAN, 13)
			if pair[i]:
				_art(pair[i], r.get_center(), 42)
				if active:
					_art("ok", r.end - Vector2(6, 6), 24)
				if hover == key:
					title = ("Retirer · " if active else "Remplacer · ") + Research.MODULES[pair[i]].name
			else:
				_label("+", r.get_center().x, r.get_center().y, 32, CYAN)
	if _mount_pages > 1:
		_box(_tree.tech_mounts, "tech_mounts")
		_label("%d / %d   ›" % [_mount_page+1, _mount_pages], _tree.tech_mounts.get_center().x, 930, 21)
		_label(title, 1547, 930, 22, MINT, false, 370)
	else:
		_label(title, 1610, 930, 23, MINT, false, 490)

func _action_button() -> void:
	var c := _button_rect.get_center()
	var module := _current in Research.MODULES
	var genetic := _current in Research.GEN
	if module and _research.owns(_current) and not _tower:
		_equipment()
		return
	if _current == Research.HARMONY and not _tower:
		_rounded(_button_rect, 21, Color("233f67"))
		_label("Offert à 100 de bonheur", c.x, c.y, 27, Color("ffe184"))
		return
	if "tech_validate" in _tree:
		_box(_button_rect, "tech_validate", MINT, MINT, 21)
		_label("Valider l’étude", c.x, c.y, 29, NAVY)
		return
	if "tech_active" in _tree:
		_box(_button_rect, "tech_active", Color("193c6c"), CYAN, 21)
		_label("Voir l’étude en cours · " + Research.GEN[_research.active_study].mob, c.x, c.y, 26, CYAN, false, _button_rect.size.x - 24)
		return
	if "tech_study" in _tree:
		_box(_button_rect, "tech_study", ACTION_COLOR, ACTION_COLOR, 21)
		var title := "Fabriquer" if module else ("Lancer l’étude" if genetic else "Rechercher")
		var price := _money(_session.wallet.price(Research.entry(_current).gold))
		var total := 40 + _width(title, 28) + 42 + _width(price, 28) + 18
		var x := c.x - total * .5
		_art("wrench" if module else "fiole", Vector2(x + 18, c.y), 36)
		_label(title, x + 43, c.y, 28, NAVY, true)
		x += _width(title, 28) + 62
		_coin(Vector2(x, c.y), 31)
		_label(price, x + 22, c.y, 28, NAVY, true)
		return
	var title := "Il faut %d or" % Research.entry(_current).gold if not _tower else ""
	var action := ""
	if _tower:
		action = "tech_return"
		title = "Voir les tours" if _from_catalog else "Retour à la recherche"
	elif _research.owns(_current):
		_rounded(_button_rect, 21, Color("10445a"))
		var status := "Fabriqué" if module else ("Étude terminée" if genetic else "Terminée")
		_art("ok", Vector2(c.x - _width(status, 28) * .5 - 24, c.y), 33)
		_label(status, c.x + 18, c.y, 28, MINT)
		return
	elif _first_link:
		action = "tech_required"
		title = "Voir le prérequis manquant"
	elif genetic and _current == _research.active_study:
		title = "Étude en cours"
	_box(_button_rect, action, ACTION_COLOR if action else Color("233f67"), ACTION_COLOR if action else Color("233f67"), 21)
	_label(title, c.x, c.y, 27, NAVY if action else LIGHT, false, _button_rect.size.x - 24)

func _study_status(info: Dictionary, count: int) -> String:
	if _research.owns(_current):
		return "Étude validée. Consulte les modules à l’atelier."
	if _research.can_validate(_current):
		return "Objectif atteint. Valide l’étude au laboratoire."
	if _research.active_study and _current != _research.active_study:
		return "Termine l’étude en cours pour lancer celle-ci."
	var remaining: int = info.kills - count
	var target := "%d %s" % [remaining, info.mob]
	if remaining > 1 and info.mob_id != "pom":
		target += "s"
	if not _research.active_study:
		return "Après le lancement, élimine %s." % target
	if info.mob_id == "figue":
		return "Élimine %s avant l’éclosion." % target
	return "Élimine encore %s, puis reviens ici." % target

func _sheet() -> void:
	if not _current and not _tower:
		_art("helix" if _page == "lab" else "ARM_07", Vector2(1610, 445), 170)
		_paragraph("En attente d’une première rencontre." if _page == "lab" else "Change de filtre pour consulter un module.", Vector2(1610, 620), 460, 28)
		return
	var info := _sheet_info()
	var lab := _page == "lab" and not _tower
	var module := _current in Research.MODULES and not _tower
	if module:
		var width := minf(_hero.size.x, _hero.size.y * float(ART.assemblage.get_width()) / ART.assemblage.get_height())
		_image(ART.assemblage, _hero.get_center().x, _hero.get_center().y, width)
	else:
		draw_texture_rect(ORBIT_ART, _hero, false)
	if _tower:
		_tower_portrait(_tower, _hero.get_center(), _hero.size.y * .72)
	elif lab and info.is_empty():
		_creature(_species, _hero.get_center(), _hero.size.y * .85)
	else:
		var span := _hero.size.y * (.62 if module else .79)
		_art(_current, _hero.get_center() + Vector2(0, -17 if module else 0), span * (1.06 if hover == "tech_zoom" and not module else 1.0))
	if "tech_zoom" in _tree and not _tower:
		var point := _hero.position + Vector2(_hero.size.x - 27, 24)
		var ink := CYAN if hover == "tech_zoom" else LIGHT
		draw_arc(point, 11, 0, TAU, 30, ink, 3, true)
		_line(point + Vector2(8, 8), point + Vector2(17, 17), ink, 3)
	_label(_species.role if lab else info.name, _button_rect.position.x, _title_y, 39, PAPER, true, _button_rect.size.x)
	for i in _description.size():
		draw_string(BODY_FONT, Vector2(_button_rect.position.x, _description_y + i * (_description_px + 6) + _description_px * .34), _description[i], HORIZONTAL_ALIGNMENT_LEFT, -1, _description_px, Color("cfe2fa"))
	if lab and info.is_empty():
		var top := _description_y + _description.size() * (_description_px + 6) + 18
		_section("Stratégie", top)
		draw_multiline_string(BODY_FONT, Vector2(_button_rect.position.x, top + 64), _species.strategy,
				HORIZONTAL_ALIGNMENT_LEFT, _button_rect.size.x, 24, -1, Color("cfe2fa"))
		return
	if "gen" in _sections:
		var y: float = _sections.gen
		_section("Étude · " + info.name, y)
		var count: int = _research.kills[info.mob_id]
		var status := _study_status(info, count)
		_art("ok" if count >= info.kills else "attente", Vector2(_button_rect.position.x + 16, y + 56), 30)
		_label(status, _button_rect.position.x + 44, y + 56, 22, LIGHT, true, _button_rect.size.x - 44)
		_label("Éliminations", _button_rect.position.x, y + 96, 22, LIGHT, true)
		_meter(Rect2(_button_rect.position.x + 166, y + 90, 294, 12), float(count) / info.kills, MINT)
		_label("%d / %d" % [count, info.kills], _button_rect.end.x - 38, y + 96, 24, MINT)
	elif "req" in _sections:
		if _current == Research.HARMONY and not _tower:
			_section("Module légendaire · Ville", _sections.req)
			var acquired := _research.owns(_current)
			_art("ok" if acquired else "attente", Vector2(_button_rect.position.x + 16, _sections.req + 58), 30)
			_label("Bonheur de la ville · %d / 100" % _session.city.happiness.total, _button_rect.position.x + 45, _sections.req + 58, 23, MINT if acquired else LIGHT, true)
		else:
			_section("Recherches requises", _sections.req, 0, 76)
			var count := _requirements.size() - _research.missing(_requirements).size()
			var left := _button_rect.position.x + _width("Recherches requises", 24) + 14
			_pill_count("%d / %d" % [count, _requirements.size()], Rect2(left, _sections.req + 1, 62, 28), Color("234877"), LIGHT, 19)
			for id in _requirements:
				_row("tech_link_" + id, id)
	if "factory" in _sections:
		_section("Bâtiment associé", _sections.factory)
		_box(_factory_rect, "", Color("193c6c99"), Color("193c6c99"), 18)
		var icon := city_view.texture_apparence(_session.collection.current("usine"))
		_image(icon, _factory_rect.position.x + 43, _factory_rect.get_center().y, 64)
		_label("Usine", _factory_rect.position.x + 89, _factory_rect.get_center().y, 24, PAPER, true)
		var status := "À débloquer"
		if CityState.STRATEGIC.usine in _session.city.built:
			status = "Réparée"
		elif _research.owns(_current):
			status = "À réparer en ville"
		_label(status, _factory_rect.end.x - 107, _factory_rect.get_center().y, 21, MINT if status == "Réparée" else LIGHT, false, 210)
	if "towers" in _sections:
		_section("Tours compatibles" if module else "Tours associées", _sections.towers)
		for id in _suggested:
			var key: String = "tech_tower_" + id
			var rect: Rect2 = _tree[key]
			_box(rect, key, Color("183c6a"), Color("183c6a"), 17)
			_tower_portrait(id, rect.get_center(), minf(rect.size.y, rect.size.x) * .92)
	if "next" in _sections:
		_section("Prochaine recherche", _sections.next)
		_row("tech_next", _first_link)
	if "related" in _sections:
		_section("Modules associés · %d" % _related_ids.size(), _sections.related, 148 if "tech_more" in _tree else 0)
		if "tech_more" in _tree:
			_box(_tree.tech_more, "tech_more", Color("193c6c99"), Color("193c6c99"), 12)
			_label("Tout voir  ›", _tree.tech_more.get_center().x, _tree.tech_more.get_center().y, 21, CYAN)
		for id in _related_visible:
			_row("tech_link_" + id, id)
	_action_button()

func _creature(species: Species, center: Vector2, width: float) -> void:
	if species.id in ART:
		_art(species.id, center, width)
		return
	var style := skin.creatures[species.id]
	if species.id == "duolys":
		_image(style.right, center.x - width * .21, center.y, width * .58)
		_image(style.variants.duolys_lilas, center.x + width * .21, center.y, width * .58)
	else:
		_image(style.right, center.x, center.y, minf(width, width * style.right.get_width() / style.right.get_height()))
