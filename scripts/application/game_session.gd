class_name GameSession
extends RefCounted
## Commandes de jeu indépendantes du périphérique, de l’affichage et du stockage.

signal menu_changed(name: String)
signal level_requested(number: int)
signal started
signal preferences_changed
signal audio_changed
signal skins_changed
signal feedback(cue: String)

## Résultats des commandes. Chaque interface décide comment les présenter.
enum Refusal {
	MARKET_CLOSED, RESEARCH_REQUIRED, MODEL_REQUIRED, NO_FREE_SLOT,
	SLOT_OCCUPIED, SPECIALIZATION_LOCKED, MAX_RANK, MISSING_GOLD, SELL_LOCKED,
}
signal refused(reason: Refusal, model: TowerDefinition, missing: int)
signal notice_cleared
signal empty_slot_selected
signal model_selected(model: TowerDefinition, loan: int)
signal tower_placed(model: TowerDefinition, loan: int)
signal tower_repaired(tower: TowerState)
signal tower_improved(tower: TowerState)
signal tower_sold(refund: int)
signal targeting_saved(model: TowerDefinition)
signal purchases_unlocked

const STEP := 1.0 / 60.0
const MAX_SPEED := 5
const DEFAULT_VOLUME := 1.0
const VOLUME_STEP := 0.05
const DISPLAY_MODES := ["auto", "fluidite", "eco"]
const STORY_MENUS := CampaignProgress.SEQUENCES
const CITY_MENUS := CityActions.CITY_MENUS

var flow: SessionFlow
var progress := CampaignProgress.new()
var _city_actions: CityActions
var game: Simulation
var chosen := -1
var buy := ""
var confirm_sell := false
var modal: String:
	get:
		return flow.current
var speed := 1
var sound_volume := DEFAULT_VOLUME:
	set(value):
		sound_volume = _quantize_volume(value)
		if sound_volume > 0.0:
			_saved_sound_volume = sound_volume
var music_volume := 0.0:
	set(value):
		music_volume = _quantize_volume(value)
		if music_volume > 0.0:
			_saved_music_volume = music_volume
var _saved_sound_volume := DEFAULT_VOLUME
var _saved_music_volume := DEFAULT_VOLUME
var _muted_channels := {}
var sound: bool:
	get:
		return sound_volume > 0.0
	set(value):
		if value:
			if sound_volume <= 0.0:
				sound_volume = _saved_sound_volume if _saved_sound_volume > 0.0 else DEFAULT_VOLUME
		else:
			sound_volume = 0.0
var music: bool:
	get:
		return music_volume > 0.0
	set(value):
		if value:
			if music_volume <= 0.0:
				music_volume = _saved_music_volume if _saved_music_volume > 0.0 else DEFAULT_VOLUME
		else:
			music_volume = 0.0
var audio_enabled: bool:
	get:
		return sound or music
var run_in_background := false
var mute_in_background := false
var fullscreen := false
var mode_affichage := "auto"
var skip_story := false
var auto_victory := false:
	set(value):
		auto_victory = value
		if game:
			game.auto_victory = value
var campaign: CampaignData
var profile: PlayerProfile
var _level_id := ""
var best: int:
	get:
		return profile.records.get(_level_id, 0)

var wallet: GoldWallet:
	get:
		return profile.wallet
var city: CityState:
	get:
		return profile.city
var collection: SkinCollection:
	get:
		return profile.collection
var achievements: Achievements:
	get:
		return profile.achievements
var next_level: int:
	get:
		return progress.next_level
var pending_level: int:
	get:
		return progress.pending_level
var pending_skin := ""
var highlight_tech := ""
var dialogue_queue: Array[String] = []

var dialogue: String:
	get:
		return dialogue_queue[0] if not dialogue_queue.is_empty() else ""

var dialogue_active: bool:
	get:
		return not dialogue_queue.is_empty()

