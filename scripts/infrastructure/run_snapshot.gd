extends RefCounted
## Instantané de la simulation, sans ressources ni références aux nœuds de la scène.
## Les identifiants relient aussi les projectiles aux tours vendues et aux cibles éliminées.

const LayoutSnapshot := preload("layout_snapshot.gd")
const STABLE_LAYOUT := 4
const VERSION := STABLE_LAYOUT
const CONTINUOUS_WAVES := 3
# Les parties en version 3 sur les anciens tracés avaient déjà les vagues
# continues. Les identifiants restent stables même si la campagne change d’ordre.
# Pour chaque niveau, le nombre de socles identifie les longueurs par portail.
const PREVIOUS_ROUTES := {
	"niveau_1": {9: [3188.7947]},
	"niveau_2": {11: [4494.8517]},
	"niveau_3": {12: [2204.2441, 2241.2597]},
	"niveau_huit": {12: [2543.5199, 2543.5198]},
	"niveau_croissant": {13: [2079.3497, 2007.6498, 2278.4867]},
	"niveau_4": {11: [5280.3934]},
	"niveau_5": {9: [2961.3677, 3232.2008]},
	"niveau_6": {16: [3952.1788, 3604.6886]},
	"niveau_farandole": {15: [2220.9244, 2068.4386, 1847.914]},
	"niveau_chene": {14: [2483.084, 2411.457, 1823.2753]},
	"niveau_7": {12: [2801.4442, 2880.0414]},
	"niveau_8": {16: [2425.4703, 2546.0643]},
	"niveau_9": {16: [2514.5901, 2366.9696, 2389.2736]},
	"niveau_sablier": {14: [2941.5337, 2941.5335, 2826.4236]},
	"niveau_eclair": {13: [2216.3113, 2239.1939, 2944.4833]},
	"niveau_10": {12: [2257.7247, 2235.8341]},
	"niveau_11": {16: [3727.9223, 3376.2903]},
	"niveau_12": {14: [2824.0532, 2869.0515, 2739.7231]},
	"niveau_cristaux": {14: [2678.3724, 2678.3726, 2096.223]},
	"niveau_fissure": {16: [1721.3149, 1721.3149, 1556.2204, 1513.5751]},
	"niveau_13": {13: [2376.6342, 2376.6344]},
	"niveau_14": {14: [2425.6966, 2425.6966, 1861.9301]},
	"niveau_15": {16: [2399.8993, 2223.9671, 1978.5656]},
	"niveau_coeur": {15: [2561.2257, 2561.2258, 2350.4691]},
	"niveau_lotus": {15: [1857.153, 1857.153, 1803.668, 1803.6678]},
	"niveau_16": {
		15: [1897.2789, 1897.2788, 2158.7356],
		30: [4472.7241, 4472.7246, 4386.8223],
	},
	"niveau_17": {17: [2109.9853, 2236.2985, 1956.9925]},
	"niveau_herse": {16: [1875.3624, 1875.3625, 1654.1407, 1654.1408]},
	"niveau_sceau": {16: [2313.7991, 2313.799, 1730.3292, 1730.3293]},
	"niveau_18": {17: [1616.7642, 1616.7647, 1467.5407, 1467.5407]},
}
# Distances au sol des anciennes pistes. Les versions 1 et 2 ne sauvegardaient
# que la distance déjà parcourue, sans la longueur de l’itinéraire.
const OLD_LENGTHS := [
	[3188.79], [4494.85], [2955.4, 2410.82], [4406.26, 2543.62], [6480.67, 5146.2, 3192.78],
	[5280.39], [8720.34, 6957.91], [8555.35, 6040.39], [5605.72, 2037.33, 3894.6], [5025.61, 3878.11, 2917.24],
	[4641.85, 4114.38], [6256.07, 2198.29], [4988.98, 4915.49, 4010.13], [6220.47, 4973.53, 2698.87], [5736.67, 3908.87, 3048.46],
	[4521.1, 3757.4], [5406.82, 3743.05], [6258.19, 4552.46, 3692.15], [5771.83, 4855.01, 5626.21], [6357.29, 6640.99, 5473.99, 4605.58],
	[2492.36, 1489.08], [3735.63, 3668.38, 2029.74], [4827.75, 4333.26, 3744.74], [5901.19, 4118.56, 5702.41], [6698.54, 6259.76, 5014.85, 3992.73],
	[3040.42, 3070.44, 1598.53], [5830.88, 5019.56, 2283.65], [4877.36, 4659.7, 2026.65, 1587.97], [8107.16, 7755.87, 6412.54, 2233.86], [7136.68, 5865.96, 5241.82, 3820.03],
]
const GAME_FIELDS := [&"state", &"life", &"time", &"wave", &"defeated", &"_serial"]
const WAVE_FIELDS := [&"resolved", &"reinforcements", &"theft_left", &"last_jump_roll",
	&"kills", &"income", &"city_income", &"_elapsed", &"_next"]
