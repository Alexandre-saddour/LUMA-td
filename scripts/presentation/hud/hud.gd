@tool
class_name GameHud
extends HudCanvas
## Bandeau de jeu. Aucun calcul de prix, de score ou de dégâts ici.

@export_group("Aperçu éditeur")
@export_file("*.tres") var preview_level: String
@export_file("*.tres") var preview_skin: String

const Notices := preload("notices.gd")
const ModuleStatus := preload("../vfx/module_status.gd")
const INTRO_HUD_DURATION := 1.10

var layout := HudLayout.new()
var camera: TerrainCamera
var clouds: BattleClouds
var extended_sky: ExtendedSky
var in_full := false
var active_slider := ""
var notices: Notices
var _session: GameSession
var _level: LevelDefinition
var _revision := []
var _last_modal := ""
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
	if _level.waves.is_empty() or not _level.waves[0] or _level.waves[0].groups.is_empty():
		return false
	var group := _level.waves[0].groups[0]
	if not group or not group.species or not skin.creatures.get(group.species.id) or not skin.creatures[group.species.id].right:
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

func _sync_cards_transition() -> void:
	if not _session:
		return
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
	if clouds and not _shop_state:
		clouds.set_battle_mode(_battle_clouds_visible(), _intro_shift(0.07, 0.72, 244.0))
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
	if camera:
		camera.resize_display(layout.margin)
	city.resize_display()
	for canvas in [$Menus, city, shop, atlas, research_tree, achievements_panel, achievement_toast]:
		canvas.queue_redraw()
	_revision.clear()
	queue_redraw()

func refresh() -> void:
	in_full = get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	if notices.label and achievement_toast.active:
		queue_redraw()
	layout.services_unlocked = _session.services_unlocked
	var g := _session.game
	var t := _session.selected
	if t and t.fitted and g.state == "wave" and not _session.modal:
		# Le compte à rebours ne nécessite aucune reconstruction des menus.
		queue_redraw()
	var side_panel := _city_state == null and MenuNavigation.backdrop(_session.flow) in HudLayout.SIDE_MENUS
	if camera:
		camera.panel_mode(side_panel)
	if _session.modal == "pilots" and _last_modal != "pilots":
		layout.pilot_choice = SkinCollection.pilot_id(_session.collection.current("pilote"))
	_last_modal = _session.modal
	var signature := [
		g.state, g.gold, g.needs_gold, g.opening_missing, g.life, g.wave, g.defeated, g.mobs.size(),
		_wave_icon() if g.state == "wave" else null,
		_session.modal, layout.pilot_choice, g.current_wave.resolved if g.current_wave else 0, hover, _session.buy, _session.chosen, _session.confirm_sell,
		_session.speed, _session.sound_volume, _session.music_volume, active_slider, _session.run_in_background, _session.mute_in_background, _session.wallet.admin, _session.skip_story, _session.auto_victory,
		in_full, _session.best, _session.city.built.size(), _session.profile.prologue, _session.can_open_skin_shop, _session.shows_skin_shortcut,
		_session.city.modules_revealed, _session.city.assembly_unlocked, _session.city.research.learned.size(), _session.achievements.unlocked_count(), layout.can_scroll_left, layout.can_scroll_right, _intro_time >= 0.0, dialogue_visible,
		t, t.level if t else 0, t.specialization if t else "", t.priority if t else "", t.prioritize_strategic if t else false,
		t.kills if t else 0, t.boosted_until > 0 if t else false,
		_session.selected_broken, g.can_repair(_session.chosen) if _session.selected_broken else false,
		_ability_wait(t, g.time) if t else 0,
		notices.label, notices.alert, notices.opacity, achievement_toast.active,
	]
	if signature != _revision:
		_revision = signature
		var in_shop := _session.modal in ["skins", "purchase"]
		_sync_cards_transition()
		towers.hover = hover
		towers.queue_redraw()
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
			clouds.set_battle_mode(_battle_clouds_visible(), _intro_shift(0.07, 0.72, 244.0))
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
	return actions

