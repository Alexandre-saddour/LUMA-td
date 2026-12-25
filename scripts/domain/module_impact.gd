class_name ModuleImpact
extends RefCounted
## Modificateurs avant le coup, puis marques, contrôle et effets de mort.
## Une copie de l'arme est un tir complet. Les dégâts dérivés conservent
## les bonus et les altérations, sans programmer un nouveau départ.

enum Kind { WEAPON, AREA, CHARGE }

const BATTERY_BONUS := .25
const DENSE_CORE_BONUS := .40

static func secondary(combat: Combat, tower: TowerState, mob: MobState, base: int, charge := false) -> void:
	if not tower:
		if combat.hit(mob, base, false, null, false, true) and mob.hp == 0:
			on_kill(combat, null, mob)
		return
	_resolve(combat, tower, mob, base, false, Kind.CHARGE if charge else Kind.AREA)

## Les braises peuvent franchir un seuil ou achever un porteur de marque.
## Elles ne se renouvellent jamais elles-mêmes.
static func burn_tick(combat: Combat, tower: TowerState, mob: MobState, damage: int) -> void:
	var before := mob.hp
	if not combat.hit(mob, damage, false, tower):
		return
	var killed := mob.hp == 0
	if tower:
		_shatter(combat, tower, mob, before, tower.damage)
		_detonate_charge(combat, tower, mob)
	combat.effects.ignite(combat, mob.position)
	if killed:
		on_kill(combat, tower, mob)

static func apply(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool,
		teamwork := false, crushing := false) -> int:
	return _resolve(combat, tower, mob, base, primary, Kind.WEAPON, teamwork, crushing)

