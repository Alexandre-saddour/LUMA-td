class_name GameSession
extends RefCounted
## Commandes de jeu indépendantes du périphérique, de l’affichage et du stockage.

signal menu_changed(name: String)
signal started
signal preferences_changed
signal skins_changed
signal feedback(cue: String)

const STEP := 1.0 / 60.0
const MAX_SPEED := 5
const RETRY_DELAY := 5.0
const STORY_MENUS := ["intro", "rebuild"]
const SUBMENUS := ["settings", "admin", "switch", "skins", "purchase", "atlas", "new_game", "city", "pilots", "targeting", "specialization"]
const CITY_MENUS: Dictionary[String, String] = {
	"tech": CityState.STRATEGIC.technologie, "factory": CityState.STRATEGIC.usine,
	"lab": CityState.STRATEGIC.genetique, "workshop": CityState.STRATEGIC.atelier,
}

var game: Simulation
var chosen := -1
var buy := ""
var confirm_sell := false
var message := {}
var modal := ""
var speed := 1
var sound := true
var music := false
var skip_story := false
var one_wave_victory := false:
	set(value):
		one_wave_victory = value
		if game:
			game.one_wave_victory = value
var best := 0
var records: Dictionary[String, int] = {}
var visited_maps := PackedStringArray(["niveau_1"])
var all_maps_unlocked := false
var wallet: GoldWallet
var collection := SkinCollection.new()
var city := CityState.new()
var achievements := Achievements.new()
var target_defaults: Dictionary[String, String] = {}
var strategic_models := PackedStringArray()
var pending_skin := ""
var retry_in := 0.0
var prologue := "complete"

var _checkpoint: LevelCheckpoint
var _menu_history: Array[String] = []
var _sell_timeout := 0.0
var _reserve := 0.0

var selected: TowerState:
	get:
		return game.towers[chosen] if chosen >= 0 else null

var can_visit_city: bool:
	get:
		return services_unlocked and game != null and game.state in ["ready", "won", "lost"]

var services_unlocked: bool:
	get:
		return skip_story or prologue == "complete"

var can_open_skin_shop: bool:
	get:
		return services_unlocked and CityState.SKIN_SHOP in city.built

var story_active: bool:
	get:
		return modal in STORY_MENUS

var can_open_study: bool:
	get:
		return modal.is_empty() and can_visit_city and CITY_MENUS.lab in city.built \
			and city.research.can_validate(city.research.active_study)

var visiting_city: bool:
	get:
		return modal in ["city", "rebuild"] or modal in CITY_MENUS or "city" in _menu_history

## Garder l’écran d’origine derrière les paramètres et les confirmations.
var backdrop: String:
	get:
		if modal in ["settings", "admin", "switch", "new_game", "reset_error"] and _menu_history:
			return _menu_history.back()
		return modal

func record_visit(id: String) -> void:
	if not id.is_empty() and id not in visited_maps:
		visited_maps.append(id)

func can_visit_map(id: String) -> bool:
	return not id.is_empty() and (all_maps_unlocked or (game != null and id == game.level.id) or (services_unlocked and id in visited_maps))

func can_visit_map_number(number: int) -> bool:
	return (game != null and number == game.level.number) or can_visit_map(LevelDefinition.campaign_id(number))

func start(level: LevelDefinition, board: BoardLayout, restored: Simulation = null,
		checkpoint: LevelCheckpoint = null, restored_speed := 1) -> void:
	game = restored if restored else Simulation.new(level, board, wallet, city)
	record_visit(level.id)
	game.one_wave_victory = one_wave_victory
	wallet = game.wallet
	collection.unlock_city_rewards(city.happiness.total)
	_checkpoint = checkpoint if checkpoint else LevelCheckpoint.new(wallet, city, collection)
	if not restored:
		_apply_target_defaults()
		achievements.begin_run(game)
	game.events.built.connect(_on_built)
	game.events.upgraded.connect(_on_upgraded)
	game.events.sold.connect(_on_sold)
	game.events.launched.connect(_on_launch)
	game.events.spawned.connect(_on_spawn)
	game.events.killed.connect(_on_elimination)
	game.events.leaked.connect(_on_leak)
	game.events.imprisoned.connect(_on_imprisoned)
	game.events.detonation.connect(_on_detonation)
	game.events.inverted.connect(_on_inverted)
	game.events.scored.connect(_on_scored)
	game.events.charged.connect(_on_charge)
	game.events.robbed.connect(_on_theft)
	game.events.cleared.connect(_on_clear)
	game.events.finished.connect(_on_finish)
	speed = restored_speed
	retry_in = 0.0
	pending_skin = ""
	_reserve = 0.0
	cancel()
	_menu_history.clear()
	# Un joueur qui a dépassé le Jardin via l’atlas a choisi de passer son prologue.
	if level.number != 1:
		prologue = "complete"
	if prologue == "defend" and game.state == "won" and game.level.number == 1:
		prologue = "rebuild"
	if not _enter_prologue():
		match game.state:
			"wave": _show_menu("pause")
			"won": _show_menu("won")
			_: _show_menu("")
	started.emit()