func _wave_icon() -> Texture2D:
	var g := _session.game
	for enemy in g.mobs:
		if enemy.species.boss:
			var style := skin.creatures[enemy.species.id]
			return style.frame(enemy, g.time)
	if not g.mobs.is_empty():
		var mob := g.mobs[0]
		return skin.creatures[mob.species.id].frame(mob, g.time)
	return skin.creatures[g.current_wave.next_species.id].right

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
		_launch(1, _level.waves[0].groups[0].species)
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
			if _session.selected:
				_management(_session.selected)
			elif _session.selected_broken:
				_broken_management(_session.selected_broken)
			else:
				_tower_arrows()
			move_draw(margin + Vector2(0, _intro_shift(0.48, 0.62, 160.0) + dock_shift))
			if g.state == "wave":
				_wave_status(wave)
			else:
				_launch(n, wave.boss if wave.boss else wave.next_species)
		move_draw(Vector2(0, -margin.y))
		if notices.label:
			_toast()
	_draw_alpha = 1.0
	move_draw(Vector2.ZERO)

func _header(n: int, gold: int, life: int, state: String, sound: bool, speed: int) -> void:
	var top := -_intro_shift(0.01, 0.66, 180.0)
	var bottom := _intro_shift(0.07, 0.72, 244.0)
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
		var damage := _session.city.bonus_percent(selected.definition.id, "cap")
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
		if reach > 0 or speed > 0 or damage > 0:
			title = "Dégâts   +%d %%" % damage if damage else "Bonus de l’usine"
			var zone := "Explosion" if selected.definition.id == "artillerie" else "Portée"
			hint = ["%s   +%d %%" % [zone, reach], "Vitesse de tir   +%d %%" % speed]
		elif not selected.next_rank:
			hint = ["Niveau maximal", "atteint !"] if selected.max_level == selected.definition.ranks.size() else ["Monte la limite", "à l’usine."]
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
	var box := HudLayout.PILOT_PORTRAIT
	if hover == "pilots":
		draw_rounded(box, 28, Color("2b5687a3"))
	var center := box.position + Vector2(63, 60)
	draw_circle(center, 52, _alpha(Color("153d75")), true, -1, true)
	draw_arc(center, 52, 0, TAU, 96, _alpha(HUD_SKY if hover == "pilots" else HUD_MUTED), 3, true)
	_pilot_image(tex, center, 100.0 * minf(1, float(tex.get_width()) / tex.get_height()))
	draw_frame(Rect2(126, 1000, 38, 38), 19, NAVY, HUD_SKY)
	_symbol("changer", 133, 1007, 24)
	draw_text_at(hint[0], 176, 950, 20, HUD_SKY, 215)
	draw_text_at(title, 176, 989, 29, HUD_INK, 215)
	draw_text_at(hint[1], 176, 1021, 22, HUD_MUTED, 215)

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

func _module_activity(tower: TowerState) -> void:
	var pair := tower.modules
	var available := _session.city.module_slots(tower.definition.id)
	draw_label("Modules", 485, 887, 22, HUD_SKY)
	for i in pair.size():
		var id := pair[i]
		var x := 554 + i * 468
		if not id:
			draw_label("Libre" if i < available else "Verrouillé", x + 224, 887, 21, PALE)
			continue
		var value := ModuleStatus.fill(tower, id, _session.game)
		var ink := ModuleStatus.color(id)
		var status := ModuleStatus.label(tower, id, _session.game, value)
		var cell := Rect2(x, 867, 458, 40)
		if value > 0:
			draw_rounded(cell, 14, Color(ink, .17))
			draw_hud_line(Vector2(x + 25, 906), Vector2(x + 25 + value * 408, 906), ink, 3)
		draw_image(ResearchCanvas.ART[id], x + 25, 887, 34, 1.0 if value else .7)
		draw_label(Research.MODULES[id].name, x + 52, 887, 22, PAPER if value else PALE, true, 276)
		draw_label(status, x + 389, 887, 20, ink if value else PALE, false, 122)

