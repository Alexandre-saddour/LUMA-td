extends RefCounted
## Une instance par combat. Les impacts secondaires passent par Combat.hit
## (armures, charges et récompenses), jamais par un nouveau tir de module.

const MINE_DELAY := 5.0
const MINE_LIMIT := 3
const MINE_TRIGGER := 45.0
const MINE_RADIUS := 100.0
const MINE_DAMAGE := 0.45

var _path: GroundPath
var _mobs: Array[MobState]
var _towers: Array[TowerState]
var _now := 0.0
var _echoes: Array[Dictionary] = []
var _acid: Array[Dictionary] = []
var _pools: Array[Dictionary] = []

func start_wave() -> void:
	_echoes.clear()
	_acid.clear()
	_pools.clear()

func advance(combat: Combat, path: GroundPath, mobs: Array[MobState], towers: Array[TowerState]) -> void:
	_path = path
	_mobs = mobs
	_towers = towers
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
			if mob.targetable and mob.id not in echo.exclude and _path.distance(mob.position, echo.point) <= echo.radius:
				combat.hit(mob, echo.damage)
	for i in range(_acid.size() - 1, -1, -1):
		if _acid[i].until <= _now:
			_acid.remove_at(i)
	for i in range(_pools.size() - 1, -1, -1):
		var pool := _pools[i]
		while pool.left > 0 and _now + .000001 >= pool.next:
			_area(combat, pool.point, pool.radius, pool.damage)
			pool.next += .5
			pool.left -= 1
			if not pool.left:
				_pools.remove_at(i)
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
			if _path.distance(tower.position, point) <= tower.radius:
				candidates.append(point)
	if candidates.is_empty():
		return Vector2(NAN, NAN)
	var chosen := candidates[0]
	if mines.is_empty():
		var best := INF
		for point in candidates:
			var d := _path.distance(tower.position, point)
			if d < best:
				best = d
				chosen = point
		return chosen
	var farthest := -1.0
	for point in candidates:
		var nearest := INF
		for mine in mines:
			nearest = minf(nearest, _path.distance(point, mine.position))
		if nearest > farthest:
			farthest = nearest
			chosen = point
	return chosen

func _detonate_mines(combat: Combat) -> void:
	for tower in _towers:
		if not tower or not tower.counters.has("mines"):
			continue
		var mines: Array = tower.counters.mines
		for i in range(mines.size() - 1, -1, -1):
			var mine: Dictionary = mines[i]
			for mob in _mobs:
				if mob.targetable and _path.distance(mob.position, mine.position) <= MINE_TRIGGER:
					mines.remove_at(i)
					_area(combat, mine.position, MINE_RADIUS, mine.damage)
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
			combat.hit(mob, m.trap_damage, false, _owner(m, "trap_owner"))
	if _now < m.get("relay", 0.0):
		for tower in _towers:
			if tower and tower.slot != m.origin and _path.distance(mob.position, tower.position) <= tower.radius:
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
		tower.cooldown /= 1.0 + .05 * TowerState.harmony_level(_towers)
	if "M008" in mods and count > 1:
		tower.cooldown *= 1.1
	if "M011" in mods and _now < state.get("grace", 0.0):
		tower.cooldown /= 1.2
	if "M013" in mods and state.shots % 2:
		tower.cooldown *= .72
	if "M101" in mods and count > 1:
		var unique := true
		for other in _towers:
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
		var other := _next(nearby, first)
		combat.hit(other if other else first, roundi(tower.damage * .6), false, tower)
	if "M100" in mods:
		for neighbor in _towers:
			if neighbor and neighbor != tower and _path.distance(neighbor.position, tower.position) < 305:
				return
		var second := _next(nearby, first)
		if second:
			combat.hit(second, roundi(tower.damage * .42), tower.definition.attack is DirectAttack, tower)

