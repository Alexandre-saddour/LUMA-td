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
		combat.effects.begin(tower, first, nearby.size())
		state.fire_period = tower.cooldown
		tower.last_shot = combat.time
		tower.shot_aim = tower.aim
		var previous: Dictionary = state.get("contacts", {})
		state.contacts = {}
		for mob in nearby:
			if previous.has(mob.id):
				state.contacts[mob.id] = previous[mob.id]
	_detonate(combat, tower, first, nearby, null, dt / state.fire_period, cycle)
	if cycle:
		combat.effects.follow_up(combat, tower, first, nearby)

static func blast(combat: Combat, shot: Projectile) -> void:
	var point := shot.position
	var targets: Array[MobState] = []
	for mob in combat.effects.targets:
		if mob.targetable and combat.effects.route.distance(mob.position, point) <= shot.radius:
			targets.append(mob)
	if shot.blaze or shot.source.definition.id == "acide":
		var ticks := TowerRank.BLAZE_TICKS if shot.blaze else 4
		var share := TowerRank.BLAZE_PERCENT if shot.blaze else 28
		combat.effects.ground_zones.append({"point": point, "radius": shot.radius, "next": combat.time + .5, "left": ticks,
				"damage": roundi(shot.damage * share * .01), "fire": shot.blaze, "start": combat.time})
	_detonate(combat, shot.source, shot.target, targets, shot)

static func _detonate(combat: Combat, tower: TowerState, first: MobState, targets: Array[MobState],
		shot: Projectile, share := 0.0, cycle := true) -> void:
	var mods := tower.fitted
	var point := shot.position if shot else tower.position
	var radius := shot.radius if shot else tower.radius
	var damage := shot.damage if shot else tower.damage
	var count := targets.size()
	if cycle and "M030" in mods:
		tower.counters.width = 1.0 + clampi(count - 1, 0, 4) * .09
	if cycle and "M031" in mods:
		combat.effects.return_wave(point, radius, damage, targets)
	for mob in targets:
		var multiplier := 1.0
		var primary := mob == first
		if "M029" in mods:
			multiplier += mini(count - 1, 5) * .065
		if "M032" in mods and combat.effects.route.distance(mob.position, point) <= radius * .55:
			multiplier += .50
		if "M040" in mods and primary:
			var travel := shot.shot_distance / shot.reach if shot else tower.aim.length() / radius
			multiplier += .32 * minf(1, travel)
		var base := roundi(damage * multiplier)
		if shot:
			ModuleImpact.apply(combat, tower, mob, base, primary, false, shot.crushing)
		else:
			ModuleImpact.expose(combat, tower, mob, base, primary, share)
	if not cycle:
		return
	if "M026" in mods or "M044" in mods:
		combat.effects.fragments(combat, tower, first, point, shot.aim if shot else tower.aim, damage)
	if "M081" in mods:
		if tower.counters.get("missed", false):
			for side in [-1, 1]:
				combat.effects.area(combat, point + Vector2(100 * side, 0), 95, roundi(damage * .42))
		tower.counters.missed = count <= 1
	if "M076" in mods and count:
		combat.effects.react(combat, point, damage)
