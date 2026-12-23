class_name DirectAttack
extends TowerAttack
## Salves, rebonds et segments du Railgun. La tour conserve ses compteurs.

func is_direct() -> bool:
	return true

func fire(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState]) -> void:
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
	var teamwork := tower.teamwork_active(first, combat.time)
	var split := combat.effects.next_target(nearby, first, 120) if "M034" in mods else null
	if split:
		damage = roundi(damage * .68)
		combat.hit(split, damage, true, tower)
	for i in (2 if "M006" in mods else 1):
		if second_target and second_target.targetable:
			ModuleImpact.apply(combat, tower, second_target, second_damage, false)
		if not first.targetable:
			continue
		var before := first.hp
		var dealt := ModuleImpact.apply(combat, tower, first, damage, true, teamwork)
		if not dealt:
			continue
		if "M015" in mods and dealt > before:
			var second := combat.effects.next_target(nearby, first)
			if second:
				combat.hit(second, roundi((dealt - before) * .7), true, tower)
		if "M025" in mods or "M027" in mods:
			_bounce(combat, tower, first, damage)
	for other in reflected:
		ModuleImpact.apply(combat, tower, other, roundi(tower.damage * .75), false)
	if "M009" in mods and state.shots % 4 == 0:
		combat.effects.area(combat, first.position, 105, roundi(tower.damage * .42), first, tower)
	if "M026" in mods or "M044" in mods:
		combat.effects.fragments(combat, tower, first, first.position, tower.aim, damage)
	if "M076" in mods:
		combat.effects.react(combat, first.position, damage)

func _beam(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], reflected: Array[MobState]) -> void:
	var axis := tower.aim.normalized()
	var width: float = 39 * tower.counters.get("width", 1.0)
	var aligned: Array[MobState] = []
	var bounce := tower.specialization == TowerRank.WALL_BOUNCE
	var count := 0
	for other in (combat.effects.targets if bounce else nearby):
		if not other.targetable:
			continue
		var outward := false
		var back := false
		if bounce:
			outward = tower.rail.crosses(combat.effects.route, other.position, 0, width)
			back = tower.rail.crosses(combat.effects.route, other.position, 1, width)
		elif tower.specialization == TowerRank.GUIDED_SHOT:
			outward = tower.rail.guided_hit(first, other, width)
		else:
			var delta := combat.effects.route.ground_delta(tower.position, other.position)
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
		ModuleImpact.apply(combat, tower, other, roundi(tower.damage * .75), false)

func _bounce(combat: Combat, tower: TowerState, first: MobState, damage: int) -> void:
	var closest: MobState
	var aligned: MobState
	var nearest := 125.0
	var through := 170.0
	for other in combat.effects.targets:
		if other == first or not other.targetable:
			continue
		var delta := combat.effects.route.ground_delta(first.position, other.position)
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