func _next(nearby: Array[MobState], first: MobState, min_gap := 0.0) -> MobState:
	var result: MobState
	for other in nearby:
		if other != first and other.targetable and _path.distance(first.position, other.position) >= min_gap:
			if not result or other.remaining < result.remaining:
				result = other
	return result

func _area(combat: Combat, point: Vector2, radius: float, damage: int, skip: MobState = null, source: TowerState = null) -> void:
	for mob in _mobs:
		if mob != skip and mob.targetable and _path.distance(point, mob.position) <= radius:
			combat.hit(mob, damage, false, source)

func direct(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState]) -> void:
	var mods := tower.fitted
	var state := tower.counters
	var damage := tower.damage
	if tower.definition.id == "canon" and (first.species.boss or first.species.id in ["galeo", "carapace", "moumoute", "transporteur", "fourgon", "aimantin"]):
		damage = roundi(damage * 1.45)
	var reflected: Array[MobState] = []
	if tower.definition.id == "railgun":
		_beam(combat, tower, first, nearby, reflected)
	if "M008" in mods and nearby.size() > 1:
		damage = roundi(damage * 1.32)
	if "M040" in mods:
		damage = roundi(damage * (1.0 + .32 * minf(1, tower.aim.length() / tower.normal_radius)))
	if "M013" in mods:
		damage = roundi(damage * (1.46 if state.shots % 2 else .75))
	# Une seule salve pour la cadence et les compteurs. Chaque cible passe
	# par les protections et les effets d'impact, avec une seule cible principale.
	var second_target := tower.second_target
	var second_damage := damage
	var teamwork := tower.teamwork_active(first, _now)
	var split := _next(nearby, first, 120) if "M034" in mods else null
	if split:
		damage = roundi(damage * .68)
		combat.hit(split, damage, true, tower)
	for i in (2 if "M006" in mods else 1):
		if second_target and second_target.targetable:
			_impact(combat, tower, second_target, second_damage, false)
		if not first.targetable:
			continue
		var before := first.hp
		var dealt := _impact(combat, tower, first, damage, true, teamwork)
		if not dealt:
			continue
		if "M015" in mods and dealt > before:
			var second := _next(nearby, first)
			if second:
				combat.hit(second, roundi((dealt - before) * .7), true, tower)
		if "M025" in mods or "M027" in mods:
			_bounce(combat, tower, first, damage)
	for other in reflected:
		_impact(combat, tower, other, roundi(tower.damage * .75), false)
	if "M009" in mods and state.shots % 4 == 0:
		_area(combat, first.position, 105, roundi(tower.damage * .42), first, tower)
	if "M026" in mods or "M044" in mods:
		_fragments(combat, tower, first, first.position, tower.aim, damage)
	if "M076" in mods:
		_react(combat, first.position, damage)

func _beam(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], reflected: Array[MobState]) -> void:
	var axis := tower.aim.normalized()
	var width: float = 39 * tower.counters.get("width", 1.0)
	var aligned: Array[MobState] = []
	var bounce := tower.specialization == TowerRank.WALL_BOUNCE
	var count := 0
	for other in (_mobs if bounce else nearby):
		if not other.targetable:
			continue
		var outward := false
		var back := false
		if bounce:
			outward = tower.rail.crosses(_path, other.position, 0, width)
			back = tower.rail.crosses(_path, other.position, 1, width)
		elif tower.specialization == TowerRank.GUIDED_SHOT:
			outward = tower.rail.guided_hit(first, other, width)
		else:
			var delta := _path.ground_delta(tower.position, other.position)
			outward = delta.dot(axis) > 0 and absf(delta.cross(axis)) <= width
		if other != first and outward:
			aligned.append(other)
		if back:
			reflected.append(other)
		# Deux passages peuvent blesser deux fois. Les modules comptent
		# les ennemis distincts, sans recompter la cible principale.
		if other != first and (outward or back):
			count += 1
	tower.counters.aligned = count
	if "M030" in tower.fitted:
		tower.counters.width = 1.0 + mini(count, 4) * .09
	for other in aligned:
		_impact(combat, tower, other, roundi(tower.damage * .75), false)

