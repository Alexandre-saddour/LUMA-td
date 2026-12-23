class_name ModuleImpact
extends RefCounted
## Modificateurs avant le coup, puis marques, contrôle et effets de mort.
## Les impacts secondaires vont directement à Combat.hit pour éviter les chaînes.

static func apply(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool,
		teamwork := false, crushing := false, share := 0.0) -> int:
	if not mob.targetable:
		return 0
	var mods := tower.fitted
	var m := mob.marks
	var direct_hit := tower.definition.attack.is_direct()
	var comet := tower.definition.id == "comete"
	var amount := base
	var bonus := TowerRank.TEAMWORK_PERCENT * .01 if teamwork else 0.0
	if "M080" in mods and mob.slow > 0:
		bonus += .18
	if "M029" in mods and tower.definition.id == "railgun":
		bonus += mini(5, tower.counters.aligned) * .065
	if tower.definition.id == "acide":
		if "M085" in mods and not mob.slow:
			mob.slow_down(.13, combat.time + 1.32)
		if "M056" in mods:
			m["print_%d" % tower.slot] = combat.time + 2.0
	var siege: bool = primary and "M002" in mods and combat.time >= m.get("rest", 0.0)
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
		for other in combat.effects.targets:
			if other != mob and other.hp > 0 and combat.effects.route.distance(mob.position, other.position) < 160:
				alone = false
				break
		if alone:
			bonus += .38
	if "M035" in mods and m.get("sector_%d" % tower.slot, 0) == 2:
		bonus += .70
	if "M041" in mods and combat.effects.route.distance(tower.position, mob.position) <= tower.radius * .65:
		bonus += .28
	if "M068" in mods:
		bonus += clampf((mob.speed_now - 95) * .0054, 0, .38)
	if "M078" in mods:
		var count := int(mob.slow > 0) + int(mob.disabled_until > combat.time) + int(mob.is_frozen(combat.time))
		for key in MobState.DEBUFF_MARKS:
			count += int(combat.time < m.get(key, 0.0))
		bonus += .1 * mini(3, count)
	if comet and combat.time < m.get("beacon", 0.0):
		bonus += .27
	var retort: bool = "M082" in mods and combat.time < m.get("heavy", 0.0)
	if retort:
		bonus += .54
	if "M083" in mods and combat.time < m.get("burn", 0.0):
		amount += roundi((1 + floori((m.burn - m.burn_next) * 2)) * m.heat * 1.38)
	if direct_hit and combat.time < m.get("window", 0.0):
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
		m.inherit = combat.time + 3.0
		mob.slow_down(.40, combat.time + 2.0)
	if direct_hit:
		m.erase("window")
	if retort:
		m.erase("heavy")
		tower.cooldown += tower.period * .15
	if comet:
		m.heavy = combat.time + 1.5
	if siege:
		m.rest = combat.time + 2
	if "M035" in mods and m.get("sector_%d" % tower.slot, 0) == 2:
		m["sector_%d" % tower.slot] = 3
	if "M083" in mods:
		m.erase("burn")
	# Un nouveau tir ne doit pas raccourcir une marque prolongée par Hors saison.
	if "M001" in mods:
		if combat.time >= m.get("burn", 0.0):
			m.burn_next = combat.time + .5
		m.burn = maxf(m.get("burn", 0.0), combat.time + 2)
		m.heat = maxi(1, roundi(base * .074))
	if "M018" in mods:
		m.rivet = maxf(m.get("rivet", 0.0), combat.time + 1.6)
	if "M022" in mods:
		m.wound = maxf(m.get("wound", 0.0), combat.time + 3.0)
	_shatter(combat, tower, mob, before, base)
	if "M033" in mods:
		m.burst = combat.time + 2
		m.burst_damage = roundi(base * .42)
		m.burst_owner = tower.build_id
	if "M075" in mods and primary and mob.slow > 0:
		mob.thaw()
		combat.effects.area(combat, mob.position, 145, roundi(base * .48), mob, tower)
	if tower.definition.id != m.get("charger", "") and combat.time < m.get("charge", 0.0):
		m.erase("charge")
		combat.effects.area(combat, mob.position, 110, m.bomb, null, combat.effects.owner(m, "charge_owner"))
	if "M077" in mods:
		m.charger = tower.definition.id
		m.charge = combat.time + 2
		m.bomb = tower.charge_damage
		m.charge_owner = tower.build_id
	if "M079" in mods:
		m.beacon = combat.time + 2.5
	if "M080" in mods and mob.slow > 0 and not m.has("extended"):
		for key in ["burn", "rivet", "wound"]:
			if combat.time < m.get(key, 0.0):
				m[key] += 2
				m.extended = true
	if mob.hp > 0:
		_control(combat, tower, mob, primary, base)
	else:
		_on_kill(combat, tower, mob, primary)
	return hit