## Point d’entrée des séquences du prologue, y compris à la reprise d’une sauvegarde.
func _enter_prologue() -> bool:
	if prologue not in STORY_MENUS:
		return false
	if prologue == "rebuild" and CityState.LIGHTHOUSE in city.built:
		prologue = "complete"
		return false
	if skip_story:
		if prologue == "intro":
			prologue = "defend"
		elif prologue == "rebuild":
			_complete_lighthouse()
		return false
	_show_menu(prologue)
	return true

func advance(dt: float) -> void:
	if modal == "lost":
		# Le bilan reste consultable. Ouvrir un autre menu suspend le décompte.
		retry_in = maxf(0.0, retry_in - dt)
		if is_zero_approx(retry_in):
			start(game.level, game.board)
		return
	if modal != "":
		return
	if message:
		message.time -= dt
		if message.time <= 0:
			message = {}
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
	if name in ["skins", "purchase"] and not can_open_skin_shop:
		if services_unlocked:
			_notify("Répare la Maison du marché en ville entre deux vagues.", true)
			feedback.emit("invalid")
		return
	if name in ["settings", "admin"] and modal != "pause":
		return
	if name == "targeting" and (modal != "" or not selected or not selected.can_configure_targeting or not game.ongoing):
		return
	if name == "specialization" and (modal != "" or not selected or not selected.specialization_choices or not game.ongoing):
		return
	if name == "city" and (not can_visit_city or modal not in ["", "pause", "won", "lost"]):
		return
	if name in CITY_MENUS and not (name == "lab" and can_open_study):
		if modal != "city" or not can_visit_city or CITY_MENUS[name] not in city.built:
			return
	if name in CITY_MENUS or name in SUBMENUS:
		_menu_history.append(modal)
	elif name in ["", "pause", "won", "lost"]:
		_menu_history.clear()
	else:
		return
	_show_menu(name)

func _show_menu(name: String) -> void:
	modal = name
	confirm_sell = false
	menu_changed.emit(name)

func back() -> void:
	if story_active:
		return
	if modal == "purchase":
		pending_skin = ""
	_show_menu(_menu_history.pop_back() if not _menu_history.is_empty() else "")

func reset_failed() -> void:
	_show_menu("reset_error")

func build_in_city(id: String) -> bool:
	if modal != "city" or not can_visit_city:
		return false
	if not city.build(id, wallet):
		feedback.emit("invalid")
		return false
	collection.unlock_city_rewards(city.happiness.total)
	achievements.on_city_changed(city)
	preferences_changed.emit()
	feedback.emit("build")
	return true

func finish_intro() -> void:
	if modal != "intro" or prologue != "intro":
		return
	prologue = "defend"
	_show_menu("")
	preferences_changed.emit()

func rebuild_lighthouse() -> bool:
	if modal != "rebuild" or prologue != "rebuild":
		return false
	if not _complete_lighthouse():
		return false
	preferences_changed.emit()
	feedback.emit("build")
	return true

func _complete_lighthouse() -> bool:
	if CityState.LIGHTHOUSE not in city.built and not city.build(CityState.LIGHTHOUSE, wallet, true):
		return false
	collection.unlock_city_rewards(city.happiness.total)
	prologue = "complete"
	achievements.on_city_changed(city)
	return true

func finish_reconstruction() -> void:
	if modal == "rebuild" and services_unlocked:
		_show_menu("won" if game.state == "won" else "")

func research(id: String) -> bool:
	var building := "lab" if id in Research.GEN else ("workshop" if id in Research.MODULES else "tech")
	if modal != building or not can_visit_city or CITY_MENUS[building] not in city.built:
		return false
	var learned := city.research.learn(id, wallet)
	if learned and id == Research.TARGETING:
		_apply_target_defaults()
	if learned:
		achievements.on_research_changed(city)
	var cue := "study_start" if id in Research.GEN else ("unlock" if id in Research.MODULES else "study_complete")
	return _city_purchase(learned, cue)

