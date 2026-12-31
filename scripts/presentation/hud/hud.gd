@tool
class_name GameHud
extends HudCanvas
## Bandeau de jeu. Aucun calcul de prix, de score ou de dégâts ici.

@export_group("Aperçu éditeur")
@export_file("*.tres") var preview_level: String
@export_file("*.tres") var preview_skin: String

const Notices := preload("notices.gd")
const INTRO_HUD_DURATION := 1.10
const PILOT_ORBIT := preload("res://assets/hud/nacre/orbite.svg")
const LAUNCH_ORBIT := preload("res://assets/hud/nacre/lancement.svg")
const HEAVY_FONT: Font = preload("res://assets/hud/nacre/Nunito-Black.woff2")

var layout := HudLayout.new()
var camera: TerrainCamera
var clouds: BattleClouds
var extended_sky: ExtendedSky
var in_full := false
var active_slider := ""
var wave_button_pressed := false
var _orbit_motion: Tween
var _orbit_target := 1.0
var _orbit_scale := 1.0
var _orbit_angle := 0.0
## Le même bouton reste éclairé au clavier, même au repos.
var keyboard_selection := false
var notices: Notices
## Pendant une transformation du terrain, les avis conservent leur temps
## de lecture. Le joueur garde les commandes et les indicateurs de combat.
var differer_avis := false
var _session: GameSession
var _level: LevelDefinition
var _revision := []
var _cards_revision := []
@onready var _panel := preload("tower_panel.gd").new()
var _last_modal := ""
var _pause_error := ""
var _intro_time := -1.0
var _shop_state: NueesScenery.State
var _city_state: NueesScenery.CityTravelState
var dialogue_visible := false
@onready var towers: TowerList = $Tours/Cartes
@onready var atlas: MapAtlas = $Atlas
@onready var city: CityView = $Ville
@onready var shop: SkinShop = $Boutique
@onready var research_tree: ResearchTree = $Recherches
@onready var achievements_panel: AchievementsPanel = $Succes
@onready var achievement_toast: AchievementToast = $SuccesBandeau

func _ready() -> void:
	_panel.name = "Panneau"
	add_child(_panel)
	move_child(_panel, 0)
	if Engine.is_editor_hint() and not owner and preview_level and preview_skin:
		preview(load(preview_level), load(preview_skin))

func preview(definition: LevelDefinition, theme_data: GameSkin) -> void:
	_level = definition
	skin = theme_data
	towers.visible = _level != null and skin != null and _can_preview()
	if towers.visible:
		towers.setup(layout, _level, skin)
	queue_redraw()

func _can_preview() -> bool:
	if not skin.common_error().is_empty():
		return false
	if _level.waves.is_empty() or not _level.waves[0]:
		return false
	for definition in _level.towers:
		if not definition or definition.ranks.is_empty() or not definition.ranks[0]:
			return false
		if not skin.towers.get(definition.id) or not skin.towers[definition.id].icon:
			return false
	return true

func bind(session: GameSession, theme_data: GameSkin) -> void:
	if not notices or notices.game != session.game:
		notices = Notices.new(session)
		layout.set_next_level(session.next_level)
	var first_bind := _session == null
	_session = session
	_level = session.game.level
	skin = theme_data
	city.bind(session, theme_data)
	research_tree.sheet.city_view = city
	if first_bind:
		layout.pilot_tab = SkinCollection.PILOTS.keys().find(SkinCollection.pilot_id(session.collection.current("pilote")))
	shop.bind(session, skin, layout, city)
	achievements_panel.setup(session, layout, skin)
	achievement_toast.bind(session)
	towers.setup(layout, _level, skin, _session)
	_panel.bind(_session, skin)
	_cards_revision.clear()
	_place_cards()
	city.resize_display()
	_revision.clear()

func _place_cards() -> void:
	var move := _shop_state.hud_move if _shop_state else (_city_state.battle_hud_move if _city_state else 0.0)
	var dock_shift := _cards_shift() + 225.0 * move
	towers.get_parent().position = layout.tower_row_area().position + Vector2(0, dock_shift)

