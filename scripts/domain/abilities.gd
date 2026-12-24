extends RefCounted
## Les capacités en cours gardent leur calendrier et leurs points d'impact
## même après la mort de la cible, la vente de la tour ou une sauvegarde.

var casts: Array[Dictionary] = []
var _blocks: Array[MobState] = []

func trigger(tower: TowerState, first: MobState, nearby: Array[MobState], now: float, events: MatchEvents) -> void:
	var kind := tower.specialization
	if now + .000001 < tower.ability_ready_at or not TowerRank.AUTO_COOLDOWNS.has(kind):
		return
	if kind == TowerRank.ICE_PRISON:
		if first.is_frozen(now) or first.species.slow_factor <= 0:
			return
		first.freeze(now)
		tower.counters.prisoner = first.id
		tower.ability_ready_at = now + TowerRank.AUTO_COOLDOWNS[kind]
		events.imprisoned.emit(tower, first)
		return
	var points := PackedVector2Array()
	var radius := tower.rank.blast
	var damage := tower.damage
	var delay := TowerRank.CARPET_DELAY
	var anchor := first
	if kind == TowerRank.MAGNET:
		anchor = _cluster(first, nearby)
		points.append(anchor.position)
		radius = TowerRank.MAGNET_RADIUS
		damage *= 2
		delay = TowerRank.MAGNET_DELAY
	else:
		points = carpet_points(first.route, first.distance, radius)
	casts.append({"kind": kind, "origin": tower.position, "points": points, "start": now,
			"portal": anchor.route.portal, "distance": anchor.distance, "damage": damage,
			"radius": radius, "index": 0, "next": now + delay})
	tower.ability_ready_at = now + TowerRank.AUTO_COOLDOWNS[kind]

## Même répartition près de l'entrée et dans les virages après un changement de carte.
static func carpet_points(path: GroundPath, distance: float, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var start := minf(path.length, maxf(distance + radius * .7, 3.5 * radius))
	var stride := minf(1.25 * radius, start / (TowerRank.CARPET_COUNT - 1))
	for i in TowerRank.CARPET_COUNT:
		points.append(path.sample(start - stride * i).origin)
	return points

func _cluster(first: MobState, nearby: Array[MobState]) -> MobState:
	var best := first
	var best_count := 0
	var best_sum := INF
	for candidate in nearby:
		var count := 0
		var total := 0.0
		for other in nearby:
			var d := candidate.route.distance(candidate.position, other.position)
			if d <= TowerRank.MAGNET_RADIUS:
				count += 1
				total += d
		if count > best_count or (count == best_count and total < best_sum):
			best = candidate
			best_count = count
			best_sum = total
	return best

func resolve(combat: Combat, mobs: Array[MobState], path: GroundPath, events: MatchEvents) -> void:
	for i in range(casts.size() - 1, -1, -1):
		var cast := casts[i]
		var points: PackedVector2Array = cast.points
		while cast.index < points.size() and combat.time + .000001 >= cast.next:
			var point := points[cast.index]
			events.detonation.emit(cast.kind, point, cast.radius)
			for mob in mobs:
				if mob.targetable and path.distance(point, mob.position) <= cast.radius:
					combat.hit(mob, cast.damage, false, null, false, true)
			cast.index += 1
			cast.next += TowerRank.CARPET_INTERVAL
		if cast.index == points.size():
			casts.remove_at(i)

func begin_motion(mobs: Array[MobState], now: float) -> void:
	_blocks.clear()
	for mob in mobs:
		if mob.is_blocking(now) and mob.targetable:
			_blocks.append(mob)

func constrain(mob: MobState, dt: float, now: float) -> void:
	if (_blocks.is_empty() and casts.is_empty()) or not mob.targetable or mob.spacing > 0 \
			or mob.is_disabled(now) or mob.is_blocking(now):
		return
	var goal := mob.distance
	if mob.phase != "jump" and mob.species.id != "bourgeon":
		goal = _pull(mob, dt, now)
	for wall in _blocks:
		if wall.hp <= 0 or not wall.shares_lane(mob) or wall.returning != mob.returning:
			continue
		# Comparer la position d'avant le pas. Un rapide ne doit jamais pouvoir
		# franchir le barrage en une seule image, même à grande vitesse.
		if mob.returning and mob.previous_distance >= wall.distance:
			goal = maxf(goal, minf(mob.previous_distance, wall.distance + 62))
		elif not mob.returning and mob.previous_distance <= wall.distance:
			goal = minf(goal, maxf(mob.previous_distance, wall.distance - 62))
	if goal == mob.distance:
		return
	if mob.phase == "jump":
		mob.phase_end += dt
		mob._jump(now)
	else:
		mob.place(mob.route, goal)
	mob.speed_now = maxf(0, (mob.distance - mob.previous_distance) * (-1 if mob.returning else 1)) / maxf(dt, .000001)

func _pull(mob: MobState, dt: float, now: float) -> float:
	var path := mob.route
	var nearest := INF
	var goal := mob.distance
	for cast in casts:
		if cast.kind != TowerRank.MAGNET or now < cast.start + TowerRank.MAGNET_FLIGHT or now > cast.next:
			continue
		var center: Vector2 = cast.points[0]
		var d := path.distance(mob.position, center)
		if d > cast.radius or d >= nearest:
			continue
		nearest = d
		if path.portal == cast.portal and absf(mob.distance - cast.distance) < cast.radius * 1.35:
			goal = cast.distance
		else:
			# À un croisement, tirer dans la direction du centre sur sa propre
			# voie, sans changer de portail ni couper une boucle de la piste.
			var tangent := path.ground_delta(path.sample(mob.distance - 4).origin, path.sample(mob.distance + 4).origin)
			goal = mob.distance + path.ground_delta(mob.position, center).dot(tangent.normalized())
	if nearest == INF:
		return mob.distance
	mob.marks.pulled = now + dt
	# Remplacer le déplacement du pas empêche les coureurs de traverser le noyau.
	return move_toward(mob.previous_distance, goal, 300.0 * dt * mob.species.slow_factor)

func restore(saved: Variant, board: BoardLayout) -> bool:
	if not saved is Array:
		return false
	for cast in saved:
		if not cast is Dictionary or cast.get("kind") not in [TowerRank.MAGNET, TowerRank.CARPET]:
			return false
		if not cast.get("points") is PackedVector2Array or not cast.get("origin") is Vector2:
			return false
		if cast.points.size() != (1 if cast.kind == TowerRank.MAGNET else TowerRank.CARPET_COUNT):
			return false
		if not cast.get("index") is int or cast.index < 0 or cast.index >= cast.points.size():
			return false
		if not cast.get("portal") is int or cast.portal < 0 or cast.portal >= board.routes.size():
			return false
		if not cast.get("damage") is int or cast.damage < 0:
			return false
		for field in ["radius", "distance", "start", "next"]:
			if not cast.get(field) is float or not is_finite(cast[field]):
				return false
		var restored: Dictionary = cast.duplicate(true)
		if restored.kind == TowerRank.MAGNET:
			# Les anciennes sauvegardes prévoyaient une attraction plus longue.
			restored.next = restored.start + TowerRank.MAGNET_DELAY
		casts.append(restored)
	return true
