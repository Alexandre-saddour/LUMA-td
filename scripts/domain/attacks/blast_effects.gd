class_name BlastEffects
extends RefCounted
## Déflagrations des projectiles et exposition continue du cercle de feu.

## Le temps de recharge cadence seulement les modules. Les ennemis qui
## entrent entre deux déclenchements commencent à brûler dès ce pas.
static func fire_ring(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], dt: float) -> void:
	if dt <= 0:
		return
	var state := tower.counters
	var cycle := tower.cooldown <= 0 or not state.has("fire_period")
	if cycle:
		tower.cooldown = tower.period
		combat.effects.begin(tower)
		state.fire_period = tower.cooldown
		tower.last_shot = combat.time
		tower.shot_aim = tower.aim
		state.contacts = _keep_contacts(state.get("contacts", {}), nearby)
		# Chaque copie est une exposition continue avec ses propres fractions
		# et ses propres protections, sans projectile ni dégâts instantanés.
		var previous: Dictionary = state.get("rings", {})
		state.rings = {}
		for id in tower.fitted:
			if (id == "M100" and state.M100) or (id == "M005" and state.reserve):
				var scale := combat.effects.ISOLATED_POWER if id == "M100" else combat.effects.RESERVE_POWER
				var contacts: Dictionary = previous.get(id, {}).get("contacts", {})
				state.rings[id] = {"damage": roundi(tower.damage * scale), "contacts": _keep_contacts(contacts, nearby)}
				combat.trigger_module(tower, id, tower.position, Vector2.INF, tower.radius)
		if state.rings.has("M005") and state.rings.has("M100"):
			var power := roundi(tower.damage * combat.effects.RESERVE_POWER * combat.effects.ISOLATED_POWER)
			state.rings.combined = {"damage": power, "contacts": _keep_contacts(previous.get("combined", {}).get("contacts", {}), nearby)}
		if "M081" in tower.fitted and state.get("missed", false):
			for side in [-1, 1]:
				var center := tower.position + Vector2(100 * side, 0)
				var radius := 95.0 * tower.mastery
				state.rings[side] = {"damage": roundi(tower.damage * Projectile.FLANK_POWER), "point": center, "radius": radius,
						"contacts": _keep_contacts(previous.get(side, {}).get("contacts", {}), nearby)}
				combat.trigger_module(tower, "M081", center, Vector2.INF, radius)
	var share: float = dt / state.fire_period
	_detonate(combat, tower, first, nearby, null, share, cycle, tower.damage, state.contacts)
	for id in state.rings:
		var ring: Dictionary = state.rings[id]
		var group := nearby
		if ring.has("point"):
			group = _targets(combat, ring.point, ring.radius)
		var other := combat.effects.next_target(group, first)
		_detonate(combat, tower, other if other else first, group, null, share, cycle, ring.damage, ring.contacts, ring)

static func _keep_contacts(previous: Dictionary, nearby: Array[MobState]) -> Dictionary:
	var contacts := {}
	for mob in nearby:
		if previous.has(mob.id):
			contacts[mob.id] = previous[mob.id]
	return contacts

static func _targets(combat: Combat, point: Vector2, radius: float) -> Array[MobState]:
	var targets: Array[MobState] = []
	for mob in combat.effects.targets:
		if mob.targetable and combat.effects.route.distance(mob.position, point) <= radius:
			targets.append(mob)
	return targets

static func blast(combat: Combat, shot: Projectile) -> void:
	var point := shot.position
	var targets := _targets(combat, point, shot.radius)
	var first := shot.target
	if shot.module == "M081":
		combat.trigger_module(shot.source, "M081", point, Vector2.INF, shot.radius)
		if first not in targets and targets:
			first = targets[0]
	if shot.blaze:
		_blaze(combat, shot.source, point, shot.radius, shot.damage)
	_detonate(combat, shot.source, first, targets, shot, 0.0, true, shot.damage)

static func _blaze(combat: Combat, tower: TowerState, point: Vector2, radius: float, damage: int) -> void:
	combat.effects.ground_zones.append({"point": point, "radius": radius, "next": combat.time + .5,
			"left": TowerRank.BLAZE_TICKS, "damage": roundi(damage * TowerRank.BLAZE_PERCENT * .01),
			"source": combat.effects.remember(tower), "power": damage, "fire": true, "start": combat.time})

## Mines et capacités conservent leur point au sol, leur propre puissance
## et les effets du modèle, même si le propriétaire a quitté le socle.
static func at(combat: Combat, tower: TowerState, point: Vector2, radius: float, damage: int) -> void:
	if not tower:
		combat.effects.area(combat, point, radius, damage)
		return
	var group := _targets(combat, point, radius)
	var first := combat.effects.next_target(group, null)
	if tower.specialization == TowerRank.BLAZE:
		_blaze(combat, tower, point, radius, damage)
	var pulse := tower.definition.attack as PulseAttack
	if pulse:
		pulse.fire_at(combat, tower, first, group, damage, point, radius, true)
	else:
		_detonate(combat, tower, first, group, null, 0.0, true, damage, {}, {"point": point, "radius": radius})

static func _detonate(combat: Combat, tower: TowerState, first: MobState, targets: Array[MobState],
		shot: Projectile, share: float, cycle: bool, damage: int, contacts := {}, ring := {}) -> void:
	var mods := tower.fitted
	var point: Vector2 = shot.position if shot else ring.get("point", tower.position)
	var radius: float = shot.radius if shot else ring.get("radius", tower.radius)
	var flank: bool = shot.module == "M081" if shot else ring.has("point")
	var count := targets.size()
	if cycle and not flank and "M030" in mods:
		tower.counters.width = combat.effects.next_width(count - 1)
		if count > 1:
			combat.trigger_module(tower, "M030", point)
	for mob in targets:
		var multiplier := 1.0
		var primary := mob == first
		if "M029" in mods:
			multiplier += mini(count - 1, 5) * .065
		var central := "M032" in mods and combat.effects.route.distance(mob.position, point) <= radius * .55
		if central:
			multiplier += ModuleImpact.DENSE_CORE_BONUS
		var travel := 0.0
		if "M040" in mods and primary:
			travel = shot.shot_distance / shot.reach if shot else combat.effects.route.distance(tower.position, mob.position) / tower.distance_reference
			multiplier += .32 * minf(1, travel)
		var base := roundi(damage * multiplier)
		var previous := mob.hp
		if shot:
			ModuleImpact.apply(combat, tower, mob, base, primary, false, shot.crushing)
		elif share <= 0:
			ModuleImpact.secondary(combat, tower, mob, base)
		else:
			ModuleImpact.expose(combat, tower, mob, base, primary, share, contacts)
		if (shot or cycle) and previous > mob.hp:
			if "M029" in mods and count > 1:
				combat.trigger_module(tower, "M029", mob.position)
			if central:
				combat.trigger_module(tower, "M032", mob.position)
			if travel > 0:
				combat.trigger_module(tower, "M040", mob.position)
	if not cycle:
		return
	if "M076" in mods and count:
		combat.effects.react(combat, tower, point, damage)
	if "M026" in mods or "M044" in mods:
		var aim := shot.aim if shot else (tower.aim if share > 0 else combat.effects.route.ground_delta(tower.position, point))
		combat.effects.fragments(combat, tower, first, point, aim, damage)
	if "M081" in mods and not flank:
		tower.counters.missed = count <= 1
