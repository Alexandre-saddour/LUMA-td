@tool
class_name WaveDefinition
extends Resource

@export var title: String
@export var hint: String
@export var power: float = 1.0
## Bonus d’or de fin de vague, en plus du butin des créatures arrêtées.
@export var reward: int = 0
@export var first_spawn: float = 0.32
@export var groups: Array[SpawnGroup]

func validation_error() -> String:
	if groups.is_empty() or power <= 0 or first_spawn < 0 or reward < 0:
		return "Vague vide ou paramètres de vague invalides."
	for i in groups.size():
		var group := groups[i]
		if not group or group.count < 1 or group.interval < 0 or group.delay < 0:
			return "Groupe %d vide ou cadence invalide." % (i + 1)
		if not group.species or not group.species.is_valid():
			return "Espèce absente ou invalide dans le groupe %d." % (i + 1)
	return ""