func validate_study(id: String) -> bool:
	if modal != "lab" or not can_visit_city or CITY_MENUS.lab not in city.built:
		return false
	var validated := city.research.validate_study(id)
	if validated:
		achievements.on_research_changed(city)
	return _city_purchase(validated, "study_complete")

## Un clic sur le même emplacement retire le module. Un modèle et une tour
## personnalisée utilisent la même validation, sans dupliquer les achats.
func equip_module(model: String, slot: int, id: String, local := false) -> bool:
	if modal != "workshop" or not can_visit_city or CITY_MENUS.workshop not in city.built:
		return false
	if slot < 0 or slot >= Research.SLOTS or not city.can_build_tower(model) or not city.research.can_fit(model, id):
		return false
	if local and (not selected or model != selected.definition.id or not game.ongoing):
		return false
	var pair := (selected.modules if local else city.research.loadout(model)).duplicate()
	if pair[slot] != id and id in pair:
		return false
	pair[slot] = "" if pair[slot] == id else id
	if local:
		selected.custom_modules = PackedStringArray() if pair == city.research.loadout(model) else pair
		if not selected.custom_modules.is_empty():
			achievements.on_custom_module_equipped(selected)
	else:
		city.research.equipment[model] = pair
		# Une tour personnalisée suit de nouveau le modèle quand les paires coïncident.
		for tower in game.towers:
			if tower and tower.definition.id == model and tower.custom_modules == pair:
				tower.custom_modules.clear()
	preferences_changed.emit()
	feedback.emit("select")
	return true

func reset_research() -> void:
	if modal != "tech" or not can_visit_city or CityState.STRATEGIC.technologie not in city.built:
		return
	city.research.restore()
	_apply_target_defaults()
	achievements.sync_profile(city, collection, records, wallet, target_defaults, true, false)
	preferences_changed.emit()

func buy_model(id: String) -> bool:
	if modal != "factory" or not can_visit_city:
		return false
	var bought := city.buy_model(id, wallet)
	if bought:
		achievements.on_factory_changed(city)
	return _city_purchase(bought, "purchase")

func upgrade_model(id: String, stat: String) -> bool:
	if modal != "factory" or not can_visit_city or not game.level.tower(id):
		return false
	var upgraded := city.upgrade_model(id, stat, wallet)
	if upgraded:
		achievements.on_factory_changed(city)
	return _city_purchase(upgraded)

func _city_purchase(success: bool, cue := "upgrade") -> bool:
	if not success:
		feedback.emit("invalid")
		return false
	message = {}
	preferences_changed.emit()
	feedback.emit(cue)
	return true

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

func toggle_sound() -> void:
	sound = not sound
	preferences_changed.emit()

func toggle_music() -> void:
	music = not music
	if music:
		sound = true
	preferences_changed.emit()

func toggle_admin() -> void:
	wallet.admin = not wallet.admin
	preferences_changed.emit()

func unlock_all_purchases() -> void:
	if modal != "admin":
		return
	var had_targeting := city.targeting_unlocked
	city.unlock_all()
	collection.unlock_all()
	collection.unlock_city_rewards(city.happiness.total)
	all_maps_unlocked = true
	_checkpoint.capture_unlocks(city, collection)
	if not had_targeting:
		_apply_target_defaults()
	achievements.sync_profile(city, collection, records, wallet, target_defaults, true, false)
	skins_changed.emit()
	preferences_changed.emit()
	_notify("Toutes les cartes et tous les achats sont débloqués !")
	feedback.emit("unlock")

func toggle_skip_story() -> void:
	skip_story = not skip_story
	if skip_story and story_active:
		_enter_prologue()
		_show_menu("won" if game.state == "won" else "")
	preferences_changed.emit()

func toggle_one_wave_victory() -> void:
	one_wave_victory = not one_wave_victory
	preferences_changed.emit()

func cancel() -> void:
	buy = ""
	chosen = -1
	confirm_sell = false
	_sell_timeout = 0.0
	message = {}

func launch() -> void:
	if modal == "" and game.state == "ready":
		cancel()
		game.launch()

