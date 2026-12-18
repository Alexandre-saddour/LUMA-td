class_name DirectAttack
extends TowerAttack

func fire(combat: Combat, tower: TowerState, first: MobState, _nearby: Array[MobState]) -> void:
	combat.hit(first, tower.rank.damage, true)