const TOWER_FIELDS := [&"level", &"paid", &"cooldown", &"priority", &"prioritize_strategic",
	&"aim", &"shot_aim", &"last_shot", &"changed_at", &"custom_modules", &"counters",
	&"fitted", &"discount", &"charge_damage"]
const MOB_FIELDS := [&"hp", &"max_hp", &"distance", &"position", &"angle", &"spawned_at", &"last_hit",
	&"slow", &"phase", &"phase_end", &"ready_at", &"charges", &"returning", &"stolen", &"boosted",
	&"disabled_until", &"inhibited_until", &"armor", &"momentum_armor", &"haste", &"regen", &"next_regen",
	&"healed_at", &"marks", &"speed_now", &"injured", &"previous_distance", &"_speed_limit_until",
	&"glide", &"jump_height", &"shortcut", &"_buried_hp", &"_heading", &"_slows", &"spacing",
	&"link_position", &"summoned"]
const SHOT_FIELDS := [&"aim", &"position", &"damage", &"radius", &"elapsed", &"reach", &"shot_distance", &"duration"]
const CHECKPOINT_FIELDS := [&"_gold", &"_buildings", &"_research", &"_active_study", &"_studies",
	&"_modules", &"_equipment", &"_factory", &"_owned", &"_equipped", &"_pilot_outfits"]
const SHOP_FIELDS := [&"spent", &"_bulk"]
const EFFECT_FIELDS := [&"_echoes", &"_acid", &"_pools"]

static func _capture(object: Object, fields: Array) -> Dictionary:
	var data := {}
	for field in fields:
		var value: Variant = object.get(field)
		data[field] = value.duplicate(true) if value is Dictionary or value is Array else value
	return data

static func _restore(object: Object, data: Variant, fields: Array) -> bool:
	if not data is Dictionary:
		return false
	for field in fields:
		if not data.has(field) or typeof(data[field]) != typeof(object.get(field)):
			return false
	for field in fields:
		var value: Variant = data[field]
		object.set(field, value.duplicate(true) if value is Dictionary or value is Array else value)
	return true

static func _mob_id(mob: MobState, mobs: Dictionary) -> int:
	if not mob:
		return 0
	if not mobs.has(mob.id):
		var data := _capture(mob, MOB_FIELDS)
		# La contribution du vent se recalcule depuis les tours restaurées.
		data.slow = mob.timed_slow
		mobs[mob.id] = data
		data.species = mob.species.id
		data.portal = mob.route.portal
		data.twin = mob.twin
		data.leader = _mob_id(mob.leader, mobs)
		data.shield = _mob_id(mob.shield, mobs)
	return mob.id

static func _tower_id(tower: TowerState, towers: Dictionary, mobs: Dictionary) -> int:
	if not tower:
		return 0
	var id := tower.get_instance_id()
	if not towers.has(id):
		var data := _capture(tower, TOWER_FIELDS)
		towers[id] = data
		data.slot = tower.slot
		data.model = tower.definition.id
		data.specialization = tower.specialization
		data.kills = tower.kills
		data.boosted_until = tower.boosted_until
		data.ability_ready_at = tower.ability_ready_at
		data.target = _mob_id(tower.target, mobs)
		data.second_target = _mob_id(tower.second_target, mobs)
	return id