func _bounce(combat: Combat, tower: TowerState, first: MobState, damage: int) -> void:
	var closest: MobState
	var aligned: MobState
	var nearest := 125.0
	var through := 170.0
	for other in _mobs:
		if other == first or not other.targetable:
			continue
		var delta := _path.ground_delta(first.position, other.position)
		var d := delta.length()
		if d < nearest:
			closest = other
			nearest = d
		if d < through and tower.aim.normalized().dot(delta.normalized()) > .97:
			aligned = other
			through = d
	if closest and "M025" in tower.fitted:
		combat.hit(closest, roundi(damage * .37), true, tower)
	if aligned and "M027" in tower.fitted:
		combat.hit(aligned, roundi(damage * .65), true, tower)

func _return_wave(point: Vector2, radius: float, damage: int, targets: Array[MobState]) -> void:
	var ids := PackedInt32Array()
	for target in targets:
		ids.append(target.id)
	_echoes.append({"at": _now + .65, "point": point, "radius": radius, "damage": roundi(damage * .43), "exclude": ids})

## Le temps de recharge cadence seulement les modules. Les ennemis qui
## entrent entre deux déclenchements commencent à brûler dès ce pas.
func fire_ring(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], dt: float) -> void:
	if dt <= 0:
		return
	var state := tower.counters
	var cycle := tower.cooldown <= 0 or not state.has("fire_period")
	if cycle:
		tower.cooldown = tower.period
		begin(tower, first, nearby.size())
		state.fire_period = tower.cooldown
		tower.last_shot = _now
		tower.shot_aim = tower.aim
		var previous: Dictionary = state.get("contacts", {})
		state.contacts = {}
		for mob in nearby:
			if previous.has(mob.id):
				state.contacts[mob.id] = previous[mob.id]
	_detonate(combat, tower, first, nearby, null, dt / state.fire_period, cycle)
	if cycle:
		follow_up(combat, tower, first, nearby)

func blast(combat: Combat, shot: Projectile) -> void:
	var point := shot.position
	var targets: Array[MobState] = []
	for mob in _mobs:
		if mob.targetable and _path.distance(mob.position, point) <= shot.radius:
			targets.append(mob)
	if shot.blaze or shot.source.definition.id == "acide":
		var ticks := TowerRank.BLAZE_TICKS if shot.blaze else 4
		var share := TowerRank.BLAZE_PERCENT if shot.blaze else 28
		_pools.append({"point": point, "radius": shot.radius, "next": _now + .5, "left": ticks,
				"damage": roundi(shot.damage * share * .01), "fire": shot.blaze, "start": _now})
	_detonate(combat, shot.source, shot.target, targets, shot)

func _detonate(combat: Combat, tower: TowerState, first: MobState, targets: Array[MobState],
		shot: Projectile, share := 0.0, cycle := true) -> void:
	var mods := tower.fitted
	var point := shot.position if shot else tower.position
	var radius := shot.radius if shot else tower.radius
	var damage := shot.damage if shot else tower.damage
	var count := targets.size()
	if cycle and "M030" in mods:
		tower.counters.width = 1.0 + clampi(count - 1, 0, 4) * .09
	if cycle and "M031" in mods:
		_return_wave(point, radius, damage, targets)
	for mob in targets:
		var multiplier := 1.0
		var primary := mob == first
		if "M029" in mods:
			multiplier += mini(count - 1, 5) * .065
		if "M032" in mods and _path.distance(mob.position, point) <= radius * .55:
			multiplier += .50
		if "M040" in mods and primary:
			var travel := shot.shot_distance / shot.reach if shot else tower.aim.length() / radius
			multiplier += .32 * minf(1, travel)
		var base := roundi(damage * multiplier)
		if shot:
			_impact(combat, tower, mob, base, primary, false, shot.crushing)
		else:
			_expose(combat, tower, mob, base, primary, share)
	if not cycle:
		return
	if "M026" in mods or "M044" in mods:
		_fragments(combat, tower, first, point, shot.aim if shot else tower.aim, damage)
	if "M081" in mods:
		if tower.counters.get("missed", false):
			for side in [-1, 1]:
				_area(combat, point + Vector2(100 * side, 0), 95, roundi(damage * .42))
		tower.counters.missed = count <= 1
	if "M076" in mods and count:
		_react(combat, point, damage)

