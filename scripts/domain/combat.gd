class_name Combat
extends RefCounted
## Ciblage commun et résolution des impacts. La définition choisit l’attaque.

var _route: GroundPath
var time := 0.0
var projectiles: Array[Projectile] = []
var _events: MatchEvents

func _init(path: GroundPath, events: MatchEvents) -> void:
	_route = path
	_events = events

func hit(mob: MobState, amount: int, direct := false) -> void:
	if not mob.targetable or amount <= 0:
		return
	if mob.shield and mob.shield.field_active(time):
		if mob.shield.species.boss:
			return
		amount = maxi(1, roundi(amount * 0.6))
	match mob.species.id:
		"galeo":
			amount = maxi(1, amount - 5)
		"perline", "noctin":
			if mob.charges > 0 and (direct or mob.species.id == "perline"):
				mob.charges -= 1
				mob.last_hit = time
				return
		"sirocco":
			amount = maxi(1, roundi(amount * (1.0 - 0.22 * mob.charges)))
	var was_charging := mob.charging
	mob.hp = maxi(0, mob.hp - amount)
	mob.last_hit = time
	if mob.hp == 0:
		_events.killed.emit(mob.leader if mob.twin else mob)
		return
	mob.wounded(time)
	if not was_charging and mob.charging:
		_events.charged.emit(mob)

func launch_projectile(tower: TowerState, target: MobState, delay: float, speed: float) -> void:
	var duration := delay + _route.distance(tower.position, target.position) / speed
	projectiles.append(Projectile.new(tower, target, maxf(0.00001, duration)))

func resolve(dt: float, now: float, mobs: Array[MobState], towers: Array[TowerState]) -> void:
	time = now
	_advance_projectiles(dt, mobs)
	for tower in towers:
		if tower:
			_activate(tower, mobs)

func _advance_projectiles(dt: float, mobs: Array[MobState]) -> void:
	for projectile in projectiles:
		if projectile.advance(dt):
			for mob in mobs:
				if mob.hp > 0 and _route.distance(mob.position, projectile.position) <= projectile.radius:
					hit(mob, projectile.damage)
			_events.exploded.emit(projectile)
	for i in range(projectiles.size() - 1, -1, -1):
		if projectiles[i].elapsed >= projectiles[i].duration:
			projectiles.remove_at(i)

func _preferred(tower: TowerState, candidate: MobState, distance: float, current: MobState, best_distance: float) -> bool:
	if tower.definition.attack is DirectAttack:
		var pulls := candidate.species.id == "aimantin" and candidate.field_active(time)
		var pulled := current.species.id == "aimantin" and current.field_active(time)
		if pulls != pulled:
			return pulls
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
	# À égalité, garder l'ordre de ciblage historique sur le chemin.
	return candidate.distance >= current.distance

func _activate(tower: TowerState, mobs: Array[MobState]) -> void:
	var nearby: Array[MobState] = []
	var first: MobState
	var best_distance := INF
	var radius := tower.radius
	for mob in mobs:
		if not mob.targetable:
			continue
		var distance := _route.distance(tower.position, mob.position)
		if distance > radius:
			continue
		nearby.append(mob)
		if not first or _preferred(tower, mob, distance, first, best_distance):
			first = mob
			best_distance = distance
	tower.target = first if tower.can_target else null
	if not first:
		return
	tower.aim = _route.ground_delta(tower.position, first.position)
	if tower.cooldown > 0.0:
		return
	tower.cooldown = tower.period
	tower.shot_aim = tower.aim
	tower.last_shot = time
	_events.fired.emit(tower, first)
	tower.definition.attack.fire(self, tower, first, nearby)