static func capture(session: GameSession) -> Dictionary:
	var game := session.game
	var data := _capture(game, GAME_FIELDS)
	data.version = VERSION
	data.layout = LayoutSnapshot.capture(game.board)
	data.speed = session.speed
	data.checkpoint = _capture(session._checkpoint, CHECKPOINT_FIELDS)
	data.waves = []
	for wave in game.waves:
		data.waves.append(_capture(wave, WAVE_FIELDS))
	data.mobs = {}
	data.active_mobs = []
	for mob in game.mobs:
		data.active_mobs.append(_mob_id(mob, data.mobs))
	data.towers = {}
	data.slots = []
	for tower in game.towers:
		data.slots.append(_tower_id(tower, data.towers, data.mobs))
	data.projectiles = []
	for shot in game.projectiles:
		var saved := _capture(shot, SHOT_FIELDS)
		saved.blaze = shot.blaze
		saved.crushing = shot.crushing
		saved.source = _tower_id(shot.source, data.towers, data.mobs)
		saved.target = _mob_id(shot.target, data.mobs)
		data.projectiles.append(saved)
	data.shop = _capture(game._shop, SHOP_FIELDS)
	data.barrage = game._combat._barrage.state
	data.effects = _capture(game._combat.effects, EFFECT_FIELDS)
	data.abilities = game.active_abilities.duplicate(true)
	data.run_stats = session.achievements.capture_run()
	return data

static func resume(session: GameSession, level: LevelDefinition, board: BoardLayout, data: Variant) -> bool:
	if not data is Dictionary or data.get("version") not in [1, 2, 3, VERSION]:
		return false
	if not board.validation_error(level).is_empty():
		return false
	# Reconstruire sans transactions ni événements, puis relier la scène à la partie complète.
	var game := Simulation.new(level, board, session.wallet, session.city)
	if not _restore(game, data, GAME_FIELDS) or not _restore(game._shop, data.get("shop"), SHOP_FIELDS):
		return false
	if game.state not in ["ready", "wave", "won"] or game.life <= 0 or game.life > level.start_life:
		return false
	if not data.get("waves") is Array:
		return false
	if data.version == 1 and level.roster:
		if not _resume_single_portal(game, data.waves):
			return false
	else:
		if data.waves.size() != game.waves.size():
			return false
		for i in game.waves.size():
			var wave := game.waves[i]
			if not _restore(wave, data.waves[i], WAVE_FIELDS) or wave._next < 0 or wave._next > wave._species.size():
				return false
	if game.wave < 0 or game.wave > game.waves.size() or (game.state == "wave" and game.wave == 0) \
			or (game.state == "ready" and game.wave == game.waves.size()) \
			or (game.state == "won" and game.wave not in [1, game.waves.size()]):
		return false
	if data.version < CONTINUOUS_WAVES and level.roster and game.state == "wave":
		_retime(game.current_wave, data.version)
	var checkpoint := LevelCheckpoint.new(session.wallet, session.city, session.collection)
	if not _restore(checkpoint, data.get("checkpoint"), CHECKPOINT_FIELDS):
		return false
	var layout := LayoutSnapshot.new()
	if not _restore_actors(game, data, layout) or not _restore(game._combat.effects, data.get("effects"), EFFECT_FIELDS):
		return false
	if not game._combat.abilities.restore(layout.restore_casts(data.get("abilities", []), board), board):
		return false
	if game.state == "won" and game.wave < game.waves.size() and (game.current_wave.resolved != game.current_wave.size or not game.mobs.is_empty()):
		return false
	game._combat.time = game.time
	game._combat.apply_wind(game.mobs, game.towers)
	game._combat._barrage.state = data.get("barrage", game._combat._barrage.state)
	# Un socle réellement retiré libère son investissement une fois la partie validée.
	if layout.refund > 0:
		game.wallet.credit(layout.refund)
		game._shop.spent -= layout.refund
	_retire_hidden_towers(game)
	session.achievements.restore_run(data.get("run_stats"), game)
	session.start(level, board, game, checkpoint, clampi(data.get("speed", 1), 1, GameSession.MAX_SPEED))
	return true

