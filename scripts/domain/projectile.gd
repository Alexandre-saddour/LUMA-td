class_name Projectile
extends RefCounted
## Un projectile déjà lancé conserve les caractéristiques de la tour au moment du tir.

var source: TowerState
var aim: Vector2
var target: MobState
var position: Vector2
var damage: int
var radius: float
var elapsed := 0.0
var duration: float

func _init(tower: TowerState, mob: MobState, flight_time: float) -> void:
	source = tower
	aim = tower.aim
	target = mob
	position = mob.position
	damage = tower.rank.damage
	radius = tower.rank.blast
	duration = flight_time

func advance(dt: float) -> bool:
	elapsed += dt
	if target.hp > 0:
		position = target.position
	return elapsed >= duration
