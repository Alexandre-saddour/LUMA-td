class_name DirectAttack
extends TowerAttack

func fire(combat: Combat, tower: TowerState, first: MobState, _nearby: Array[MobState]) -> void:
	combat.effects.direct(combat, tower, first, _nearby)