## Seulement après validation complète de la partie. Le socle est libéré à son
## prix payé, y compris les rangs, et les achats de la ville restent acquis.
static func _retire_hidden_towers(game: Simulation) -> void:
	for tower in game.towers:
		if tower and tower.definition.id in CityState.HIDDEN_TOWERS:
			game._shop.sell(tower.slot, false)
	for i in range(game.projectiles.size() - 1, -1, -1):
		if game.projectiles[i].source.definition.id in CityState.HIDDEN_TOWERS:
			game.projectiles.remove_at(i)
	if "acide" in CityState.HIDDEN_TOWERS:
		# Les anciennes flaques acides ne comportaient aucun attribut « fire ».
		for i in range(game.ground_zones.size() - 1, -1, -1):
			if not game.ground_zones[i].get("fire", false):
				game.ground_zones.remove_at(i)

## Les sauvegardes à douze vagues utilisaient les formations 0 à 10 puis la finale.
## Conserver les dépenses, les gains réels et les ennemis déjà présents sur la piste.
static func _resume_single_portal(game: Simulation, saved: Array) -> bool:
	var active := game.state == "wave"
	var cleared := game.wave - int(active)
	if saved.size() != 12 or cleared < 0 or cleared > 12 or (cleared == 12 and game.state != "won"):
		return false
	if game.state == "won" and game.wave not in [1, 12]:
		return false
	var schedule: Array = BiomeRoster.SCHEDULES[(game.level.number - 1) % 5]
	var finished := schedule.bsearch(cleared)
	if cleared == 12 or (active and cleared == 11):
		finished = game.waves.size() - int(active)
	game.wave = finished + int(active)
	for i in finished:
		var past := game.waves[i]
		past._next = past._species.size()
		past.resolved = past.size
	for i in cleared:
		var past := game.waves[mini(schedule.bsearch(i), finished - 1)]
		if not saved[i] is Dictionary or not saved[i].get("income") is int or not saved[i].get("city_income") is int:
			return false
		past.income += saved[i].income
		past.city_income += saved[i].city_income
	if active:
		var wave := game.current_wave
		if not _restore(wave, saved[cleared], WAVE_FIELDS) or wave._next < 0:
			return false
		if wave._next > wave._species.size():
			return false
	return true

## Reprendre juste après le dernier départ. Le boss ne doit être ni sauté ni rejoué.
static func _retime(wave: WaveRun, version: int) -> void:
	if wave.boss:
		var groups := wave.definition.groups
		var offset := floori(wave._species.size() / 3.0) * 2
		var old_boss := offset + floori((groups[0].count + groups[1].count) / 3.0)
		var new_boss := wave._species.find(wave.boss)
		var next := wave._next + (offset if version == 1 else 0)
		if next > old_boss:
			next = maxi(next, new_boss + 1)
		else:
			next = mini(next, new_boss)
		wave.resolved += next - wave._next
		wave._next = next
	if wave._next > 0:
		wave._elapsed = wave._times[wave._next - 1]

