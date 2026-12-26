extends RefCounted
## Une instance par combat. Les départs supplémentaires sont programmés
## une seule fois par cycle, indépendamment des impacts et des dégâts au sol.

const MINE_DELAY := 5.0
const MINE_LIMIT := 3
const MINE_TRIGGER := 45.0
const MINE_RADIUS := 100.0
const MINE_DAMAGE := 1.50
const ACID_RADIUS := 120.0
const ACID_DURATION := 3.0
const RELAY_WINDOW := 3.0
const BRAKE_DURATION := 1.2
const BRAKE_STRENGTH := .6885
const ISOLATED_POWER := .42
const RESERVE_POWER := 2.0
const STREAK_LIMIT := 6
const BURST_POWER := 1.35
const HEAVY_DELAY := .72
const WIDTH_STEP := .20
const WIDTH_LIMIT := 3

var route: GroundPath
var targets: Array[MobState]
var defenses: Array[TowerState]
var _now := 0.0
var acid_zones: Array[Dictionary] = []
var ground_zones: Array[Dictionary] = []
var sources: Dictionary[int, TowerState] = {}
var _explosions: Array[Dictionary] = []

func start_wave() -> void:
	acid_zones.clear()
	ground_zones.clear()
	sources.clear()

## Rang serré compte les voisins de la cible principale, même pour le Railgun.
func next_width(neighbors: int) -> float:
	return 1.0 + clampi(neighbors, 0, WIDTH_LIMIT) * WIDTH_STEP

func set_context(path: GroundPath, mobs: Array[MobState], towers: Array[TowerState], now: float) -> void:
	route = path
	targets = mobs
	defenses = towers
	_now = now

func advance(combat: Combat, path: GroundPath, mobs: Array[MobState], towers: Array[TowerState]) -> void:
	set_context(path, mobs, towers, combat.time)
	for mob in mobs:
		if not mob.targetable:
			continue
		if not mob.marks.is_empty():
			_tick(combat, mob)
	for i in range(acid_zones.size() - 1, -1, -1):
		if acid_zones[i].until <= _now:
			acid_zones.remove_at(i)
	for i in range(ground_zones.size() - 1, -1, -1):
		var pool := ground_zones[i]
		while pool.left > 0 and _now + .000001 >= pool.next:
			var source := owner(pool, "source")
			pool.next += .5
			pool.left -= 1
			area(combat, pool.point, pool.radius, pool.damage, null, source, false, pool.get("consumed", []))
			ignite(combat, pool.point)
			if not pool.left:
				ground_zones.remove_at(i)
	_detonate_mines(combat)

