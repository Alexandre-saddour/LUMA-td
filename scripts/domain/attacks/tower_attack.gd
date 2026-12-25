@abstract
class_name TowerAttack
extends Resource
## Une attaque est partagée entre les tours. Garder les compteurs dans TowerState.

## Les boucliers et les effets d’impact distinguent un coup direct.
func is_direct() -> bool:
	return false

## Les synergies de zone reconnaissent les attaques qui frappent une aire.
func is_area() -> bool:
	return false

func supports(_rank: TowerRank) -> bool:
	return true

## Les attaques qui frappent toute leur zone peuvent ignorer la cible principale.
func uses_target() -> bool:
	return true

## Même attaque pour tous les départs. La puissance fournie précède les
## modificateurs propres à la cible, aux spécialisations et aux impacts.
@abstract func fire(combat: Combat, tower: TowerState, first: MobState, nearby: Array[MobState], damage: int) -> void