func set_dialogue_visible(shown: bool) -> void:
	if dialogue_visible == shown and city.dialogue_visible == shown:
		return
	dialogue_visible = shown
	city.dialogue_visible = shown
	_sync_cards_transition()
	queue_redraw()
	if city.visible:
		city.queue_redraw()

func _sync_panel() -> void:
	if not _session:
		return
	var show_panel := not dialogue_visible and (not _session.story_active or _intro_time >= 0.0) \
		and (not MenuNavigation.visiting_city(_session.flow) or _city_state != null) \
		and (_session.modal not in ["skins", "purchase"] or _shop_state != null) \
		and MenuNavigation.backdrop(_session.flow) not in HudLayout.SIDE_MENUS \
		and (not _city_state or _session.game.ongoing)
	var alpha := 1.0 - (_shop_state.hud_alpha if _shop_state else (_city_state.battle_hud_alpha if _city_state else 0.0))
	_panel.refresh(hover, towers.get_parent().position.y - HudLayout.TOWER_ROW.position.y, alpha if show_panel else 0.0)

func _sync_cards_transition() -> void:
	if not _session:
		return
	_sync_panel()
	var show_cards := _session.selected == null and _session.selected_broken == null and _session.game.ongoing and not dialogue_visible and (not _session.story_active or _intro_time >= 0.0)
	if _shop_state or _city_state:
		var a := 1.0 - (_shop_state.hud_alpha if _shop_state else _city_state.battle_hud_alpha)
		towers.visible = show_cards and (not MenuNavigation.visiting_city(_session.flow) or _city_state != null) and a > 0.004
		towers.modulate.a = a
	else:
		var backdrop := MenuNavigation.backdrop(_session.flow)
		var side_panel := backdrop in HudLayout.SIDE_MENUS
		var in_shop := _session.modal in ["skins", "purchase"]
		towers.visible = show_cards and not side_panel and not in_shop and backdrop != "achievements" and not MenuNavigation.visiting_city(_session.flow)
		towers.modulate.a = 1.0

func set_shop_transition(state: NueesScenery.State) -> void:
	_shop_state = state
	_place_cards()
	_sync_cards_transition()
	queue_redraw()

func set_city_transition(state: NueesScenery.CityTravelState) -> void:
	_city_state = state
	if _session.modal in ["won", "lost"]:
		$Menus.visible = state == null
		if camera:
			camera.panel_mode(state == null)
	_place_cards()
	_sync_cards_transition()
	queue_redraw()

func intro_arrival(time: float) -> void:
	if is_equal_approx(_intro_time, time):
		return
	_intro_time = time
	_place_cards()
	_sync_panel()
	if clouds and not _shop_state:
		clouds.set_battle_mode(_battle_clouds_visible(), _intro_shift(0.07, 0.72, HudLayout.DOCK_HEIGHT))
	queue_redraw()

func _battle_clouds_visible() -> bool:
	if not _session:
		return false
	if MenuNavigation.visiting_city(_session.flow):
		return false
	if MenuNavigation.backdrop(_session.flow) in ["atlas", "achievements"]:
		return false
	if _session.modal in ["skins", "purchase"]:
		return false
	return not _session.story_active or _intro_time >= 0.0

func covers_battle() -> bool:
	if dialogue_visible:
		return false
	match _session.modal:
		"city": return city.visible and city.carte.draw_sky
		"skins", "purchase": return _shop_state == null and _covers_view(shop)
		"atlas", "switch": return MenuNavigation.backdrop(_session.flow) == "atlas" and _covers_view(atlas)
		"achievements": return achievements_panel.visible
		_ when _session.modal in GameSession.CITY_MENUS: return research_tree.visible
	return false

func _covers_view(panel: HudCanvas) -> bool:
	# L’atlas et la boutique peignent screen_area() jusqu’aux bords du canevas centré.
	return panel.is_visible_in_tree() and modulate.a == 1.0 and panel.modulate.a == 1.0 \
		and panel.self_modulate.a == 1.0 \
		and panel.get_global_transform_with_canvas().is_equal_approx(Transform2D(0.0, panel.screen_margin()))

func _intro_shift(start: float, duration: float, distance: float) -> float:
	if _intro_time < 0.0:
		return 0.0
	var t := clampf((_intro_time - start) / duration, 0.0, 1.0)
	return distance * pow(1.0 - t, 3.0)

