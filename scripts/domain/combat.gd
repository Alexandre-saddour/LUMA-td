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

func hit(mob: MobState, amount: int) -> void:
	if mob.hp <= 0:
		return
	var was_charging := mob.charging
	mob.hp = maxi(0, mob.hp - amount)
	mob.last_hit = time
	if mob.hp == 0:
		_events.killed.emit(mob)
	elif not was_charging and mob.charging:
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

func _activate(tower: TowerState, mobs: Array[MobState]) -> void:
	var nearby: Array[MobState] = []
	var first: MobState
	var radius := tower.radius
	for mob in mobs:
		if mob.hp <= 0 or _route.distance(tower.position, mob.position) > radius:
			continue
		nearby.append(mob)
		if not first or mob.distance >= first.distance:
			first = mob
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