func _management(tower: TowerState) -> void:
	var info := tower.definition
	var style := skin.towers[info.id]
	var cost := _session.wallet.price(tower.upgrade_cost)
	_hud_glass(Rect2(406, 924, 1092, 120), 24)
	draw_image(style.icon, 463, 984, 78)
	draw_label("%s  ·  %d/%d" % [info.display_name, tower.level + 1, tower.max_level], 510, 947, 27, HUD_SKY, true, 220)
	var damage := "Dégâts  %d" % tower.damage
	if tower.specialization == TowerRank.FIRE_RING:
		damage = "%d dégâts/s" % tower.fire_dps
	elif tower.next_rank:
		damage += " → %d" % tower.next_damage
	draw_label(damage, 510, 985, 24, PAPER, true, 220)
	var detail := info.tag
	if tower.rank.slow > 0:
		detail = "Ralentit de %d %%" % roundi(tower.rank.slow * 100)
	elif is_inf(tower.rank.radius):
		detail = "Portée infinie"
	elif tower.rank.blast > 0:
		detail = "Dégâts de zone"
	match tower.specialization:
		TowerRank.BLAZE: detail = "Sol en feu · 2 s"
		TowerRank.FIRE_RING: detail = "Feu continu"
		TowerRank.SKY_EYE: detail = "Portée infinie"
		TowerRank.HEADHUNTER: detail = "%d élim.  ·  +%d %%" % [tower.kills, tower.kills * TowerRank.KILL_PERCENT]
		TowerRank.TRANSFER: detail = "+%d %% aux alliés" % TowerRank.TRANSFER_PERCENT
		TowerRank.INVERSION: detail = "Soins en dégâts"
		TowerRank.SHORT_CIRCUIT: detail = "Étourdit · 1 s"
		TowerRank.CRUSHER: detail = "Soins −75 % · 4 s"
		TowerRank.IMPALE: detail = "Explose au 3ᵉ obus"
		TowerRank.ROADBLOCK: detail = "Arrêt · %s" % HudCanvas.seconds_label(TowerRank.BLOCK_DURATION)
		TowerRank.WALL_BOUNCE: detail = "Un rebond par tir"
		TowerRank.GUIDED_SHOT: detail = "Suit le chemin"
	if tower.specialization in TowerRank.AUTO_COOLDOWNS:
		var wait := _ability_wait(tower, _session.game.time)
		if tower.specialization == TowerRank.ICE_PRISON:
			detail = "−%d %% · %s" % [roundi(tower.rank.slow * 100), _freeze_label(wait)]
		else:
			detail = ("Auto dans %.1f s" % wait).replace(".", ",") if wait > 0 else "Auto · prête"
	elif tower.boosted_until > 0:
		detail = "Transfert  ·  +%d %%" % TowerRank.TRANSFER_PERCENT
	draw_label(detail, 510, 1018, 22, PALE, true, 220)
	if _session.city.research.modules:
		var module_bar := Rect2(406, 862, 1092, 50)
		draw_pill(module_bar, 18, "card")
		var slots := _session.city.module_slots(tower.definition.id)
		var labels := PackedStringArray()
		var equipped := false
		for i in tower.modules.size():
			var id := tower.modules[i]
			if id:
				equipped = true
				labels.append(Research.MODULES[id].name)
			elif i < slots:
				labels.append("Libre")
			else:
				labels.append("Verrouillé")
		var modules := "Modules    ·    "
		if slots == 0 and not equipped:
			modules += "Aucun emplacement"
			if _session.can_visit_city:
				modules += "     ·     Ma ville → Usine"
		else:
			modules += "    /    ".join(labels)
			if _session.can_visit_city:
				modules += "     ·     Ma ville → Atelier"
		var center := module_bar.get_center()
		if equipped and (_session.game.state == "wave" or tower.discount):
			_module_activity(tower)
		else:
			draw_label(modules, center.x, center.y, 22, CYAN, false, 962)
	_target_button(tower)
	var options := tower.specialization_choices
	var disabled := (not tower.next_rank and not options) or not _session.wallet.can_afford(cost)
	var x: float = HudLayout.MANAGE.upgrade.get_center().x
	_hud_card(HudLayout.MANAGE.upgrade, "upgrade", tower.specialization != "", not tower.specialization, disabled)
	if tower.specialization:
		var title: String = TowerRank.SPECIALIZATION_NAMES[tower.specialization]
		var ink := SpecializationFX.tint(tower.specialization)
		if tower.specialization in [TowerRank.BLIZZARD, TowerRank.ICE_PRISON, TowerRank.MAGNET, TowerRank.CRUSHER, TowerRank.CARPET]:
			var words := title.split(" ", false, 1)
			SpecializationFX.emblem(self, tower.specialization, Vector2(x, 951), 16)
			draw_label(words[0], x, 985, 23, ink, false, 198)
			draw_label(words[1], x, 1011, 23, ink, false, 198)
		else:
			SpecializationFX.emblem(self, tower.specialization, Vector2(x, 962), 20)
			draw_label(title, x, 1004, 25, ink, false, 198)
	elif options and not tower.next_rank:
		draw_label("Spécialiser", x, 958, 29, NAVY)
		draw_label("Déjà payé", x, 1002, 24, NAVY)
	elif tower.next_rank:
		draw_label("Spécialiser" if options else "Améliorer", x, 958, 29, PAPER if disabled else NAVY)
		draw_coin(Vector2(x - 31, 1001), 32)
		draw_label(cost, x + 7, 1002, 28, Color("#ffbcb4") if disabled else NAVY, true)
	elif tower.max_level < info.ranks.size():
		draw_label("Niv. %d à l’usine" % (tower.max_level + 1), x, 979, 26, PALE, false, 174)
	else:
		draw_label("Niveau max.", x, 979, 26, CYAN)
	var refund := _session.game.refund(tower.slot)
	x = HudLayout.MANAGE.sell.get_center().x
	if not _session.game.can_sell:
		_hud_card(HudLayout.MANAGE.sell, "", false, false, true)
		draw_glyph("lock", Vector2(x - 50, 958), 0.78)
		draw_label("Vendre" if refund else "Retirer", x + 18, 958, 26, PALE, false, 124)
		draw_label("Hors vague", x, 1002, 22, HUD_MUTED, false, 175)
	else:
		if _session.confirm_sell:
			draw_pill(HudLayout.MANAGE.sell, 24, "red", hover == "sell")
		else:
			_hud_card(HudLayout.MANAGE.sell, "sell")
		draw_label("Confirmer" if _session.confirm_sell else ("Vendre" if refund else "Retirer"), x, 958, 28, PAPER, false, 150)
		if refund:
			draw_coin(Vector2(x - 37, 1001), 31)
			draw_label("+%d" % refund, x - 14, 1002, 27, Color("#ffe9a7"), true, 89)
		else:
			draw_label("Tour offerte", x, 1002, 23, PALE)
	_hud_close(HudLayout.MANAGE.cancel, "cancel")

