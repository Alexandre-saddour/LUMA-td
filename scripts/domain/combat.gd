class_name Combat
extends RefCounted
## Ciblage commun et résolution des impacts. La définition choisit l’attaque.

var _route: GroundPath
var _routes: Array[GroundPath] = []
var _bounds: Rect2
var time := 0.0
var projectiles: Array[Projectile] = []
var _barrage := RandomNumberGenerator.new()
var _events: MatchEvents
var _wind_active := false
var _towers: Array[TowerState]
var effects := preload("res://scripts/domain/module_effects.gd").new()
var abilities := preload("res://scripts/domain/abilities.gd").new()

func _init(path: GroundPath, events: MatchEvents, bounds := BoardLayout.TERRAIN, routes: Array[GroundPath] = []) -> void:
	_route = path
	_routes.assign(routes if not routes.is_empty() else [path])
	_bounds = bounds
	_events = events
	# Une série indépendante des animations et des autres parties.
	_barrage.seed = roundi(path.length * 100)

## Résultat avant écrêtage aux PV restants. Une protection qui absorbe
## l’impact renvoie zéro et ne déclenche aucun bonus offensif.
func hit(mob: MobState, amount: int, direct := false, source: TowerState = null, crushing := false, area := false) -> int:
	if not mob.targetable or amount <= 0:
		return 0
	if area and time < mob.marks.get("beacon", 0.0):
		amount = roundi(amount * 1.27)
	if crushing:
		mob.marks.crushed = time + TowerRank.WOUND_DURATION
		mob.marks.wound = maxf(mob.marks.get("wound", 0.0), mob.marks.crushed)
	else:
		amount = _protected_amount(mob, amount, direct)
		if not amount:
			return 0
	if direct and source:
		var body := mob.leader if mob.twin else mob
		if source.specialization == TowerRank.IMPALE:
			amount += _plant_shell(body, amount)
		elif source.specialization == TowerRank.ROADBLOCK and not body.is_blocking(time):
			body.marks.block = time + TowerRank.BLOCK_DURATION
			body.speed_now = 0.0
	var dealt := _damage(mob, amount, source, time)
	if area and dealt > 0:
		mark_area_hit(mob)
	return dealt

func mark_area_hit(mob: MobState, source_id := 0) -> void:
	var m := mob.marks
	if time < m.get("heavy", 0.0) and m.get("heavy_owner", 0) != source_id:
		m.heavy_owner = 0
	else:
		m.heavy_owner = source_id
	m.heavy = maxf(m.get("heavy", 0.0), time + 1.5)

func _plant_shell(mob: MobState, amount: int) -> int:
	# La victime conserve les obus, même si les Canons changent de cible.
	var m := mob.marks
	m.shells = m.get("shells", 0) + 1
	m.payload = m.get("payload", 0) + amount
	if m.shells < TowerRank.SHELL_COUNT:
		return 0
	var extra: int = m.payload
	m.erase("shells")
	m.erase("payload")
	_events.detonation.emit(TowerRank.IMPALE, mob.position, 107.0)
	return extra

func _protected_amount(mob: MobState, amount: int, direct: bool) -> int:
	if mob.armor or mob.momentum_armor:
		amount = maxi(1, amount - mob.impact_armor())
	if mob.shield and mob.shield.field_active(time):
		if mob.shield.species.boss:
			return 0
		amount = maxi(1, roundi(amount * 0.6))
	match mob.species.id:
		"galeo":
			amount = maxi(1, amount - 5)
		"perline", "noctin":
			if mob.charges > 0 and (direct or mob.species.id == "perline"):
				mob.charges -= 1
				mob.last_hit = time
				return 0
		"sirocco":
			amount = maxi(1, roundi(amount * (1.0 - 0.22 * mob.charges)))
	return amount

## Le blindage s'applique à la puissance d'un tir avant de répartir les dégâts
## sur le temps d'exposition. Une perle absorbe un cycle entier du cercle.
func burn(mob: MobState, power: int, tower: TowerState, share: float, contact: Dictionary) -> int:
	if contact.get("absorbed", -INF) == tower.last_shot:
		return 0
	var charges := mob.charges
	var amount := _protected_amount(mob, power, false)
	if amount <= 0:
		if mob.charges < charges:
			contact.absorbed = tower.last_shot
		return 0
	var due: float = contact.get("remainder", 0.0) + amount * share
	amount = roundi(due)
	contact.remainder = due - amount
	contact.last = time
	return _damage(mob, amount, tower, time, false) if amount > 0 else 0

