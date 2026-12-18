@tool
class_name SpawnGroup
extends Resource
## Le délai précède le groupe. L’intervalle suit chaque créature, même la dernière.

@export var species: Species
@export var count: int = 1
@export var interval: float = 1.0
@export var delay: float = 0.0
