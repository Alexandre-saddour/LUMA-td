class_name Simulation
extends RefCounted
## Point d’entrée des règles. Le pilote choisit le pas de temps et gère la pause.

var level: LevelDefinition
var catalog: Array[TowerDefinition]
var species_by_id: Dictionary[String, Species]
var board: BoardLayout
var wallet: GoldWallet
var events := MatchEvents.new()
var waves: Array[WaveRun] = []
var mobs: Array[MobState] = []
var state := "ready"
var life: int
var time := 0.0
var wave := 0
var auto_victory := false
var auto_won := false
var defeated := 0
var last_leak: Species
var _serial := 0
var _opened: Array[MobState] = []
var _combat: Combat
var _shop: TowerShop
var _city: CityState
const Constellations := preload("constellations.gd")
var constellations: Constellations:
	get:
		return _combat.constellations

var ongoing: bool:
	get:
		return state == "ready" or state == "wave"
var current_wave: WaveRun:
	get:
		return waves[wave - 1] if wave > 0 else null
## En préparation, montrer les entrées de la vague à lancer.
var first_portal: int:
	get:
		return board.first_portal(wave + int(state == "ready"))
var open_portals: int:
	get:
		return board.open_portals(wave + int(state == "ready"))
var open_routes: Array[GroundPath]:
	get:
		return board.routes.slice(first_portal, first_portal + open_portals)
## Une vague de campagne sans élimination ne verse ni prime ni rente.
var wave_defended: bool:
	get:
		return not auto_won and current_wave != null and (not level.roster or current_wave.kills > 0)
var full_victory: bool:
	get:
		return wave == waves.size() and not auto_won

var gold: int:
	get:
		return wallet.balance
var towers: Array[TowerState]:
	get:
		return _shop.towers
var wrecks: Dictionary[int, TowerDefinition]:
	get:
		return _shop.wrecks
var needs_gold: bool:
	get:
		return _shop.needs_gold(wave > 0)
var opening_missing: int:
	get:
		return _shop.opening_missing(wave > 0)
var fallback_tower: String:
	get:
		return _shop.fallback_tower
var tower_spending: int:
	get:
		return _shop.spent
var projectiles: Array[Projectile]:
	get:
		return _combat.projectiles
var delayed_sources: Dictionary[int, TowerState]:
	get:
		return _combat.effects.sources
var ground_zones: Array[Dictionary]:
	get:
		return _combat.effects.ground_zones
var acid_zones: Array[Dictionary]:
	get:
		return _combat.effects.acid_zones
var active_abilities: Array[Dictionary]:
	get:
		return _combat.abilities.casts

func _init(definition: LevelDefinition, layout: BoardLayout, campaign: CampaignData,
		funds: GoldWallet = null, city: CityState = null) -> void:
	level = definition
	catalog = level.towers
	species_by_id = campaign.species
	board = layout
	life = level.start_life
	wallet = funds if funds else GoldWallet.new(level.start_gold)
	_city = city if city else CityState.new(campaign)
	_shop = TowerShop.new(level, board, events, wallet, _city)
	_combat = Combat.new(board.route, events, board.bounds, board.routes)
	for spec in level.waves:
		waves.append(WaveRun.new(spec))
	events.killed.connect(_on_killed)
	events.built.connect(_refresh_constellations.unbind(1))
	events.sold.connect(_refresh_constellations.unbind(2))
	_city.skins.tower_skins_changed.connect(_refresh_constellations)
	_city.research.equipment_restored.connect(_refresh_constellations)
	_refresh_constellations()

func _refresh_constellations() -> void:
	var routes := open_routes
	if board.exclusive_portal >= 0:
		_combat.set_routes(routes)
	constellations.refresh(routes, towers, _city)

func portal_open(index: int) -> bool:
	return index >= first_portal and index < first_portal + open_portals

func build_cost(definition: TowerDefinition) -> int:
	return _shop.build_cost(definition, wave > 0)

func can_build(definition: TowerDefinition) -> bool:
	return ongoing and _shop.can_build(definition, wave > 0)

func tower_radius(kind: String, rank: int) -> float:
	return _city.tower_radius(level.tower(kind), rank)

func build(index: int, kind: String) -> bool:
	return ongoing and _shop.build(index, kind, time, wave > 0)

func broken_tower(index: int) -> TowerDefinition:
	return _shop.broken_tower(index)

func is_broken(index: int) -> bool:
	return _shop.broken_tower(index) != null

func has_free_slot() -> bool:
	return _shop.has_free_slot()

func repair_cost(index: int) -> int:
	return _shop.repair_cost(index)

func can_repair(index: int) -> bool:
	return ongoing and _shop.can_repair(index)

func repair(index: int) -> bool:
	return ongoing and _shop.repair(index, time)

func improve(index: int, choice := "") -> bool:
	return ongoing and _shop.improve(index, time, choice)

var can_sell: bool:
	get:
		return state == "ready"

func refund(index: int) -> int:
	return _shop.refund(index, wave > 0)

