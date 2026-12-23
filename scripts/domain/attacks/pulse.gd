class_name PulseAttack
extends TowerAttack

@export var duration: float = 1.38

func supports(_rank: TowerRank) -> bool:
	return duration > 0.0

func uses_target() -> bool:
	return false

static func slow_strength(tower: TowerState, mob: MobState) -> float:
	var strength := tower.rank.slow
	var already_slow := mob.timed_slow if tower.specialization == TowerRank.BLIZZARD else mob.slow
	if "M085" in tower.fitted and not already_slow:
		strength += .13
	if "M088" in tower.fitted and (mob.charging or mob.boosted or mob.speed_now > mob.species.speed):
		strength += .18
	return minf(.7, strength)

func _disrupt(combat: Combat, tower: TowerState, owner: MobState, seconds: float) -> bool:
	# Tester le porteur avant de couper son champ. Plusieurs protégés ne
	# provoquent qu'un étourdissement et un champ déjà éteint n'en donne pas.
	var charged := owner.species.id in ["perline", "noctin"] and owner.charges > 0
	var active := owner.field_active(combat.time) or charged
	if tower.specialization == TowerRank.SHORT_CIRCUIT and active:
		owner.marks.stun = combat.time + TowerRank.STUN_DURATION * owner.species.slow_factor
		owner.speed_now = 0.0
		owner.glide = 0.0
	if charged:
		owner.charges = 0
	owner.disable_field(combat.time, seconds)
	return active

func _on_neutralized(combat: Combat, tower: TowerState, owner: MobState) -> void:
	var mods := tower.fitted
	if "M091" in mods:
		neutralize(owner, combat.time)
	else:
		owner.disable_field(combat.time, 1)
	if "M094" in mods:
		tower.counters.charges = mini(4, tower.counters.charges + 1)
	if "M087" in mods:
		for other in combat.effects.targets:
			if other.field_active(combat.time) and combat.effects.route.distance(owner.position, other.position) <= 115:
				if tower.specialization == TowerRank.SHORT_CIRCUIT and other.species.id != "lampion":
					_disrupt(combat, tower, other, .8)
				else:
					other.disable_field(combat.time, .8)

func fire(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState]) -> void:
	var mods := tower.fitted
	var iem := tower.definition.id == "iem"
	var neutralizes := "M091" in mods or "M087" in mods or "M094" in mods
	var state := tower.counters
	var multiplier: float = 1.0 + state.get("charges", 0) * .16
	state.charges = 0
	state.refund = 0.0
	if "M008" in mods and nearby.size() > 1:
		multiplier += .32
	if "M031" in mods:
		combat.effects.return_wave(tower.position, tower.radius, tower.damage, nearby)
	var split := combat.effects.next_target(nearby, first, 120) if "M034" in mods else null
	for mob in nearby:
		if not mob.targetable:
			continue
		var end := combat.time + duration
		var distance := combat.effects.route.distance(tower.position, mob.position)
		var power := multiplier
		if split and mob in [split, first]:
			power *= 1.68
		if "M032" in mods and distance <= tower.radius * .55:
			power += .50
		if "M041" in mods and distance < tower.radius * .65:
			end += .37
		var interrupted := false
		# L'IEM peut atteindre un porteur par son protégé avant de le toucher
		# directement. Seule la première coupure active les modules.
		if iem and mob.shield:
			interrupted = _disrupt(combat, tower, mob.shield, duration)
			if interrupted and neutralizes:
				_on_neutralized(combat, tower, mob.shield)
		if "M092" in mods and mob.shield:
			interrupted = interrupted or mob.shield.field_active(combat.time)
			mob.shield.disable_field(combat.time, 1.5)
		var active := false
		if iem and mob.species.id not in ["lampion", "frisson"]:
			active = _disrupt(combat, tower, mob, duration)
		elif neutralizes:
			active = mob.field_active(combat.time) or (mob.species.id == "perline" and mob.charges > 0)
		if active and neutralizes:
			interrupted = true
			_on_neutralized(combat, tower, mob)
		# Les modules de neutralisation détectent le Lampion encore allumé
		# avant que l'inhibition native ne coupe sa bioluminescence.
		if tower.definition.id == "inhibitrice":
			combat.inhibit(tower, mob, combat.time + duration, combat.effects.defenses, interrupted)
		if tower.specialization != TowerRank.BLIZZARD:
			mob.slow_down(slow_strength(tower, mob), end)
		elif "M041" in mods and distance < tower.radius * .65:
			mob.slow_down(tower.rank.slow, combat.time + .37)
		if "M093" in mods:
			mob.slow_down(.27, end + 1.2)
		if "M090" in mods:
			mob.marks.window = combat.time + 1.5
		if "M089" in mods:
			mob.marks.refund = end
			mob.marks.freezer = tower.build_id
		if "M056" in mods:
			mob.marks["print_%d" % tower.slot] = end
		ModuleImpact.apply(combat, tower, mob, roundi(tower.damage * power), mob == first)

static func neutralize(mob: MobState, now: float) -> void:
	mob.disable_field(now, 1.2 if mob.marks.has("echo") else 2.2)
	mob.marks.echo = true