func _cards_shift() -> float:
	return _intro_shift(0.25, 0.68, 160.0)

func resize_display() -> void:
	layout.margin = HudLayout.margins(get_viewport_rect().size)
	var layer := get_parent() as CanvasLayer
	if layer:
		layer.offset = layout.margin
	get_viewport().canvas_transform = Transform2D(0.0, layout.margin)
	_place_cards()
	_sync_panel()
	if camera:
		camera.resize_display(layout.margin)
	city.resize_display()
	for canvas in [towers, $Menus, city, shop, atlas, research_tree, achievements_panel, achievement_toast]:
		canvas.queue_redraw()
	_revision.clear()
	queue_redraw()

func show_pause_error(message: String) -> void:
	_pause_error = message
	queue_redraw()

func refresh() -> void:
	if _session.modal != "pause":
		_pause_error = ""
	in_full = GameWindow.is_fullscreen(get_window())
	layout.services_unlocked = _session.services_unlocked
	var g := _session.game
	var t := _session.selected
	var side_panel := _city_state == null and MenuNavigation.backdrop(_session.flow) in HudLayout.SIDE_MENUS
	if camera:
		camera.panel_mode(side_panel)
	if _session.modal == "pilots" and _last_modal != "pilots":
		layout.pilot_choice = SkinCollection.pilot_id(_session.collection.current("pilote"))
	var menu_changed := _last_modal != _session.modal or _revision.is_empty()
	_last_modal = _session.modal
	var cards := [g.state, g.gold, g.needs_gold, g.opening_missing, _session.buy, hover, _session.wallet.admin,
		_session.city.built.size(), _session.city.research.learned.size(), _session.city.factory.size()]
	if cards != _cards_revision:
		_cards_revision = cards
		towers.refresh(hover)

	var signature := [
		cards, g.life, g.wave, g.defeated, g.mobs.size(),
		wave_button_pressed,
		_session.modal, layout.pilot_choice, g.current_wave.resolved if g.current_wave else 0, _session.chosen, _session.confirm_sell,
		_session.speed, _session.sound_volume, _session.music_volume, active_slider, _session.run_in_background, _session.mute_in_background, _session.skip_story, _session.auto_victory,
		in_full, _session.best, _session.profile.prologue, _session.can_open_skin_shop, _session.shows_skin_shortcut,
		_session.city.modules_revealed, _session.city.assembly_unlocked, _session.highlight_tech, _session.achievements.unlocked_count(), layout.can_scroll_left, layout.can_scroll_right, _intro_time >= 0.0, dialogue_visible,
		t, t.level if t else 0, t.specialization if t else "", t.priority if t else "", t.prioritize_strategic if t else false,
		t.kills if t else 0, t.boosted_until > 0 if t else false,
		_session.selected_broken, g.can_repair(_session.chosen) if _session.selected_broken else false,
		differer_avis, notices.label, notices.alert, notices.opacity, achievement_toast.active,
		achievement_toast.notice_y() if notices.label else 0.0,
	]
	if _session.modal == "settings":
		signature.append(_session.mode_affichage)
		signature.append(layout.game_fps_cap)
	if signature == _revision:
		if t:
			_sync_panel()
		return
	_revision = signature
	_sync_orbit()
	_sync_cards_transition()
	if menu_changed or not _session.modal.is_empty():
		var in_shop := _session.modal in ["skins", "purchase"]
		$Menus.refresh(_session, skin, layout, hover, in_full, active_slider)
		if _city_state and _session.modal in ["won", "lost"]:
			$Menus.visible = false
		if in_shop:
			shop.refresh(hover)
		elif not shop.transitioning_out:
			shop.hide()
		if _session.modal in GameSession.CITY_MENUS:
			research_tree.refresh(_session, skin, layout, hover)
		else:
			research_tree.visible = false
		atlas.visible = MenuNavigation.backdrop(_session.flow) == "atlas"
		if atlas.visible:
			atlas.hover = hover
			atlas.queue_redraw()
		achievements_panel.visible = MenuNavigation.backdrop(_session.flow) == "achievements"
		if achievements_panel.visible:
			achievements_panel.refresh(hover, achievement_toast.active)
		city.visible = MenuNavigation.visiting_city(_session.flow) or city.transitioning_out
		if city.visible:
			city.hover = hover if _session.modal == "city" else ""
			city.actualiser()
	if clouds and not _shop_state and not _city_state:
		clouds.set_battle_mode(_battle_clouds_visible(), _intro_shift(0.07, 0.72, HudLayout.DOCK_HEIGHT))
	queue_redraw()

