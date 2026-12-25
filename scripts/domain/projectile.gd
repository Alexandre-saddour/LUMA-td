class_name Projectile
extends RefCounted
## Un projectile déjà lancé conserve les caractéristiques de la tour au moment du tir.

const FLANK_POWER := .567

var source: TowerState
var aim: Vector2
var target: MobState
var position: Vector2
var offset := Vector2.ZERO
var damage: int
var module: String
var blaze: bool
var crushing: bool
var adjusted: bool
var radius: float
var elapsed := 0.0
var reach: float
var shot_distance: float
var duration: float

func _init(tower: TowerState, mob: MobState, flight_time: float, power := 0) -> void:
	source = tower
	aim = tower.aim
	target = mob
	position = mob.position
	module = tower.shot_module
	damage = power if power > 0 else tower.damage
	blaze = tower.specialization == TowerRank.BLAZE
	crushing = tower.specialization == TowerRank.CRUSHER
	adjusted = tower.counters.get("missed", false)
	radius = tower.blast_radius * tower.counters.get("width", 1.0)
	reach = tower.distance_reference
	shot_distance = aim.length()
	duration = flight_time

## Un tir latéral suit le déplacement de la cible, décalé dans le monde.
## Le tir central reste seul responsable du prochain réglage.
func flank(side: int) -> Projectile:
	var shot := Projectile.new(source, target, duration, roundi(damage * FLANK_POWER))
	shot.module = "M081"
	shot.adjusted = false
	shot.offset = Vector2(side * 100, 0)
	shot.position += shot.offset
	shot.aim += shot.offset
	shot.shot_distance = shot.aim.length()
	shot.radius = radius * 95.0 / source.rank.blast
	return shot

func advance(dt: float) -> bool:
	elapsed += dt
	if target.hp > 0:
		position = target.position + offset
	return elapsed >= duration

func capture_state() -> Dictionary:
	return {
		"aim": aim, "position": position, "offset": offset, "damage": damage, "radius": radius, "elapsed": elapsed,
		"reach": reach, "shot_distance": shot_distance, "duration": duration, "blaze": blaze,
		"crushing": crushing, "adjusted": adjusted, "module": module,
	}

func restore_state(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	data = data.duplicate()
	data.merge({"blaze": false, "crushing": false, "adjusted": false, "module": "", "offset": Vector2.ZERO})
	if not StateFields.accepts(data, capture_state()):
		return false
	aim = data.aim
	position = data.position
	offset = data.offset
	damage = data.damage
	module = data.module
	radius = data.radius
	elapsed = data.elapsed
	reach = data.reach
	shot_distance = data.shot_distance
	duration = data.duration
	blaze = data.blaze
	crushing = data.crushing
	adjusted = data.adjusted
	return true
