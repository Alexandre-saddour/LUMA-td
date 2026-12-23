class_name Projectile
extends RefCounted
## Un projectile déjà lancé conserve les caractéristiques de la tour au moment du tir.

var source: TowerState
var aim: Vector2
var target: MobState
var position: Vector2
var damage: int
var blaze: bool
var crushing: bool
var radius: float
var elapsed := 0.0
var reach: float
var shot_distance: float
var duration: float

func _init(tower: TowerState, mob: MobState, flight_time: float) -> void:
	source = tower
	aim = tower.aim
	target = mob
	position = mob.position
	damage = tower.damage
	blaze = tower.specialization == TowerRank.BLAZE
	crushing = tower.specialization == TowerRank.CRUSHER
	radius = tower.rank.blast * tower.counters.get("width", 1.0)
	if "M032" in tower.fitted:
		radius *= .90
	reach = tower.radius
	shot_distance = aim.length()
	duration = flight_time

func advance(dt: float) -> bool:
	elapsed += dt
	if target.hp > 0:
		position = target.position
	return elapsed >= duration

func capture_state() -> Dictionary:
	return {
		"aim": aim, "position": position, "damage": damage, "radius": radius, "elapsed": elapsed,
		"reach": reach, "shot_distance": shot_distance, "duration": duration, "blaze": blaze,
		"crushing": crushing,
	}

func restore_state(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	data = data.duplicate()
	data.merge({"blaze": false, "crushing": false})
	if not StateFields.accepts(data, capture_state()):
		return false
	aim = data.aim
	position = data.position
	damage = data.damage
	radius = data.radius
	elapsed = data.elapsed
	reach = data.reach
	shot_distance = data.shot_distance
	duration = data.duration
	blaze = data.blaze
	crushing = data.crushing
	return true