## Point de fusion avance les pulsations de cette victime uniquement.
## Le brasier garde sa durée et sa puissance pour tous les autres ennemis.
func fires_under(mob: MobState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for pool in ground_zones:
		if pool.left > 0 and mob.id not in pool.get("consumed", []) and route.distance(pool.point, mob.position) <= pool.radius:
			result.append(pool)
	return result

func idle(tower: TowerState, routes: Array[GroundPath]) -> void:
	if "M055" not in tower.fitted:
		return
	var state := tower.counters
	var mines: Array = state.get("mines", [])
	if mines.size() >= MINE_LIMIT:
		state.erase("mine_since")
		return
	if not state.has("mine_since"):
		state.mine_since = _now
		return
	while mines.size() < MINE_LIMIT and _now - state.mine_since >= MINE_DELAY - .000001:
		var spot := _mine_spot(tower, routes, mines)
		if is_nan(spot.x):
			break
		mines.append({"position": spot, "damage": roundi(tower.damage * MINE_DAMAGE)})
		state.mines = mines
		state.mine_since += MINE_DELAY
	if mines.size() >= MINE_LIMIT:
		state.erase("mine_since")

func _mine_spot(tower: TowerState, routes: Array[GroundPath], mines: Array) -> Vector2:
	var candidates: Array[Vector2] = []
	for route in routes:
		if route.length <= 0.0:
			continue
		var steps := maxi(2, ceili(route.length / 40.0))
		for i in steps + 1:
			var point := route.sample(route.length * i / steps).origin
			if route.distance(tower.position, point) <= tower.radius:
				candidates.append(point)
	if candidates.is_empty():
		return Vector2(NAN, NAN)
	var chosen := candidates[0]
	if mines.is_empty():
		var best := INF
		for point in candidates:
			var d := route.distance(tower.position, point)
			if d < best:
				best = d
				chosen = point
		return chosen
	var farthest := -1.0
	for point in candidates:
		var nearest := INF
		for mine in mines:
			nearest = minf(nearest, route.distance(point, mine.position))
		if nearest > farthest:
			farthest = nearest
			chosen = point
	return chosen

func _detonate_mines(combat: Combat) -> void:
	for tower in defenses:
		if not tower or not tower.counters.has("mines"):
			continue
		var mines: Array = tower.counters.mines
		for i in range(mines.size() - 1, -1, -1):
			var mine: Dictionary = mines[i]
			for mob in targets:
				if mob.targetable and route.distance(mob.position, mine.position) <= MINE_TRIGGER:
					mines.remove_at(i)
					var radius := MINE_RADIUS * tower.mastery
					combat.trigger_module(tower, "M055", mine.position, Vector2.INF, radius)
					BlastEffects.at(combat, tower, mine.position, radius, mine.damage)
					break

func _tick(combat: Combat, mob: MobState) -> void:
	var m := mob.marks
	if m.has("burn") and _now >= m.burn_next:
		if m.burn_next <= m.burn + .001:
			m.burn_next += .5
			ModuleImpact.burn_tick(combat, owner(m, "burn_owner"), mob, m.heat)
		else:
			m.erase("burn")
	if mob.targetable and _now < m.get("relay", 0.0):
		_try_brake(combat, mob)

func mark_relay(combat: Combat, tower: TowerState, mob: MobState) -> void:
	var m := mob.marks
	m.relay = _now + RELAY_WINDOW
	m.origin = tower.slot
	m.relay_owner = tower.build_id
	# Tester le recouvrement dès l'impact, avant que la cible ne quitte la zone.
	if not _try_brake(combat, mob):
		combat.trigger_module(tower, "M073", mob.position)

func _try_brake(combat: Combat, mob: MobState) -> bool:
	var m := mob.marks
	for tower in defenses:
		if not tower or (tower.slot == m.origin and tower.build_id == m.relay_owner):
			continue
		if route.distance(mob.position, tower.position) > tower.radius:
			continue
		m.erase("relay")
		var body := mob.leader if mob.twin else mob
		if body.species.slow_factor > 0:
			var end := _now + BRAKE_DURATION
			body.slow_down(BRAKE_STRENGTH, end)
			if not body.marks.has("brakes"):
				body.marks.brakes = {}
			body.marks.brakes[m.relay_owner] = end
			combat.trigger_module(owner(m, "relay_owner"), "M073", mob.position, tower.position)
		return true
	return false

func isolated(tower: TowerState) -> bool:
	for other in defenses:
		if other and other != tower and route.distance(other.position, tower.position) < 305:
			return false
	return true

## Le seuil vaut aussi pendant la recharge. La visée, les tirs et l’affichage
## utilisent le même groupe de cibles et le même voisinage au sol.
func track(tower: TowerState, first: MobState, nearby: Array[MobState]) -> void:
	var state := tower.counters
	var count := nearby.size()
	for id in tower.fitted:
		match id:
			"M008":
				state[id] = count >= 2
			"M100":
				state[id] = count >= 2 and isolated(tower) and next_target(nearby, nearby[0]) != null
				if not state[id] and state.has("rings"):
					state.rings.erase(id)
					state.rings.erase("combined")
			"M101":
				state[id] = count >= 2
				if count < 2:
					continue
				for other in defenses:
					if not other or other == tower:
						continue
					if other.definition.id == tower.definition.id:
						state[id] = false
						break
	if state.has("streaks"):
		# Chaque cible maintenue en joue garde sa propre série, même si
		# Tir double et Poste isolé inversent leur ordre de priorité.
		var side := next_target(nearby, first) if state.get("M100", false) else null
		for serial in state.streaks.keys():
			if first and first.id == serial or tower.second_target and tower.second_target.id == serial or side and side.id == serial:
				continue
			state.streaks.erase(serial)
		state.streak = state.streaks.values().max() if state.streaks else 0

func begin(tower: TowerState) -> void:
	var mods := tower.fitted
	if mods.is_empty():
		return
	var state := tower.counters
	state.shots = state.get("shots", 0) + 1
	if "M005" in mods:
		state.reserve = _now >= state.reserve_at
		state.reserve_at = _now + 3.0
	# Avec une salve, le tir qui suit l'obus lourd est à l'intérieur du cycle.
	if "M006" in mods:
		tower.cooldown *= 1.75
	if "M007" in mods:
		if not state.has("since"):
			state.since = _now
		tower.cooldown /= 1.0 + minf(.22, (_now - state.since) * .04)
	if Research.HARMONY in mods:
		tower.cooldown /= 1.0 + TowerState.HARMONY_PERCENT * .01 * TowerState.harmony_level(defenses)
	if state.get("M008", false):
		tower.cooldown *= 1.1
	if "M011" in mods and _now < state.get("grace", 0.0):
		tower.cooldown /= 1.2
	if "M013" in mods and "M006" not in mods and state.get("rounds", 0) % 2 == 0:
		tower.cooldown *= HEAVY_DELAY
	if state.get("M101", false):
		tower.cooldown /= 1.22

## Un cycle paie une seule recharge, mais chaque départ fait progresser
## les modules qui comptent les tirs.
func fired(tower: TowerState, target: MobState) -> void:
	var state := tower.counters
	if "M009" in tower.fitted or "M013" in tower.fitted:
		state.rounds = state.get("rounds", 0) + 1
	if "M003" in tower.fitted:
		if not state.has("streaks"):
			state.streaks = {}
		for mob in [target, tower.second_target]:
			if mob:
				state.streaks[mob.id] = mini(STREAK_LIMIT, state.streaks.get(mob.id, -1) + 1)
		state.streak = state.streaks.values().max()

func follow_up(tower: TowerState, first: MobState, nearby: Array[MobState], damage: int) -> void:
	var mods := tower.fitted
	if mods.is_empty():
		return
	var state := tower.counters
	var last := _now
	var comet := tower.definition.id == "comete"
	if state.get("M100", false):
		var second := next_target(nearby, first)
		if second:
			# Les projectiles se croisent en vol. Un intervalle plus long
			# distingue deux ondes de Givre ou deux directions de tir.
			var gap := .10 if comet else (.22 if tower.definition.id == "givre" else .15)
			last += minf(gap, tower.cooldown * (.20 if "M006" in mods else .40))
			state.isolated = {"at": last, "first": first.id, "second": second.id, "damage": roundi(damage * ISOLATED_POWER)}
	var partner := tower.second_target
	if "M006" in mods and (first.targetable or (partner and partner.targetable)):
		var gap := minf(.30, tower.cooldown * .40)
		if "M013" in mods and state.rounds % 2 == 1:
			gap *= HEAVY_DELAY
		last = _now + gap
		state.burst = {
			"at": last, "first": first.id if first.targetable else -1,
			"second": partner.id if partner and partner.targetable else -1, "damage": roundi(damage * BURST_POWER),
		}
	if "M005" in mods and state.reserve and (first.targetable or next_target(nearby, first)):
		var gap := minf(.10 if comet else .25, tower.cooldown * .25)
		state.backup = {"at": last + gap, "first": first.id, "second": -1, "damage": roundi(damage * RESERVE_POWER)}
		if "M006" in mods:
			state.backup.repeat_after = minf(.30, tower.cooldown * .25)
		elif state.has("isolated"):
			state.backup.mirror_after = state.isolated.at - _now
	elif state.has("isolated") and "M006" in mods:
		state.isolated.repeat_after = minf(.30, tower.cooldown * .40)

## Le quatrième tir combine les deux emplacements. Il est produit uniquement
## par un départ réussi, sans jamais remettre le même module en file.
func combine(tower: TowerState, shot: Dictionary, target: MobState, partner: MobState, nearby: Array[MobState]) -> void:
	if shot.has("repeat_after") and (target.targetable or (partner and partner.targetable)):
		tower.counters.combined = {"at": _now + shot.repeat_after, "first": target.id,
				"second": partner.id if partner else -1, "damage": roundi(shot.damage * BURST_POWER), "module": "M006"}
	elif shot.has("mirror_after"):
		var other := next_target(nearby, target)
		if other:
			tower.counters.combined = {"at": _now + shot.mirror_after, "first": target.id,
					"second": other.id, "damage": roundi(tower.damage * RESERVE_POWER * ISOLATED_POWER), "module": "M100"}

func refund_on_kill(combat: Combat, mob: MobState, now: float) -> void:
	for tower in defenses:
		if not tower or "M089" not in tower.fitted or now >= mob.marks.refunds.get(tower.build_id, 0.0):
			continue
		if tower.cooldown <= 0 or route.distance(tower.position, mob.position) > tower.radius:
			continue
		var gain := minf(.16, .43 - tower.counters.refund)
		if gain > 0:
			tower.counters.refund += gain
			tower.cooldown = maxf(0.0, tower.cooldown - tower.period * gain)
			combat.trigger_module(tower, "M089", tower.position, mob.position)

func next_target(nearby: Array[MobState], first: MobState) -> MobState:
	var result: MobState
	for other in nearby:
		if other.targetable and (not first or not other.shares_health(first)):
			if not result or other.remaining < result.remaining:
				result = other
	return result

## Un rayon de module est indépendant du projectile de la tour. Appliquer
## la maîtrise une fois, avec le même rayon pour le visuel et les victimes.
func module_blast(combat: Combat, source: TowerState, id: String, point: Vector2,
		radius: float, damage: int, skip: MobState = null) -> void:
	if source:
		radius *= source.mastery
	combat.trigger_module(source, id, point, Vector2.INF, radius)
	area(combat, point, radius, damage, skip, source, id == "M077")

## Une explosion peut en déclencher plusieurs autres. Résoudre chaque cercle
## en entier avant le suivant, sans empiler un appel par victime de la vague.
func area(combat: Combat, point: Vector2, radius: float, damage: int, skip: MobState = null,
		source: TowerState = null, charge := false, consumed := []) -> void:
	_explosions.append({"point": point, "radius": radius, "damage": damage, "skip": skip,
			"source": source, "charge": charge, "consumed": consumed})
	if _explosions.size() > 1:
		return
	var index := 0
	while index < _explosions.size():
		var blast := _explosions[index]
		index += 1
		for mob in targets:
			if mob != blast.skip and mob.targetable and mob.id not in blast.consumed and route.distance(blast.point, mob.position) <= blast.radius:
				ModuleImpact.secondary(combat, blast.source, mob, blast.damage, blast.charge)
	_explosions.clear()

func fragments(combat: Combat, tower: TowerState, first: MobState, point: Vector2, aim: Vector2, damage: int) -> void:
	var direction := aim.normalized()
	for other in targets:
		if not other.targetable or other == first:
			continue
		var delta := route.ground_delta(point, other.position)
		if "M026" in tower.fitted and delta.length() <= 200 and direction.dot(delta.normalized()) >= .819:
			combat.trigger_module(tower, "M026", other.position, point)
			_fragment(combat, tower, other, roundi(damage * .32))
		if "M044" in tower.fitted and absf(direction.dot(delta)) < 45 and delta.length() <= 220:
			combat.trigger_module(tower, "M044", other.position, point)
			_fragment(combat, tower, other, roundi(damage * .28))

func _fragment(combat: Combat, tower: TowerState, mob: MobState, damage: int) -> void:
	var before := mob.hp
	ModuleImpact.secondary(combat, tower, mob, damage)
	if mob.hp < before and "M076" in tower.fitted:
		react(combat, tower, mob.position, damage)

func ignite(combat: Combat, point: Vector2) -> void:
	if acid_zones:
		react(combat, null, point, 0)

## Un tir équipé peut poser une flaque. Le feu d'une autre tour peut
## l'allumer, en conservant la puissance et l'origine du dépôt.
func react(combat: Combat, tower: TowerState, point: Vector2, damage: int) -> void:
	for pool in acid_zones:
		if pool.until > _now and route.distance(point, pool.point) <= ACID_RADIUS:
			acid_zones.erase(pool)
			if not tower:
				tower = owner(pool, "owner")
				damage = pool.get("power", 0)
			module_blast(combat, tower, "M076", pool.point, ACID_RADIUS, roundi(damage * .46))
			return
	if not tower:
		return
	combat.trigger_module(tower, "M076", point)
	acid_zones.append({"point": point, "until": _now + ACID_DURATION, "owner": remember(tower), "power": damage})

## Les anciennes sauvegardes marquaient la première réactivation par « used ».
## Comme « inside », cet état autorise un nouveau bonus après la prochaine sortie.
func boundary(tower: TowerState, mob: MobState, inside: bool) -> bool:
	if not tower.counters.has("visits"):
		tower.counters.visits = {}
	var visits: Dictionary = tower.counters.visits
	if inside and not visits.has(mob.id):
		visits[mob.id] = "inside"
	elif not inside and visits.get(mob.id) in ["inside", "used"]:
		visits[mob.id] = "left"
	return inside and visits.get(mob.id) == "left"

func remember(tower: TowerState) -> int:
	sources[tower.build_id] = tower
	return tower.build_id

func owner(marks: Dictionary, key: String) -> TowerState:
	var id: int = marks.get(key, 0)
	for tower in defenses:
		if tower and tower.build_id == id:
			return tower
	return sources.get(id)

func capture_state() -> Dictionary:
	return {
		"_acid": acid_zones.duplicate(true),
		"_pools": ground_zones.duplicate(true),
	}

func restore_state(data: Variant) -> bool:
	if not StateFields.accepts(data, capture_state()):
		return false
	acid_zones = data._acid.duplicate(true)
	ground_zones = data._pools.duplicate(true)
	return true