func over_study(point: Vector2) -> bool:
	return _session.modal.is_empty() and not _session.city.research.active_study.is_empty() \
		and HudLayout.STUDY.grow(4).has_point(point + layout.margin)

func hit(point: Vector2) -> String:
	if _session.story_active or dialogue_visible:
		return ""
	if _session.modal in ["skins", "purchase"]:
		return shop.hit(point)
	if _session.modal == "achievements":
		return achievements_panel.hit(point)
	if _session.modal == "city":
		return city.hit(point)
	if _session.modal in GameSession.CITY_MENUS:
		return research_tree.hit(point)
	if over_study(point):
		return "lab" if _session.can_open_study else ""
	var action := layout.hit(point, _session.modal, _session.game.state == "ready", _session.selected != null, _session.selected_broken != null)
	if action in HudLayout.SPECIALIZATION_ACTIONS and _session.selected.specialization:
		return ""
	if action == "targeting" and not _session.selected.can_configure_targeting:
		return ""
	if action == "target_strategic" and _session.selected.strategic_priority_fixed:
		return ""
	if action == "sell" and not _session.game.can_sell:
		return ""
	if action == "city" and not _session.can_visit_city:
		return ""
	if action.begins_with("level") and not _session.can_visit_map_number(action.trim_prefix("level").to_int()):
		return ""
	return action

func combat_actions() -> Array:
	var actions := HudLayout.HEADER.keys()
	if _session.can_open_study:
		actions.push_front("lab")
	if not _session.can_visit_city:
		actions.erase("city")
	actions.append("pilots")
	if _session.selected:
		actions.append_array(HudLayout.MANAGE.keys())
		if not _session.selected.can_configure_targeting:
			actions.erase("targeting")
		if not _session.game.can_sell:
			actions.erase("sell")
	elif _session.selected_broken:
		actions.append_array(HudLayout.MANAGE_BROKEN.keys())
	else:
		for slot in layout.cards:
			actions.append("buy%d" % slot)
	if _session.game.state == "ready":
		actions.append("start")
	elif _session.game.state == "wave":
		actions.append("pause_wave")
	return actions

func _sync_orbit() -> void:
	var lit := hover in ["start", "pause_wave"]
	var target := (0.97 if wave_button_pressed else 1.05) if lit else 1.0
	if target == _orbit_target:
		return
	_orbit_target = target
	if _orbit_motion:
		_orbit_motion.kill()
	_orbit_motion = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_orbit_motion.tween_method(func(size: float) -> void:
		_orbit_scale = size
		queue_redraw()
	, _orbit_scale, target, 0.19)
	_orbit_motion.tween_method(func(angle: float) -> void:
		_orbit_angle = angle
		queue_redraw()
	, _orbit_angle, deg_to_rad(8) if lit else 0.0, 0.29)

