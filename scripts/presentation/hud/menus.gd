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
	visible = session.modal not in ["", "atlas", "city", "tech", "lab", "workshop", "skins", "purchase"]
	if visible:
		queue_redraw()

func _level_title() -> String:
	var level := _session.game.level
	return "NIVEAU %d  •  %s" % [level.number, level.title.to_upper()]

func _button(action: String, caption: String, mode := "card", px := 31) -> void:
	var rect: Rect2 = _layout.menu_buttons(_session.modal)[action]
	_pill(rect, 32, mode, hover == action)
	_label(caption, rect.get_center().x, rect.get_center().y + 1, px, NAVY if mode == "primary" else PAPER, false, rect.size.x - 29)

func _panel(w: float, h: float) -> void:
	_surface(Rect2(960 - w / 2, 522 - h / 2, w, h))

func _progress_buttons() -> void:
	var rect: Rect2 = _layout.menu_buttons(_session.modal).atlas
	_pill(rect, 31, "selected", hover == "atlas")
	var center := rect.get_center()
	_image(skin.images.embleme, center.x - 125, center.y, 48)
	_label("Cartes et bestiaire", center.x + 24, center.y + 1, 27, PAPER, false, 245)
	_button("new_game", "Nouvelle partie", "dark", 28)

func _draw() -> void:
	if not _session:
		return
	var g := _session.game
	draw_rect(Rect2(0, 0, 1920, 1080), SHADE)
	match _session.modal:
		"pause":
			_pause(g)
		"targeting":
			_targeting()
		"new_game":
			_panel(932, 554)
			_image(skin.images.embleme, 960, 263, 140)
			_label("Nouvelle partie ?", 960, 370, 56)
			_label("Tu repartiras au jardin avec 0 or et neuf socles libres.", 960, 448, 29, CYAN, false, 822)
			_label("Tu perdras ta ville, tes recherches et tes améliorations.", 960, 508, 28, PALE, false, 828)
			_label("Ton or, tes skins et tes records seront aussi effacés.", 960, 549, 28, PALE, false, 828)
			_label("Cette action est irréversible.", 960, 605, 28, Color("#ffb9ad"))
			_button("back", "Annuler", "card", 33)
			_button("erase_progress", "Tout effacer", "red", 33)
		"reset_error":
			_panel(836, 441)
			_label("Nouvelle partie impossible", 960, 411, 48)
			_label("Impossible de réinitialiser la sauvegarde.", 960, 510, 30, PALE)
			_button("back", "Retour", "card", 32)
		"switch":
			_panel(836, 441)
			_label("Changer de niveau ?", 960, 408, 55)
			_label("Tes tours restent ici. Tu emportes %d or." % g.gold, 960, 505, 30, PALE, false, 754)
			_button("back", "Annuler", "card", 34)
			_button("change", "Niveau %d" % _layout.pending_level, "primary", 32)
		"factory":
			_factory(g)
		"pilots":
			_pilots()
		"won", "lost":
			_result(g)

func _targeting() -> void:
	var tower := _session.selected
	var model := tower.definition
	var buttons := _layout.menu_buttons("targeting")
	_surface(Rect2(430, 125, 1060, 800))
	draw_circle(Vector2(533, 208), 60, Color("113a69"), true, -1, true)
	_tower_portrait(model.id, Vector2(533, 208), 117)
	_label("Ciblage de " + model.display_name, 619, 182, 48, PAPER, true, 715)
	var standard: String = HudLayout.PRIORITY_NAMES[_session.default_priority(model.id)]
	if model.id in _session.strategic_models:
		standard += " + stratégiques"
	_label("Priorité du modèle   ·   " + standard, 620, 238, 27, CYAN, true, 715)
	_close_button(buttons.close)
	var hints := {
		TowerState.FIRST: "Le plus loin sur le chemin",
		TowerState.NEAREST: "Le plus près de la tour",
		TowerState.LEAST_HP: "10 PV avant 80 PV",
		TowerState.MOST_HP: "80 PV avant 10 PV",
	}
	for mode in TowerState.PRIORITIES:
		var rect: Rect2 = buttons[mode]
		var chosen: bool = mode == tower.priority
		var icon := rect.position + Vector2(58, 60)
		_pill(rect, 20, "selected" if chosen else "card", hover == mode)
		_priority_icon(mode, icon)
		_label(HudLayout.PRIORITY_NAMES[mode], icon.x + 55, icon.y - 20, 33, CYAN if chosen else PAPER, true)
		_label(hints[mode], icon.x + 55, icon.y + 23, 24, PALE, true, 290)
		var mark := Vector2(rect.end.x - 42, icon.y)
		draw_circle(mark, 21, NAVY, true, -1, true)
		draw_arc(mark, 21, 0, TAU, 48, CYAN if chosen else EDGE, 2.5, true)
		if chosen:
			_glyph("check", mark, 0.8)
	_strategic_toggle(buttons.target_strategic, tower)
	_label("Ces réglages s’appliquent immédiatement à cette tour.", 960, 722, 26, PALE)
	var apply: Rect2 = buttons.target_all
	var center := apply.get_center()
	_pill(apply, 20, "selected", hover == "target_all")
	_label("Appliquer sur les tours " + model.display_name, center.x, center.y - 18, 32, PAPER, false, apply.size.x - 40)
	_label("Sur cette carte et les suivantes", center.x, center.y + 23, 24, CYAN)

