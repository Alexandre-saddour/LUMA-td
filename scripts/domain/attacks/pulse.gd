class_name PulseAttack
extends TowerAttack

@export var duration: float = 1.38

const PROPAGATED_DURATION := 1.08

func is_area() -> bool:
	return true

func supports(_rank: TowerRank) -> bool:
	return duration > 0.0

func uses_target() -> bool:
	return false

static func slow_strength(tower: TowerState, mob: MobState) -> float:
	var strength := tower.rank.slow
	var already_slow := mob.timed_slow if tower.specialization == TowerRank.BLIZZARD else mob.slow
	if "M085" in tower.fitted and not already_slow:
		strength += .13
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

func _on_neutralized(combat: Combat, tower: TowerState, owner: MobState, propagated := false) -> void:
	var mods := tower.fitted
	if "M091" in mods:
		neutralize(owner, combat.time)
		combat.trigger_module(tower, "M091", owner.position)
	elif not propagated:
		owner.disable_field(combat.time, 1.35 if "M087" in mods else 1.0)
	if "M094" in mods:
		tower.counters.charges = mini(4, tower.counters.charges + 1)
		combat.trigger_module(tower, "M094", tower.position, owner.position)
	if not propagated and "M087" in mods:
		combat.trigger_module(tower, "M087", owner.position, Vector2.INF, 115)
		for other in combat.effects.targets:
			if other.field_active(combat.time) and combat.effects.route.distance(owner.position, other.position) <= 115:
				combat.trigger_module(tower, "M087", other.position, owner.position)
				if tower.specialization == TowerRank.SHORT_CIRCUIT and other.species.id != "lampion":
					_disrupt(combat, tower, other, PROPAGATED_DURATION)
				else:
					other.disable_field(combat.time, PROPAGATED_DURATION)
				_on_neutralized(combat, tower, other, true)
	owner.marks.disrupted_at = combat.time

func _slow_bonus(combat: Combat, tower: TowerState, mob: MobState, id: String, end: float) -> void:
	if mob.species.slow_factor <= 0:
		return
	var body := mob.leader if mob.twin else mob
	if not body.marks.has("module_slows"):
		body.marks.module_slows = {}
	var key := "%s_%d" % [id, tower.build_id]
	body.marks.module_slows[key] = maxf(end, body.marks.module_slows.get(key, 0.0))
	combat.trigger_module(tower, id, mob.position)

func fire(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], damage: int) -> void:
	fire_at(combat, tower, first, nearby, damage, tower.position, tower.radius)

func fire_at(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], damage: int,
		origin: Vector2, radius: float, mine := false) -> void:
	var mods := tower.fitted
	var iem := tower.definition.id == "iem"
	var neutralizes := "M091" in mods or "M087" in mods or "M094" in mods
	var state := tower.counters
	var revealed: Array = state.get("revealed", [])
	state.erase("revealed")
	var multiplier: float = 1.0 + state.get("charges", 0) * .216
	state.charges = 0
	if not mine or not state.has("refund"):
		state.refund = 0.0
	if state.get("M008", false):
		multiplier += ModuleImpact.BATTERY_BONUS
	for mob in nearby:
		if not mob.targetable:
			continue
		var end := combat.time + duration
		var distance := combat.effects.route.distance(origin, mob.position)
		var power := multiplier
		var central := "M032" in mods and distance <= radius * .55
		if central:
			power += ModuleImpact.DENSE_CORE_BONUS
		if "M041" in mods and distance <= tower.radius * .65:
			end += .37
		var interrupted := mob.id in revealed
		if interrupted:
			_on_neutralized(combat, tower, mob)
		# L'IEM peut atteindre un porteur par son protégé avant de le toucher
		# directement. Seule la première coupure active les modules.
		var linked := mob.shield != null and mob.shield.field_active(combat.time)
		if iem and mob.shield:
			interrupted = _disrupt(combat, tower, mob.shield, duration)
			if interrupted and neutralizes:
				_on_neutralized(combat, tower, mob.shield)
		if "M092" in mods and linked:
			interrupted = true
			combat.trigger_module(tower, "M092", mob.shield.position, mob.position)
			mob.shield.marks.disrupted_at = combat.time
			mob.shield.disable_field(combat.time, 2.025)
			if not iem and neutralizes:
				_on_neutralized(combat, tower, mob.shield)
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
		if mine or tower.specialization != TowerRank.BLIZZARD:
			mob.slow_down(slow_strength(tower, mob), end)
			if "M085" in mods and not mob.slow:
				_slow_bonus(combat, tower, mob, "M085", end)
		elif "M041" in mods and distance <= tower.radius * .65:
			mob.slow_down(tower.rank.slow, combat.time + .37)
		if "M093" in mods:
			mob.slow_down(.27, end + 1.2)
			_slow_bonus(combat, tower, mob, "M093", end + 1.2)
		if "M090" in mods:
			mob.marks.window = combat.time + 1.5
			mob.marks.window_owner = tower.build_id
			combat.trigger_module(tower, "M090", mob.position)
		if "M089" in mods:
			var body := mob.leader if mob.twin else mob
			if not body.marks.has("refunds"):
				body.marks.refunds = {}
			body.marks.refunds[tower.build_id] = end + (1.2 if "M093" in mods else 0.0)
		var dealt := ModuleImpact.apply(combat, tower, mob, roundi(damage * power), mob == first)
		if central and dealt:
			combat.trigger_module(tower, "M032", mob.position)

static func neutralize(mob: MobState, now: float) -> void:
	mob.disable_field(now, 1.62 if mob.marks.has("echo") else 2.97)
	mob.marks.disrupted_at = now
	mob.marks.echo = true
