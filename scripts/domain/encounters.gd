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

static func enter(game: Simulation, mob: MobState) -> void:
	match mob.species.id:
		"sautille":
			mob.shortcut = game.level.shortcut * game.board.route.length
		"duolys":
			game.reinforce(mob.species, 0, mob, 82.0)
		"sirocco":
			for i in 2:
				game.reinforce(WAGON, 0, mob, 145.0 + 123.0 * i)
		"umbro":
			for i in 3:
				game.reinforce(POM, i * 58.0)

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
				game.reinforce(SKATER, mob.distance + i * 48.0)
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
				game.reinforce(POM, mob.distance + i * 39.0)
	elif mob.phase == "" and game.time + 0.75 >= mob.ready_at:
		mob.phase = "opening"

static func update(game: Simulation, mob: MobState) -> void:
	var now := game.time
	var progress := mob.distance / game.board.route.length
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
					game.reinforce(SEED, mob.distance + (i - 1) * 38.0)
			elif progress >= 0.47:
				mob.phase = "opening"
		"ruchou":
			if now >= mob.ready_at:
				game.reinforce(WORKER, mob.distance)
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
	mob.stolen = mini(10, mini(game.gold, game.current_wave.theft_left))
	if game.wallet.spend(mob.stolen):
		game.current_wave.theft_left -= mob.stolen
		game.current_wave.income -= mob.stolen
	mob.returning = true
	mob.place(game.board.route, game.board.route.length)
	game.events.robbed.emit(mob)

static func passengers(game: Simulation, mob: MobState, arrived: bool) -> void:
	var thief := mob.species.id == "fourgon"
	for i in 2:
		var passenger := game.reinforce(THIEF if thief else FILOU, mob.distance)
		# Même point de départ, léger décalage entre les deux sorties.
		passenger.ready_at = game.time + 0.32 * i
		if arrived:
			steal(game, passenger)
