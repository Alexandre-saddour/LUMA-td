class_name DirectAttack
extends TowerAttack
## Salves, rebonds et segments du Railgun. La tour conserve ses compteurs.

func is_direct() -> bool:
	return true

const BOUNCED := 1
const TRANSFERRED := 2

func fire(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], base: int) -> void:
	# Chaque branche de Tir double est un impact principal à part entière.
	_strike(combat, tower, first, nearby, base, tower.position, tower.rail, 0)
	if tower.second_target and tower.second_target.targetable:
		_strike(combat, tower, tower.second_target, nearby, base, tower.position, null, 0)

## Un ricochet et un excédent peuvent se succéder dans les deux sens.
## Chaque module ne prolonge chaque branche qu'une fois.
func _strike(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], base: int,
		origin: Vector2, rail: TowerState.RailShot, used: int) -> void:
	var aim := combat.effects.route.ground_delta(origin, first.position)
	var mods := tower.fitted
	var state := tower.counters
	var damage := base
	if tower.definition.id == "canon" and (first.species.boss or first.species.id in ["galeo", "carapace", "moumoute", "transporteur", "fourgon", "aimantin"]):
		damage = roundi(damage * 1.45)
	var reflected: Array[MobState] = []
	if tower.definition.id == "railgun":
		_beam(combat, tower, first, nearby, reflected, base, origin, aim, rail, used)
	if state.get("M008", false):
		damage = roundi(damage * (1.0 + ModuleImpact.BATTERY_BONUS))
	if "M040" in mods:
		damage = roundi(damage * (1.0 + .32 * minf(1, aim.length() / tower.distance_reference)))
	if "M013" in mods:
		damage = roundi(damage * (1.30 if state.rounds % 2 else .75))
		combat.trigger_module(tower, "M013", first.position)
	var before := first.hp
	var dealt := ModuleImpact.apply(combat, tower, first, damage, true, tower.teamwork_active(first, combat.time))
	if dealt and "M040" in mods and aim.length() > 0:
		combat.trigger_module(tower, "M040", first.position)
	for other in reflected:
		_pierce(combat, tower, other, nearby, base, used)
	if "M009" in mods and state.rounds % 4 == 0:
		combat.trigger_module(tower, "M009", first.position, Vector2.INF, 105)
		combat.effects.area(combat, first.position, 105, roundi(base * .42), first, tower)
	if "M076" in mods:
		combat.effects.react(combat, tower, first.position, damage)
	if "M026" in mods or "M044" in mods:
		combat.effects.fragments(combat, tower, first, first.position, aim, damage)

	if not dealt:
		return
	_transfer(combat, tower, first, nearby, dealt - before, used)
	if "M025" in mods and not (used & BOUNCED):
		var other := _closest(combat, first)
		if other:
			var trace := combat.relay(tower, first, other, "M025")
			_strike(combat, tower, other, nearby, roundi(base * .37), first.position, trace, used | BOUNCED)

func _transfer(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], surplus: int, used: int) -> void:
	if surplus <= 0 or used & TRANSFERRED or "M015" not in tower.fitted:
		return
	var other := combat.effects.next_target(nearby, first)
	if other:
		var trace := combat.relay(tower, first, other, "M015")
		_strike(combat, tower, other, nearby, roundi(surplus * .70), first.position, trace, used | TRANSFERRED)

func _pierce(combat: Combat, tower: TowerState, other: MobState, nearby: Array[MobState], base: int, used: int) -> void:
	var before := other.hp
	var dealt := ModuleImpact.apply(combat, tower, other, roundi(base * .75), false)
	_transfer(combat, tower, other, nearby, dealt - before, used)

func _beam(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], reflected: Array[MobState],
		base: int, origin: Vector2, aim: Vector2, rail: TowerState.RailShot, used: int) -> void:
	var axis := aim.normalized()
	var width: float = 39 * tower.counters.get("width", 1.0)
	var aligned: Array[MobState] = []
	var bounce := tower.specialization == TowerRank.WALL_BOUNCE
	var count := 0
	for other in (combat.effects.targets if bounce or used else nearby):
		if not other.targetable:
			continue
		var outward := false
		var back := false
		if bounce:
			outward = rail.crosses(combat.effects.route, other.position, 0, width)
			back = rail.crosses(combat.effects.route, other.position, 1, width)
		elif tower.specialization == TowerRank.GUIDED_SHOT:
			outward = rail.guided_hit(first, other, width)
		else:
			var delta := combat.effects.route.ground_delta(origin, other.position)
			if used and delta.length() > tower.radius:
				continue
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
		if count:
			combat.trigger_module(tower, "M030", first.position)
		tower.counters.width = combat.effects.next_width(count)
	for other in aligned:
		_pierce(combat, tower, other, nearby, base, used)

func _closest(combat: Combat, first: MobState) -> MobState:
	var closest: MobState
	var nearest := 125.0
	for other in combat.effects.targets:
		if other.shares_health(first) or not other.targetable:
			continue
		var d := combat.effects.route.ground_delta(first.position, other.position).length()
		if d < nearest:
			closest = other
			nearest = d
	return closest