func select_slot(i: int) -> void:
	if modal != "" or i < 0 or i >= game.towers.size():
		return
	if buy != "" and not game.towers[i]:
		_purchase(i, game.level.tower(buy))
		return
	var next := -1 if chosen == i else i
	cancel()
	chosen = next
	if chosen >= 0 and not selected:
		_notify("Sélectionne la tour à construire sur ce socle.")
	feedback.emit("select")

func select_card(index: int, drag := false) -> void:
	if modal != "" or index < 0 or index >= game.catalog.size():
		return
	var tower := game.catalog[index]
	if not city.can_build_tower(tower.id):
		buy = ""
		if city.needs_research(tower.id):
			_refuse("Étudie %s au Centre technologique, puis achète le modèle à l’usine." % tower.display_name)
		else:
			_refuse("Achète la tour %s à l’usine de ta ville." % tower.display_name)
		return
	if not game.can_build(tower):
		_missing_gold(game.build_cost(tower))
		return
	if not drag and chosen >= 0 and not selected:
		_purchase(chosen, tower)
		return
	var keep := drag or buy != tower.id
	cancel()
	if keep:
		if not game.towers.has(null):
			_refuse("Tous les socles sont occupés. Sélectionne une tour.")
			return
		buy = tower.id
		if drag:
			return
		var cost := game.build_cost(tower)
		if not wallet.can_afford(cost):
			_notify("Prêt sans intérêt de %d or   •   %s" % [cost - game.gold, tower.summary], false, 3.5)
		else:
			_notify(tower.summary, false, 2.6)
	feedback.emit("select")

func _purchase(index: int, tower: TowerDefinition) -> void:
	var before := game.gold
	if game.build(index, tower.id):
		cancel()
		if before >= 0 and game.gold < 0:
			_notify("%s en place !   •   Prêt de %d or sans intérêt. Tes gains le remboursent." % [tower.display_name, -game.gold], false, 4.0)
		else:
			_notify("%s en place !" % tower.display_name, false, 1.3)
	elif game.towers[index]:
		_refuse("Choisis un socle libre.")
	else:
		_missing_gold(game.build_cost(tower))

func improve() -> void:
	var tower := selected
	if modal != "" or not tower:
		return
	confirm_sell = false
	if tower.specialization_choices:
		message = {}
		menu("specialization")
	elif not tower.next_rank and tower.max_level < tower.definition.ranks.size():
		_refuse("Augmente le niveau maximal de %s à l’usine." % tower.definition.display_name)
	elif not tower.next_rank:
		_refuse("Cette tour est déjà au niveau maximal.")
	elif game.improve(chosen):
		_notify("%s     •     Niveau %d" % [tower.definition.display_name, tower.level + 1], false, 1.5)
	else:
		_missing_gold(tower.next_rank.cost)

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
	_notify("%s   •   Niveau %d   •   %s" % [tower.definition.display_name, tower.level + 1,
			TowerRank.SPECIALIZATION_NAMES[choice]], false, 2.0)

func default_priority(model: String) -> String:
	return target_defaults.get(model, TowerState.FIRST)

func _on_built(tower: TowerState) -> void:
	_apply_default(tower)
	achievements.on_tower_built(game, tower)

func _on_upgraded(tower: TowerState) -> void:
	_targeting_after_upgrade(tower)
	achievements.on_tower_upgraded(tower)

func _on_sold(_tower: TowerState, _amount: int) -> void:
	achievements.on_tower_sold(wallet)

func _targeting_after_upgrade(tower: TowerState) -> void:
	# Givre n'avait pas de cible individuelle avant cet achat.
	if tower.specialization == TowerRank.ICE_PRISON:
		_apply_default(tower)

func _apply_default(tower: TowerState) -> void:
	# Les préférences du profil restent en mémoire tant que la recherche est verrouillée.
	var enabled := tower.can_configure_targeting
	tower.priority = default_priority(tower.definition.id) if enabled else TowerState.FIRST
	tower.prioritize_strategic = enabled and tower.definition.id in strategic_models

func _apply_target_defaults(model := "") -> void:
	for tower in game.towers:
		if tower and (model.is_empty() or tower.definition.id == model):
			_apply_default(tower)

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
	target_defaults[model.id] = selected.priority
	if not selected.strategic_priority_fixed:
		strategic_models.erase(model.id)
		if selected.prioritize_strategic:
			strategic_models.append(model.id)
	_apply_target_defaults(model.id)
	achievements.on_targeting_saved()
	preferences_changed.emit()
	_notify("Ciblage enregistré pour le modèle %s." % model.display_name, false, 1.8)
	back()
	feedback.emit("select")