static func _resolve(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool, kind: Kind,
		teamwork := false, crushing := false, share := 0.0, contact := {}) -> int:
	if not mob.targetable or base <= 0:
		return 0
	var mods := tower.fitted
	var m := mob.marks
	var direct_hit := kind == Kind.WEAPON and tower.definition.attack.is_direct()
	var area_hit := kind != Kind.WEAPON or tower.definition.attack.is_area() or tower.definition.id == "railgun"
	var amount := base
	var bonus := TowerRank.TEAMWORK_PERCENT * .01 if teamwork else 0.0
	# Attendre la résolution des protections avant de signaler un bonus de dégâts.
	var triggered: Array[String] = []
	if "M080" in mods and mob.is_slowed(combat.time):
		bonus += .45
		triggered.append("M080")
	if kind == Kind.WEAPON and "M029" in mods and tower.definition.id == "railgun" and tower.counters.aligned > 0:
		bonus += mini(5, tower.counters.aligned) * .065
		triggered.append("M029")
	var siege: bool = primary and "M002" in mods and combat.time >= m.get("rest", 0.0)
	if siege:
		amount += mini(roundi(mob.max_hp * .032), roundi(base * (.38 if mob.species.boss else .75)))
	if "M004" in mods and primary:
		bonus += .20
	if "M003" in mods and primary:
		var streak: int = tower.counters.get("streaks", {}).get(mob.id, 0)
		if streak:
			bonus += streak * .10
			triggered.append("M003")
	if "M016" in mods and not mob.injured:
		bonus += .48
		triggered.append("M016")
	if "M017" in mods and mob.hp * 10 < mob.max_hp * 3:
		bonus += .65
		triggered.append("M017")
	if "M020" in mods:
		var alone := true
		for other in combat.effects.targets:
			if other != mob and other.hp > 0 and combat.effects.route.distance(mob.position, other.position) < 160:
				alone = false
				break
		if alone:
			bonus += 1.50
			triggered.append("M020")
	# Un projectile en vol peut atteindre sa cible hors de portée ou au pas
	# de son retour, avant que la tour ne recommence à choisir une cible.
	if "M035" in mods and combat.effects.boundary(tower, mob,
			combat.effects.route.distance(tower.position, mob.position) <= tower.radius):
		bonus += .70
		triggered.append("M035")
	if "M041" in mods and combat.effects.route.distance(tower.position, mob.position) <= tower.radius * .65:
		bonus += .28
		triggered.append("M041")
	if "M068" in mods and mob.speed_now > 95:
		bonus += clampf((mob.speed_now - 95) * .0054, 0, .38)
		triggered.append("M068")
	if "M078" in mods:
		var count := mob.weakness_count(combat.time)
		bonus += .35 * mini(3, count)
		if count:
			triggered.append("M078")
	if area_hit and combat.time < m.get("beacon", 0.0):
		bonus += .27
	var retort: bool = direct_hit and "M082" in mods and combat.time < m.get("heavy", 0.0) and tower.build_id != m.get("heavy_owner", 0)
	if retort:
		bonus += .54
	var fires: Array[Dictionary] = []
	if "M083" in mods:
		var remaining := 0
		if combat.time < m.get("burn", 0.0):
			remaining = maxi(0, 1 + floori((m.burn - m.burn_next) * 2 + .001)) * m.heat
		fires = combat.effects.fires_under(mob)
		for pool in fires:
			remaining += pool.left * pool.damage
		if remaining:
			amount += roundi(remaining * 1.80)
			triggered.append("M083")
	if direct_hit and combat.time < m.get("window", 0.0):
		bonus += .4725
	var before := mob.hp
	var power := roundi(amount + base * bonus)
	var hit: int
	if share > 0:
		hit = combat.burn(mob, power, tower, share, contact)
		if hit:
			contact.cycle = tower.last_shot
			contact.factor = float(power) / base
	else:
		hit = combat.hit(mob, power, direct_hit, tower, crushing)
	if hit == 0:
		return 0
	var killed := mob.hp == 0
	for id in triggered:
		combat.trigger_module(tower, id, mob.position)
	if direct_hit:
		m.erase("window")
	if retort:
		combat.trigger_module(tower, "M082", mob.position)
		m.erase("heavy")
		m.erase("heavy_owner")
		if tower.counters.get("combined_shot", -INF) != tower.last_shot:
			tower.counters.combined_shot = tower.last_shot
			tower.cooldown += tower.period * .15
	if area_hit:
		# Un autre module peut préparer Tir combiné sur cette même tour.
		# Le rayon de base d'un Railgun ne s'amplifie pas tout seul.
		combat.mark_area_hit(mob, tower.build_id if kind == Kind.WEAPON else 0)
	if siege:
		m.rest = combat.time + 2
		combat.trigger_module(tower, "M002", mob.position)
	if "M035" in triggered:
		tower.counters.visits[mob.id] = "inside"
	if "M083" in triggered:
		m.erase("burn")
		for pool in fires:
			if not pool.has("consumed"):
				pool.consumed = []
			pool.consumed.append(mob.id)
	# Un nouveau tir ne doit pas raccourcir une marque prolongée par Hors saison.
	if "M001" in mods:
		combat.trigger_module(tower, "M001", mob.position)
		var heat := maxi(1, roundi(base * .074))
		if combat.time >= m.get("burn", 0.0):
			m.burn_next = combat.time + .5
		elif heat < m.heat:
			# Un tir moins puissant renouvelle les braises sans les affaiblir.
			heat = m.heat
		m.burn = maxf(m.get("burn", 0.0), combat.time + 2)
		m.heat = heat
		m.burn_owner = combat.effects.remember(tower)
	if "M022" in mods:
		combat.trigger_module(tower, "M022", mob.position)
		m.wound = maxf(m.get("wound", 0.0), combat.time + 3.0)
		m.wound_owner = tower.build_id
	if "M033" in mods:
		combat.trigger_module(tower, "M033", mob.position)
		var previous: int = m.burst_damage if combat.time < m.get("burst", 0.0) else 0
		m.burst = combat.time + 2
		m.burst_damage = maxi(previous, roundi(base * .42))
		m.burst_owner = combat.effects.remember(tower)
	_shatter(combat, tower, mob, before, base)
	if "M075" in mods and primary and mob.is_slowed(combat.time):
		mob.thaw()
		combat.trigger_module(tower, "M075", mob.position, Vector2.INF, 145)
		combat.effects.area(combat, mob.position, 145, roundi(base * .80), mob, tower)
	_detonate_charge(combat, tower, mob)
	# Une charge peut en allumer une autre, sans en reposer sur ses victimes.
	if kind != Kind.CHARGE and "M077" in mods and mob.hp > 0:
		combat.trigger_module(tower, "M077", mob.position)
		m.charger = tower.definition.id
		m.charge = combat.time + 2
		m.bomb = tower.charge_damage
		m.charge_owner = combat.effects.remember(tower)
	if "M079" in mods:
		combat.trigger_module(tower, "M079", mob.position)
		m.beacon = maxf(m.get("beacon", 0.0), combat.time + 2.5)
		m.beacon_owner = tower.build_id
	if "M080" in triggered:
		for key in ["burn", "beacon", "wound"]:
			if combat.time < m.get(key, 0.0):
				m[key] += 2
	if killed:
		on_kill(combat, tower, mob)
	elif mob.hp > 0:
		_control(combat, tower, mob, primary)
	return hit

