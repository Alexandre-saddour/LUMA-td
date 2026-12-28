extends HudCanvas
## Les menus se superposent au bandeau, même lorsque la simulation est en pause.

signal star_earned(index: int)

const STAR_TIMES := [0.26, 0.375, 0.49]
const DISPLAY_MODES := {
	"auto": ["Automatique", "Adapte la cadence à ton écran et aux performances en combat."],
	"fluidite": ["Fluidité", "Jusqu’à 120 images/s en jeu."],
	"eco": ["Économie d’énergie", "Jusqu’à 60 images/s en jeu pour limiter la consommation."],
}

var _session: GameSession
var _layout: HudLayout
var in_full := false
var _active_slider := ""
var _side := ""
var _last_side := ""
var _exiting_side := ""
var _drawer_ui_alpha := 1.0
var _travel_shift := 0.0
var _travel_top := 0.0
var _travel_bottom := 0.0
var _travel_alpha := 1.0
var _travel_banner := false
var _celebration := 0.0
var glide := 0.0:
	set(value):
		if glide != value:
			glide = value
			queue_redraw()

func _ready() -> void:
	set_process(false)
	z_index = 1 # La confirmation de voyage passe devant l’atlas.

func refresh(session: GameSession, theme_data: GameSkin, boxes: HudLayout, target: String, full: bool, slider := "") -> void:
	_session = session
	skin = theme_data
	_layout = boxes
	hover = target
	in_full = full
	_active_slider = slider
	if session.game.state != "won":
		_celebration = 0.0
		set_process(false)
	elif session.modal == "won" and _celebration < 1.0:
		set_process(true)
	var backdrop := MenuNavigation.backdrop(session.flow)
	if not _side.is_empty():
		_last_side = _side
	_side = backdrop if backdrop in HudLayout.SIDE_MENUS else ""
	if not _side.is_empty():
		_exiting_side = ""
	visible = not _side.is_empty() or not _exiting_side.is_empty() or session.modal in HudLayout.DIALOGS
	if visible:
		queue_redraw()

func start_drawer_exit() -> void:
	if _side.is_empty() and not _last_side.is_empty():
		_exiting_side = _last_side
		show()
		queue_redraw()

func set_drawer_state(offset: float, clouds: Array[float], ui_alpha := 1.0) -> void:
	position.x = offset
	side_cloud_layers = clouds
	_drawer_ui_alpha = ui_alpha
	queue_redraw()

func set_travel_exit(shift: float, top_shift: float, bottom_shift: float, alpha: float) -> void:
	_travel_shift = shift
	_travel_top = top_shift
	_travel_bottom = bottom_shift
	_travel_alpha = alpha
	_travel_banner = true
	visible = alpha > 0.004
	queue_redraw()

func clear_drawer_state() -> void:
	_exiting_side = ""
	position.x = 0.0
	glide = 0.0
	side_cloud_layers = [1.0, 1.0, 1.0, 1.0]
	_drawer_ui_alpha = 1.0
	if _session:
		visible = not _side.is_empty() or _session.modal in HudLayout.DIALOGS
	queue_redraw()

func _button(action: String, caption: String, mode := "card", px := 31) -> void:
	var rect: Rect2 = _layout.menu_buttons(_session.modal)[action]
	draw_pill(rect, 32, mode, hover == action)
	draw_label(caption, rect.get_center().x, rect.get_center().y + 1, px, NAVY if mode == "primary" else PAPER, false, rect.size.x - 29)