func _draw() -> void:
	if not skin or not _level:
		return
	move_draw(Vector2.ZERO)
	if Engine.is_editor_hint():
		if not _can_preview():
			return
		_header(1, _level.start_gold, _level.start_life, "ready", true, 1)
		_guide()
		_tower_arrows()
		_wave_button(1, false)
		return
	if (MenuNavigation.visiting_city(_session.flow) and not _city_state) or (_session.story_active and _intro_time < 0.0):
		return
	if _session.modal in ["skins", "purchase"] and not _shop_state:
		return
	var margin := layout.margin
	if MenuNavigation.backdrop(_session.flow) in HudLayout.SIDE_MENUS or (_city_state and not _session.game.ongoing):
		var a := 1.0 - _city_state.battle_hud_alpha if _city_state else 1.0
		var m := _city_state.battle_hud_move if _city_state else 0.0
		if a > 0.004:
			_draw_alpha = a
			_hud_fades(false, -1.0, -134.0 * m, 225.0 * m)
			move_draw(-margin + Vector2(0, -90.0 * m))
			var game := _session.game
			_symbol("drapeau", 36, 37, 32)
			draw_label(_level.title, 80, 51, 30, HUD_INK, true, 660)
			draw_label("Vague %d / %d" % [clampi(game.wave + int(game.state == "ready"), 1, game.waves.size()), game.waves.size()], 80, 91, 24, HUD_MUTED, true)
			_draw_alpha = 1.0
			move_draw(Vector2.ZERO)
			if _pause_error:
				_toast(_pause_error, true, 1.0, HudLayout.SIDE_PANEL.position.x / 2)
		return
	var g := _session.game
	var n := clampi(g.wave + int(g.state == "ready"), 1, g.waves.size())
	var wave := g.waves[n - 1]
	var hud_a := 1.0 - (_shop_state.hud_alpha if _shop_state else (_city_state.battle_hud_alpha if _city_state else 0.0))
	var hud_m := _shop_state.hud_move if _shop_state else (_city_state.battle_hud_move if _city_state else 0.0)
	var dock_shift := 225.0 * hud_m
	_header(n, g.gold, g.life, g.state, _session.audio_enabled, _session.speed)
	_draw_alpha = hud_a
	if hud_a > 0.004:
		if not dialogue_visible:
			move_draw(Vector2(-margin.x, margin.y + _intro_shift(0.14, 0.64, 160.0) + dock_shift))
			_guide(wave)
			move_draw(Vector2(0, margin.y + _cards_shift() + dock_shift))
			if not _session.selected and not _session.selected_broken:
				_tower_arrows()
				if towers.visible and hover.begins_with("buy"):
					var index := hover.trim_prefix("buy").to_int()
					if layout.cards.has(index):
						_dock_hint(towers.hint(index), layout.cards[index].get_center().x, HudLayout.TOWER_ROW.position.y - 42)
			move_draw(margin + Vector2(0, _intro_shift(0.48, 0.62, 160.0) + dock_shift))
			_wave_button(n, g.state == "wave")
		move_draw(Vector2(0, -margin.y))
		if notices.label and not differer_avis:
			_toast(notices.label, notices.alert, notices.opacity)
	_draw_alpha = 1.0
	move_draw(Vector2.ZERO)

func _header(n: int, gold: int, life: int, state: String, sound: bool, speed: int) -> void:
	var top := -_intro_shift(0.01, 0.66, 180.0)
	var bottom := _intro_shift(0.07, 0.72, HudLayout.DOCK_HEIGHT)
	var hud_a := 1.0 - (_shop_state.hud_alpha if _shop_state else (_city_state.battle_hud_alpha if _city_state else 0.0))
	var hud_m := _shop_state.hud_move if _shop_state else (_city_state.battle_hud_move if _city_state else 0.0)
	var wallet_a := 1.0 - (_shop_state.hud_wallet_alpha if _shop_state else (_city_state.battle_hud_alpha if _city_state else 0.0))
	var wallet_y := -90.0 * hud_m if _city_state else 0.0
	_draw_alpha = hud_a
	_hud_fades(true, -1.0, top - 134.0 * hud_m, bottom + 225.0 * hud_m)
	var margin := layout.margin
	if wallet_a > 0.004:
		_draw_alpha = wallet_a
		move_draw(-margin + Vector2(0, top + wallet_y))
		_hud_balance(gold, false)
	if hud_a > 0.004:
		_draw_alpha = hud_a
		move_draw(-margin + Vector2(0, top - 90.0 * hud_m))
		draw_rect(Rect2(284, 43, 1, 36), _alpha(HUD_LINE))
		_symbol("vie", 309, 40, 42)
		draw_text_at(life, 365, 72, 36, Color("ffacaf") if life <= 3 else HUD_INK, 95)
		if _session and _session.city.research.active_study:
			_study_progress(_session.city.research)
		move_draw(Vector2(0, -margin.y + top - 134.0 * hud_m))
		var count := _level.waves.size()
		draw_label("NIV. %d" % _level.number, 808, 54, 20, HUD_SKY)
		draw_label("Victoire !" if state == "won" else "Vague %d / %d" % [n, count], 978, 54, 31, HUD_INK, false, 252)
		_symbol("drapeau", 1111, 37, 31)
		var first := clampi(n - 7, 0, maxi(0, count - 15))
		var visible_count := mini(count, 15)
		for i in visible_count:
			var step := 381.0 / visible_count
			var number := first + i + 1
			var color := HUD_GOLD if number == n and state != "won" else HUD_SKY
			draw_rounded(Rect2(770 + step * i, 80, step - 7, 6), 3, color if number <= n else Color("496291"))
		move_draw(Vector2(margin.x, -margin.y + top - 105.0 * hud_m))
		var city_enabled := (not _session or _session.services_unlocked) and state != "wave"
		_hud_nav(HudLayout.HEADER.city, "city", "ville", "Ma ville", city_enabled)
		draw_rect(Rect2(1660, 43, 1, 36), _alpha(HUD_LINE))
		_hud_nav(HudLayout.HEADER.sound, "sound", "son" if sound else "muet", "")
		if hover == "speed":
			draw_rounded(HudLayout.HEADER.speed, 33, Color("2b5687a3"))
		draw_label("×%d" % speed, HudLayout.HEADER.speed.get_center().x, 57, 27, HUD_INK)
		_hud_card(HudLayout.HEADER.pause, "pause", false, false, false, 33)
		_hud_nav(HudLayout.HEADER.pause, "pause", "pause", "")
	_draw_alpha = 1.0
	move_draw(Vector2.ZERO)

