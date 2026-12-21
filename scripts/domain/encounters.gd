class_name Encounters
extends RefCounted
## Interactions entre créatures d’une vague. Les renforts sont créés au
## point où se produit l’action et ne rapportent jamais d’or supplémentaire.

const POM := preload("res://content/species/pom.tres")
const FILOU := preload("res://content/species/filou.tres")
const THIEF := preload("res://content/species/chapardeur.tres")
const SKATER := preload("res://content/species/glissou.tres")
const SEED := preload("res://content/species/renforts/pepin.tres")
const WORKER := preload("res://content/species/renforts/ouvrier.tres")
const WAGON := preload("res://content/species/renforts/wagon.tres")
const BUD := preload("res://content/species/renforts/bourgeon.tres")

const JUMP_VARIATION_SECONDS := 1.0
const MAX_LANDING_FRACTION := 0.85

static func _shortcut(game: Simulation, mob: MobState) -> Vector2:
	var length := mob.route.length
	var jump := game.level.shortcut * length
	var limit := length * MAX_LANDING_FRACTION
	if jump.x >= limit:
		return Vector2.ZERO
	jump.y = minf(jump.y, limit)

	# Tirage reproductible, indépendant du générateur des tours.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([game.level.id, game.wave, mob.id])
	var roll := rng.randf()
	# Si deux départs sont trop proches, déplacer le second d’une demi-plage.
	if absf(roll - game.current_wave.last_jump_roll) < 0.25:
		roll = fmod(roll + 0.5, 1.0)
	game.current_wave.last_jump_roll = roll

	# Garder au moins 90 % de l’approche prévue.
	# Décaler les deux points ensemble préserve la longueur de la boucle coupée.
	var spread := minf(mob.species.speed * JUMP_VARIATION_SECONDS, jump.x * 0.1)
	var offset := lerpf(-spread, minf(spread, limit - jump.y), roll)
	return jump + Vector2.ONE * offset

static func enter(game: Simulation, mob: MobState) -> void:
	match mob.species.id:
		"sautille":
			mob.shortcut = _shortcut(game, mob)
		"duolys":
			game.reinforce(mob.species, 0, mob, 82.0)
		"sirocco":
			for i in 2:
				game.reinforce(WAGON, 0, mob, 145.0 + 123.0 * i)
		"umbro":
			for i in 3:
				game.reinforce(POM, i * 58.0, mob)

static func _near(game: Simulation, a: MobState, b: MobState) -> bool:
	return a != b and b.hp > 0 and not b.species.boss and game.board.route.distance(a.position, b.position) <= MobState.FIELD_RADIUS

static func fields(game: Simulation) -> void:
	for mob in game.mobs:
		mob.shield = null
		mob.boosted = false
	for source in game.mobs:
		if source.species.id not in ["lampion", "boreole", "floe", "umbro"] or not source.field_active(game.time):
			continue
		for other in game.mobs:
			if not _near(game, source, other):
				continue
			match source.species.id:
				"lampion":
					other.boosted = true
				"boreole":
					if other.species.id != "boreole" and not other.shield:
						other.shield = source
				"floe":
					if other.species.id == "glissou":
						other.shield = source
				"umbro":
					if other.species.id == "pom":
						other.shield = source

static func _carillon(game: Simulation, source: MobState) -> void:
	if not source.charges or game.time < source.ready_at:
		return
	var rings := source.phase == "ring"
	if rings and game.time < source.phase_end:
		return
	for mob in game.mobs:
		if mob.hp < mob.max_hp and not mob.twin and mob.species.id != "carillon" and _near(game, source, mob):
			if not rings:
				source.phase = "ring"
				source.phase_end = game.time + 0.6
				return
			mob.heal(ceili(mob.max_hp * 0.24), game.time)
	if rings:
		source.charges -= 1
		source.phase = ""
		source.ready_at = game.time + 2.8

static func _floe(game: Simulation, mob: MobState, progress: float) -> void:
	if mob.phase == "signal":
		if game.time >= mob.phase_end:
			mob.phase = ""
		elif mob.ready_at <= game.time:
			for i in 3:
				game.reinforce(SKATER, mob.distance + i * 48.0, mob)
			mob.ready_at = INF
	elif mob.charges > 0 and progress >= (4 - mob.charges) * 0.23:
		mob.charges -= 1
		mob.phase = "signal"
		mob.ready_at = game.time + 0.65
		mob.phase_end = game.time + 2.2

static func _bud(game: Simulation, mob: MobState) -> void:
	if game.time >= mob.ready_at:
		if mob.phase == "bloom":
			game.retire(mob)
		else:
			mob.phase = "bloom"
			mob.ready_at = game.time + 0.35
			for i in 3:
				game.reinforce(POM, mob.distance + i * 39.0, mob)
	elif mob.phase == "" and game.time + 0.75 >= mob.ready_at:
		mob.phase = "opening"

static func update(game: Simulation, mob: MobState) -> void:
	var now := game.time
	if mob.is_disabled(now):
		return
	var progress := mob.distance / mob.route.length
	match mob.species.id:
		"moussu":
			if mob.charges > 0 and mob.hp < mob.max_hp and now >= mob.ready_at:
				if mob.phase != "flowers":
					mob.phase = "flowers"
					mob.phase_end = now + 0.55
				elif now >= mob.phase_end:
					mob.heal(ceili(mob.max_hp * 0.33), now)
					mob.charges -= 1
					mob.phase = ""
					mob.ready_at = now + 2.1
		"figue":
			if progress >= 0.5:
				game.retire(mob)
				for i in 3:
					game.receive_passenger(mob, game.reinforce(SEED, mob.distance + (i - 1) * 38.0, mob))
			elif progress >= 0.47:
				mob.phase = "opening"
		"ruchou":
			if now >= mob.ready_at:
				game.reinforce(WORKER, mob.distance, mob)
				mob.ready_at = now + 4.0
		"carillon":
			_carillon(game, mob)
		"floe":
			_floe(game, mob, progress)
		"azalee":
			if mob.charges > 0 and progress >= (4 - mob.charges) * 0.22:
				mob.charges -= 1
				game.reinforce(BUD, mob.distance, mob)
		"bourgeon":
			_bud(game, mob)
		"umbro":
			if mob.phase == "heal" and now >= mob.ready_at:
				mob.heal(ceili(mob.max_hp * 0.008), now)
				mob.ready_at = now + 0.75

static func steal(game: Simulation, mob: MobState) -> void:
	mob.stolen = mini(WaveRun.BAG_SIZE, mini(game.wallet.available, game.current_wave.theft_left))
	if game.wallet.withdraw(mob.stolen):
		game.current_wave.theft_left -= mob.stolen
		game.current_wave.income -= mob.stolen
	mob.returning = true
	mob.place(mob.route, mob.route.length)
	game.events.robbed.emit(mob)

static func passengers(game: Simulation, mob: MobState, arrived: bool) -> void:
	var thief := mob.species.id == "fourgon"
	for i in 2:
		var passenger := game.reinforce(THIEF if thief else FILOU, mob.distance, mob)
		# Même point de départ, léger décalage entre les deux sorties.
		passenger.ready_at = game.time + 0.32 * i
		if arrived:
			steal(game, passenger)
		game.receive_passenger(mob, passenger)