func _broken_management(info: TowerDefinition) -> void:
	var style := skin.towers[info.id]
	var normal_cost := info.ranks[0].cost
	var cost := _session.game.repair_cost(_session.chosen)
	var disabled := not _session.game.can_repair(_session.chosen)
	_hud_glass(Rect2(406, 924, 1092, 120), 24)
	var broken_tex := skin.broken_texture(info.id)
	if broken_tex:
		draw_image(broken_tex, 463, 976, 92)
	else:
		draw_image(style.icon, 463, 984, 78, 0.65)
	draw_label("%s  ·  Cassée" % info.display_name, 516, 947, 27, HUD_GOLD, true, 240)
	draw_label("Dégâts  %d" % _session.city.damage(info, 0), 516, 985, 24, PAPER, true, 240)
	var rank := info.ranks[0]
	var detail := info.tag
	if rank.slow > 0:
		detail = "Ralentit de %d %%" % roundi(rank.slow * 100)
	elif is_inf(rank.radius):
		detail = "Portée infinie"
	elif rank.blast > 0:
		detail = "Dégâts de zone"
	draw_label(detail, 516, 1018, 22, PALE, true, 240)
	draw_rect(Rect2(762, 944, 1, 80), _alpha(HUD_LINE))
	if not _session.city.owns_model(info.id):
		draw_label("Répare pour l’essayer !", 782, 956, 24, HUD_SKY, true, 344)
		draw_label("−25 %% sur le prix normal (%d or)" % normal_cost, 782, 990, 21, PAPER, true, 344)
		draw_label("Débloque-la ensuite à l’usine.", 782, 1019, 20, PALE, true, 344)
	else:
		draw_label("Remise de 25 %", 782, 964, 25, HUD_SKY, true, 344)
		draw_label("Prix normal %d or → %d or" % [normal_cost, cost], 782, 1002, 22, PALE, true, 344)
	var rect: Rect2 = HudLayout.MANAGE_BROKEN.repair
	var x := rect.get_center().x
	_hud_card(rect, "repair", false, true, disabled)
	draw_label("Réparer", x, 958, 29, PAPER if disabled else NAVY)
	if cost > 0:
		draw_coin(Vector2(x - 31, 1001), 32)
		draw_label(cost, x + 7, 1002, 28, Color("#ffbcb4") if disabled else NAVY, true)
	else:
		draw_label("Gratuit", x, 1002, 26, NAVY)
	_hud_close(HudLayout.MANAGE_BROKEN.cancel, "cancel")

