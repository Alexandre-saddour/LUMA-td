class_name Species
extends Resource

@export var id: String
@export var display_name: String
@export var hp: int = 40
@export var speed: float = 120.0
@export var loot: int = 6
@export var hurt: int = 1
@export_range(0.0, 1.0, 0.01) var slow_factor: float = 1.0
@export var scale_hp: bool = true
@export var boss: bool = false
@export_multiline var defeat_hint: String

func is_valid() -> bool:
	return not id.strip_edges().is_empty() and not display_name.is_empty() \
		and hp > 0 and speed > 0 and loot >= 0 and hurt >= 0 \
		and slow_factor >= 0 and slow_factor <= 1
