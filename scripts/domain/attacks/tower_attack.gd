@abstract
class_name TowerAttack
extends Resource
## Une attaque est partagée entre les tours. Garder les compteurs dans TowerState.

func supports(_rank: TowerRank) -> bool:
	return true

@abstract func fire(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState]) -> void
