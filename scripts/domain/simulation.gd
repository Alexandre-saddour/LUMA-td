class_name Simulation
extends RefCounted
## Point d’entrée des règles. Le pilote choisit le pas de temps et gère la pause.

var level: LevelDefinition
var board: BoardLayout
var wallet: GoldWallet
var events := MatchEvents.new()
var waves: Array[WaveRun] = []
var mobs: Array[MobState] = []
var state := "ready"
var life: int
var time := 0.0
var wave := 0
var defeated := 0
var last_leak: Species
var _serial := 0
var _combat: Combat
var _shop: TowerShop
var _city: CityState

var ongoing: bool:
	get:
		return state == "ready" or state == "wave"
var current_wave: WaveRun:
	get:
		return waves[wave - 1] if wave > 0 else null
var gold: int:
	get:
		return wallet.balance
var towers: Array[TowerState]:
	get:
		return _shop.towers
var needs_gold: bool:
	get:
		return _shop.needs_gold
var projectiles: Array[Projectile]:
	get:
		return _combat.projectiles

func _init(definition: LevelDefinition, layout: BoardLayout, funds: GoldWallet = null, city: CityState = null) -> void:
	level = definition
	board = layout
	life = level.start_life
	wallet = funds if funds else GoldWallet.new(level.start_gold)
	_city = city if city else CityState.new()
	_shop = TowerShop.new(level, board, events, wallet, _city)
	_combat = Combat.new(board.route, events)
	for spec in level.waves:
		waves.append(WaveRun.new(spec))
	events.killed.connect(_on_killed)

func build_cost(definition: TowerDefinition) -> int:
	return _shop.build_cost(definition)

func tower_radius(kind: String, rank: int) -> float:
	return _city.tower_radius(level.tower(kind), rank)

func build(index: int, kind: String) -> bool:
	return ongoing and _shop.build(index, kind, time)

func improve(index: int) -> bool:
	return ongoing and _shop.improve(index, time)

func refund(index: int) -> int:
	return _shop.refund(index, wave > 0)

func sell(index: int) -> bool:
	return ongoing and _shop.sell(index, wave > 0)

func launch() -> bool:
	if state != "ready" or wave >= waves.size() or board.route.length <= 0.0:
		return false
	wave += 1
	state = "wave"
	events.launched.emit(wave)
	return true

func _spawn(species: Species, power: float) -> void:
	_serial += 1
	var mob := MobState.new(_serial, species, power, time, board.route.sample(0.0).origin)
	mobs.append(mob)
	events.spawned.emit(mob)

func _on_killed(mob: MobState) -> void:
	wallet.credit(mob.species.loot)
	current_wave.income += mob.species.loot
	defeated += 1
	current_wave.resolved += 1

func _leak(mob: MobState) -> void:
	life = maxi(0, life - mob.species.hurt)
	mob.hp = 0
	current_wave.resolved += 1
	events.leaked.emit(mob)
	if life == 0:
		last_leak = mob.species
		state = "lost"
		events.finished.emit(false)

func _end_wave() -> void:
	projectiles.clear()
	var reward := current_wave.definition.reward
	current_wave.shop_income = _city.income_per_wave
	var payout := reward + current_wave.shop_income
	wallet.credit(payout)
	current_wave.income += payout
	if wave == waves.size():
		state = "won"
		events.finished.emit(true)
	else:
		state = "ready"
		events.cleared.emit(wave, reward)

func step(dt: float) -> void:
	if not ongoing:
		return
	time += dt
	for tower in towers:
		if tower:
			tower.cooldown = maxf(0.0, tower.cooldown - dt)
	if state != "wave":
		return
	current_wave.advance(dt, _spawn)
	for mob in mobs:
		mob.advance(board.route, dt, time)
		if mob.distance >= board.route.length:
			_leak(mob)
			if not ongoing:
				return
	_combat.resolve(dt, time, mobs, towers)
	for i in range(mobs.size() - 1, -1, -1):
		if mobs[i].hp <= 0:
			mobs.remove_at(i)
	if current_wave.resolved == current_wave.size:
		_end_wave()
