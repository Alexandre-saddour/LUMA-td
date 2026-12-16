extends HudCanvas
## Les menus se superposent au bandeau, même lorsque la simulation est en pause.

var _session: GameSession
var _layout: HudLayout
@onready var _city: CityView = $"../Ville"
@onready var _models: FactoryList = $Usine/Cartes
var in_full := false

func _ready() -> void:
	_models.moved.connect(queue_redraw)

func refresh(session: GameSession, theme_data: GameSkin, boxes: HudLayout, target: String, full: bool) -> void:
	_session = session
	skin = theme_data
	_layout = boxes
	hover = target
	in_full = full
	visible = session.modal not in ["", "atlas", "city", "tech"]
	if visible:
		queue_redraw()

func _level_title() -> String:
	var level := _session.game.level
	return "NIVEAU %d  •  %s" % [level.number, level.title.to_upper()]

func _button(action: String, caption: String, mode := "card", px := 31) -> void:
	var rect: Rect2 = _layout.menu_buttons(_session.modal)[action]
	_pill(rect, 32, mode, hover == action)
	_label(caption, rect.get_center().x, rect.get_center().y + 1, px, skin.plum if mode == "mint" else skin.white, false, rect.size.x - 29)


func _panel(w: float, h: float) -> void:
	_pill(Rect2(960 - w / 2, 522 - h / 2, w, h), 62)

func _progress_buttons() -> void:
	var rect: Rect2 = _layout.menu_buttons(_session.modal).atlas
	_pill(rect, 31, "selected", hover == "atlas")
	var center := rect.get_center()
	_image(skin.images.embleme, center.x - 125, center.y, 48)
	_label("Cartes et bestiaire", center.x + 24, center.y + 1, 27, skin.white, false, 245)
	_button("new_game", "Nouvelle partie", "dark", 28)

func _draw() -> void:
	if not _session:
		return
	var g := _session.game
	draw_rect(Rect2(0, 0, 1920, 1080), Color("#100926a5"))
	match _session.modal:
		"pause":
			_pill(Rect2(545, 230, 830, 680), 62)
			_image(skin.images.embleme, 960, 245, 133)
			_label(_level_title(), 960, 356, 27, skin.mint, false, 740)
			_label("Pause", 960, 426, 60)
			_button("resume", "Reprendre", "mint", 37)
			_skins_button(_layout.menu_buttons("pause").skins)
			_button("sound", "Sons activés" if _session.sound else "Sons coupés")
			_button("music", "Musique activée" if _session.music else "Musique coupée", "selected" if _session.music else "card", 28)
			_button("full", "Quitter le plein écran" if in_full else "Plein écran", "card", 28)
			_progress_buttons()
		"new_game":
			_panel(932, 554)
			_image(skin.images.embleme, 960, 263, 140)
			_label("Nouvelle partie ?", 960, 370, 56)
			_label("Tu repartiras au jardin avec 0 or et neuf socles libres.", 960, 448, 29, skin.mint, false, 822)
			_label("Tu perdras ta ville, tes commerces, tes recherches et tes améliorations.", 960, 508, 28, skin.light, false, 828)
			_label("Ton or, tes skins et tes records seront aussi effacés.", 960, 549, 28, skin.light, false, 828)
			_label("Cette action est irréversible.", 960, 605, 28, Color("#ffb9ad"))
			_button("back", "Annuler", "card", 33)
			_button("erase_progress", "Tout effacer", "red", 33)
		"reset_error":
			_panel(836, 441)
			_label("Nouvelle partie impossible", 960, 411, 48)
			_label("Impossible de réinitialiser la sauvegarde.", 960, 510, 30, skin.light)
			_button("back", "Retour", "card", 32)
		"switch":
			_panel(836, 441)
			_label("Changer de niveau ?", 960, 408, 55)
			_label("Tes tours restent ici. Tu emportes %d or." % g.gold, 960, 505, 30, skin.light, false, 754)
			_button("back", "Annuler", "card", 34)
			_button("change", "Niveau %d" % _layout.pending_level, "mint", 32)
		"bank":
			_bank(g)
		"lab":
			_panel(990, 604)
			_building_icon(Vector2(633, 343), "genetique")
			_label("Laboratoire génétique", 747, 343, 53, skin.white, true, 632)
			_button("back", "Retour en ville", "card", 31)
		"factory":
			_factory(g)
		"pilots":
			_pilots()
		"skins":
			_skins(g)
		"purchase":
			_confirm_skin(g)
		"won", "lost":
			_result(g)

