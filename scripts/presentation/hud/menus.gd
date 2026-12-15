extends HudCanvas
## Les menus se superposent au bandeau, même lorsque la simulation est en pause.

var _session: GameSession
var _layout: HudLayout
var in_full := false

func refresh(session: GameSession, theme_data: GameSkin, boxes: HudLayout, target: String, full: bool) -> void:
	_session = session
	skin = theme_data
	_layout = boxes
	hover = target
	in_full = full
	visible = not session.modal.is_empty()
	if visible:
		queue_redraw()

func _level_title() -> String:
	var level := _session.game.level
	return "NIVEAU %d  •  %s" % [level.number, level.title.to_upper()]

func _button(action: String, caption: String, mode := "card", px := 31) -> void:
	var rect: Rect2 = HudLayout.MENUS[_session.modal][action]
	_pill(rect, 32, mode, hover == action)
	_label(caption, rect.get_center().x, rect.get_center().y + 1, px, skin.plum if mode == "mint" else skin.white, false, rect.size.x - 29)


func _panel(w: float, h: float) -> void:
	_pill(Rect2(960 - w / 2, 522 - h / 2, w, h), 62)


func _draw() -> void:
	if not _session:
		return
	var g := _session.game
	draw_rect(Rect2(0, 0, 1920, 1080), Color("#100926a5"))
	match _session.modal:
		"pause":
			_panel(830, 672)
			_image(skin.images.embleme, 960, 201, 133)
			_label(_level_title(), 960, 312, 27, skin.mint, false, 740)
			_label("Pause", 960, 382, 60)
			_button("resume", "Reprendre", "mint", 37)
			_button("sound", "Sons activés" if _session.sound else "Sons coupés")
			_button("music", "Musique activée" if _session.music else "Musique coupée", "selected" if _session.music else "card", 28)
			_button("help", "Comment jouer", "card", 28)
			_button("full", "Quitter le plein écran" if in_full else "Plein écran", "card", 28)
			_button("retry", "Recommencer", "dark", 27)
		"retry":
			_panel(836, 441)
			_label("Recommencer ?", 960, 408, 60)
			_label("La défense reprendra à la première vague.", 960, 505, 32, skin.light)
			_button("back", "Annuler", "card", 34)
			_button("restart", "Recommencer", "red", 32)
		"help":
			_help(g)
		"won", "lost":
			_result(g)


func _help(g: Simulation) -> void:
	_panel(1172, 858)
	_label("Défends la serre", 960, 183, 60)
	_round_button(HudLayout.MENUS.help.close, "back", "x")
	var waves := "%d vagues" % g.waves.size() if g.waves.size() > 1 else "une vague"
	var life := "%d cœurs" % g.level.start_life if g.level.start_life > 1 else "un cœur"
	_label("Résiste à %s. La serre commence avec %s." % [waves, life], 960, 257, 31, skin.light, false, 1050)
	var first := _layout.page * HudLayout.PAGE_SIZE
	for i in _layout.cards.size():
		var info := g.level.towers[first + i]
		var style := skin.towers[info.id]
		var y := 355 + i * 108
		_image(style.icon, 509, y, 90)
		_label(info.display_name, 591, y, 33, style.color, true, 171)
		_label(info.summary, 775, y, 27, skin.white, true, 686)
		if i + 1 < _layout.cards.size():
			_line(Vector2(475, y + 53), Vector2(1444, y + 53), Color("#ffffff27"), 2)
	_label("Choisis un socle + et une carte pour construire. Touche une tour", 960, 686, 30)
	_label("pour l’améliorer ou la vendre. " + g.level.help_tip, 960, 729, 30, skin.white, false, 1070)
	var count := mini(9, g.level.towers.size())
	var keys := "1 à %d  Tours" % count if count > 1 else "1  Tour"
	if _layout.pages > 1:
		keys += "     •     Tab  Page"
		_pill(HudLayout.HELP_PAGE, 32, "card", hover == "page")
		_label("Page %d/%d  ›" % [_layout.page + 1, _layout.pages], 1317, 890, 28)
	_label(keys + "     •     Espace  Lancer / pause     •     V  Vitesse     •     F  Plein écran", 960, 804, 25, Color("#d7c6f7"), false, 1100)
	_button("back", "Compris", "mint", 32)


func _result(g: Simulation) -> void:
	var won := g.state == "won"
	_panel(923, 740)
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
	_label(stats, 960, 615, 31, skin.white, false, 854)
	var foot := "Meilleur résultat sur cet appareil  ·  %d / 3 étoiles" % _session.best if won else "Les cristaux gagnés permettent aussi d’améliorer tes tours."
	_label(foot, 960, 683, 27, Color("#d4c3fc"), false, 854)
	_button("restart", "Rejouer le niveau" if won else "Réessayer", "mint", 36)