var _checkpoint: LevelCheckpoint
var _sell_timeout := 0.0
var _reserve := 0.0

var selected: TowerState:
	get:
		return game.towers[chosen] if chosen >= 0 else null

var selected_broken: TowerDefinition:
	get:
		return game.broken_tower(chosen) if game and chosen >= 0 else null

var can_visit_city: bool:
	get:
		return services_unlocked and game != null and game.state in ["ready", "won", "lost"]

var services_unlocked: bool:
	get:
		return profile.prologue == "complete"

var can_continue: bool:
	get:
		return (modal == "won" or (modal == "city" and flow.parent() == "won")) \
			and game != null and game.state == "won" and services_unlocked and next_level > 0

var can_open_skin_shop: bool:
	get:
		return services_unlocked and CityState.SKIN_SHOP in city.built

var shows_skin_shortcut: bool:
	get:
		return services_unlocked and (can_open_skin_shop or city.skin_shop_promoted)

var story_active: bool:
	get:
		return modal in STORY_MENUS

var can_open_study: bool:
	get:
		return modal.is_empty() and can_visit_city and CITY_MENUS.lab in city.built \
			and city.research.can_validate(city.research.active_study)

func _init(data: CampaignData, clock: Callable, navigation: SessionFlow = null) -> void:
	flow = navigation if navigation else SessionFlow.new()
	flow.changed.connect(_on_activity_changed)
	campaign = data
	profile = PlayerProfile.new(data, clock)

## Une relecture conserve les références de la simulation et des observateurs.
func prepare_profile(level_id: String) -> void:
	_level_id = level_id
	if not wallet:
		profile.wallet = GoldWallet.new(0)

## À appeler sur la session de destination avant le démarrage du niveau.
func inherit_from(previous: GameSession, new_game := false) -> void:
	_saved_sound_volume = previous._saved_sound_volume
	_saved_music_volume = previous._saved_music_volume
	sound_volume = previous.sound_volume
	music_volume = previous.music_volume
	_muted_channels = previous._muted_channels.duplicate()
	run_in_background = previous.run_in_background
	mute_in_background = previous.mute_in_background
	fullscreen = previous.fullscreen
	mode_affichage = previous.mode_affichage
	skip_story = previous.skip_story
	auto_victory = previous.auto_victory
	if new_game:
		achievements.account_stats = previous.achievements.account_stats
		profile.wallet = GoldWallet.new(0)
		wallet.admin = previous.wallet.admin
		profile.prologue = "intro"
		highlight_tech = ""
	else:
		profile = previous.profile
		highlight_tech = previous.highlight_tech

func configure_destinations(current: int, numbers: Array[int]) -> void:
	progress.configure_destinations(current, numbers)

func can_enter(level: LevelDefinition) -> bool:
	return (can_continue and level.number == next_level) or can_visit_map(level.id)

func continue_campaign() -> void:
	if can_continue:
		level_requested.emit(next_level)

func request_level(number: int, id := "") -> void:
	if story_active or modal == "switch" or number == game.level.number:
		return
	if not can_visit_map(id if id else campaign.level_ids.get(number, "")):
		return
	if game.ongoing:
		progress.pending_level = number
		menu("switch")
		feedback.emit("ui")
	else:
		level_requested.emit(number)

func confirm_level() -> void:
	if modal == "switch" and pending_level > 0:
		level_requested.emit(pending_level)

func can_visit_map(id: String) -> bool:
	return not id.is_empty() and (profile.all_maps_unlocked or (game != null and id == game.level.id)
		or (services_unlocked and id in profile.visited_maps))

func can_visit_map_number(number: int) -> bool:
	return (game != null and number == game.level.number) or can_visit_map(campaign.level_ids.get(number, ""))