## Une marque ou un recul ne doit pas se redéclencher à chaque image.
## Seuls les dégâts et les seuils de PV sont continus.
func _expose(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool, share: float) -> void:
	if not mob.targetable:
		return
	var contacts: Dictionary = tower.counters.contacts
	if not contacts.has(mob.id):
		contacts[mob.id] = {}
	var contact: Dictionary = contacts[mob.id]
	if contact.get("cycle", -INF) != tower.last_shot:
		_impact(combat, tower, mob, base, primary, false, false, share)
		return
	var before := mob.hp
	if combat.burn(mob, roundi(base * contact.factor), tower, share, contact):
		_shatter(combat, tower, mob, before, base)
		if mob.hp == 0:
			_on_kill(combat, tower, mob, primary)

func _fragments(combat: Combat, tower: TowerState, first: MobState, point: Vector2, aim: Vector2, damage: int) -> void:
	var direction := aim.normalized()
	for other in _mobs:
		if not other.targetable or other == first:
			continue
		var delta := _path.ground_delta(point, other.position)
		if "M026" in tower.fitted and delta.length() <= 200 and direction.dot(delta.normalized()) >= .819:
			combat.hit(other, roundi(damage * .32), false, tower)
		if "M044" in tower.fitted and absf(direction.dot(delta)) < 45 and delta.length() <= 220:
			combat.hit(other, roundi(damage * .28), false, tower)

func _react(combat: Combat, point: Vector2, damage: int) -> void:
	for pool in _acid:
		if _path.distance(point, pool.point) <= 120:
			_area(combat, pool.point, 120, roundi(damage * .46))
			_acid.erase(pool)
			return
	_acid.append({"point": point, "until": _now + 3})

func slow_strength(tower: TowerState, mob: MobState) -> float:
	var strength := tower.rank.slow
	var already_slow := mob.timed_slow if tower.specialization == TowerRank.BLIZZARD else mob.slow
	if "M085" in tower.fitted and not already_slow:
		strength += .13
	if "M088" in tower.fitted and (mob.charging or mob.boosted or mob.speed_now > mob.species.speed):
		strength += .18
	return minf(.7, strength)

func _disrupt(tower: TowerState, owner: MobState, duration: float) -> void:
	# Tester le porteur avant de couper son champ. Plusieurs protégés ne
	# provoquent qu'un étourdissement et un champ déjà éteint n'en donne pas.
	var charged := owner.species.id in ["perline", "noctin"] and owner.charges > 0
	if tower.specialization == TowerRank.SHORT_CIRCUIT and (owner.field_active(_now) or charged):
		owner.marks.stun = _now + TowerRank.STUN_DURATION * owner.species.slow_factor
		owner.speed_now = 0.0
		owner.glide = 0.0
	if charged:
		owner.charges = 0
	owner.disable_field(_now, duration)