func _damage(mob: MobState, amount: int, source: TowerState, now: float, flash := true) -> int:
	mob.injured = true
	var was_charging := mob.charging
	mob.hp = maxi(0, mob.hp - amount)
	if flash:
		mob.last_hit = now
	if mob.hp == 0:
		if source and source.definition.id == "sniper":
			source.kills += 1
			if source.specialization == TowerRank.HEADHUNTER:
				_events.scored.emit(source)
		_events.killed.emit(mob.leader if mob.twin else mob)
		return amount
	mob.wounded(now)
	if not was_charging and mob.charging:
		_events.charged.emit(mob)
	return amount

func watch_inhibition(mob: MobState, towers: Array[TowerState]) -> void:
	_towers = towers
	if not mob.inhibited.is_connected(_on_inhibited):
		mob.inhibited.connect(_on_inhibited)

func inhibit(tower: TowerState, mob: MobState, until: float, towers: Array[TowerState], interrupted := false) -> void:
	var light := mob.species.id == "lampion" and mob.field_active(time)
	mob.inhibited_until = maxf(mob.inhibited_until, until)
	if not tower.specialization:
		return
	watch_inhibition(mob, towers)
	if tower.specialization == TowerRank.TRANSFER:
		# La source garde ses propres délais. Un socle revendu ne les transmet pas.
		tower.counters[mob.id] = until
		if light or interrupted:
			_transfer(tower, time)
	elif tower.specialization == TowerRank.INVERSION:
		mob.marks.inversion = maxf(mob.marks.get("inversion", 0.0), until)

func _on_inhibited(mob: MobState, healing: int, now: float) -> void:
	for tower in _towers:
		if tower and tower.specialization == TowerRank.TRANSFER and now < tower.counters.get(mob.id, 0.0):
			_transfer(tower, now)
	# Un même soin ne peut être retourné qu'une fois, même dans deux champs.
	if healing > 0 and now < mob.marks.get("inversion", 0.0):
		_events.inverted.emit(mob, healing)
		_damage(mob, healing, null, now)

func _transfer(source: TowerState, now: float) -> void:
	# Une seule impulsion pour le groupe, même si plusieurs ennemis se soignent.
	if source.counters.get("transfer_at", -INF) == now:
		return
	source.counters.transfer_at = now
	var radius := source.radius
	for ally in _towers:
		if not ally or ally == source or _route.distance(ally.position, source.position) > radius:
			continue
		var signal_boost: bool = ally.boosted_until <= now or now >= source.counters.get("visual_at", 0.0)
		ally.boosted_until = now + TowerRank.TRANSFER_DURATION
		if signal_boost:
			_events.boosted.emit(source, ally)
	if now >= source.counters.get("visual_at", 0.0):
		source.counters.visual_at = now + 1.0

func launch_projectile(tower: TowerState, target: MobState, delay: float, speed: float) -> void:
	var duration := delay + _route.distance(tower.position, target.position) / speed
	projectiles.append(Projectile.new(tower, target, maxf(0.00001, duration)))

## Le blizzard agit indépendamment de la cadence des dégâts. On mesure le
## rayon au sol, y compris les bonus d'usine et le module Cœur dense.
func apply_wind(mobs: Array[MobState], towers: Array[TowerState]) -> void:
	if _wind_active:
		for mob in mobs:
			mob.wind_slow = 0.0
		_wind_active = false
	for tower in towers:
		if not tower or tower.specialization != TowerRank.BLIZZARD:
			continue
		_wind_active = true
		var radius := tower.radius
		for mob in mobs:
			if not mob.targetable or _route.distance(tower.position, mob.position) > radius:
				continue
			var body := mob.leader if mob.twin else mob
			var strength: float = PulseAttack.slow_strength(tower, body)
			body.wind_slow = maxf(body.wind_slow, strength * body.species.slow_factor)
	if _wind_active:
		for mob in mobs:
			if mob.twin:
				mob.wind_slow = mob.leader.wind_slow

func resolve(dt: float, now: float, mobs: Array[MobState], towers: Array[TowerState]) -> void:
	time = now
	_towers = towers
	# Les nouvelles positions doivent bénéficier à toutes les tours, même
	# si une Luciole tire avant Givre dans l'ordre des socles.
	apply_wind(mobs, towers)
	effects.advance(self, _route, mobs, towers)
	_advance_projectiles(dt)
	abilities.resolve(self, mobs, _route, _events)
	for tower in towers:
		if tower:
			_activate(tower, mobs, dt)

func _advance_projectiles(dt: float) -> void:
	for projectile in projectiles:
		if projectile.advance(dt):
			BlastEffects.blast(self, projectile)
			_events.exploded.emit(projectile)
	for i in range(projectiles.size() - 1, -1, -1):
		if projectiles[i].elapsed >= projectiles[i].duration:
			projectiles.remove_at(i)