func start(level: LevelDefinition, board: BoardLayout, restored: Simulation = null,
		checkpoint: LevelCheckpoint = null, restored_speed := 1) -> void:
	game = restored if restored else Simulation.new(level, board, campaign, wallet, city)
	_level_id = level.id
	progress.start(profile, game)
	_city_actions = CityActions.new(game, profile, flow)
	_city_actions.changed.connect(_on_city_change)
	_city_actions.purchased.connect(notice_cleared.emit)
	_city_actions.refused.connect(_city_refused)
	game.auto_victory = auto_victory
	profile.wallet = game.wallet
	collection.unlock_city_rewards(city.happiness.total)
	_checkpoint = checkpoint if checkpoint else LevelCheckpoint.new(wallet, city, collection)
	if not restored:
		profile.apply_defaults(game.towers)
		achievements.begin_run(game)
	game.events.built.connect(_on_built)
	game.events.upgraded.connect(_on_upgraded)
	game.events.sold.connect(_on_sold)
	game.events.launched.connect(achievements.on_wave_launched.unbind(1))
	game.events.spawned.connect(_on_spawn)
	game.events.killed.connect(_on_elimination)
	game.events.leaked.connect(achievements.on_mob_leaked.unbind(1))
	game.events.imprisoned.connect(achievements.on_imprisoned.unbind(2))
	game.events.detonation.connect(achievements.on_detonation.unbind(2))
	game.events.inverted.connect(achievements.on_inverted)
	game.events.scored.connect(achievements.on_sniper_scored)
	game.events.cleared.connect(_on_clear)
	game.events.finished.connect(_on_finish)
	speed = restored_speed
	pending_skin = ""
	if skip_story or (not highlight_tech.is_empty() and city.research.owns(highlight_tech)):
		highlight_tech = ""
	_reserve = 0.0
	cancel()
	dialogue_queue.clear()
	flow.reset()
	if not _enter_prologue():
		match game.state:
			"wave": flow.replace("pause")
			"won": flow.replace("won")
			_: flow.replace("")
		if game.state == "ready" and game.wave == 0:
			queue_dialogue(StoryCatalog.map_intro_for(level.id))
	started.emit()

## Point d’entrée des séquences du prologue, y compris à la reprise d’une sauvegarde.
func _enter_prologue() -> bool:
	var sequence := progress.sequence(profile, skip_story)
	if sequence.is_empty():
		return false
	flow.replace(sequence)
	return true

func advance(dt: float) -> void:
	if modal != "":
		return
	if dialogue_active and StoryCatalog.context_for(dialogue) == "map_event":
		return
	if confirm_sell:
		_sell_timeout -= dt
		if _sell_timeout <= 0:
			confirm_sell = false
	_reserve += dt * (speed if game.state == "wave" else 1)
	while _reserve >= STEP and modal == "":
		_reserve -= STEP
		game.step(STEP)

func menu(name: String) -> void:
	if story_active:
		return
	if name == "skins" and modal != "city":
		return
	if name in ["skins", "purchase"] and not can_open_skin_shop:
		if services_unlocked:
			_refuse(Refusal.MARKET_CLOSED)
		return
	flow.enter(self, name)

func _on_activity_changed() -> void:
	if modal != "switch":
		progress.pending_level = 0
	cancel_sale()
	if modal == "city":
		if _citadel_defeated() and StoryCatalog.FINAL_VICTORY not in dialogue_queue:
			_queue_city_epilogue()
		else:
			_queue_city_module_dialogues()
	menu_changed.emit(modal)

func back() -> void:
	if story_active:
		return
	if modal == "city" and can_continue:
		continue_campaign()
		return
	if modal == "purchase":
		pending_skin = ""
	flow.back()

func build_in_city(id: String) -> bool:
	if not can_visit_city:
		return false
	var completed_before := _completed_island_count()
	if not _city_actions.build_in_city(id):
		return false
	var seen_before := profile.seen_stories.size()
	_queue_city_build_dialogues(CityState.STRATEGIC.get(id, id), completed_before)
	if profile.seen_stories.size() != seen_before:
		preferences_changed.emit()
	return true

