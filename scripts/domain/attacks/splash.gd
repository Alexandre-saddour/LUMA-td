class_name SplashAttack
extends TowerAttack

@export var delay: float = 0.19
@export var speed: float = 1700.0

func is_area() -> bool:
	return true

func supports(rank: TowerRank) -> bool:
	return rank.blast > 0 and speed > 0 and delay >= 0

func fire(combat: Combat, tower: TowerState, first: MobState, _nearby: Array[MobState], damage: int) -> void:
	combat.launch_projectile(tower, first, delay, speed, damage)