func pulse(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], duration: float) -> void:
	var mods := tower.fitted
	var state := tower.counters
	var multiplier: float = 1.0 + state.get("charges", 0) * .16
	state.charges = 0
	state.refund = 0.0
	if "M008" in mods and nearby.size() > 1:
		multiplier += .32
	if "M031" in mods:
		_return_wave(tower.position, tower.radius, tower.damage, nearby)
	var split := _next(nearby, first, 120) if "M034" in mods else null
	for mob in nearby:
		if not mob.targetable:
			continue
		var end := _now + duration
		var distance := _path.distance(tower.position, mob.position)
		var power := multiplier
		if split and mob in [split, first]:
			power *= 1.68
		if tower.definition.id == "iem":
			if mob.shield:
				_disrupt(tower, mob.shield, duration)
			if mob.species.id not in ["lampion", "frisson"]:
				_disrupt(tower, mob, duration)
		if "M032" in mods and distance <= tower.radius * .55:
			power += .50
		if "M041" in mods and distance < tower.radius * .65:
			end += .37
		var interrupted := false
		if "M092" in mods and mob.shield:
			interrupted = mob.shield.field_active(_now)
			mob.shield.disable_field(_now, 1.5)
		if "M091" in mods or "M087" in mods or "M094" in mods:
			if mob.field_active(_now) or (mob.species.id == "perline" and mob.charges > 0):
				interrupted = true
				if "M091" in mods:
					neutralize(mob, _now)
				else:
					mob.disable_field(_now, 1)
				if "M094" in mods:
					state.charges = mini(4, state.charges + 1)
				if "M087" in mods:
					for other in _mobs:
						if other.field_active(_now) and _path.distance(mob.position, other.position) <= 115:
							if tower.specialization == TowerRank.SHORT_CIRCUIT and other.species.id != "lampion":
								_disrupt(tower, other, .8)
							else:
								other.disable_field(_now, .8)
		# Les modules de neutralisation détectent le Lampion encore allumé
		# avant que l'inhibition native ne coupe sa bioluminescence.
		if tower.definition.id == "inhibitrice":
			combat.inhibit(tower, mob, _now + duration, _towers, interrupted)
		if tower.specialization != TowerRank.BLIZZARD:
			mob.slow_down(slow_strength(tower, mob), end)
		elif "M041" in mods and distance < tower.radius * .65:
			mob.slow_down(tower.rank.slow, _now + .37)
		if "M093" in mods:
			mob.slow_down(.27, end + 1.2)
		if "M090" in mods:
			mob.marks.window = _now + 1.5
		if "M089" in mods:
			mob.marks.refund = end
			mob.marks.freezer = tower.get_instance_id()
		if "M056" in mods:
			mob.marks["print_%d" % tower.slot] = end
		_impact(combat, tower, mob, roundi(tower.damage * power), mob == first)

func neutralize(mob: MobState, now: float) -> void:
	mob.disable_field(now, 1.2 if mob.marks.has("echo") else 2.2)
	mob.marks.echo = true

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
		elif track.source != mob.id and _path.distance(track.position, mob.position) <= 60:
			mob.slow_down(.48, _now + 1)
			tower.counters.erase("print")

func passenger(parent: MobState, child: MobState, now: float) -> void:
	if now < parent.marks.get("inherit", 0.0):
		child.inherit_slow(parent, now)
		child.slow_down(.40, now + 1.5)