func sell(index: int) -> bool:
	return can_sell and _shop.sell(index, wave > 0)

## Les modules sont figés pour une vague. Une paire identique au modèle
## retire la personnalisation du socle, quel que soit le montage modifié.
func equip_module(model: String, slot: int, id: String, local: TowerState = null) -> bool:
	if state == "wave" or slot < 0 or slot >= _city.module_slots(model):
		return false
	var research := _city.research
	if not _city.can_build_tower(model) or not research.can_fit(model, id):
		return false
	if local and (not ongoing or local.definition.id != model or local not in towers):
		return false
	var pair := (local.modules if local else research.loadout(model)).duplicate()
	if pair[slot] != id and id in pair:
		return false
	if id in Research.CONSTELLATIONS and pair[slot] != id:
		var assigned := research.assigned_model(id)
		if (assigned and assigned != model) or id in constellations.bearers:
			return false
	pair[slot] = "" if pair[slot] == id else id
	if local:
		local.custom_modules = PackedStringArray() if pair == research.loadout(model) else pair
	else:
		research.equipment[model] = pair
		for tower in towers:
			if tower and tower.definition.id == model and tower.custom_modules == pair:
				tower.custom_modules.clear()
	_refresh_constellations()
	return true

func launch() -> bool:
	if state != "ready" or wave >= waves.size() or board.route.length <= 0.0:
		return false
	if auto_victory:
		wave += 1
		auto_won = true
		_shop.reset_discounts()
		state = "won"
		events.finished.emit(true)
		return true
	_refresh_constellations()
	for tower in towers:
		if tower:
			tower.prepare_wave(time)
	_combat.effects.start_wave()
	wave += 1
	state = "wave"
	events.launched.emit(wave)
	return true

func _create(species: Species, power: float, distance: float, route: GroundPath) -> MobState:
	_serial += 1
	var mob := MobState.new(_serial, species, power, time, Vector2.ZERO)
	mob.place(route, distance)
	mobs.append(mob)
	return mob

func _spawn(species: Species, power: float, index: int) -> void:
	# Les renforts n’avancent pas la rotation. Le calendrier reste commun.
	var mob := _create(species, power, 0, board.routes[first_portal + index % open_portals])
	var spec := current_wave.definition
	mob.armor = spec.armor
	mob.momentum_armor = spec.momentum_armor
	mob.haste += spec.haste_percent * .01
	mob.regen = roundi(mob.max_hp * spec.regen_percent * .001)
	mob.next_regen = time + .1
	Encounters.enter(self, mob)
	events.spawned.emit(mob)

func reinforce(species: Species, distance: float, source: MobState = null, spacing := 0.0) -> MobState:
	var mob := _create(species, current_wave.definition.power, distance, source.route if source else board.routes[first_portal])
	mob.summoned = true
	# Seuls les suivants et les bourgeons disparaissent avec leur porteur.
	if spacing > 0 or species.id == "bourgeon":
		mob.leader = source
	mob.twin = species.id == "duolys" and mob.leader != null
	mob.spacing = spacing
	if not mob.twin:
		current_wave.reinforcements += 1
	events.spawned.emit(mob)
	return mob

func _on_killed(mob: MobState) -> void:
	var payout := mob.loot + mob.stolen
	wallet.credit(payout)
	current_wave.income += payout
	defeated += 1
	current_wave.kills += 1
	current_wave.resolved += 1
	match mob.species.id:
		"transporteur", "fourgon":
			# Les passagers ne peuvent pas subir le coup qui ouvre la coque.
			_opened.append(mob)
		"wagon":
			if mob.leader:
				mob.leader.charges -= 1

func retire(mob: MobState) -> void:
	mob.hp = 0
	current_wave.resolved += 1

func _arrive(mob: MobState) -> void:
	if mob.returning:
		retire(mob)
		return
	match mob.species.id:
		"chapardeur":
			Encounters.steal(self, mob)
			return
		"fourgon":
			retire(mob)
			Encounters.passengers(self, mob, true)
			return
	life = maxi(0, life - mob.species.hurt)
	retire(mob)
	events.leaked.emit(mob)
	if life == 0:
		last_leak = mob.species
		state = "lost"
		events.finished.emit(false)

func _end_wave() -> void:
	_shop.reset_discounts()
	delayed_sources.clear()
	for tower in towers:
		if tower:
			tower.counters.erase("ring_width")
			tower.counters.erase("mines")
			tower.counters.erase("isolated")
			tower.counters.erase("burst")
			tower.counters.erase("backup")
			tower.counters.erase("combined")
			tower.counters.erase("rings")
	acid_zones.clear()
	projectiles.clear()
	active_abilities.clear()
	# Sans défense, laisser passer la première vague puis relancer ne doit
	# pas produire l’intégralité de la rente de l’archipel.
	var defended := wave_defended
	var reward := current_wave.definition.reward if defended else 0
	current_wave.city_income = _city.income_per_wave * current_wave.definition.city_payments if defended else 0
	var payout := reward + current_wave.city_income
	wallet.credit(payout)
	current_wave.income += payout
	if wave == waves.size():
		state = "won"
		events.finished.emit(true)
	else:
		state = "ready"
		_refresh_constellations()
		events.cleared.emit(wave, reward)