func _draw() -> void:
	if not _session:
		return
	var g := _session.game
	move_draw(Vector2.ZERO)
	var active_side := _side if not _side.is_empty() else _exiting_side
	if active_side:
		if _travel_banner:
			_draw_alpha = _travel_alpha
			_hud_fades(false, -1.0, _travel_top, _travel_bottom)
			move_draw(-screen_margin() + Vector2(0, _travel_top))
			_symbol("drapeau", 36, 37, 32)
			draw_label(g.level.title, 80, 51, 30, HUD_INK, true, 660)
			draw_label("Vague %d / %d" % [clampi(g.wave + int(g.state == "ready"), 1, g.waves.size()), g.waves.size()], 80, 91, 24, HUD_MUTED, true)
			move_draw(Vector2.ZERO)
		_side_cloud_anchor_x = screen_margin().x - position.x + _travel_shift
		_side_cloud_alpha = _travel_alpha
		_draw_alpha = _drawer_ui_alpha * _travel_alpha
		move_draw(Vector2(screen_margin().x + _travel_shift, 0))
		match active_side:
			"pause": _pause(g)
			"pilots": _pilots()
			"won", "lost": _result(g)
		_draw_alpha = 1.0
		move_draw(Vector2.ZERO)
	if _session.modal not in HudLayout.DIALOGS:
		return
	draw_rect(screen_area(), SHADE)
	_surface(HudLayout.DIALOGS[_session.modal])
	match _session.modal:
		"settings":
			_settings()
		"admin":
			_admin()
		"targeting":
			_targeting()
		"specialization":
			_specialization()
		"new_game":
			draw_image(skin.images.embleme, 960, 263, 140)
			draw_label("Nouvelle partie ?", 960, 370, 56)
			draw_label("Tu repartiras au jardin avec 0 or et quinze socles libres.", 960, 448, 29, CYAN, false, 822)
			draw_label("Tu perdras ta ville, tes recherches et tes améliorations.", 960, 508, 28, PALE, false, 828)
			draw_label("Ton or, tes skins et tes records seront aussi effacés.", 960, 549, 28, PALE, false, 828)
			draw_label("Cette action est irréversible.", 960, 605, 28, Color("#ffb9ad"))
			_button("back", "Annuler", "card", 33)
			_button("erase_progress", "Tout effacer", "red", 33)
		"reset_error":
			draw_label("Nouvelle partie impossible", 960, 411, 48)
			draw_label("Impossible de réinitialiser la sauvegarde.", 960, 510, 30, PALE)
			_button("back", "Retour", "card", 32)
		"switch":
			draw_label("Changer de niveau ?", 960, 408, 55)
			draw_label("Tes tours restent ici. Tu emportes %d or." % g.gold, 960, 505, 30, PALE, false, 754)
			_button("back", "Annuler", "card", 34)
			_button("change", "Niveau %d" % _session.pending_level, "primary", 32)
	move_draw(Vector2.ZERO)

func _settings() -> void:
	var buttons := _layout.menu_buttons("settings")
	draw_label("Paramètres", buttons.sound.position.x, buttons.close.get_center().y, 46, PAPER, true)
	draw_close_button(buttons.close)
	_volume_setting("sound", "Sons", _session.sound_volume, "son", "muet")
	_volume_setting("music", "Musique", _session.music_volume, "music", "music_muted")
	_setting("background", "Jeu en arrière-plan", _session.run_in_background, "window", "Continuer en changeant de fenêtre")
	_setting("mute_background", "Muet en arrière-plan", _session.mute_in_background, "muet", "Couper le son en changeant de fenêtre")
	_setting("full", "Plein écran", in_full, "cadrer", "Raccourci clavier · F")
	_frame_rate_setting(buttons.frame_rate)