func _impact(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool,
		teamwork := false, crushing := false, share := 0.0) -> int:
	if not mob.targetable:
		return 0
	var mods := tower.fitted
	var m := mob.marks
	var direct_hit := tower.definition.attack is DirectAttack
	var comet := tower.definition.id == "comete"
	var amount := base
	var bonus := TowerRank.TEAMWORK_PERCENT * .01 if teamwork else 0.0
	if "M080" in mods and mob.slow > 0:
		bonus += .18
	if "M029" in mods and tower.definition.id == "railgun":
		bonus += mini(5, tower.counters.aligned) * .065
	if tower.definition.id == "acide":
		if "M085" in mods and not mob.slow:
			mob.slow_down(.13, _now + 1.32)
		if "M056" in mods:
			m["print_%d" % tower.slot] = _now + 2.0
	var siege: bool = primary and "M002" in mods and _now >= m.get("rest", 0.0)
	if siege:
		amount += mini(roundi(mob.max_hp * .032), roundi(base * (.38 if mob.species.boss else .75)))
	if "M004" in mods and primary:
		amount += 7
	if "M003" in mods and mob != tower.second_target:
		bonus += tower.counters.streak * .065
	if "M016" in mods and not mob.injured:
		bonus += .48
	if "M017" in mods and mob.hp * 10 < mob.max_hp * 3:
		bonus += .43
	if "M020" in mods:
		var alone := true
		for other in _mobs:
			if other != mob and other.hp > 0 and _path.distance(mob.position, other.position) < 160:
				alone = false
				break
		if alone:
			bonus += .38
	if "M035" in mods and m.get("sector_%d" % tower.slot, 0) == 2:
		bonus += .70
	if "M041" in mods and _path.distance(tower.position, mob.position) <= tower.radius * .65:
		bonus += .28
	if "M068" in mods:
		bonus += clampf((mob.speed_now - 95) * .0054, 0, .38)
	if "M078" in mods:
		var count := int(mob.slow > 0) + int(mob.disabled_until > _now) + int(mob.is_frozen(_now))
		for key in MobState.DEBUFF_MARKS:
			count += int(_now < m.get(key, 0.0))
		bonus += .1 * mini(3, count)
	if comet and _now < m.get("beacon", 0.0):
		bonus += .27
	var retort: bool = "M082" in mods and _now < m.get("heavy", 0.0)
	if retort:
		bonus += .54
	if "M083" in mods and _now < m.get("burn", 0.0):
		amount += roundi((1 + floori((m.burn - m.burn_next) * 2)) * m.heat * 1.38)
	if direct_hit and _now < m.get("window", 0.0):
		bonus += .35
	var before := mob.hp
	var power := roundi(amount + base * bonus)
	var hit: int
	if share > 0:
		var contact: Dictionary = tower.counters.contacts[mob.id]
		hit = combat.burn(mob, power, tower, share, contact)
		if hit:
			contact.cycle = tower.last_shot
			contact.factor = float(power) / base
	else:
		hit = combat.hit(mob, power, direct_hit, tower, crushing)
	if hit == 0:
		return 0
	if "M084" in mods and mob.species.id in ["figue", "transporteur", "fourgon"]:
		m.inherit = _now + 3.0
		mob.slow_down(.40, _now + 2.0)
	if direct_hit:
		m.erase("window")
	if retort:
		m.erase("heavy")
		tower.cooldown += tower.period * .15
	if comet:
		m.heavy = _now + 1.5
	if siege:
		m.rest = _now + 2
	if "M035" in mods and m.get("sector_%d" % tower.slot, 0) == 2:
		m["sector_%d" % tower.slot] = 3
	if "M083" in mods:
		m.erase("burn")
	# Un nouveau tir ne doit pas raccourcir une marque prolongée par Hors saison.
	if "M001" in mods:
		if _now >= m.get("burn", 0.0):
			m.burn_next = _now + .5
		m.burn = maxf(m.get("burn", 0.0), _now + 2)
		m.heat = maxi(1, roundi(base * .074))
	if "M018" in mods:
		m.rivet = maxf(m.get("rivet", 0.0), _now + 1.6)
	if "M022" in mods:
		m.wound = maxf(m.get("wound", 0.0), _now + 3.0)
	_shatter(combat, tower, mob, before, base)
	if "M033" in mods:
		m.burst = _now + 2
		m.burst_damage = roundi(base * .42)
		m.burst_owner = tower.get_instance_id()
	if "M075" in mods and primary and mob.slow > 0:
		mob.thaw()
		_area(combat, mob.position, 145, roundi(base * .48), mob, tower)
	if tower.definition.id != m.get("charger", "") and _now < m.get("charge", 0.0):
		m.erase("charge")
		_area(combat, mob.position, 110, m.bomb, null, _owner(m, "charge_owner"))
	if "M077" in mods:
		m.charger = tower.definition.id
		m.charge = _now + 2
		m.bomb = tower.charge_damage
		m.charge_owner = tower.get_instance_id()
	if "M079" in mods:
		m.beacon = _now + 2.5
	if "M080" in mods and mob.slow > 0 and not m.has("extended"):
		for key in ["burn", "rivet", "wound"]:
			if _now < m.get(key, 0.0):
				m[key] += 2
				m.extended = true
	if mob.hp > 0:
		_control(tower, mob, primary, base)
	else:
		_on_kill(combat, tower, mob, primary)
	return hit