func queue_dialogue(id: String) -> bool:
	if id.is_empty() or not StoryCatalog.has_scene(id) or profile.has_seen_story(id) or id in dialogue_queue:
		return false
	if skip_story:
		profile.mark_story_seen(id)
		return false
	dialogue_queue.append(id)
	return true

func clear_tech_highlight(id := "") -> void:
	if id.is_empty() or highlight_tech == id:
		highlight_tech = ""

func finish_dialogue(id := "") -> void:
	if dialogue_queue.is_empty():
		return
	var index := 0 if id.is_empty() else dialogue_queue.find(id)
	if index < 0:
		return
	var finished: String = dialogue_queue[index]
	dialogue_queue.remove_at(index)
	profile.mark_story_seen(finished)
	if finished == StoryCatalog.FINAL_VICTORY:
		flow.enter_over(self, "won" if game and game.state == "won" else "", "city")
		_queue_city_epilogue()
	elif finished == StoryCatalog.ASSEMBLY_UNLOCKED:
		if not skip_story and not city.research.owns(Research.WORKSHOP_UNLOCK):
			highlight_tech = Research.WORKSHOP_UNLOCK
			if modal == "city" and CityState.STRATEGIC.technologie in city.built:
				flow.enter(self, "tech")
	preferences_changed.emit()

func skip_dialogue(id := "") -> void:
	finish_dialogue(id)

func clear_dialogues(mark_seen := true) -> void:
	var finished_final := StoryCatalog.FINAL_VICTORY in dialogue_queue
	if mark_seen:
		for id in dialogue_queue:
			profile.mark_story_seen(id)
	dialogue_queue.clear()
	if mark_seen and finished_final:
		_queue_city_epilogue()

func _completed_island_count() -> int:
	var count := 0
	for info in city.happiness.get("islands", {}).values():
		if info.count == info.capacity:
			count += 1
	return count

func _all_city_sites_built() -> bool:
	return not city.sites.is_empty() and city.built.size() == city.sites.size()

func _citadel_defeated() -> bool:
	return StoryCatalog.FINAL_LEVEL in profile.records or profile.has_seen_story(StoryCatalog.FINAL_VICTORY)

func _queue_city_epilogue() -> void:
	queue_dialogue(StoryCatalog.CITY_RETURN_AFTER_FINAL)
	if _all_city_sites_built():
		queue_dialogue(StoryCatalog.ALL_BUILDINGS_RESTORED)
	queue_dialogue(StoryCatalog.CAMPAIGN_EPILOGUE)

func _queue_city_module_dialogues() -> void:
	if not services_unlocked or _citadel_defeated():
		return
	if city.modules_revealed or city.research.owns(Research.WORKSHOP_UNLOCK):
		if CityState.STRATEGIC.atelier not in city.built and CityState.STRATEGIC.genetique not in city.built:
			queue_dialogue(StoryCatalog.MODULES_BUILDINGS_UNLOCKED)
	elif city.assembly_unlocked:
		queue_dialogue(StoryCatalog.ASSEMBLY_UNLOCKED)

func _queue_city_build_dialogues(site_id: String, completed_before: int) -> void:
	var site: Dictionary = city.sites.get(site_id, {})
	var specific := StoryCatalog.building_scene_for(site_id)
	if not specific.is_empty():
		if specific != StoryCatalog.SHUTTLE_STATION or CityState.LIGHTHOUSE in city.built:
			queue_dialogue(specific)
	if site_id == CityState.LIGHTHOUSE and "port-4" in city.built:
		queue_dialogue(StoryCatalog.SHUTTLE_STATION)
	if site.get("role", "") == "Population":
		queue_dialogue(StoryCatalog.FIRST_HOUSE)
	if _completed_island_count() > completed_before:
		queue_dialogue(StoryCatalog.FIRST_ISLAND)
	if _citadel_defeated() and _all_city_sites_built():
		queue_dialogue(StoryCatalog.ALL_BUILDINGS_RESTORED)