func _pilots() -> void:
	var buttons := _layout.menu_buttons("pilots")
	var active := SkinCollection.pilot_id(_session.collection.current("pilote"))
	_panel(1132, 864)
	_label("Choisis ton pilote", 960, 164, 56)
	_round_button(buttons.close, "back", "x")
	for id in SkinCollection.PILOTS:
		var rect: Rect2 = buttons[id]
		var center := rect.get_center() - Vector2(0, 24)
		var outfit := _session.collection.pilot_outfit(id)
		var selected := id == active
		_pill(rect, 40, "selected" if selected else "card", hover == id)
		_skin_glow(outfit, center, 99)
		_image(skin.pilot_texture(outfit), center.x, center.y, 204)
		_label(SkinCollection.PILOTS[id], center.x, rect.end.y - 38, 38, skin.mint if selected else skin.white)
		if selected:
			_rounded(rect.grow(2), 42, skin.mint, 5)
			var badge := rect.position + Vector2(rect.size.x - 35, 36)
			draw_circle(badge, 22, skin.plum, true, -1, true)
			_glyph("check", badge, 0.88)

func _bank(g: Simulation) -> void:
	var city := _session.city
	var buttons := _layout.menu_buttons("bank")
	var cost := CityState.SHOP_COST
	var affordable := g.gold >= cost
	_panel(942, 632)
	_building_icon(Vector2(640, 313), "banque")
	_label("Banque", 751, 313, 59, skin.white, true)
	_gold_balance(Vector2(1078, 275), g.gold)
	var rate := CityState.INCOME_PER_SHOP
	var description := "Chaque commerce rapporte %d pièce%s par vague réussie." % [rate, "s" if rate > 1 else ""]
	_label(description, 960, 433, 31, skin.light, false, 808)

	_pill(Rect2(560, 478, 800, 147), 36)
	_line(Vector2(960, 505), Vector2(960, 598), Color("#906ab9"), 3)
	_label("Commerces", 760, 517, 29, skin.light)
	_label(city.shop_count, 760, 576, 51, skin.mint, false, 351)
	_label("Revenu par vague", 1160, 517, 29, skin.light)
	_label("+%d or" % city.income_per_wave, 1160, 576, 49, Color("#ffdf77"), false, 351)

	if not affordable:
		var missing := cost - g.gold
		_label("Il manque %d pièce%s d’or." % [missing, "s" if missing > 1 else ""], 960, 655, 26, Color("#ffb9ad"))
	_button("back", "Retour", "card", 32)
	_pill(buttons.buy_shop, 34, "mint" if affordable else "dim", affordable and hover == "buy_shop")
	var ink := skin.plum if affordable else skin.light
	_label("Acheter un commerce", 1015, 731, 33, ink, false, 356)
	_line(Vector2(1214, 710), Vector2(1214, 752), Color("#35225c45"), 3)
	_coin(Vector2(1259, 731), 46)
	_label(cost, 1314, 731, 35, ink)