func _shatter(combat: Combat, tower: TowerState, mob: MobState, before: int, base: int) -> void:
	if "M024" in tower.fitted and before * 2 > mob.max_hp and mob.hp * 2 <= mob.max_hp and not mob.marks.has("shattered"):
		mob.marks.shattered = true
		_area(combat, mob.position, 115, roundi(base * .60), mob)

func _on_kill(combat: Combat, tower: TowerState, mob: MobState, primary: bool) -> void:
	var m := mob.marks
	if primary and "M011" in tower.fitted:
		var active: bool = _now < tower.counters.get("grace", 0.0)
		tower.counters.grace = maxf(_now, tower.counters.get("grace", 0.0)) + 5.0
		if not active:
			tower.cooldown /= 1.2
	if _now < m.get("burst", 0.0):
		_area(combat, mob.position, 100, m.burst_damage, mob, _owner(m, "burst_owner"))
	if _now < m.get("refund", 0.0):
		var freezer := instance_from_id(m.freezer) as TowerState
		if freezer and freezer in _towers and _path.distance(freezer.position, mob.position) <= freezer.radius:
			var gain := minf(.16, .43 - freezer.counters.refund)
			freezer.counters.refund += gain
			freezer.cooldown = maxf(0.0, freezer.cooldown - freezer.period * gain)

func _control(tower: TowerState, mob: MobState, primary: bool, base: int) -> void:
	var mods := tower.fitted
	var m := mob.marks
	if "M039" in mods or "M071" in mods:
		var path := mob.route if mob.route else _path
		var bend := absf(angle_difference(path.sample(mob.distance - 35).get_rotation(), path.sample(mob.distance + 60).get_rotation()))
		if bend >= .22:
			if "M039" in mods and _now >= m.get("turn", 0.0):
				mob.slow_down(.55, _now + .8)
				m.turn = _now + 2
			if primary and "M071" in mods and _now >= m.get("push", 0.0):
				m.push = _now + 3
				if mob.returning or mob.species.boss or mob.leader or mob.phase != "" or mob.is_frozen(_now):
					mob.slow_down(.6, _now + .9)
				else:
					mob.place(path, mob.distance - 52)
	if "M043" in mods and not m.has("stopped") and _path.distance(tower.position, mob.position) >= tower.radius * .85:
		mob.slow_down(1, _now + .6)
		m.stopped = true
	if "M067" in mods:
		mob.cap_speed(_now + 2.2)
	if "M069" in mods and _now < m.get("pass_time", 0.0):
		mob.slow_down(.6, _now + 1.0)
		m.erase("pass_time")
	if "M070" in mods:
		var gap := INF
		for other in _mobs:
			if other.hp > 0 and other.remaining > mob.remaining and mob.shares_lane(other):
				gap = minf(gap, other.remaining - mob.remaining)
		if gap >= 90 and gap <= 210:
			mob.slow_down(.45, _now + 1)
	if "M072" in mods and _now >= m.get("trap", 0.0):
		m.trap = _now + 2
		m.walked = 0.0
		m.steps = 4
		m.trap_damage = maxi(1, roundi(base * .087))
		m.trap_owner = tower.get_instance_id()
	if "M073" in mods:
		m.relay = _now + 3
		m.origin = tower.slot

func _owner(marks: Dictionary, key: String) -> TowerState:
	var id: int = marks.get(key, 0)
	return instance_from_id(id) as TowerState if id and is_instance_id_valid(id) else null
