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
var constellations := preload("res://scripts/domain/constellations.gd").new()

func set_routes(routes: Array[GroundPath]) -> void:
	_route = routes[0]
	_routes.assign(routes)

func _init(path: GroundPath, events: MatchEvents, bounds := BoardLayout.TERRAIN, routes: Array[GroundPath] = []) -> void:
	_route = path
	_routes.assign(routes if not routes.is_empty() else [path])
	_bounds = bounds
	_events = events
	# Une série indépendante des animations et des autres parties.
	_barrage.seed = roundi(path.length * 100)

func trigger_module(tower: TowerState, id: String, point: Vector2, origin := Vector2.INF, radius := 0.0) -> void:
	# Une charge ou une marque peut survivre à la vente de sa tour.
	if tower:
		tower.triggered_at[id] = time
	_events.module_triggered.emit(tower, id, point, origin, radius)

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
		"duvet":
			amount = maxi(1, roundi(amount * (1.0 - 0.2 * mob.charges)))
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
	var first_wound := not mob.injured
	mob.injured = true
	var was_charging := mob.charging
	var before := mob.hp
	mob.hp = maxi(0, before - amount)
	_events.damaged.emit(source, mob, amount, before - mob.hp)
	if flash:
		mob.last_hit = now
	if mob.hp == 0:
		if mob.marks.has("refunds"):
			effects.refund_on_kill(self, mob, now)
		if source and source.definition.id == "sniper":
			source.kills += 1
			if source.specialization == TowerRank.HEADHUNTER:
				_events.scored.emit(source)
		_events.killed.emit(mob.leader if mob.twin else mob)
		return amount
	mob.wounded(now, first_wound)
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
		if mob.hp == 0:
			ModuleImpact.on_kill(self, null, mob)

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

func launch_projectile(tower: TowerState, target: MobState, delay: float, speed: float, damage: int) -> void:
	var duration := delay + _route.distance(tower.position, target.position) / speed
	var main := Projectile.new(tower, target, maxf(0.00001, duration), damage)
	projectiles.append(main)
	if main.adjusted and "M081" in tower.fitted:
		for side in [-1, 1]:
			projectiles.append(main.flank(side))
		trigger_module(tower, "M081", tower.position)
	# Le bonus appartient au seul projectile suivant, même si deux vols se chevauchent.
	tower.counters.erase("width")
	tower.counters.erase("missed")

## Le blizzard agit indépendamment de la cadence des dégâts. On mesure le
## rayon au sol, y compris les bonus d'usine.
func apply_wind(mobs: Array[MobState], towers: Array[TowerState]) -> void:
	if _wind_active:
		for mob in mobs:
			mob.wind_slow = 0.0
		_wind_active = false
	for tower in towers:
		if not tower or tower.specialization != TowerRank.BLIZZARD:
			continue
		_wind_active = true
		tower.counters.erase("M085")
		var radius := tower.radius
		for mob in mobs:
			if not mob.targetable or _route.distance(tower.position, mob.position) > radius:
				continue
			var body := mob.leader if mob.twin else mob
			var strength: float = PulseAttack.slow_strength(tower, body)
			if body.species.slow_factor > 0 and "M085" in tower.fitted and not body.timed_slow:
				tower.counters.M085 = true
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
	abilities.resolve(self, _events)
	for tower in towers:
		if tower:
			var state := tower.counters
			if state.has("isolated") and now + .000001 >= state.isolated.at:
				_extra_shot(tower, mobs, "isolated")
			if state.has("burst") and now + .000001 >= state.burst.at:
				_extra_shot(tower, mobs, "burst")
			if state.has("backup") and now + .000001 >= state.backup.at:
				_extra_shot(tower, mobs, "backup")
			if state.has("combined") and now + .000001 >= state.combined.at:
				_extra_shot(tower, mobs, "combined")
			_activate(tower, mobs, dt)

## Le calendrier appartient à la tour. Une vente ou une nouvelle vague
## annule les départs en attente. Un projectile déjà lancé reste autonome.
func _extra_shot(tower: TowerState, mobs: Array[MobState], key: String) -> void:
	var shot: Dictionary = tower.counters[key]
	tower.counters.erase(key)
	var nearby: Array[MobState] = []
	var first: MobState
	var second: MobState
	var origin := tower.position
	var radius := tower.radius
	for mob in mobs:
		if not mob.targetable or _route.distance(origin, mob.position) > radius:
			continue
		nearby.append(mob)
		if mob.id == shot.first:
			first = mob
		elif mob.id == shot.second:
			second = mob
	if key == "combined":
		if "M100" in tower.fitted and not effects.isolated(tower):
			return
		key = "burst" if shot.module == "M006" else "isolated"
	if key == "burst":
		# Tir double de Luciole peut conserver une seule des deux cibles.
		if first or second:
			_fire(tower, first if first else second, second if first else null, nearby, shot.damage, "M006")
	elif key == "isolated":
		if second and effects.isolated(tower):
			var partner := effects.next_target(nearby, second) if tower.specialization == TowerRank.DOUBLE_SHOT else null
			_fire(tower, second, partner, nearby, shot.damage, "M100")
			effects.combine(tower, shot, second, partner, nearby)
	else:
		var other := effects.next_target(nearby, first)
		if other or first:
			var target := other if other else first
			var partner := effects.next_target(nearby, target) if tower.specialization == TowerRank.DOUBLE_SHOT else null
			_fire(tower, target, partner, nearby, shot.damage, "M005")
			effects.combine(tower, shot, target, partner, nearby)