static func _shatter(combat: Combat, tower: TowerState, mob: MobState, before: int, base: int) -> void:
	if "M024" in tower.fitted and before * 2 > mob.max_hp and mob.hp * 2 <= mob.max_hp and not mob.marks.has("shattered"):
		mob.marks.shattered = true
		combat.effects.area(combat, mob.position, 115, roundi(base * .60), mob)

static func _on_kill(combat: Combat, tower: TowerState, mob: MobState, primary: bool) -> void:
	var m := mob.marks
	if primary and "M011" in tower.fitted:
		var active: bool = combat.time < tower.counters.get("grace", 0.0)
		tower.counters.grace = maxf(combat.time, tower.counters.get("grace", 0.0)) + 5.0
		if not active:
			tower.cooldown /= 1.2
	if combat.time < m.get("burst", 0.0):
		combat.effects.area(combat, mob.position, 100, m.burst_damage, mob, combat.effects.owner(m, "burst_owner"))
	if combat.time < m.get("refund", 0.0):
		var freezer := combat.effects.owner(m, "freezer")
		if freezer and freezer in combat.effects.defenses and combat.effects.route.distance(freezer.position, mob.position) <= freezer.radius:
			var gain := minf(.16, .43 - freezer.counters.refund)
			freezer.counters.refund += gain
			freezer.cooldown = maxf(0.0, freezer.cooldown - freezer.period * gain)

static func _control(combat: Combat, tower: TowerState, mob: MobState, primary: bool, base: int) -> void:
	var mods := tower.fitted
	var m := mob.marks
	if "M039" in mods or "M071" in mods:
		var path := mob.route if mob.route else combat.effects.route
		var bend := absf(angle_difference(path.sample(mob.distance - 35).get_rotation(), path.sample(mob.distance + 60).get_rotation()))
		if bend >= .22:
			if "M039" in mods and combat.time >= m.get("turn", 0.0):
				mob.slow_down(.55, combat.time + .8)
				m.turn = combat.time + 2
			if primary and "M071" in mods and combat.time >= m.get("push", 0.0):
				m.push = combat.time + 3
				if mob.returning or mob.species.boss or mob.leader or mob.phase != "" or mob.is_frozen(combat.time):
					mob.slow_down(.6, combat.time + .9)
				else:
					mob.place(path, mob.distance - 52)
	if "M043" in mods and not m.has("stopped") and combat.effects.route.distance(tower.position, mob.position) >= tower.radius * .85:
		mob.slow_down(1, combat.time + .6)
		m.stopped = true
	if "M067" in mods:
		mob.cap_speed(combat.time + 2.2)
	if "M069" in mods and combat.time < m.get("pass_time", 0.0):
		mob.slow_down(.6, combat.time + 1.0)
		m.erase("pass_time")
	if "M070" in mods:
		var gap := INF
		for other in combat.effects.targets:
			if other.hp > 0 and other.remaining > mob.remaining and mob.shares_lane(other):
				gap = minf(gap, other.remaining - mob.remaining)
		if gap >= 90 and gap <= 210:
			mob.slow_down(.45, combat.time + 1)
	if "M072" in mods and combat.time >= m.get("trap", 0.0):
		m.trap = combat.time + 2
		m.walked = 0.0
		m.steps = 4
		m.trap_damage = maxi(1, roundi(base * .087))
		m.trap_owner = tower.build_id
	if "M073" in mods:
		m.relay = combat.time + 3
		m.origin = tower.slot

## Une marque ou un recul ne doit pas se redéclencher à chaque image.
## Seuls les dégâts et les seuils de PV sont continus.
static func expose(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool, share: float) -> void:
	if not mob.targetable:
		return
	var contacts: Dictionary = tower.counters.contacts
	if not contacts.has(mob.id):
		contacts[mob.id] = {}
	var contact: Dictionary = contacts[mob.id]
	if contact.get("cycle", -INF) != tower.last_shot:
		apply(combat, tower, mob, base, primary, false, false, share)
		return
	var before := mob.hp
	if combat.burn(mob, roundi(base * contact.factor), tower, share, contact):
		_shatter(combat, tower, mob, before, base)
		if mob.hp == 0:
			_on_kill(combat, tower, mob, primary)