func _study_progress(research: Research) -> void:
	var info: Dictionary = Research.GEN[research.active_study]
	var count: int = research.kills[info.mob_id]
	var ready := research.can_validate(research.active_study)
	if hover == "lab" and _session.can_open_study:
		draw_rounded(HudLayout.STUDY, HudLayout.NAV_RADIUS, Color("2b5687a3"))
	draw_image(skin.creatures[info.mob_id].right, 500, 60, 54)
	draw_label("À valider au labo" if ready else "Étude · " + info.mob, 539, 44, 20, HUD_MINT if ready else HUD_SKY, true, 181)
	draw_meter(Rect2(539, 71, 96, 8), float(count) / info.kills, HUD_MINT)
	draw_label("%d / %d" % [count, info.kills], 683, 74, 22, HUD_INK, false, 80)

func _guide(wave: WaveRun = null) -> void:
	var title := _level.title
	var hint := ["Choisis une tour,", "puis un socle +."]
	if _session and _session.buy:
		hint = ["Place " + _level.tower(_session.buy).display_name, "sur un socle libre."]
	elif _session and _session.game.needs_gold:
		var fallback := _session.game.fallback_tower
		if fallback.is_empty():
			var remaining := _session.game.opening_missing
			title = "Prêt sans intérêt"
			hint = ["À court d’or ?", "Pour une seule tour" if remaining == 1 else "Jusqu’à %d tours" % remaining]
		else:
			var choice := "Choisis %s" % _level.tower(fallback).display_name
			if _session.chosen >= 0 and fallback == "luciole":
				title = "Portée de Luciole"
			hint = [choice + ",", "puis un socle +."] if _session.chosen < 0 else [choice, "pour la placer."]
	elif _session and _session.selected:
		var selected := _session.selected
		var reach := _session.city.bonus_percent(selected.definition.id, "range")
		var speed := _session.city.bonus_percent(selected.definition.id, "speed")
		title = "Tour sélectionnée"
		if selected.definition.id == "iem":
			hint = ["Désactive les", "boucliers proches."]
		elif selected.definition.id == "inhibitrice":
			hint = ["Bloque les soins et", "les pouvoirs biologiques."]
		elif selected.definition.id == "artillerie":
			hint = ["Portée infinie", "Cible aléatoire"]
		elif not selected.can_target:
			hint = ["Ralentit tous les", "ennemis à portée."]
		elif not selected.can_configure_targeting:
			hint = ["Étudie le ciblage", "au Centre."]
		else:
			hint = ["Choisis sa cible", "ou améliore-la."]
		if selected.specialization_locked:
			title = "Spécialisations"
			hint = ["Niveau 3 atteint", "À débloquer à l’usine"]
		elif selected.can_specialize:
			title = "Spécialiser"
			hint = ["Niveau 3 atteint", "Deux effets au choix"]
		elif reach > 0 or speed > 0:
			title = "Bonus de l’usine"
			var zone := "Explosion" if selected.definition.id == "artillerie" else "Portée"
			hint = ["%s   +%d %%" % [zone, reach], "Vitesse de tir   +%d %%" % speed]
		elif selected.specialization:
			title = TowerRank.SPECIALIZATION_NAMES[selected.specialization]
			hint = ["Niveau 3 atteint", "Spécialisation active"]
		elif not selected.next_rank:
			hint = [selected.definition.display_name, "Niveau maximal atteint"]
	elif _session and _session.selected_broken:
		var broken := _session.selected_broken
		title = broken.display_name
		hint = ["Tour cassée", "Répare-la à −25 %."]
	elif _session and _session.chosen >= 0:
		title = "Portée de Luciole" if _level.tower("luciole") else "Socle choisi"
		hint = ["Choisis une tour", "ci-contre."]
	elif wave and wave.definition.regen_percent:
		title = wave.definition.title
		hint = ["Soins +%d %% / s" % wave.definition.regen_percent, "Anti-soin ou tir groupé."]
	elif wave and wave.definition.armor and wave.definition.haste_percent:
		title = wave.definition.title
		hint = ["Freine le groupe", "pour réduire l’armure."]
	elif wave and wave.definition.armor:
		title = wave.definition.title
		hint = ["−%d par impact" % wave.definition.armor, "Tirs lourds conseillés."]
	elif wave and wave.definition.haste_percent:
		title = wave.definition.title
		hint = ["Vitesse +%d %%" % wave.definition.haste_percent, "Ralentis le groupe."]
	elif wave and wave.boss:
		title = wave.definition.title
		hint = ["%d cœurs en jeu." % wave.boss.hurt, wave.boss.role if wave.boss.role else "Arrête le boss !"]
	elif _level.discovery and _session and _session.game.wave == 0:
		var next := _level.discovery
		title = next.display_name
		hint = ["Boss • vague %d" % _level.waves.size() if next.boss else "Nouvelle espèce", next.role]
	elif _session and _session.game.state == "ready" and _session.game.wave > 0:
		title = "Vague %d réussie" % _session.game.wave
		var previous := _session.game.current_wave
		hint = ["%+d or" % previous.income, "Bonus inclus" if previous.kills else "Aucune élimination"]
		if previous.city_income > 0:
			hint[1] = "dont %d de la ville" % previous.city_income
	elif _session and _session.game.state == "wave":
		title = wave.definition.title
		hint = ["En chemin", "%d sur %d" % [wave.size - wave.resolved, wave.size]]
	var pilot := _session.collection.current("pilote") if _session else "pilote"
	var tex := skin.pilot_texture(pilot)
	var center := HudLayout.PILOT_PORTRAIT.position + Vector2(60, 61)
	var lit := hover == "pilots"
	draw_circle(center + Vector2(0, 4), 49, _alpha(Color("473986")), true, -1, true)
	draw_circle(center, 48, _alpha(Color("153d75")), true, -1, true)
	_pilot_image(tex, center, 92.0 * minf(1, float(tex.get_width()) / tex.get_height()))
	draw_image(PILOT_ORBIT, center.x, center.y + 2, 141)
	draw_frame(Rect2(110, 1019, 33, 33), 17, Color("2257c7") if lit else Color("1c338f"), Color("68f5f4"))
	_symbol("changer", 116, 1025, 21)
	var small := get_screen_transform().get_scale().x < 0.8
	draw_label(hint[0], 158, 968, 22 if small else 20, Color("80ffea"), true, 211, DOCK_FONT)
	draw_label(title, 158, 1000, 26, HUD_INK, true, 211, DOCK_FONT)
	draw_label(hint[1], 158, 1032, 21 if small else 20, Color("d8e6ff"), true, 211)
	if lit:
		_dock_hint("Changer de pilote", 132, 912)