func _strategic_toggle(rect: Rect2, tower: TowerState) -> void:
	var enabled := tower.prioritize_strategic
	var y := rect.get_center().y
	_pill(rect, 20, "selected" if enabled else "card", hover == "target_strategic")
	_strategic_icon(Vector2(rect.position.x + 58, y))
	var x := rect.position.x + 113
	_label("Priorité aux ennemis stratégiques", x, y - 20, 32, CYAN if enabled else PAPER, true)
	var mode: String = HudLayout.PRIORITY_NAMES[tower.priority]
	_label("En leur absence, la tour garde le mode « %s »." % mode, x, y + 22, 24, PALE, true, 712)
	var toggle := Rect2(rect.end.x - 125, y - 25, 99, 50)
	_frame(toggle, 25, CYAN if enabled else NAVY, CYAN if enabled else EDGE)
	var knob := toggle.get_center() + Vector2(24 if enabled else -24, 0)
	draw_circle(knob, 19, NAVY if enabled else PALE, true, -1, true)
	if enabled:
		_glyph("check", knob, 0.75)

func _pause(g: Simulation) -> void:
	var buttons := _layout.menu_buttons("pause")
	_surface(Rect2(601, 184, 718, 738))
	_close_button(buttons.close)
	_label("Pause", 960, 254, 48)
	var wave := clampi(g.wave + int(g.state == "ready"), 1, g.waves.size())
	_label("%s  •  Vague %d / %d" % [g.level.title, wave, g.waves.size()], 960, 314, 27, PALE, false, 620)
	_button("resume", "Reprendre", "primary", 33)
	_symbol("lancer", 691, buttons.resume.get_center().y - 19, 38)
	_button("restart", "Recommencer", "card", 31)
	_symbol("relancer", 691, buttons.restart.get_center().y - 19, 38)
	draw_rect(Rect2(641, 580, 638, 2), EDGE)
	_progress_buttons()
	_skins_button(buttons.skins)
	var sound: Rect2 = buttons.sound
	_pill(sound, 16, "card", hover == "sound")
	_symbol("son" if _session.sound else "muet", sound.position.x + 24, sound.position.y + 17, 38)
	_label("Couper le son" if _session.sound else "Activer le son", sound.get_center().x + 24, sound.get_center().y, 27)
	_button("music", "Musique activée" if _session.music else "Musique coupée", "selected" if _session.music else "card", 27)
	_button("full", "Quitter le plein écran" if in_full else "Plein écran", "card", 27)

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
		_label(SkinCollection.PILOTS[id], center.x, rect.end.y - 38, 38, CYAN if selected else PAPER)
		if selected:
			_rounded(rect.grow(2), 42, CYAN, 5)
			var badge := rect.position + Vector2(rect.size.x - 35, 36)
			draw_circle(badge, 22, NAVY, true, -1, true)
			_glyph("check", badge, 0.88)

