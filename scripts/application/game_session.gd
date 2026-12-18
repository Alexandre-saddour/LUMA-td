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
const SUBMENUS := ["switch", "skins", "purchase", "atlas", "new_game", "city", "pilots", "targeting"]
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
var best := 0
var wallet: GoldWallet
var collection := SkinCollection.new()
var city := CityState.new()
var target_defaults: Dictionary[String, String] = {}
var strategic_models := PackedStringArray()
var pending_skin := ""
var retry_in := 0.0

var _checkpoint: LevelCheckpoint
var _menu_history: Array[String] = []
var _sell_timeout := 0.0
var _reserve := 0.0

var selected: TowerState:
	get:
		return game.towers[chosen] if chosen >= 0 else null

var can_visit_city: bool:
	get:
		return game != null and game.state in ["ready", "won", "lost"]

var visiting_city: bool:
	get:
		return modal == "city" or "city" in _menu_history

func start(level: LevelDefinition, board: BoardLayout) -> void:
	game = Simulation.new(level, board, wallet, city)
	wallet = game.wallet
	_checkpoint = LevelCheckpoint.new(wallet, city, collection)
	_apply_target_defaults()
	game.events.built.connect(_apply_default)
	game.events.launched.connect(_on_launch)
	game.events.spawned.connect(_on_spawn)
	game.events.killed.connect(_on_elimination)
	game.events.charged.connect(_on_charge)
	game.events.robbed.connect(_on_theft)
	game.events.cleared.connect(_on_clear)
	game.events.finished.connect(_on_finish)
	speed = 1
	retry_in = 0.0
	pending_skin = ""
	_reserve = 0.0
	cancel()
	menu("")
	started.emit()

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
	if name == "targeting" and (modal != "" or not selected or not selected.can_configure_targeting or not game.ongoing):
		return
	if name == "city" and (not can_visit_city or modal not in ["", "pause", "won", "lost"]):
		return
	if name in CITY_MENUS:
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
	preferences_changed.emit()
	feedback.emit("build")
	return true

func research(id: String) -> bool:
	var building := "lab" if id in Research.GEN else ("workshop" if id in Research.MODULES else "tech")
	if modal != building or not can_visit_city or CITY_MENUS[building] not in city.built:
		return false
	var learned := city.research.learn(id, wallet)
	if learned and id == Research.TARGETING:
		_apply_target_defaults()
	return _city_purchase(learned)

func reset_research() -> void:
	if modal != "tech" or not can_visit_city or CityState.STRATEGIC.technologie not in city.built:
		return
	city.research.restore()
	_apply_target_defaults()
	preferences_changed.emit()

func buy_model(id: String) -> bool:
	if modal != "factory" or not can_visit_city:
		return false
	return _city_purchase(city.buy_model(id, wallet))

func upgrade_model(id: String, stat: String) -> bool:
	if modal != "factory" or not can_visit_city or not game.level.tower(id):
		return false
	return _city_purchase(city.upgrade_model(id, stat, wallet))

func _city_purchase(success: bool) -> bool:
	if not success:
		feedback.emit("invalid")
		return false
	message = {}
	preferences_changed.emit()
	feedback.emit("upgrade")
	return true

func select_pilot(id: String) -> void:
	if modal != "pilots" or id not in SkinCollection.PILOTS:
		return
	var outfit := collection.pilot_outfit(id)
	if collection.current("pilote") != outfit:
		collection.toggle(outfit)
		skins_changed.emit()
		preferences_changed.emit()
		feedback.emit("select")
	back()

func select_skin(id: String) -> void:
	if modal != "skins":
		return
	var category := id.get_slice("_", 0)
	if category in SkinCollection.VARIANTS:
		if collection.current(category) == id:
			return
	elif not game.level.tower(category):
		return
	if collection.toggle(id):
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
	if modal != "purchase" or not collection.purchase(pending_skin, wallet):
		return
	skins_changed.emit()
	preferences_changed.emit()
	feedback.emit("upgrade")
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
	if modal != "" or index < 0 or index >= game.level.towers.size():
		return
	var tower := game.level.towers[index]
	if not city.can_build_tower(tower.id):
		buy = ""
		if city.needs_research(tower.id):
			_refuse("Étudie %s au Centre technologique, puis achète le modèle à l’usine." % tower.display_name)
		else:
			_refuse("Achète la tour %s à l’usine de ta ville." % tower.display_name)
		return
	var cost := game.build_cost(tower)
	if game.gold < cost:
		_missing_gold(cost)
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
		_notify(tower.summary, false, 2.6)
	feedback.emit("select")

func _purchase(index: int, tower: TowerDefinition) -> void:
	if game.build(index, tower.id):
		cancel()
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
	if not tower.next_rank and tower.max_level < tower.definition.ranks.size():
		_refuse("Augmente le niveau maximal de %s à l’usine." % tower.definition.display_name)
	elif not tower.next_rank:
		_refuse("Cette tour est déjà au niveau maximal.")
	elif game.improve(chosen):
		_notify("%s     •     Niveau %d" % [tower.definition.display_name, tower.level + 1], false, 1.5)
	else:
		_missing_gold(tower.next_rank.cost)

func default_priority(model: String) -> String:
	return target_defaults.get(model, TowerState.FIRST)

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
	if not _can_edit_targeting():
		return
	selected.prioritize_strategic = not selected.prioritize_strategic
	feedback.emit("select")

func apply_priority_to_model() -> void:
	if not _can_edit_targeting():
		return
	var model := selected.definition
	target_defaults[model.id] = selected.priority
	strategic_models.erase(model.id)
	if selected.prioritize_strategic:
		strategic_models.append(model.id)
	_apply_target_defaults(model.id)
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
	var wave := game.current_wave.definition
	if not wave.hint.is_empty() and game.level.discovery:
		_notify("%s     •     %s" % [wave.title, wave.hint.replace("\n", " ")], false, 4.5)
	else:
		_notify("Vague %d / %d     •     %s" % [number, game.waves.size(), wave.title])

func _on_theft(mob: MobState) -> void:
	if mob.stolen > 0:
		_notify("Chapardeur   •   Intercepte le sac de %d pièces avant le portail." % mob.stolen, true)

func _on_spawn(mob: MobState) -> void:
	city.research.observe(mob.species.id)
	if mob.species.boss:
		_notify("%s est là !     •     %d cœurs en jeu." % [mob.species.display_name, mob.species.hurt], true, 3.0)

func _on_charge(mob: MobState) -> void:
	_notify("%s accélère !" % mob.species.display_name, true, 2.4)

func _on_clear(number: int, reward: int) -> void:
	preferences_changed.emit()
	var city_gold := game.current_wave.city_income
	var loot := game.current_wave.income - reward - city_gold
	var summary := "Vague %d réussie     •     Butin %+d or     •     Bonus +%d or" % [number, loot, reward]
	if city_gold > 0:
		summary += "     •     Ville +%d or" % city_gold
	_notify(summary, false, 2.4)

func _on_finish(won: bool) -> void:
	if won:
		best = maxi(best, game.level.stars(game.life))
	else:
		_checkpoint.restore(wallet, city, collection)
		_apply_target_defaults()
		skins_changed.emit()
		retry_in = RETRY_DELAY
	preferences_changed.emit()
	cancel()
	menu(game.state)

func change_research_building(page: String) -> void:
	var pages := ["tech", "lab", "workshop"]
	if modal in pages and page in pages and can_visit_city and CITY_MENUS[page] in city.built:
		_show_menu(page)

func _on_elimination(mob: MobState) -> void:
	city.research.observe(mob.species.id, true)