func _dock_hint(text: String, x: float, y: float) -> void:
	var width := minf(510, HEAVY_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 36)
	var box := Rect2(x - width * 0.5, y - 22, width, 44)
	var fill := Color("fff9eb")
	draw_rounded(Rect2(box.position + Vector2(0, 4), box.size), 22, Color("fab5d1"))
	draw_rounded(box, 22, fill)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 10, y + 21), Vector2(x, y + 31), Vector2(x + 10, y + 21)]), _alpha(fill))
	draw_label(text, x, y, 21, Color("172263"), false, width - 36, HEAVY_FONT)

func _tower_arrows() -> void:
	if not layout.scrollable:
		return
	for id in HudLayout.TOWER_ARROWS:
		var rect: Rect2 = HudLayout.TOWER_ARROWS[id]
		var enabled := layout.can_scroll_left if id == "tower_prev" else layout.can_scroll_right
		var direction := -1 if id == "tower_prev" else 1
		if enabled and hover == id:
			draw_rounded(rect, 30, HUD_CARD)
		draw_rounded(rect, 30, Color(HUD_MUTED, 0.45 if enabled else 0.18), 1)
		var tip := rect.get_center() + Vector2(direction * 7, 0)
		var ink := HUD_SKY if enabled else Color(HUD_MUTED, 0.36)
		for dy in [-11, 11]:
			draw_hud_line(tip, tip + Vector2(-direction * 11, dy), ink, 4)