func step(dt: float) -> void:
	if not ongoing:
		return
	time += dt
	for tower in towers:
		if tower:
			tower.cooldown = maxf(0.0, tower.cooldown - dt)
			if state != "wave" and tower.boosted_until <= time:
				tower.boosted_until = 0.0
	if state != "wave":
		return
	current_wave.advance(dt, _spawn)
	# Y compris au premier pas après une apparition, un achat ou une vente.
	_combat.apply_wind(mobs, towers)
	_combat.abilities.begin_motion(mobs, time)
	var thread_active := constellations.partner != null
	if thread_active:
		# Le fil peut tuer et déclencher des réactions avant l’arrivée à la serre.
		_combat.time = time
		_combat.effects.set_context(board.routes[first_portal], mobs, towers, time)
	# Les naissances de ce pas commencent à avancer au pas suivant.
	for i in mobs.size():
		var mob := mobs[i]
		if mob.hp <= 0 or (mob.summoned and mob.species.id in ["filou", "chapardeur"] and time < mob.ready_at):
			continue
		var start := mob.position
		var jumping := thread_active and mob.phase == "jump"
		mob.advance(mob.route, dt, time)
		if mob.hp <= 0:
			continue
		_combat.abilities.constrain(mob, dt, time)
		if thread_active:
			if jumping or mob.phase == "jump":
				constellations.cross_jump(_combat, mob, start)
			else:
				constellations.cross(_combat, mob, mob.previous_distance)
			if mob.hp <= 0:
				continue
		Encounters.update(self, mob)
		if mob.hp > 0 and (mob.distance <= 0 if mob.returning else mob.remaining <= 0):
			_arrive(mob)
			if not ongoing:
				return
	Encounters.fields(self)
	_combat.resolve(dt, time, mobs, towers)
	for mob in _opened:
		Encounters.passengers(self, mob, false)
	_opened.clear()
	var preceding_wagon: MobState
	for mob in mobs:
		if mob.leader and mob.leader.hp <= 0 and mob.hp > 0:
			retire(mob)
		if mob.species.id == "wagon" and mob.hp > 0:
			if preceding_wagon and preceding_wagon.leader == mob.leader:
				mob.link_position = preceding_wagon.position
			preceding_wagon = mob
	for i in range(mobs.size() - 1, -1, -1):
		if mobs[i].hp <= 0:
			mobs.remove_at(i)
	if current_wave.resolved == current_wave.size and mobs.is_empty():
		_end_wave()

func capture_state() -> Dictionary:
	var data := _progress()
	if auto_won:
		data.auto_won = true
	data.shop = _shop.capture_state()
	data.merge(_combat.capture_state())
	return data

func _progress() -> Dictionary:
	return {
		"state": state, "life": life, "time": time, "wave": wave, "defeated": defeated,
		"_serial": _serial,
	}

func restore_state(data: Variant) -> bool:
	if not StateFields.accepts(data, _progress()):
		return false
	if data.has("auto_won") and not data.auto_won is bool:
		return false
	var won_automatically: bool = data.get("auto_won", false)
	if won_automatically and data.state != "won":
		return false
	if data.state not in ["ready", "wave", "won"] or data.life <= 0 or data.life > level.start_life:
		return false
	if not _shop.restore_state(data.get("shop")):
		return false
	state = data.state
	life = data.life
	time = data.time
	wave = data.wave
	defeated = data.defeated
	_serial = data._serial
	auto_won = won_automatically
	return true

## Le numéro ne prend son sens qu’après conversion des anciens calendriers.
func valid_wave() -> bool:
	match state:
		"ready": return wave >= 0 and wave < waves.size()
		"wave": return wave > 0 and wave <= waves.size()
		"won": return (wave > 0 and wave <= waves.size()) if auto_won else wave in [1, waves.size()]
	return false

func restore_tower(slot: int, definition: TowerDefinition, build_id: int) -> TowerState:
	return _shop.create_tower(slot, definition, build_id)

func restore_wrecks(restored: Dictionary[int, TowerDefinition]) -> void:
	_shop.wrecks = restored

## Réinstaller les liens du combat après avoir reconstruit les acteurs.
func restore_combat(data: Dictionary, casts: Variant) -> bool:
	if not _combat.restore_state(data, casts, board):
		return false
	_combat.time = time
	_refresh_constellations()
	for mob in mobs:
		if mob.inhibited_until > time:
			_combat.watch_inhibition(mob, towers)
	_combat.apply_wind(mobs, towers)
	return true

## Appliquer les remboursements seulement après validation de toute la partie.
func refund_removed_slots(amount: int) -> void:
	if amount > 0:
		wallet.credit(amount)
		_shop.spent -= amount