func take_chemistry_reveal() -> bool:
	if modal != "tech" or not city.chemistry_pending:
		return false
	city.chemistry_pending = false
	preferences_changed.emit()
	return true

func finish_intro() -> void:
	if modal != "intro" or profile.prologue != "intro":
		return
	profile.prologue = "defend"
	profile.mark_story_seen(StoryCatalog.PROLOGUE_INTRO)
	flow.replace("")
	preferences_changed.emit()

func rebuild_lighthouse() -> bool:
	if modal != "rebuild" or profile.prologue != "rebuild":
		return false
	if not progress.complete_lighthouse(profile):
		return false
	preferences_changed.emit()
	return true

func finish_reconstruction() -> void:
	if modal == "rebuild" and services_unlocked:
		flow.enter_over(self, "won" if game.state == "won" else "", "city")
		queue_dialogue(StoryCatalog.LIGHTHOUSE_RESTORED)

func research(id: String) -> bool:
	if not can_visit_city or not _city_actions.research(id):
		return false
	var seen_before := profile.seen_stories.size()
	if id == Research.WORKSHOP_UNLOCK:
		clear_tech_highlight(id)
		dialogue_queue.erase(StoryCatalog.ASSEMBLY_UNLOCKED)
		profile.mark_story_seen(StoryCatalog.ASSEMBLY_UNLOCKED)
	elif id in Research.MODULES:
		queue_dialogue(StoryCatalog.FIRST_MODULE_CRAFTED)
	if profile.seen_stories.size() != seen_before:
		preferences_changed.emit()
	return true

func validate_study(id: String) -> bool:
	return can_visit_city and _city_actions.validate_study(id)

func equip_module(model: String, slot: int, id: String, local := false) -> bool:
	return can_visit_city and _city_actions.equip_module(model, slot, id, local, selected)

func reset_research() -> void:
	if can_visit_city:
		_city_actions.reset_research()

func buy_model(id: String) -> bool:
	return can_visit_city and _city_actions.buy_model(id)

func upgrade_model(id: String, stat: String) -> bool:
	return can_visit_city and _city_actions.upgrade_model(id, stat)

func _on_city_change(cue: String) -> void:
	preferences_changed.emit()
	if not cue.is_empty():
		feedback.emit(cue)

func _city_refused() -> void:
	feedback.emit("invalid")

func select_pilot(id: String) -> void:
	if modal != "pilots" or id not in SkinCollection.PILOTS:
		return
	var outfit := collection.pilot_outfit(id)
	if collection.current("pilote") != outfit:
		collection.toggle(outfit)
		achievements.on_pilot_selected(id)
		skins_changed.emit()
		preferences_changed.emit()
		feedback.emit("select")
	back()

func select_skin(id: String) -> void:
	if modal != "skins" or not can_open_skin_shop:
		return
	var category := id.get_slice("_", 0)
	if category in CityState.BUILDING_SKINS and not city.site_visible(CityState.BUILDING_SKINS[category]):
		return
	if category in SkinCollection.VARIANTS:
		if collection.current(category) == id:
			return
	elif not game.level.tower(category):
		return
	if collection.toggle(id):
		if category == "pilote":
			achievements.on_pilot_selected(SkinCollection.pilot_id(collection.current("pilote")))
		skins_changed.emit()
		preferences_changed.emit()
		feedback.emit("select")
	elif collection.can_buy(id, wallet):
		pending_skin = id
		menu("purchase")
		feedback.emit("ui")
	else:
		feedback.emit("invalid")

func confirm_skin() -> void:
	if modal != "purchase" or not can_open_skin_shop or not collection.purchase(pending_skin, wallet):
		return
	achievements.on_skin_purchased(collection)
	skins_changed.emit()
	preferences_changed.emit()
	feedback.emit("purchase")
	back()

