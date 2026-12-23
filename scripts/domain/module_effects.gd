extends RefCounted
## Une instance par combat. Les impacts secondaires passent par Combat.hit
## (armures, charges et récompenses), jamais par un nouveau tir de module.

const MINE_DELAY := 5.0
const MINE_LIMIT := 3
const MINE_TRIGGER := 45.0
const MINE_RADIUS := 100.0
const MINE_DAMAGE := 0.45

var route: GroundPath
var targets: Array[MobState]
var defenses: Array[TowerState]
var _now := 0.0
var _echoes: Array[Dictionary] = []
var _acid: Array[Dictionary] = []
var ground_zones: Array[Dictionary] = []

func start_wave() -> void:
	_echoes.clear()
	_acid.clear()
	ground_zones.clear()

func advance(combat: Combat, path: GroundPath, mobs: Array[MobState], towers: Array[TowerState]) -> void:
	route = path
	targets = mobs
	defenses = towers
	_now = combat.time
	var track_passes := false
	for tower in towers:
		if tower and "M069" in tower.fitted:
			track_passes = true
			break
	for mob in mobs:
		if not mob.targetable:
			continue
		if track_passes:
			for other in mobs:
				if other.hp > 0 and mob.remaining <= other.remaining and mob.shares_lane(other) \
						and mob.previous_remaining > other.previous_remaining:
					mob.marks.pass_time = _now + 1.0
		if not mob.marks.is_empty():
			_tick(combat, mob)
	while _echoes and _echoes.front().at <= _now:
		var echo: Dictionary = _echoes.pop_front()
		for mob in mobs:
			if mob.targetable and mob.id not in echo.exclude and route.distance(mob.position, echo.point) <= echo.radius:
				combat.hit(mob, echo.damage)
	for i in range(_acid.size() - 1, -1, -1):
		if _acid[i].until <= _now:
			_acid.remove_at(i)
	for i in range(ground_zones.size() - 1, -1, -1):
		var pool := ground_zones[i]
		while pool.left > 0 and _now + .000001 >= pool.next:
			area(combat, pool.point, pool.radius, pool.damage)
			pool.next += .5
			pool.left -= 1
			if not pool.left:
				ground_zones.remove_at(i)
	_detonate_mines(combat)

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
					area(combat, mine.position, MINE_RADIUS, mine.damage)
					break

func _tick(combat: Combat, mob: MobState) -> void:
	var m := mob.marks
	if m.has("burn") and _now >= m.burn_next:
		if m.burn_next <= m.burn + .001:
			combat.hit(mob, m.heat)
			m.burn_next += .5
		else:
			m.erase("burn")
	if _now < m.get("trap", 0.0) and m.steps > 0:
		m.walked += clampf(mob.distance - mob.previous_distance, 0, 5)
		if m.walked >= 60:
			m.walked -= 60
			m.steps -= 1
			combat.hit(mob, m.trap_damage, false, owner(m, "trap_owner"))
	if _now < m.get("relay", 0.0):
		for tower in defenses:
			if tower and tower.slot != m.origin and route.distance(mob.position, tower.position) <= tower.radius:
				mob.slow_down(.51, _now + 1.2)
				m.erase("relay")
				break

func begin(tower: TowerState, first: MobState, count: int) -> void:
	var mods := tower.fitted
	if mods.is_empty():
		return
	var state := tower.counters
	state.shots = state.get("shots", 0) + 1
	state.reserve = _now - tower.last_shot >= 3
	if "M003" in mods:
		state.streak = mini(5, state.get("streak", 0) + 1) if first.id == state.get("last", -1) else 0
		state.last = first.id
	if "M006" in mods:
		tower.cooldown *= 1.75
	if "M007" in mods:
		if not state.has("since"):
			state.since = _now
		tower.cooldown /= 1.0 + minf(.22, (_now - state.since) * .04)
	if Research.HARMONY in mods:
		tower.cooldown /= 1.0 + .05 * TowerState.harmony_level(defenses)
	if "M008" in mods and count > 1:
		tower.cooldown *= 1.1
	if "M011" in mods and _now < state.get("grace", 0.0):
		tower.cooldown /= 1.2
	if "M013" in mods and state.shots % 2:
		tower.cooldown *= .72
	if "M101" in mods and count > 1:
		var unique := true
		for other in defenses:
			if other and other != tower and other.definition.id == tower.definition.id:
				unique = false
				break
		if unique:
			tower.cooldown /= 1.22