func _frame_rate_setting(rect: Rect2) -> void:
	var mode: Array = DISPLAY_MODES[_session.mode_affichage]
	var x := rect.position.x + 26
	var y := rect.position.y
	draw_pill(rect, 20, "selected", hover == "frame_rate")
	draw_label("Cadence d’affichage", x, y + 34, 31, PAPER, true)
	draw_text_at("En jeu · %d FPS max." % _layout.game_fps_cap, rect.end.x - 26, y + 43, 24, CYAN, 288, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_label(mode[0], x, y + 79, 32, CYAN, true)
	_symbol("chevronDroit", rect.end.x - 56, y + 62, 34)
	draw_label(mode[1], x, y + 123, 23, PALE, true, rect.size.x - 52)

func _volume_setting(action: String, caption: String, volume: float, icon_on: String, icon_off: String) -> void:
	var rect: Rect2 = _layout.menu_buttons("settings")[action]
	var active := volume > 0.0
	var dragging := _active_slider == action
	var bar_lit := dragging or hover == action
	var mute_lit := not dragging and hover == action + "_mute"
	var mute_box := HudLayout.settings_mute_rect(action)
	var track := HudLayout.settings_slider_track(action)
	var knob_x := HudLayout.settings_slider_x(action, volume)
	var knob := Vector2(knob_x, track.get_center().y)
	draw_pill(rect, 20, "selected" if active else "card", bar_lit or mute_lit)
	var mute_fill := Color("17649a") if (mute_lit and active) else Color("174679") if mute_lit else Color("0b3a66") if active else Color("0a2850")
	var mute_edge := CYAN if mute_lit else Color(CYAN, 0.45) if active else EDGE
	draw_frame(mute_box, 18, mute_fill, mute_edge, 2)
	draw_glyph(icon_on if active else icon_off, mute_box.get_center(), 0.92)
	var title_y := rect.position.y + 39.0
	draw_label(caption, track.position.x, title_y, 31, PAPER, true, track.size.x - 110.0)
	var percent := "%d %%" % roundi(volume * 100.0)
	draw_text_at(percent, track.end.x, title_y + 31.0 * 0.34, 27, CYAN if active else PALE, 110.0, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_frame(track, 8, NAVY, Color(CYAN, 0.5) if (active and bar_lit) else EDGE, 2)
	if active:
		var fill_w := maxf(track.size.y, knob_x - track.position.x + 6.0)
		draw_rounded(Rect2(track.position, Vector2(minf(fill_w, track.size.x), track.size.y)), 8, CYAN.lightened(0.14) if bar_lit else CYAN)
	var radius := (HudLayout.SETTINGS_SLIDER_KNOB + 2.5) if bar_lit else HudLayout.SETTINGS_SLIDER_KNOB
	if dragging:
		draw_circle(knob, radius + 6.0, Color(CYAN, 0.22), true, -1, true)
	draw_circle(knob + Vector2(0, 2), radius, Color("02153670"), true, -1, true)
	draw_circle(knob, radius, PAPER if active else PALE, true, -1, true)
	draw_arc(knob, radius, 0, TAU, 48, CYAN if (active or bar_lit) else EDGE, 3.0 if bar_lit else 2.5, true)
	if active:
		draw_circle(knob, 5.5 if dragging else 4.5, NAVY, true, -1, true)

func _admin() -> void:
	var buttons := _layout.menu_buttons("admin")
	draw_label("Admin", buttons.free_purchases.position.x, buttons.close.get_center().y, 46, PAPER, true)
	draw_close_button(buttons.close)
	_setting("free_purchases", "Achats gratuits", _session.wallet.admin, "or", "Acheter sans dépenser d’or")
	_setting("skip_story", "Skip story", _session.skip_story, "skip", "Passer les séquences narratives")
	_setting("auto_victory", "Victoire automatique", _session.auto_victory, "drapeau", "Gagner au lancement d’une vague")
	_button("unlock_all", "Tout débloquer", "primary", 34)

func _setting(action: String, caption: String, enabled: bool, icon: String, detail := "") -> void:
	var rect: Rect2 = _layout.menu_buttons(_session.modal)[action]
	var center := Vector2(rect.position.x + 54, rect.get_center().y)
	var text_width := rect.end.x - 141 - (center.x + 46)
	draw_pill(rect, 20, "selected" if enabled else "card", hover == action)
	draw_glyph(icon, center)
	draw_label(caption, center.x + 46, center.y - (16 if detail else 0), 32, PAPER, true, text_width)
	if detail:
		draw_label(detail, center.x + 46, center.y + 21, 23, PALE, true, text_width)
	if action == "full":
		_symbol("caseCochee" if enabled else "caseVide", rect.end.x - 100, center.y - 24, 48)
	else:
		_toggle(rect, enabled)

func _specialization() -> void:
	var tower := _session.selected
	var buttons := _layout.menu_buttons("specialization")
	var options := tower.specialization_choices
	var cost := _session.wallet.price(tower.upgrade_cost)
	var affordable := _session.wallet.can_afford(cost)
	draw_circle(Vector2(507, 327), 55, Color("113a69"), true, -1, true)
	draw_tower_portrait(tower.definition.id, Vector2(507, 327), 108)
	var model_name := tower.definition.display_name
	var prefix := "de "
	match tower.definition.id:
		"inhibitrice", "iem": prefix = "de la "
		"artillerie": prefix = "de l’"
		"canon", "railgun": prefix = "du "
	draw_label("Spécialisation " + prefix + model_name, 586, 304, 45, PAPER, true, 780)
	var base := tower.base_damage(4)
	var stats := "Niveau 5    ·    %d dégâts de base" % base
	if tower.definition.id == "sniper" and tower.kills:
		stats += "    ·    " + ("1 élimination" if tower.kills == 1 else "%d éliminations" % tower.kills)
	draw_label(stats, 587, 355, 26, HUD_GOLD, true, 780)
	draw_close_button(buttons.close)
	for i in options.size():
		var action: String = HudLayout.SPECIALIZATION_ACTIONS[i]
		var rect: Rect2 = buttons[action]
		var choice := options[i]
		var active := tower.specialization == choice
		var locked := not active and tower.specialization != ""
		var lit := hover == action and affordable and not locked
		var ink := HUD_MUTED if locked else SpecializationFX.tint(choice)
		var c := rect.get_center()
		draw_frame(rect, 24, Color("164672") if lit else Color("0d2b52"), ink if lit or active else EDGE, 3 if lit or active else 2)
		if tower.definition.id in ["givre", "canon", "iem", "artillerie", "railgun"]:
			var automatic := TowerRank.AUTO_COOLDOWNS.has(choice)
			var badge := "Auto · " + HudCanvas.seconds_label(snappedf(tower.ability_cooldown(choice), .01)) if automatic else "Passif"
			var tag := Rect2(rect.position + Vector2(18, 19), Vector2(163 if automatic else 91, 39))
			draw_rounded(tag, 14, Color(ink, .14))
			draw_label(badge, tag.get_center().x, tag.get_center().y, 21, ink)
		draw_circle(c + Vector2.UP * 102, 43, Color(ink, 0.12), true, -1, true)
		SpecializationFX.emblem(self, choice, c + Vector2.UP * 102, 30, 0.48 if locked else 1.0)
		draw_label(TowerRank.SPECIALIZATION_NAMES[choice], c.x, c.y - 28, 36, ink, false, 445)
		var description := ""
		match choice:
			TowerRank.DOUBLE_SHOT:
				description = "Tire sur deux ennemis à la fois, à pleine puissance sur chacun."
			TowerRank.TEAMWORK:
				description = "+%d %% de dégâts contre les ennemis ralentis, contrôlés ou affaiblis." % TowerRank.TEAMWORK_PERCENT
			TowerRank.BLIZZARD:
				var rank := tower.next_rank if tower.next_rank else tower.rank
				description = "Un vent glacial ralentit de %d %% tous les ennemis dans la zone." % roundi(rank.slow * 100)
			TowerRank.ICE_PRISON:
				description = "Gèle une cible %s et ralentit le groupe. Priorité aux cibles stratégiques." % HudCanvas.seconds_label(TowerRank.FREEZE_DURATION)
			TowerRank.BLAZE:
				description = "Chaque impact embrase le sol et brûle les ennemis pendant 2 s."
			TowerRank.FIRE_RING:
				var dps := roundi(base * tower.mastery / _session.city.firing_period(tower.definition, 4))
				description = "Brûle en continu tous les ennemis à portée (%d dégâts/s chacun)." % dps
			TowerRank.SKY_EYE:
				description = "Portée infinie. Le Sniper peut viser un ennemi sur toute la carte."
			TowerRank.HEADHUNTER:
				description = "+%d %% de dégâts par ennemi tué par ce Sniper depuis sa construction." % TowerRank.KILL_PERCENT
			TowerRank.TRANSFER:
				description = "Chaque inhibition donne +%d %% de dégâts aux tours proches pendant %d s." % [TowerRank.TRANSFER_PERCENT, TowerRank.TRANSFER_DURATION]
			TowerRank.INVERSION:
				description = "Les soins et la régénération bloqués infligent autant de dégâts purs."
			TowerRank.MAGNET:
				description = "Lance une bombe qui attire les ennemis pendant %d s, puis explose." % TowerRank.MAGNET_HOLD
			TowerRank.SHORT_CIRCUIT:
				description = "Neutraliser une capacité énergétique étourdit son porteur pendant 1 s."
			TowerRank.CRUSHER:
				description = "Ignore les protections. Soins et régénération −75 %% pendant %d s." % TowerRank.WOUND_DURATION
			TowerRank.CARPET:
				description = "Enchaîne %d bombardements le long du chemin en remontant vers le portail." % TowerRank.CARPET_COUNT
			TowerRank.IMPALE:
				description = "Au troisième obus planté dans la même cible, les trois explosent ensemble."
			TowerRank.ROADBLOCK:
				description = "La cible s’arrête et bloque les ennemis derrière elle pendant %s." % HudCanvas.seconds_label(TowerRank.BLOCK_DURATION)
			TowerRank.WALL_BOUNCE:
				description = "Le tir rebondit une fois au bord du terrain et peut frapper deux fois."
			TowerRank.GUIDED_SHOT:
				description = "Remonte la voie et transperce les ennemis jusqu’à la limite de portée."
		draw_paragraph(description, c + Vector2.DOWN * 36, 444, 24)
		var y := c.y + 112
		if locked or active:
			draw_glyph("lock" if locked else "check", Vector2(c.x - 89, y), 0.85)
			draw_label("Verrouillée" if locked else "Choisie", c.x + 18, y, 27, ink)
		else:
			draw_rounded(Rect2(c.x - 209, y - 32, 418, 64), 19, (ink.lightened(0.25) if lit else ink) if affordable else HUD_CARD)
			var text := NAVY if affordable else PALE
			draw_label("Choisir", c.x - (48 if cost else 0), y, 27, text)
			if cost:
				draw_coin(Vector2(c.x + 29, y), 31)
				draw_label(cost, c.x + 53, y, 27, text, true)
	var hint := "Une seule spécialisation par tour. Ce choix est définitif."
	if tower.specialization:
		hint = "Cette tour a déjà sa spécialisation."
	elif not affordable:
		hint = "Il manque %d or pour spécialiser cette tour." % (cost - _session.wallet.balance)
	draw_label(hint, 960, 781, 25, PALE if affordable else Color("ffb3af"))

func _targeting() -> void:
	var tower := _session.selected
	var model := tower.definition
	var buttons := _layout.menu_buttons("targeting")
	draw_circle(Vector2(533, 208), 60, Color("113a69"), true, -1, true)
	draw_tower_portrait(model.id, Vector2(533, 208), 117)
	draw_label("Ciblage de " + model.display_name, 619, 182, 48, PAPER, true, 715)
	var standard: String = HudLayout.PRIORITY_NAMES[_session.profile.default_priority(model.id)]
	if tower.strategic_priority_fixed or model.id in _session.profile.strategic_models:
		standard += " + stratégiques"
	draw_label("Priorité du modèle   ·   " + standard, 620, 238, 27, CYAN, true, 715)
	draw_close_button(buttons.close)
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
		draw_pill(rect, 20, "selected" if chosen else "card", hover == mode)
		_priority_icon(mode, icon)
		draw_label(HudLayout.PRIORITY_NAMES[mode], icon.x + 55, icon.y - 20, 33, CYAN if chosen else PAPER, true)
		draw_label(hints[mode], icon.x + 55, icon.y + 23, 24, PALE, true, 290)
		var mark := Vector2(rect.end.x - 42, icon.y)
		draw_circle(mark, 21, NAVY, true, -1, true)
		draw_arc(mark, 21, 0, TAU, 48, CYAN if chosen else EDGE, 2.5, true)
		if chosen:
			draw_glyph("check", mark, 0.8)
	_strategic_toggle(buttons.target_strategic, tower)
	draw_label("Ces réglages s’appliquent immédiatement à cette tour.", 960, 722, 26, PALE)
	var apply: Rect2 = buttons.target_all
	var center := apply.get_center()
	draw_pill(apply, 20, "selected", hover == "target_all")
	draw_label("Appliquer sur les tours " + model.display_name, center.x, center.y - 18, 32, PAPER, false, apply.size.x - 40)
	draw_label("Sur cette carte et les suivantes", center.x, center.y + 23, 24, CYAN)

func _strategic_toggle(rect: Rect2, tower: TowerState) -> void:
	var enabled := tower.prioritize_strategic
	var y := rect.get_center().y
	draw_pill(rect, 20, "selected" if enabled else "card", hover == "target_strategic")
	_strategic_icon(Vector2(rect.position.x + 58, y))
	var x := rect.position.x + 113
	if tower.strategic_priority_fixed:
		draw_label("Ennemis stratégiques toujours prioritaires", x, y - 20, 32, CYAN, true, 760)
		draw_label("Le mode choisi les départage et sert aussi en leur absence.", x, y + 22, 24, PALE, true, 760)
		draw_glyph("lock", Vector2(rect.end.x - 75, y), .95)
		return
	draw_label("Priorité aux ennemis stratégiques", x, y - 20, 32, CYAN if enabled else PAPER, true)
	var mode: String = HudLayout.PRIORITY_NAMES[tower.priority]
	draw_label("En leur absence, la tour garde le mode « %s »." % mode, x, y + 22, 24, PALE, true, 712)
	_toggle(rect, enabled)

func _toggle(rect: Rect2, enabled: bool) -> void:
	var toggle := Rect2(rect.end.x - 125, rect.get_center().y - 25, 99, 50)
	draw_frame(toggle, 25, CYAN if enabled else NAVY, CYAN if enabled else EDGE)
	var knob := toggle.get_center() + Vector2(24 if enabled else -24, 0)
	draw_circle(knob, 19, NAVY if enabled else PALE, true, -1, true)
	if enabled:
		draw_glyph("check", knob, 0.75)

func _side_header(title: String, wallet := true) -> void:
	var active_side := _side if not _side.is_empty() else _exiting_side
	var has_close := active_side not in ["won", "lost"]
	_hud_side_panel()
	draw_label(title, 1342, 57, 34, HUD_INK, true, (280 if has_close else 356) if wallet else 456)
	if wallet:
		_hud_wallet(Rect2(1630 if has_close else 1712, 29, 172, 56), _session.wallet.balance)
	if has_close:
		_hud_close(HudLayout.PANEL_CLOSE, "back")

func _side_button(action: String, caption: String, primary := false, disabled := false, icon := "") -> void:
	var active_side := _side if not _side.is_empty() else _exiting_side
	var rect: Rect2 = _layout.menu_buttons(active_side)[action]
	rect.position.x += glide * (15.0 + rect.position.y * 0.035)
	_hud_card(rect, action, false, primary, disabled, HudLayout.NAV_RADIUS)
	var c := rect.get_center()
	var ink := NAVY if primary and not disabled else HUD_MUTED if disabled else HUD_INK
	if icon != "":
		draw_glyph("lock" if disabled else icon, Vector2(rect.position.x + 35, c.y), 34.0 / 44.0)
		draw_label(caption, c.x + 18, c.y, 26, ink, false, rect.size.x - 70)
	else:
		draw_label(caption, c.x, c.y, 27, ink, false, rect.size.x - 20)

func _pause(g: Simulation) -> void:
	_side_header("Pause")
	_hud_orbit(Vector2(1613 + 18 * glide, 244), 330, 150)
	draw_image(skin.images.embleme, 1613 + 64 * glide, 238, 210)
	draw_label("NIVEAU %d" % g.level.number, 1342, 405, 20, HUD_GOLD, true)
	draw_label(g.level.title, 1342, 446, 43, HUD_INK, true, 542)
	var wave := clampi(g.wave + int(g.state == "ready"), 1, g.waves.size())
	draw_label("Vague %d / %d" % [wave, g.waves.size()], 1342, 491, 26, HUD_SKY, true)
	_symbol("vie", 1786, 472, 32)
	draw_label(g.life, 1844, 491, 29, HUD_INK)
	_side_button("settings", "Paramètres", false, false, "sliders")
	_side_button("admin", "Admin", false, false, "bonus")
	_side_button("restart", "Recommencer le niveau", false, false, "relancer")
	_side_button("atlas", "Cartes et bestiaire", false, false, "drapeau")
	_side_button("achievements", "Succès  ·  %d / %d" % [_session.achievements.unlocked_count(), _session.achievements.total_count()], false, false, "trophy")
	_side_button("main_menu", "Retour au menu principal", false, false, "retour")
	_side_button("resume", "Reprendre", true, false, "lancer")

func _pilots() -> void:
	var buttons := _layout.menu_buttons("pilots")
	var active := SkinCollection.pilot_id(_session.collection.current("pilote"))
	var choice := _layout.pilot_choice if _layout.pilot_choice in SkinCollection.PILOTS else active
	_side_header("Choisis ton pilote", false)
	for id in SkinCollection.PILOTS:
		var rect: Rect2 = buttons[id]
		rect.position.x += glide * (16.0 + rect.position.y * 0.070)
		var center := rect.get_center() - Vector2(0, 26)
		var selected := id == choice
		var outfit := _session.collection.pilot_outfit(id)
		_hud_card(rect, id, selected)
		var portrait := center + Vector2(14 * glide, 0)
		draw_circle(portrait, 91, _alpha(Color("102754")), true, -1, true)
		_pilot_image(skin.pilot_texture(outfit), portrait, 181)
		draw_label(SkinCollection.PILOTS[id], center.x, rect.end.y - 30, 26, HUD_INK)
		if selected:
			var badge := rect.end - Vector2(26, rect.size.y - 26)
			draw_circle(badge, 16, _alpha(HUD_SKY), true, -1, true)
			_symbol("oui", badge.x - 12, badge.y - 12, 24)
	_side_button("apply_pilot", ("Garder " if choice == active else "Choisir ") + SkinCollection.PILOTS[choice], true)

func _process(delta: float) -> void:
	var before := _celebration
	_celebration = minf(1.0, _celebration + minf(delta, 0.04))
	set_process(_celebration < 1.0)
	if _side == "won":
		var game := _session.game
		for i in game.level.stars(game.life):
			if before < STAR_TIMES[i] and _celebration >= STAR_TIMES[i]:
				star_earned.emit(i)
		queue_redraw()

func _star(index: int, earned: bool) -> void:
	var center := Vector2(1613 + (index - 1) * 92, 361)
	var width := 75.0 if index == 1 else 58.0
	var t := clampf((_celebration - STAR_TIMES[index]) / 0.39, 0.0, 1.0)
	if not earned or t == 0.0:
		draw_image(skin.images.etoile, center.x, center.y, width, 0.22)
		return
	# Une étoile par note du carillon de victoire, avec un léger rebond.
	var pop: float = Tween.interpolate_value(0.0, 1.0, minf(t, 0.72), 0.72, Tween.TRANS_BACK, Tween.EASE_OUT)
	draw_image(skin.images.etoile, center.x, center.y + (1.0 - pop) * 14, width * (0.55 + 0.45 * pop), 0.22 + 0.78 * minf(1, t * 5))
	if t < 1.0:
		for i in 5:
			var p := center + Vector2.from_angle(i * TAU / 5 - 0.3) * width * (0.45 + t * 0.48)
			draw_image(SYMBOLS.astro, p.x, p.y, 13, sin(PI * t))

func _result(g: Simulation) -> void:
	var won := g.state == "won"
	_side_header("Victoire !" if won else "Défaite")
	_hud_orbit(Vector2(1613, 244), 330, 150)
	var image: Texture2D = skin.images.embleme
	if not won and g.last_leak:
		image = skin.creatures[g.last_leak.id].right
	draw_image(image, 1613, 235, 190)
	if won:
		var stars := g.level.stars(g.life)
		for i in 3:
			_star(i, i < stars)
	draw_label("NIVEAU %d" % g.level.number, 1342, 423, 20, HUD_GOLD, true)
	draw_label(g.level.title, 1342, 462, 41, HUD_INK, true, 542)
	draw_label("Vague %d / %d" % [g.wave, g.waves.size()], 1342, 507, 25, HUD_SKY, true)
	_symbol("vie", 1760, 487, 32)
	draw_label("%d / %d" % [g.life, g.level.start_life], 1845, 507, 25, HUD_INK)
	_hud_section("Bilan", 1342, 554, 542)
	draw_label("Créatures arrêtées", 1342, 589, 24, HUD_MUTED, true)
	draw_label(g.defeated, 1840, 589, 26, HUD_SKY)
	if won:
		var income := 0
		var city_gold := 0
		for wave in g.waves:
			income += wave.income
			city_gold += wave.city_income
		draw_label("Gains %d or · Ville %d or" % [income, city_gold], 1342, 629, 23, HUD_MUTED, true, 542)
		draw_label("Tours −%d or · Marge %+d or" % [g.tower_spending, income - g.tower_spending], 1342, 664, 23, HUD_MUTED, true, 542)
		draw_label("Or conservé %s · Record %d/3" % [format_money(g.gold), _session.best], 1342, 721, 25, HUD_GOLD, true, 542)
	else:
		var hint := g.last_leak.defeat_hint if g.last_leak and g.last_leak.defeat_hint else g.level.defeat_hint
		_hud_wrap(hint.replace("\n", " "), Vector2(1342, 610), 542, 23, HUD_MUTED, 3)
		draw_label("Or restauré %s or" % format_money(g.gold), 1342, 744, 24, HUD_GOLD, true, 542)
	if won:
		if _session.services_unlocked:
			_side_button("city", "Ma ville", false, false, "ville")
		if _session.next_level > 0:
			_side_button("restart", "Rejouer", false, false, "relancer")
			_side_button("continue", "Continuer", true, false, "lancer")
		else:
			_side_button("restart", "Rejouer", true)
		return
	if _session.services_unlocked:
		_side_button("city", "Ma ville", false, false, "ville")
	_side_button("restart", "Réessayer", true, false, "relancer")