func cycle_speed() -> void:
	speed = speed % MAX_SPEED + 1

static func _quantize_volume(value: float) -> float:
	return roundf(clampf(value, 0.0, 1.0) * 100.0) / 100.0

func restore_audio(sound_on: bool, sound_vol: float, music_on: bool, music_vol: float) -> void:
	_muted_channels.clear()
	var s_vol := _quantize_volume(sound_vol)
	var m_vol := _quantize_volume(music_vol)
	_saved_sound_volume = s_vol if s_vol > 0.0 else DEFAULT_VOLUME
	_saved_music_volume = m_vol if m_vol > 0.0 else DEFAULT_VOLUME
	sound_volume = s_vol if sound_on else 0.0
	music_volume = m_vol if music_on else 0.0

func remembered_sound_volume() -> float:
	return sound_volume if sound else _saved_sound_volume

func remembered_music_volume() -> float:
	return music_volume if music else _saved_music_volume

func set_sound_volume(value: float, persist := true) -> void:
	_muted_channels.clear()
	var next := _quantize_volume(value)
	var changed := not is_equal_approx(sound_volume, next)
	sound_volume = next
	if changed:
		audio_changed.emit()
	if persist:
		preferences_changed.emit()

func set_music_volume(value: float, persist := true) -> void:
	_muted_channels.clear()
	var next := _quantize_volume(value)
	var changed := not is_equal_approx(music_volume, next)
	music_volume = next
	if changed:
		audio_changed.emit()
	if persist:
		preferences_changed.emit()

func step_sound_volume(delta: float) -> void:
	set_sound_volume(sound_volume + delta, true)

func step_music_volume(delta: float) -> void:
	set_music_volume(music_volume + delta, true)

func toggle_sound() -> void:
	_muted_channels.clear()
	sound = not sound
	audio_changed.emit()
	preferences_changed.emit()

func toggle_music() -> void:
	_muted_channels.clear()
	music = not music
	audio_changed.emit()
	preferences_changed.emit()

func toggle_audio() -> void:
	if audio_enabled:
		_muted_channels = {"sound": sound, "music": music}
		sound = false
		music = false
	else:
		var restore_sound: bool = _muted_channels.get("sound", true)
		var restore_music: bool = _muted_channels.get("music", false)
		_muted_channels.clear()
		if not restore_sound and not restore_music:
			restore_sound = true
		if restore_sound:
			sound = true
		if restore_music:
			music = true
	audio_changed.emit()
	preferences_changed.emit()

func toggle_run_in_background() -> void:
	run_in_background = not run_in_background
	preferences_changed.emit()

func cycle_display_mode(direction := 1) -> void:
	var index := posmod(DISPLAY_MODES.find(mode_affichage) + direction, DISPLAY_MODES.size())
	if mode_affichage != DISPLAY_MODES[index]:
		mode_affichage = DISPLAY_MODES[index]
		preferences_changed.emit()

func toggle_mute_in_background() -> void:
	mute_in_background = not mute_in_background
	audio_changed.emit()
	preferences_changed.emit()

func toggle_admin() -> void:
	wallet.admin = not wallet.admin
	preferences_changed.emit()

func unlock_all_purchases() -> void:
	if modal != "admin":
		return
	var had_targeting := city.targeting_unlocked
	city.unlock_all()
	clear_tech_highlight()
	collection.unlock_all()
	collection.unlock_city_rewards(city.happiness.total)
	profile.all_maps_unlocked = true
	_checkpoint.capture_unlocks(city, collection)
	if not had_targeting:
		profile.apply_defaults(game.towers)
	profile.sync_achievements()
	skins_changed.emit()
	preferences_changed.emit()
	purchases_unlocked.emit()
	feedback.emit("unlock")

