@tool
class_name Species
extends Resource

@export var id: String
@export var display_name: String
@export var hp: int = 40
@export var speed: float = 120.0
@export var loot: int = 6
@export var hurt: int = 1
@export_range(0.0, 1.0, 0.01) var slow_factor: float = 1.0
## Multiplicateur de vitesse à partir de la moitié des points de vie.
@export_range(1.0, 3.0, 0.05) var charge_factor: float = 1.0
@export var scale_hp: bool = true
@export var boss: bool = false
## Les tours avec l’option stratégique active visent ces espèces en priorité.
@export var strategic: bool = false
@export var role: String
@export_multiline var guide: String
@export_multiline var rule: String
@export_multiline var strategy: String
@export_multiline var alternative: String
@export_multiline var defeat_hint: String

func health_at(power: float) -> int:
	return maxi(1, roundi(hp * (power if scale_hp else 1.0)))

func is_valid() -> bool:
	return not id.strip_edges().is_empty() and not display_name.is_empty() \
		and hp > 0 and speed > 0 and charge_factor >= 1.0 and loot >= 0 and hurt >= 0 \
		and slow_factor >= 0 and slow_factor <= 1
