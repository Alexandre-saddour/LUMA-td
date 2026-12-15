class_name TowerRank
extends Resource
## Un rang complet. Le premier prix est celui de la construction.

@export var cost: int = 75
@export var radius: float = 250.0
@export var period: float = 1.0
@export var damage: int = 10
@export_range(0.0, 1.0, 0.01) var slow: float = 0.0
@export var blast: float = 0.0

func is_valid() -> bool:
	return cost > 0 and radius > 0 and period > 0 and damage >= 0 \
		and slow >= 0 and slow <= 1 and blast >= 0