func _factory(g: Simulation) -> void:
	_panel(1494, 932)
	_building_icon(Vector2(362, 163), "usine")
	_label("Usine", 477, 136, 58, skin.white, true)
	var count := _layout.factory_cards.size()
	_label("%d modèles   •   %d tours jouables" % [count, CityState.PLAYABLE_TOWERS.size()], 477, 201, 31, skin.light, true)
	_gold_balance(Vector2(1354, 125), g.gold)
	if _models.last_offset > 0:
		var buttons := _layout.menu_buttons("factory")
		_arrow(HudLayout.FACTORY_PREV, "factory_prev", -1, buttons.has("factory_prev"))
		_arrow(HudLayout.FACTORY_NEXT, "factory_next", 1, buttons.has("factory_next"))
		_rounded(HudLayout.FACTORY_SCROLLBAR.grow_individual(0, -9, 0, -9), 7, Color("#1b103d"))
		_rounded(_models.thumb(), 7, skin.white if hover == "factory_scroll" else skin.mint)
		var first := roundi(_models.offset) + 1
		_label("%d – %d / %d" % [first, first + HudLayout.FACTORY_VISIBLE - 1, count], 1297, 864, 23, skin.light)
	_button("back", "Retour en ville", "card", 30)
	var cost := CityState.UPGRADE_COST
	if hover.begins_with("model_"):
		cost = CityState.MODEL_COST
	var actions := _layout.factory_actions()
	if g.gold < cost and actions.size() > 1:
		var missing := cost - g.gold
		_label("Il manque %d pièce%s d’or." % [missing, "s" if missing > 1 else ""], 1130, 917, 30, Color("#ffb9ad"))
	elif not actions.any(func(id: String): return id.begins_with("improve_")):
		_label("Tu gardes tes modèles d’une carte à l’autre.", 1130, 917, 29, skin.light)

func _building_icon(center: Vector2, category: String, classic := false) -> void:
	draw_circle(center + Vector2(0, 6), 82, Color("#1b103d"), true, -1, true)
	draw_circle(center, 81, Color("#ffe4a0"), true, -1, true)
	var id := _session.collection.current(category)
	var texture: Texture2D
	var origin: Vector2
	var radius: float
	if classic or id == category:
		# Les quatre façades classiques font partie des illustrations de la ville.
		var i := CityState.IDS.find(category)
		texture = CityView.VUES[2 if i < 2 else 1]
		origin = [Vector2(586, 207), Vector2(1168, 285), Vector2(292, 521), Vector2(1410, 504)][i]
		radius = [205, 213, 225, 207][i]
	else:
		texture = _city.texture_apparence(id)
		origin = texture.get_size() * Vector2(0.5, 0.53)
		radius = texture.get_height() * 0.47
		draw_circle(center, 75, Color("#735097"), true, -1, true)
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for step in 64:
		var direction := Vector2.from_angle(step * TAU / 64)
		points.append(center + 75 * direction)
		uvs.append((origin + radius * direction) / texture.get_size())
	draw_colored_polygon(points, Color.WHITE, uvs, texture)

func _skin_name(g: Simulation, id: String) -> String:
	if SkinCollection.is_classic(id):
		return "Classique"
	if id.begins_with("pilote_"):
		return id.rsplit("_", true, 1)[1].capitalize()
	var tower := skin.tower_variant(id)
	if tower:
		return tower.resource_name if tower.resource_name else g.level.tower(id.get_slice("_", 0)).display_name
	if id.get_slice("_", 0) in HudLayout.CITY_TABS:
		return CityView.COLLECTIONS[id.get_slice("_", 1)]
	return id.get_slice("_", 1).capitalize()

func _skin_preview(id: String, center: Vector2, factor := 1.0) -> void:
	var tower := skin.tower_variant(id)
	if tower:
		_preview_tower(tower, center + Vector2(0, 72 * factor), 1.49 * factor)
	elif id.get_slice("_", 0) == "socle":
		var size := Vector2(255, 144) if factor == 1.0 else Vector2(334, 188)
		var rect := Rect2(center - size / 2.0, size)
		var points := _contour(rect, 20)
		var uvs := PackedVector2Array()
		for p in points:
			uvs.append((p - rect.position) / rect.size)
		draw_colored_polygon(points, Color.WHITE, uvs, _city.texture_apparence(id))
		_rounded(rect, 20, Color("#ffe4a0"), 3)
	elif id in CityState.IDS:
		_building_icon(center, id, true)
	elif id.get_slice("_", 0) in CityState.IDS:
		var building := _city.texture_apparence(id)
		var width := minf(249, 167.0 * building.get_width() / building.get_height())
		_image(building, center.x, center.y, width * factor)
	else:
		var texture := skin.pilot_texture(id) if id.get_slice("_", 0) == "pilote" else skin.outfits[id]
		_image(texture, center.x, center.y, 216.0 * factor * texture.get_width() / texture.get_height())