func _preferred(tower: TowerState, candidate: MobState, distance: float, current: MobState, best_distance: float) -> bool:
	if tower.definition.attack.is_direct():
		var pulls := candidate.species.id == "aimantin" and candidate.field_active(time)
		var pulled := current.species.id == "aimantin" and current.field_active(time)
		if pulls != pulled:
			return pulls
	if "M013" in tower.fitted and tower.counters.get("shots", 0) % 2 == 1 and candidate.injured != current.injured:
		return candidate.injured
	if tower.prioritize_strategic and candidate.species.strategic != current.species.strategic:
		return candidate.species.strategic
	match tower.priority:
		TowerState.NEAREST:
			if distance != best_distance:
				return distance < best_distance
		TowerState.LEAST_HP:
			if candidate.hp != current.hp:
				return candidate.hp < current.hp
		TowerState.MOST_HP:
			if candidate.hp != current.hp:
				return candidate.hp > current.hp
	# Les portails peuvent être à des distances différentes de la serre.
	return candidate.remaining <= current.remaining

func _activate(tower: TowerState, mobs: Array[MobState], dt: float) -> void:
	if tower.boosted_until > 0 and tower.boosted_until <= time:
		tower.boosted_until = 0.0
	var prison := tower.specialization == TowerRank.ICE_PRISON
	var nearby: Array[MobState] = []
	var first: MobState
	var best_distance := INF
	var double_shot := tower.specialization == TowerRank.DOUBLE_SHOT
	var second: MobState
	var second_distance := INF
	var radius := tower.radius
	for mob in mobs:
		if not mob.targetable:
			if mob.phase == "ghost" and "M091" in tower.fitted and tower.cooldown == 0 and _route.distance(tower.position, mob.position) <= radius:
				PulseAttack.neutralize(mob, time)
				if tower.specialization == TowerRank.TRANSFER and mob.targetable:
					_transfer(tower, time)
			if not mob.targetable:
				continue
		var distance := _route.distance(tower.position, mob.position)
		if "M035" in tower.fitted:
			effects.boundary(tower, mob, distance <= radius)
		if distance > radius:
			continue
		nearby.append(mob)
		# Le gel ne retire personne de la zone de dégâts et de ralentissement.
		if prison and (mob.is_frozen(time) or mob.species.slow_factor <= 0):
			continue
		# Même priorité, une seule mesure de distance par ennemi.
		if not first or _preferred(tower, mob, distance, first, best_distance):
			if double_shot and first and not mob.shares_health(first):
				second = first
				second_distance = best_distance
			first = mob
			best_distance = distance
		elif double_shot and not mob.shares_health(first) and (not second or _preferred(tower, mob, distance, second, second_distance)):
			second = mob
			second_distance = distance
	if prison and time < tower.ability_ready_at and tower.target and tower.target.is_frozen(time) \
			and tower.counters.get("prisoner", 0) == tower.target.id and tower.target in nearby:
		first = tower.target
	tower.target = first if tower.can_target else null
	tower.second_target = second
	if nearby.is_empty():
		tower.counters.erase("since")
		effects.idle(tower, _routes)
		return
	tower.counters.erase("mine_since")
	if not first:
		# Aucun ennemi ne peut être gelé. L'onde part quand même.
		first = nearby[0]
	if tower.specialization in TowerRank.AUTO_COOLDOWNS:
		abilities.trigger(tower, first, nearby, time, _events)
	if tower.definition.id == "artillerie" and tower.cooldown <= 0.0:
		first = nearby[_barrage.randi_range(0, nearby.size() - 1)]
	tower.aim = _route.ground_delta(tower.position, first.position)
	if tower.specialization == TowerRank.FIRE_RING:
		BlastEffects.fire_ring(self, tower, first, nearby, dt)
		return
	if tower.cooldown > 0.0:
		return
	tower.cooldown = tower.period
	effects.begin(tower, first, nearby.size())
	tower.shot_aim = tower.aim
	tower.last_shot = time
	if tower.specialization == TowerRank.WALL_BOUNCE:
		tower.rail = TowerState.RailShot.new()
		tower.rail.bounce(tower.position, first.position, _bounds)
	elif tower.specialization == TowerRank.GUIDED_SHOT:
		tower.rail = TowerState.RailShot.new()
		tower.rail.guide(tower.position, first, radius)
	_events.fired.emit(tower, first)
	tower.definition.attack.fire(self, tower, first, nearby)
	effects.follow_up(self, tower, first, nearby)

func capture_state() -> Dictionary:
	return {"barrage": _barrage.state, "effects": effects.capture_state(),
		"abilities": abilities.casts.duplicate(true)}

func restore_state(data: Dictionary, casts: Variant, board: BoardLayout) -> bool:
	var barrage: Variant = data.get("barrage", _barrage.state)
	if not barrage is int or not effects.restore_state(data.get("effects")):
		return false
	if not abilities.restore(casts, board):
		return false
	_barrage.state = barrage
	return true