func toggle_skip_story() -> void:
	skip_story = not skip_story
	if skip_story:
		clear_tech_highlight()
		if story_active:
			_enter_prologue()
			flow.replace("won" if game.state == "won" else "")
		if dialogue_active:
			clear_dialogues(true)
	preferences_changed.emit()

func toggle_auto_victory() -> void:
	auto_victory = not auto_victory
	preferences_changed.emit()

func cancel_sale() -> void:
	confirm_sell = false
	_sell_timeout = 0.0

func cancel() -> void:
	buy = ""
	chosen = -1
	cancel_sale()
	notice_cleared.emit()

func launch() -> void:
	if modal == "" and game.state == "ready":
		cancel()
		game.launch()

func select_slot(i: int) -> void:
	if modal != "" or i < 0 or i >= game.towers.size():
		return
	if buy != "" and not game.towers[i] and not game.is_broken(i):
		_purchase(i, game.level.tower(buy))
		return
	var next := -1 if chosen == i else i
	cancel()
	chosen = next
	if chosen >= 0 and not selected and not selected_broken:
		empty_slot_selected.emit()
	feedback.emit("select")

func select_card(index: int, drag := false) -> void:
	if modal != "" or index < 0 or index >= game.catalog.size():
		return
	var tower := game.catalog[index]
	if not city.can_build_tower(tower.id):
		buy = ""
		if city.needs_research(tower.id):
			_refuse(Refusal.RESEARCH_REQUIRED, tower)
		else:
			_refuse(Refusal.MODEL_REQUIRED, tower)
		return
	if not game.can_build(tower):
		_refuse(Refusal.MISSING_GOLD, tower, game.build_cost(tower) - game.gold)
		return
	if not drag and chosen >= 0 and not selected and not selected_broken:
		_purchase(chosen, tower)
		return
	var keep := drag or buy != tower.id
	cancel()
	if keep:
		if not game.has_free_slot():
			_refuse(Refusal.NO_FREE_SLOT)
			return
		buy = tower.id
		if drag:
			return
		var cost := game.build_cost(tower)
		model_selected.emit(tower, 0 if wallet.can_afford(cost) else cost - wallet.available)
	feedback.emit("select")

func _purchase(index: int, tower: TowerDefinition) -> void:
	var before := game.gold
	if game.build(index, tower.id):
		cancel()
		tower_placed.emit(tower, maxi(0, mini(before, 0) - game.gold))
	elif game.towers[index] or game.is_broken(index):
		_refuse(Refusal.SLOT_OCCUPIED)
	else:
		_refuse(Refusal.MISSING_GOLD, tower, game.build_cost(tower) - game.gold)

func repair() -> void:
	var broken := selected_broken
	if modal != "" or not broken:
		return
	cancel_sale()
	var slot := chosen
	if game.repair(slot):
		var repaired := game.towers[slot]
		if broken.id == "comete" and not city.owns_model(broken.id) and services_unlocked:
			if queue_dialogue(StoryCatalog.COMET_REPAIRED) or skip_story:
				preferences_changed.emit()
		tower_repaired.emit(repaired)
	else:
		_refuse(Refusal.MISSING_GOLD, broken, game.repair_cost(slot) - game.gold)

func improve() -> void:
	var tower := selected
	if modal != "" or not tower:
		return
	cancel_sale()
	if tower.specialization_choices:
		notice_cleared.emit()
		menu("specialization")
	elif tower.specialization_locked:
		_refuse(Refusal.SPECIALIZATION_LOCKED, tower.definition)
	elif not tower.next_rank:
		_refuse(Refusal.MAX_RANK)
	elif game.improve(chosen):
		tower_improved.emit(tower)
	else:
		_refuse(Refusal.MISSING_GOLD, tower.definition, tower.upgrade_cost - game.gold)

func specialize(index: int) -> void:
	var tower := selected
	if modal != "specialization" or not tower or tower.specialization:
		return
	var options := tower.specialization_choices
	if index < 0 or index >= options.size():
		return
	var choice := options[index]
	if not game.improve(chosen, choice):
		feedback.emit("invalid")
		return
	back()
	tower_improved.emit(tower)