func _factory(g: Simulation) -> void:
	_panel(1494, 932)
	_building_icon(Vector2(362, 163), "usine")
	_label("Usine", 477, 136, 58, PAPER, true)
	var count := _layout.factory_cards.size()
	_label("%d modèles   •   %d tours jouables" % [count, CityState.PLAYABLE_TOWERS.size()], 477, 201, 31, PALE, true)
	_gold_balance(Vector2(1354, 125), g.gold)
	if _models.last_offset > 0:
		var buttons := _layout.menu_buttons("factory")
		_arrow(HudLayout.FACTORY_PREV, "factory_prev", -1, buttons.has("factory_prev"))
		_arrow(HudLayout.FACTORY_NEXT, "factory_next", 1, buttons.has("factory_next"))
		_rounded(HudLayout.FACTORY_SCROLLBAR.grow_individual(0, -9, 0, -9), 7, Color("041938"))
		_rounded(_models.thumb(), 7, PAPER if hover == "factory_scroll" else CYAN)
		var first := roundi(_models.offset) + 1
		_label("%d – %d / %d" % [first, first + HudLayout.FACTORY_VISIBLE - 1, count], 1297, 864, 23, PALE)
	_button("back", "Retour en ville", "card", 30)
	var cost := CityState.UPGRADE_COST
	if hover.begins_with("model_"):
		cost = CityState.MODEL_COST
	if g.gold < cost and _layout.factory_actions().size() > 1:
		var missing := cost - g.gold
		_label("Il manque %d pièce%s d’or." % [missing, "s" if missing > 1 else ""], 1130, 917, 30, Color("#ffb9ad"))

func _building_icon(center: Vector2, category: String) -> void:
	draw_circle(center + Vector2(0, 6), 82, Color("041938"), true, -1, true)
	draw_circle(center, 81, Color("#ffe4a0"), true, -1, true)
	var id := _session.collection.current(category)
	draw_circle(center, 75, Color("103563"), true, -1, true)
	var tex := _city.texture_apparence(id)
	_image(tex, center.x, center.y, 126 * minf(1, float(tex.get_width()) / tex.get_height()))

func _skin_glow(id: String, center: Vector2, radius: int) -> void:
	var x := center.x
	var color := Color("#ffb26a") if id.ends_with("amanite") else CYAN
	for i in 4:
		draw_circle(center, radius - i * 18, Color(color, 0.075), true, -1, true)
	draw_arc(center, radius, 0, TAU, 96, Color(color, 0.33), 3, true)
	_image(skin.images.etoile, x - radius - 9, center.y - 68, 23 if radius < 100 else 30)
	_image(skin.images.etoile, x + radius + 10, center.y + 67, 24)
	_image(skin.images.etoile, x + radius - 4, center.y - 84, 16)

func _result(g: Simulation) -> void:
	var won := g.state == "won"
	_surface(Rect2(498, 152, 924, 811))
	_image(skin.images.embleme if won else skin.creatures[g.last_leak.id].right, 960, 186, 170)
	_label(_level_title(), 960, 303, 26, CYAN, false, 820)
	_label("Serre sauvée !" if won else "La serre est tombée", 960, 371, 60)
	if won:
		var stars := g.level.stars(g.life)
		for i in 3:
			_image(skin.images.etoile, 960 + (i - 1) * 122, 476 if i == 1 else 499, 131 if i == 1 else 98, 1.0 if i < stars else 0.22)
	else:
		var hint := g.last_leak.defeat_hint if g.last_leak.defeat_hint else g.level.defeat_hint
		var lines := hint.split("\n", false, 1)
		for i in lines.size():
			_label(lines[i], 960, 463 + 44 * i, 30, PALE, false, 830)
	var stats := "Vague %d / %d     •     %d créatures arrêtées     •     %d / %d cœurs" % [
		g.wave, g.waves.size(), g.defeated, g.life, g.level.start_life
	]
	_label(stats, 960, 581, 30, PAPER, false, 854)
	if won:
		var income := 0
		var city_gold := 0
		for wave in g.waves:
			income += wave.income
			city_gold += wave.city_income
		var foot := "Butin et bonus   +%d or" % income
		if city_gold > 0:
			foot = "Gains +%d or, dont %d de la ville" % [income, city_gold]
		foot += "     •     Record   %d / 3 étoiles" % _session.best
		_label(foot, 960, 620, 25, PALE, false, 854)
	else:
		var delay := ceili(_session.retry_in)
		_label("Point de départ restauré   •   Retour à la vague 1 dans %d s" % delay, 960, 620, 27, CYAN, false, 854)
	_coin(Vector2(598, 684), 48)
	var balance := "Or conservé    %d" if won else "Or restauré    %d"
	_label(balance % g.gold, 637, 686, 31, YELLOW, true, 271)
	_skins_button(_layout.menu_buttons(g.state).skins)
	_city_button(_layout.menu_buttons(g.state).city, _session.can_visit_city)
	var next := g.level.number + 1 if won else -1
	if not g.level.can_afford_tower(g.gold):
		next = 1
	_button("restart", "Rejouer" if won else "Réessayer", "card" if next in _layout.destinations else "primary", 36)
	for number in _layout.destinations:
		_button("level%d" % number, "Niveau %d" % number, "primary" if number == next else "card", 32)
	_progress_buttons()