func _pilot_tabs() -> void:
	var equipped := _session.collection.current("pilote")
	var pilots := SkinCollection.PILOTS.keys()
	for i in pilots.size():
		var id: String = pilots[i]
		var active := SkinCollection.pilot_id(equipped) == id
		var key := "pilot_%d" % i
		var rect: Rect2 = _layout.menu_buttons("skins")[key]
		var center := rect.get_center()
		_pill(rect, 29, "selected" if i == _layout.pilot_tab else "dark", hover == key)
		_image(skin.pilot_texture(equipped if active else id), center.x - 56, center.y, 44)
		_label(SkinCollection.PILOTS[id], center.x + 12, center.y + 1, 27, skin.white, false, 84)
		if active:
			_glyph("check", center + Vector2(70, 0), 0.62)

func _skins(g: Simulation) -> void:
	_panel(1390, 858)
	_glyph("shirt", Vector2(379, 168), 1.62)
	_label("Boutique de skins", 448, 169, 54, skin.white, true)
	_gold_balance(Vector2(1188, 131), g.gold)
	_round_button(_layout.menu_buttons("skins").close, "back", "x")
	for i in HudLayout.SKIN_TABS.size():
		var tab: String = HudLayout.SKIN_TABS[i]
		var key := "tab_%d" % i
		var rect: Rect2 = _layout.menu_buttons("skins")[key]
		var pos := rect.get_center()
		var selected := _layout.skin_tab == i
		_pill(rect, 30, "mint" if selected else "card", hover == key)
		var icon := skin.towers[g.level.towers[0].id].icon if i == 0 else skin.outfits.get(tab) as Texture2D
		if tab == "ville":
			icon = _city.texture_apparence("banque_lagon")
		elif tab == "pilote":
			icon = skin.pilot_texture(_session.collection.current("pilote"))
		if icon:
			_image(icon, pos.x - 59, pos.y, 44 if tab == "pilote" else 56)
		_label("Pilotes" if tab == "pilote" else tab.capitalize(), pos.x + 29, pos.y + 1, 32, skin.plum if selected else skin.white)
	if _layout.shows_towers:
		for i in _layout.tower_tabs.size():
			_button("collection_%d" % i, _layout.tower_tabs[i], "selected" if i == _layout.tower_tab else "dark", 29)
	elif _layout.shows_pilots:
		_pilot_tabs()
	elif _layout.shows_buildings:
		for i in HudLayout.CITY_TABS.size():
			var active := i == _layout.building_tab
			var category: String = HudLayout.CITY_TABS[i]
			var label := "Socle" if category == "socle" else str(CityView.NOMS[CityState.IDS.find(category)])
			_button("building_%d" % i, label, "selected" if active else "dark", 26)
	for id in _layout.offers:
		_skin_card(g, id)
	if _layout.offers.is_empty():
		_label("Aucun skin disponible dans cette catégorie.", 960, 532, 35)
	var hint := "Tes tours et tes skins coûtent de l’or. Tu gardes le solde pour la prochaine carte."
	if _layout.shows_towers:
		hint = "Tu peux mélanger les collections et changer gratuitement de skin après l’achat."
	elif _layout.shows_pilots:
		var outfit := _session.collection.current("pilote")
		var pilot_name := SkinCollection.PILOTS[SkinCollection.pilot_id(outfit)]
		hint = "En jeu   •   %s en tenue %s.   Équipe une tenue pour changer de pilote." % [pilot_name, _skin_name(g, outfit)]
	elif _layout.shows_buildings:
		hint = "Le skin s’applique dès la construction du bâtiment, sur toutes les cartes."
		if HudLayout.CITY_TABS[_layout.building_tab] == "socle":
			hint = "Le socle change le décor de ta ville. Tes bâtiments gardent leurs skins."
	_label(hint, 960, 874, 28, skin.light, false, 1250)