func _on_built(tower: TowerState) -> void:
	profile.apply_default(tower)
	achievements.on_tower_built(game, tower)

func _on_upgraded(tower: TowerState) -> void:
	# Givre n’avait pas de cible individuelle avant cet achat.
	if tower.specialization == TowerRank.ICE_PRISON:
		profile.apply_default(tower)
	achievements.on_tower_upgraded(tower)

func _on_sold(_tower: TowerState, _amount: int) -> void:
	achievements.on_tower_sold(wallet)

func _can_edit_targeting() -> bool:
	return modal == "targeting" and selected != null and selected.can_configure_targeting

func select_priority(priority: String) -> void:
	if not _can_edit_targeting() or priority not in TowerState.PRIORITIES:
		return
	selected.priority = priority
	feedback.emit("select")

func toggle_strategic() -> void:
	if not _can_edit_targeting() or selected.strategic_priority_fixed:
		return
	selected.prioritize_strategic = not selected.prioritize_strategic
	feedback.emit("select")

func apply_priority_to_model() -> void:
	if not _can_edit_targeting():
		return
	var model := selected.definition
	profile.save_priority(selected)
	profile.apply_defaults(game.towers, model.id)
	achievements.on_targeting_saved()
	preferences_changed.emit()
	targeting_saved.emit(model)
	back()
	feedback.emit("confirm")

func sell() -> void:
	if modal != "" or not selected:
		return
	if not game.can_sell:
		cancel_sale()
		_refuse(Refusal.SELL_LOCKED)
		return
	if not confirm_sell:
		confirm_sell = true
		_sell_timeout = 4.0
		feedback.emit("select")
		return
	var refund := game.refund(chosen)
	if game.sell(chosen):
		cancel()
		tower_sold.emit(refund)

func _refuse(reason: Refusal, model: TowerDefinition = null, missing := 0) -> void:
	refused.emit(reason, model, missing)
	feedback.emit("invalid")

func _on_spawn(mob: MobState) -> void:
	var newly_seen := not city.research.discovered(mob.species.id)
	city.research.observe(mob.species.id)
	if newly_seen:
		achievements.on_mob_spawned(city)

func _on_clear(_number: int, _reward: int) -> void:
	achievements.on_wave_cleared(game)
	preferences_changed.emit()

func restore_checkpoint() -> void:
	if not _checkpoint:
		return
	_checkpoint.restore(wallet, city, collection)
	if game:
		profile.apply_defaults(game.towers)
	skins_changed.emit()
	profile.sync_achievements()

func _on_finish(won: bool) -> void:
	if won:
		progress.victory(profile, game)
		achievements.on_match_finished(game, true, profile.full_records)
	else:
		restore_checkpoint()
		achievements.on_match_finished(game, false, profile.full_records)
		profile.sync_achievements()
	cancel()
	flow.reset()
	if not (won and _enter_prologue()):
		menu(game.state)
		if won:
			var victory_story := StoryCatalog.map_victory_for(game.level.id)
			if not queue_dialogue(victory_story) and skip_story and game.level.id == StoryCatalog.FINAL_LEVEL:
				_queue_city_epilogue()
	preferences_changed.emit()

func change_research_building(page: String) -> void:
	if modal in CITY_MENUS and page in CITY_MENUS and can_visit_city and CITY_MENUS[page] in city.built:
		flow.replace(page)

func _on_elimination(mob: MobState) -> void:
	var lab := city.research
	var study := lab.active_study
	var ready := lab.can_validate(study)
	lab.observe(mob.species.id, true)
	if not ready and lab.can_validate(study):
		feedback.emit("study_ready")
	achievements.on_mob_killed(game, mob)

func capture_checkpoint() -> Dictionary:
	return _checkpoint.capture_state()