func _wave_button(n: int, running: bool) -> void:
	var box := HudLayout.START
	var center := Vector2(box.end.x - 72, box.get_center().y)
	# L’orbite reste dans la zone tactile d’origine, même au survol.
	var scale_factor := Vector2.ONE * _orbit_scale * 0.78
	# Seul l’anneau tourne. Les symboles de lecture et de pause restent droits.
	local_draw_transform(center, _orbit_angle, scale_factor)
	draw_image(LAUNCH_ORBIT, 0, 0, 144)
	local_draw_transform(center, 0.0, scale_factor)
	if running:
		draw_texture_rect(SYMBOLS.pause, Rect2(-23, -23, 46, 46), false, _alpha(Color("061b45")))
	else:
		_symbol("lancer", -24, -23, 46)
	local_draw_transform(Vector2.ZERO)
	# Les centres des deux lignes encadrent celui de la planète à 15 px de part et d’autre.
	var right := center.x - 66
	var title_y := center.y - 15
	var caption_y := center.y + 15
	draw_text_at("Pause" if running else "Lancer", right, title_y + 10, 27, Color.WHITE, 0, HORIZONTAL_ALIGNMENT_RIGHT, HEAVY_FONT)
	var caption := "Vague %d" % n
	var px := 21 if get_screen_transform().get_scale().x < 0.8 else 19
	if not running:
		var definition := _level.waves[n - 1]
		var reward := definition.reward
		if _session:
			reward += _session.city.income_per_wave * definition.city_payments
		if reward > 0:
			var label := "+%d" % reward
			# Réserver la pièce et ses deux espacements, même pour les gains à quatre chiffres.
			var span := DOCK_FONT.get_string_size(caption + label, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			px = mini(px, floori(px * (right - box.position.x - 36) / span))
			var width := DOCK_FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			draw_text_at(label, right, caption_y + px * 0.34, px, Color("ffeb9e"), 0, HORIZONTAL_ALIGNMENT_RIGHT, DOCK_FONT)
			draw_image(DOCK_COIN, right - width - 14, caption_y, 19)
			right -= width + 36
	draw_text_at(caption, right, caption_y + px * 0.34, px, Color("e3efff"), 0, HORIZONTAL_ALIGNMENT_RIGHT, DOCK_FONT)

func _toast(message: String, alert: bool, fade: float, center := 960.0) -> void:
	var w := minf(1250.0, HUD_FONT.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 62)
	var top := achievement_toast.notice_y() if achievement_toast else 100.0
	var rect := Rect2(center - w * 0.5, top, w, 55)
	var edge := Color("ff929f") if alert else Color("3185ad")
	draw_rounded(rect, 18, Color(NAVY, fade), 0, false)
	draw_rounded(rect.grow(1), 19, Color(edge, fade), 2, false)
	draw_text_at(message, center, top + 36.0, 25, Color(Color("ffbec2") if alert else PAPER, fade), w - 42, HORIZONTAL_ALIGNMENT_CENTER)