func follow_up(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState]) -> void:
	var mods := tower.fitted
	if mods.is_empty():
		return
	if "M005" in mods and tower.counters.reserve:
		var other := next_target(nearby, first)
		combat.hit(other if other else first, roundi(tower.damage * .6), false, tower)
	if "M100" in mods:
		for neighbor in defenses:
			if neighbor and neighbor != tower and route.distance(neighbor.position, tower.position) < 305:
				return
		var second := next_target(nearby, first)
		if second:
			combat.hit(second, roundi(tower.damage * .42), tower.definition.attack.is_direct(), tower)

func next_target(nearby: Array[MobState], first: MobState, min_gap := 0.0) -> MobState:
	var result: MobState
	for other in nearby:
		if other != first and other.targetable and route.distance(first.position, other.position) >= min_gap:
			if not result or other.remaining < result.remaining:
				result = other
	return result

func area(combat: Combat, point: Vector2, radius: float, damage: int, skip: MobState = null, source: TowerState = null) -> void:
	for mob in targets:
		if mob != skip and mob.targetable and route.distance(point, mob.position) <= radius:
			combat.hit(mob, damage, false, source)

func return_wave(point: Vector2, radius: float, damage: int, victims: Array[MobState]) -> void:
	var ids := PackedInt32Array()
	for target in victims:
		ids.append(target.id)
	_echoes.append({"at": _now + .65, "point": point, "radius": radius, "damage": roundi(damage * .43), "exclude": ids})

func fragments(combat: Combat, tower: TowerState, first: MobState, point: Vector2, aim: Vector2, damage: int) -> void:
	var direction := aim.normalized()
	for other in targets:
		if not other.targetable or other == first:
			continue
		var delta := route.ground_delta(point, other.position)
		if "M026" in tower.fitted and delta.length() <= 200 and direction.dot(delta.normalized()) >= .819:
			combat.hit(other, roundi(damage * .32), false, tower)
		if "M044" in tower.fitted and absf(direction.dot(delta)) < 45 and delta.length() <= 220:
			combat.hit(other, roundi(damage * .28), false, tower)

func react(combat: Combat, point: Vector2, damage: int) -> void:
	for pool in _acid:
		if route.distance(point, pool.point) <= 120:
			area(combat, pool.point, 120, roundi(damage * .46))
			_acid.erase(pool)
			return
	_acid.append({"point": point, "until": _now + 3})

func boundary(tower: TowerState, mob: MobState, inside: bool) -> void:
	var key := "sector_%d" % tower.slot
	var state: int = mob.marks.get(key, 0)
	if inside and state == 0:
		mob.marks[key] = 1
	elif not inside and state == 1:
		mob.marks[key] = 2
		if "M056" in tower.fitted and _now < mob.marks.get("print_%d" % tower.slot, 0.0):
			tower.counters.print = {"until": _now + 2.2, "position": mob.position, "source": mob.id}
	if tower.counters.has("print"):
		var track: Dictionary = tower.counters.print
		if track.until < _now:
			tower.counters.erase("print")
		elif track.source != mob.id and route.distance(track.position, mob.position) <= 60:
			mob.slow_down(.48, _now + 1)
			tower.counters.erase("print")

func passenger(parent: MobState, child: MobState, now: float) -> void:
	if now < parent.marks.get("inherit", 0.0):
		child.inherit_slow(parent, now)
		child.slow_down(.40, now + 1.5)

func owner(marks: Dictionary, key: String) -> TowerState:
	var id: int = marks.get(key, 0)
	for tower in defenses:
		if tower and tower.build_id == id:
			return tower
	return null

func capture_state() -> Dictionary:
	return {
		"_echoes": _echoes.duplicate(true), "_acid": _acid.duplicate(true),
		"_pools": ground_zones.duplicate(true),
	}

func restore_state(data: Variant) -> bool:
	if not StateFields.accepts(data, capture_state()):
		return false
	_echoes = data._echoes.duplicate(true)
	_acid = data._acid.duplicate(true)
	ground_zones = data._pools.duplicate(true)
	return true