func sell() -> void:
	if modal != "" or not selected:
		return
	if not confirm_sell:
		confirm_sell = true
		_sell_timeout = 4.0
		feedback.emit("select")
		return
	var refund := game.refund(chosen)
	if game.sell(chosen):
		cancel()
		_notify("Tour vendue     •     +%d or" % refund if refund else "Tour offerte retirée.")

func _missing_gold(cost: int) -> void:
	var missing := cost - game.gold
	_refuse("Il manque %d pièce%s d’or." % [missing, "s" if missing > 1 else ""])

func _refuse(text: String) -> void:
	_notify(text, true)
	feedback.emit("invalid")

func _notify(text: String, alert := false, duration := 2.1) -> void:
	message = {"label": text, "bad": alert, "time": duration}

func _on_launch(number: int) -> void:
	achievements.on_wave_launched()
	var wave := game.current_wave.definition
	if not wave.hint.is_empty() and game.level.discovery:
		_notify("%s     •     %s" % [wave.title, wave.hint.replace("\n", " ")], false, 4.5)
	else:
		_notify("Vague %d / %d     •     %s" % [number, game.waves.size(), wave.title])

func _on_theft(mob: MobState) -> void:
	if mob.stolen > 0:
		_notify("Chapardeur   •   Intercepte le sac de %d pièces avant le portail." % mob.stolen, true)

func _on_spawn(mob: MobState) -> void:
	var newly_seen := not city.research.discovered(mob.species.id)
	city.research.observe(mob.species.id)
	if newly_seen:
		achievements.on_mob_spawned(city)
	if mob.species.boss:
		_notify("%s est là !     •     %d cœurs en jeu." % [mob.species.display_name, mob.species.hurt], true, 3.0)

func _on_charge(mob: MobState) -> void:
	_notify("%s accélère !" % mob.species.display_name, true, 2.4)

func _on_clear(number: int, reward: int) -> void:
	achievements.on_wave_cleared(game)
	preferences_changed.emit()
	if game.level.roster and game.current_wave.kills == 0:
		_notify("Aucune élimination   •   Pas de bonus ni de revenu de la ville.", true, 3.5)
		return
	var city_gold := game.current_wave.city_income
	var loot := game.current_wave.income - reward - city_gold
	var summary := "Vague %d réussie     •     Butin %+d or     •     Bonus +%d or" % [number, loot, reward]
	if city_gold > 0:
		summary += "     •     Ville +%d or" % city_gold
	if game.open_portals > game.board.open_portals(number):
		summary += "     •     Nouveau portail ouvert !"
	_notify(summary, false, 2.4)

func _on_finish(won: bool) -> void:
	if won:
		best = maxi(best, game.level.stars(game.life))
		records[game.level.id] = maxi(records.get(game.level.id, 0), best)
		if prologue == "defend" and game.level.number == 1:
			prologue = "rebuild"
		achievements.on_match_finished(game, true, records)
	else:
		_checkpoint.restore(wallet, city, collection)
		_apply_target_defaults()
		skins_changed.emit()
		achievements.on_match_finished(game, false, records)
		achievements.sync_profile(city, collection, records, wallet, target_defaults, true, false)
		retry_in = RETRY_DELAY
	cancel()
	_menu_history.clear()
	if not (won and _enter_prologue()):
		menu(game.state)
	preferences_changed.emit()

func change_research_building(page: String) -> void:
	if modal in CITY_MENUS and page in CITY_MENUS and can_visit_city and CITY_MENUS[page] in city.built:
		_show_menu(page)

func _on_elimination(mob: MobState) -> void:
	var lab := city.research
	var study := lab.active_study
	var ready := lab.can_validate(study)
	lab.observe(mob.species.id, true)
	if not ready and lab.can_validate(study):
		feedback.emit("study_ready")
	achievements.on_mob_killed(game, mob)

func _on_leak(_mob: MobState) -> void:
	achievements.on_mob_leaked()

func _on_imprisoned(_tower: TowerState, _target: MobState) -> void:
	achievements.on_imprisoned()

func _on_detonation(kind: String, _point: Vector2, _radius: float) -> void:
	achievements.on_detonation(kind)

func _on_inverted(mob: MobState, damage: int) -> void:
	achievements.on_inverted(mob, damage)

func _on_scored(sniper: TowerState) -> void:
	achievements.on_sniper_scored(sniper)