func _skin_glow(id: String, center: Vector2, radius: int) -> void:
	var x := center.x
	var tower := skin.tower_variant(id)
	var color := tower.color if tower else (Color("#ffb26a") if id.ends_with("amanite") else skin.mint)
	for i in 4:
		draw_circle(center, radius - i * 18, Color(color, 0.075), true, -1, true)
	draw_arc(center, radius, 0, TAU, 96, Color(color, 0.33), 3, true)
	_image(skin.images.etoile, x - radius - 9, center.y - 68, 23 if radius < 100 else 30)
	_image(skin.images.etoile, x + radius + 10, center.y + 67, 24)
	_image(skin.images.etoile, x + radius - 4, center.y - 84, 16)

func _skin_card(g: Simulation, id: String) -> void:
	var collection := _session.collection
	var rect := _layout.offers[id]
	var x := rect.get_center().x
	var tower := skin.tower_variant(id)
	var category := id.get_slice("_", 0)
	var classic := SkinCollection.is_classic(id)
	var active := collection.current(category) == id
	var action := "skin_" + id
	var city := _layout.shows_buildings
	var compact := city or _layout.shows_towers or _layout.shows_pilots
	var status_y := 672 if compact else 658
	_pill(rect, 41, "selected" if active else "card")
	var title_y := 438 if compact else 371
	var center := Vector2(x, 562 if compact else 517)
	var radius := 88 if compact else 113
	var factor := 0.86 if tower or _layout.shows_pilots else 1.0
	if tower and not tower.resource_name.is_empty():
		_label(g.level.tower(category).display_name, x, 423, 25, skin.mint)
		title_y = 456
		center.y = 570
		radius = 82
		factor = 0.78
	_label(_skin_name(g, id), x, title_y, 35 if compact else 39, skin.white, false, rect.size.x - 42)
	if category != "socle":
		_skin_glow(id, center, radius)
	_skin_preview(id, center, factor)
	if classic or id in collection.owned:
		if tower:
			_label("Équipé" if active else "Débloqué", x, status_y, 26, skin.mint if active else skin.light)
			_button(action, "Remettre le classique" if active else "Équiper", "dark" if active else "mint", 29)
		else:
			_label("Inclus" if classic else "Débloqué", x, status_y, 26, skin.light)
			_button(action, "Équipé" if active else "Équiper", "dark" if active else "mint", 30)
		return
	var price := SkinCollection.PRICES[id]
	var can_buy := collection.can_buy(id, g.wallet)
	var missing := price - g.gold
	var status := "Disponible" if can_buy else "Il manque %d pièce%s" % [missing, "s" if missing > 1 else ""]
	_label(status, x, status_y, 26, skin.mint if can_buy else skin.light, false, rect.size.x - 24)
	var button: Rect2 = _layout.menu_buttons("skins")[action]
	_pill(button, 30, "mint" if can_buy else "dim", hover == action and can_buy)
	var y := button.get_center().y
	_label("Acheter", x - (48 if city else 69), y + 1, 27 if city else 31, skin.plum if can_buy else skin.light)
	_coin(Vector2(x + (25 if city else 33), y - 1), 35 if city else 40)
	_label(price, x + (76 if city else 99), y + 1, 28 if city else 32, skin.plum if can_buy else Color("#ffdf77"))

