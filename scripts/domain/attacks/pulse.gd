class_name PulseAttack
extends TowerAttack

@export var duration: float = 1.38

func supports(_rank: TowerRank) -> bool:
	return duration > 0.0

func uses_target() -> bool:
	return false

func fire(combat: Combat, tower: TowerState, _first: MobState, nearby: Array[MobState]) -> void:
	combat.effects.pulse(combat, tower, _first, nearby, duration)