## Tous les tirs visent, animent et exécutent la même arme. Seul _activate
## ouvre un cycle et programme les départs supplémentaires.
func _fire(tower: TowerState, target: MobState, second: MobState, nearby: Array[MobState], damage: int, module := "") -> void:
	tower.second_target = second
	tower.aim = _route.ground_delta(tower.position, target.position)
	tower.shot_aim = tower.aim
	tower.shot_module = module
	tower.last_shot = time
	if tower.fitted:
		effects.fired(tower, target)
	tower.rail = _rail(tower, tower.position, target)
	if "M005" in tower.fitted:
		tower.counters.reserve_at = time + 3.0
	if module:
		trigger_module(tower, module, tower.position)
	_events.fired.emit(tower, target)
	tower.definition.attack.fire(self, tower, target, nearby, damage)

func _rail(tower: TowerState, origin: Vector2, target: MobState) -> TowerState.RailShot:
	if tower.specialization not in [TowerRank.WALL_BOUNCE, TowerRank.GUIDED_SHOT]:
		return null
	var rail := TowerState.RailShot.new()
	if tower.specialization == TowerRank.WALL_BOUNCE:
		rail.bounce(origin, target.position, _bounds)
	else:
		rail.guide(origin, target, tower.radius)
	return rail

func relay(tower: TowerState, origin: MobState, target: MobState, id: String) -> TowerState.RailShot:
	var rail := _rail(tower, origin.position, target)
	trigger_module(tower, id, target.position)
	_events.relayed.emit(tower, origin, target, rail)
	return rail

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
		var pulls := candidate.species.id in ["aimantin", "bouchon"] and candidate.field_active(time)
		var pulled := current.species.id in ["aimantin", "bouchon"] and current.field_active(time)
		if pulls != pulled:
			return pulls
	if "M013" in tower.fitted and tower.counters.get("rounds", 0) % 2 == 1 and candidate.injured != current.injured:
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
	# Le cercle applique au cycle suivant le rayon préparé au cycle précédent.
	if tower.specialization == TowerRank.FIRE_RING and tower.cooldown <= 0 and "M030" in tower.fitted:
		tower.counters.ring_width = tower.counters.get("width", 1.0)
	var origin := tower.position
	# Sans ennemi, conserver le suivi des modules et la pose de mines.
	var radius := 0.0 if mobs.is_empty() else tower.radius
	var track_visits := "M035" in tower.fitted
	var reveal := tower.cooldown == 0 and "M091" in tower.fitted
	# Marge pour les arrondis de Vector2 et de length(). Au bord du
	# rectangle projeté, seule la distance au sol décide de la portée.
	var limit_x := radius + maxf(0.001, radius * 0.000001)
	var limit_y := limit_x * _route.y_scale
	for mob in mobs:
		var point := mob.position
		if absf(point.x - origin.x) > limit_x or absf(point.y - origin.y) > limit_y:
			if track_visits and mob.targetable:
				effects.boundary(tower, mob, false)
			continue
		if not mob.targetable:
			if reveal and mob.phase == "ghost" and _route.distance(origin, mob.position) <= radius:
				# Rendre la cible accessible dès la visée. L'onde créditera la
				# coupure après avoir dépensé les charges du tir précédent.
				mob.disable_field(time, 0)
				if not tower.counters.has("revealed"):
					tower.counters.revealed = []
				tower.counters.revealed.append(mob.id)
				if tower.specialization == TowerRank.TRANSFER and mob.targetable:
					_transfer(tower, time)
			if not mob.targetable:
				continue
		var distance := _route.distance(origin, mob.position)
		if track_visits:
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
	if tower.fitted:
		effects.track(tower, first, nearby)
	if nearby.is_empty():
		tower.counters.erase("since")
		effects.idle(tower, _routes)
		return
	tower.counters.erase("mine_since")
	if not first:
		# Aucun ennemi ne peut être gelé. L'onde part quand même.
		first = nearby[0]
	if tower.specialization in TowerRank.AUTO_COOLDOWNS:
		if tower.specialization != TowerRank.ICE_PRISON and time >= tower.ability_ready_at:
			effects.remember(tower)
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
	effects.begin(tower)
	if tower.counters.get("M008", false):
		trigger_module(tower, "M008", first.position)
	if tower.counters.get("M101", false):
		trigger_module(tower, "M101", first.position)
	var damage := tower.damage
	_fire(tower, first, second, nearby, damage)
	effects.follow_up(tower, first, nearby, damage)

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