static func _restore_actors(game: Simulation, data: Dictionary, layout: LayoutSnapshot) -> bool:
	if not data.get("mobs") is Dictionary or not data.get("towers") is Dictionary \
			or not data.get("active_mobs") is Array or not data.get("slots") is Array \
			or not data.get("projectiles") is Array:
		return false
	var count: int = data.slots.size()
	if data.version >= STABLE_LAYOUT:
		if not layout.match_board(data.get("layout"), game.board, count):
			return false
	else:
		# Versions 1 à 3, indices historiques de la campagne.
		layout.slots = PackedInt32Array(range(count))
		layout.portals = PackedInt32Array(range(game.board.routes.size()))
	if data.version < STABLE_LAYOUT and count != game.towers.size():
		var previous: Dictionary = PREVIOUS_ROUTES.get(game.level.id, {})
		if count > game.towers.size() or not previous.has(count):
			return false
		layout.lengths = previous[count]
	if data.version < CONTINUOUS_WAVES and game.level.roster:
		var number := game.level.number
		if number < 1 or number > OLD_LENGTHS.size():
			return false
		layout.lengths = OLD_LENGTHS[number - 1]
	var species := Bestiary.species_by_id.duplicate()
	for wave in game.waves:
		for group in wave.definition.groups:
			species[group.species.id] = group.species
	var mobs := {}
	for id in data.mobs:
		var saved: Variant = data.mobs[id]
		if not saved is Dictionary or not species.has(saved.get("species")):
			return false
		var mob := MobState.new(id, species[saved.species], 1.0, game.time, Vector2.ZERO)
		var portal: Variant = 0 if data.version == 1 else saved.get("portal")
		if not portal is int or portal < 0 or portal >= layout.portals.size():
			return false
		var current := layout.portals[portal]
		if current < 0 or current >= game.open_portals:
			return false
		mob.route = game.board.routes[current]
		if not _restore(mob, saved, MOB_FIELDS):
			return false
		if data.version >= STABLE_LAYOUT:
			layout.restore_marks(mob.marks)
		if not layout.lengths.is_empty() and portal >= layout.lengths.size():
			return false
		if not layout.lengths.is_empty() and layout.lengths[portal] > 0.0:
			var ratio: float = mob.route.length / layout.lengths[portal]
			mob.previous_distance *= ratio
			mob.shortcut *= ratio
			mob.place(mob.route, mob.distance * ratio)
			if mob.phase == "jump":
				mob._jump(game.time)
		mobs[id] = mob
	for id in mobs:
		var mob: MobState = mobs[id]
		var saved: Dictionary = data.mobs[id]
		mob.leader = mobs.get(saved.get("leader"))
		mob.shield = mobs.get(saved.get("shield"))
		mob.twin = saved.get("twin", false)
		if mob.twin and (not mob.leader or mob.leader == mob or mob.leader.twin):
			return false
	for id in data.active_mobs:
		if not mobs.has(id):
			return false
		game.mobs.append(mobs[id])
	var towers := {}
	for id in data.towers:
		var saved: Variant = data.towers[id]
		if not saved is Dictionary or not saved.get("slot") is int or not saved.get("model") is String:
			return false
		var slot: int = saved.slot
		var definition := game.level.tower(saved.model)
		if not definition or slot < 0 or slot >= data.slots.size():
			return false
		var target := layout.slots[slot]
		var point := game.board.slots[target] if target >= 0 else Vector2.ZERO
		var tower := TowerState.new(target, point, definition, game._city)
		if not _restore(tower, saved, TOWER_FIELDS) or tower.level < 0 or tower.level >= definition.ranks.size():
			return false
		var choice: Variant = saved.get("specialization", "")
		if not choice is String or (choice != "" and choice not in tower.rank.specializations):
			return false
		tower.specialization = choice
		if not saved.get("kills", 0) is int or saved.get("kills", 0) < 0 or not saved.get("boosted_until", 0.0) is float:
			return false
		tower.kills = saved.get("kills", 0)
		tower.boosted_until = saved.get("boosted_until", 0.0)
		if not saved.get("ability_ready_at", 0.0) is float:
			return false
		tower.ability_ready_at = saved.get("ability_ready_at", 0.0)
		tower.target = mobs.get(saved.get("target"))
		tower.second_target = mobs.get(saved.get("second_target"))
		towers[id] = tower
	for i in data.slots.size():
		var tower: TowerState = towers.get(data.slots[i])
		if data.slots[i] != 0 and (not tower or data.towers[data.slots[i]].slot != i):
			return false
		if layout.slots[i] >= 0:
			game.towers[layout.slots[i]] = tower
		elif tower:
			if tower.paid < 0:
				return false
			layout.refund += tower.paid
	# Les marques différées retrouvent la tour d’origine, même entre deux tirs.
	for mob: MobState in mobs.values():
		for key in ["freezer", "trap_owner", "burst_owner", "charge_owner"]:
			if mob.marks.has(key):
				var owner: TowerState = towers.get(mob.marks[key])
				mob.marks[key] = owner.get_instance_id() if owner else 0
		if mob.inhibited_until > game.time:
			game._combat.watch_inhibition(mob, game.towers)
	for saved in data.projectiles:
		if not saved is Dictionary or not towers.has(saved.get("source")) or not mobs.has(saved.get("target")):
			return false
		var shot := Projectile.new(towers[saved.source], mobs[saved.target], 1.0)
		if not _restore(shot, saved, SHOT_FIELDS) or not saved.get("blaze", false) is bool:
			return false
		shot.blaze = saved.get("blaze", false)
		if not saved.get("crushing", false) is bool:
			return false
		shot.crushing = saved.get("crushing", false)
		if shot.source.slot >= 0:
			game.projectiles.append(shot)
	return true