func _target_button(tower: TowerState) -> void:
	var rect: Rect2 = HudLayout.MANAGE.targeting
	var c := rect.get_center()
	if not tower.can_target:
		draw_label("Ciblage", c.x, c.y - 20, 24, PALE)
		draw_label("Toute la zone", c.x, c.y + 20, 27, CYAN)
		return
	if not tower.can_configure_targeting:
		_hud_card(rect, "", false, false, true)
		draw_glyph("lock", c - Vector2(57, 21), 0.85)
		draw_label("Ciblage", c.x + 19, c.y - 21, 25, PALE)
		var mode := "Stratégiques" if tower.strategic_priority_fixed else HudLayout.PRIORITY_NAMES[TowerState.FIRST]
		draw_label(mode, c.x, c.y + 21, 28, CYAN if tower.strategic_priority_fixed else PALE)
		return
	_hud_card(rect, "targeting", true)
	if tower.prioritize_strategic:
		_priority_icon(tower.priority, c - Vector2(77, 21), 0.56)
		_strategic_icon(c - Vector2(32, 21), 0.56)
		draw_label("Ciblage", c.x + 34, c.y - 21, 22, CYAN)
	else:
		_priority_icon(tower.priority, c - Vector2(67, 21), 0.66)
		draw_label("Ciblage", c.x + 11, c.y - 21, 25, CYAN)
	_symbol("chevronDroit", rect.end.x - 42, c.y - 38, 34)
	draw_label(HudLayout.PRIORITY_NAMES[tower.priority], c.x, c.y + 21, 28, PAPER, false, rect.size.x - 16)

func _enemy_badge(texture: Texture2D) -> void:
	var width := 102.0 * minf(1, float(texture.get_width()) / texture.get_height())
	draw_image(texture, 1820, 984, width)

func _wave_status(wave: WaveRun) -> void:
	var box := HudLayout.START
	_hud_card(box, "pause", true)
	_symbol("pause", 1558, 942, 30)
	draw_text_at("En cours", 1600, 975, 31, HUD_SKY, 161)
	var remaining := wave.size - wave.resolved
	draw_text_at("%d créatures" % remaining, 1563, 1013, 23, HUD_MUTED, 201)
	draw_meter(Rect2(1564, 1028, 206, 7), float(wave.resolved) / wave.size, HUD_SKY)
	_enemy_badge(_wave_icon())

func _launch(n: int, enemy: Species) -> void:
	_hud_card(HudLayout.START, "start", false, true)
	_symbol("lancer", 1558, 942, 34)
	draw_text_at("Lancer", 1603, 975, 33, NAVY, 155)
	draw_text_at("Vague %d" % n, 1563, 1015, 23, NAVY, 118)
	var reward := _level.waves[n - 1].reward
	if _session:
		reward += _session.city.income_per_wave
	if reward > 0:
		draw_coin(Vector2(1706, 1007), 27)
		draw_text_at("+%d" % reward, 1725, 1015, 23, NAVY, 60)
	_enemy_badge(skin.creatures[enemy.id].right)

func _toast() -> void:
	var fade := notices.opacity
	var w := minf(1250.0, HUD_FONT.get_string_size(notices.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 62)
	var top := achievement_toast.notice_y() if achievement_toast else 100.0
	var rect := Rect2(960 - w * 0.5, top, w, 55)
	var edge := Color("ff929f") if notices.alert else Color("3185ad")
	draw_rounded(rect, 18, Color(NAVY, fade), 0, false)
	draw_rounded(rect.grow(1), 19, Color(edge, fade), 2, false)
	draw_text_at(notices.label, 960, top + 36.0, 25, Color(Color("ffbec2") if notices.alert else PAPER, fade), w - 42, HORIZONTAL_ALIGNMENT_CENTER)