func _confirm_skin(g: Simulation) -> void:
	var id := _session.pending_skin
	var price := SkinCollection.PRICES[id]
	_panel(878, 626)
	var category := id.get_slice("_", 0)
	var family := "Serre"
	var building := CityState.IDS.find(category)
	var tower := skin.tower_variant(id)
	if tower:
		family = _layout.tower_tabs[_layout.tower_tab]
		if tower.resource_name:
			family += "  •  " + g.level.tower(category).display_name
	elif category == "pilote":
		family = "Pilotes  •  " + SkinCollection.PILOTS[SkinCollection.pilot_id(id)]
	elif building >= 0:
		family = CityView.NOMS[building]
	elif id.begins_with("socle_"):
		family = "Socle de la ville"
	if _session.city.needs_research(category):
		_label("Étudie cette tour au Centre technologique avant de l’acheter à l’usine.", 960, 282, 28, Color("#ffcf85"), false, 790)
	elif not _session.city.can_build_tower(category):
		_label("Achète aussi la tour à l’usine pour la construire.", 960, 282, 28, Color("#ffcf85"))
	else:
		_label(family, 960, 282, 28, skin.mint)
	_label(_skin_name(g, id), 960, 339, 50)
	_skin_preview(id, Vector2(960, 475), 0.84)
	_coin(Vector2(815, 602), 45)
	_label("%d pièces d’or" % price, 992, 605, 35, Color("#ffdf77"))
	var left := g.gold - price
	if g.level.can_afford_tower(left):
		_label("Après cet achat, il te restera %d or pour tes tours." % left, 960, 650, 26, skin.light)
	else:
		_label("Il te restera %d or, trop peu pour acheter une tour." % left, 960, 650, 26, Color("#ffcf85"))
	_button("back", "Annuler", "card", 32)
	_button("confirm_skin", "Acheter et équiper", "mint", 32)

func _result(g: Simulation) -> void:
	var won := g.state == "won"
	_pill(Rect2(498, 152, 924, 811), 62)
	_image(skin.images.embleme if won else skin.creatures[g.last_leak.id].right, 960, 186, 170)
	_label(_level_title(), 960, 303, 26, skin.mint, false, 820)
	_label("Serre sauvée !" if won else "La serre est tombée", 960, 371, 60)
	if won:
		var stars := g.level.stars(g.life)
		for i in 3:
			_image(skin.images.etoile, 960 + (i - 1) * 122, 476 if i == 1 else 499, 131 if i == 1 else 98, 1.0 if i < stars else 0.22)
	else:
		var hint := g.last_leak.defeat_hint if g.last_leak.defeat_hint else g.level.defeat_hint
		var lines := hint.split("\n", false, 1)
		for i in lines.size():
			_label(lines[i], 960, 463 + 44 * i, 30, skin.light, false, 830)
	var stats := "Vague %d / %d     •     %d créatures arrêtées     •     %d / %d cœurs" % [
		g.wave, g.waves.size(), g.defeated, g.life, g.level.start_life
	]
	_label(stats, 960, 581, 30, skin.white, false, 854)
	if won:
		var income := 0
		var shops := 0
		for wave in g.waves:
			income += wave.income
			shops += wave.shop_income
		var foot := "Butin et bonus   +%d or" % income
		if shops > 0:
			foot = "Gains +%d or, dont %d des commerces" % [income, shops]
		foot += "     •     Record   %d / 3 étoiles" % _session.best
		_label(foot, 960, 620, 25, Color("#d4c3fc"), false, 854)
	else:
		var delay := ceili(_session.retry_in)
		_label("Point de départ restauré   •   Retour à la vague 1 dans %d s" % delay, 960, 620, 27, skin.mint, false, 854)
	_coin(Vector2(598, 684), 48)
	var balance := "Or conservé    %d" if won else "Or restauré    %d"
	_label(balance % g.gold, 637, 686, 31, Color("#ffdf77"), true, 271)
	_skins_button(_layout.menu_buttons(g.state).skins)
	_city_button(_layout.menu_buttons(g.state).city, _session.can_visit_city)
	var next := g.level.number + 1 if won else -1
	if not g.level.can_afford_tower(g.gold):
		next = 1
	_button("restart", "Rejouer" if won else "Réessayer", "card" if next in _layout.destinations else "mint", 36)
	for number in _layout.destinations:
		_button("level%d" % number, "Niveau %d" % number, "mint" if number == next else "card", 32)
	_progress_buttons()