static func _detonate_charge(combat: Combat, tower: TowerState, mob: MobState) -> void:
	var m := mob.marks
	if tower.definition.id == m.get("charger", "") or combat.time >= m.get("charge", 0.0):
		return
	m.erase("charge")
	var owner := combat.effects.owner(m, "charge_owner")
	combat.trigger_module(owner, "M077", mob.position, Vector2.INF, 110)
	combat.effects.area(combat, mob.position, 110, m.bomb, null, owner, true)

static func _shatter(combat: Combat, tower: TowerState, mob: MobState, before: int, base: int) -> void:
	var body := mob.leader if mob.twin else mob
	if "M024" in tower.fitted and before * 2 >= mob.max_hp and mob.hp * 2 < mob.max_hp and not body.marks.has("shattered"):
		body.marks.shattered = true
		combat.trigger_module(tower, "M024", mob.position, Vector2.INF, 115)
		combat.effects.area(combat, mob.position, 115, roundi(base * .60), mob, tower)

static func on_kill(combat: Combat, tower: TowerState, mob: MobState) -> void:
	var m := mob.marks
	if tower and "M011" in tower.fitted:
		combat.trigger_module(tower, "M011", mob.position, tower.position)
		var active: bool = combat.time < tower.counters.get("grace", 0.0)
		tower.counters.grace = maxf(combat.time, tower.counters.get("grace", 0.0)) + 5.0
		tower.counters.grace_start = combat.time
		if not active:
			tower.cooldown /= 1.2
	if combat.time < m.get("burst", 0.0):
		m.erase("burst")
		var owner := combat.effects.owner(m, "burst_owner")
		combat.trigger_module(owner, "M033", mob.position, Vector2.INF, 100)
		combat.effects.area(combat, mob.position, 100, m.burst_damage, mob, owner)

static func _control(combat: Combat, tower: TowerState, mob: MobState, primary: bool) -> void:
	var mods := tower.fitted
	var m := mob.marks
	if primary and "M071" in mods and combat.time >= m.get("push", 0.0):
		var path := mob.route if mob.route else combat.effects.route
		var bend := absf(angle_difference(path.sample(mob.distance - 35).get_rotation(), path.sample(mob.distance + 60).get_rotation()))
		if bend >= .22:
			m.push = combat.time + 3
			var start := mob.position
			if mob.returning or mob.species.boss or mob.leader or mob.phase != "" or mob.is_frozen(combat.time):
				mob.slow_down(.81, combat.time + .9)
			else:
				mob.place(path, mob.distance - 70.2)
			combat.trigger_module(tower, "M071", mob.position, start)
	if "M073" in mods:
		combat.effects.mark_relay(combat, tower, mob)

## Une marque ou un recul ne doit pas se redéclencher à chaque image.
## Seuls les dégâts et les seuils de PV sont continus.
static func expose(combat: Combat, tower: TowerState, mob: MobState, base: int, primary: bool, share: float, contacts: Dictionary) -> void:
	if not mob.targetable:
		return
	if not contacts.has(mob.id):
		contacts[mob.id] = {}
	var contact: Dictionary = contacts[mob.id]
	if contact.get("cycle", -INF) != tower.last_shot:
		if _resolve(combat, tower, mob, base, primary, Kind.WEAPON, false, false, share, contact):
			combat.effects.ignite(combat, mob.position)
		return
	var before := mob.hp
	if combat.burn(mob, roundi(base * contact.factor), tower, share, contact):
		var killed := mob.hp == 0
		_shatter(combat, tower, mob, before, base)
		combat.effects.ignite(combat, mob.position)
		if killed:
			on_kill(combat, tower, mob)
