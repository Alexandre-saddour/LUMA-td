@tool
class_name WaveDefinition
extends Resource

@export var title: String
@export var hint: String
@export var power: float = 1.0
## Conditions de terrain applicables aux groupes de la vague.
@export var regen_percent := 0
@export var armor := 0
@export var momentum_armor := 0
@export var haste_percent := 0
## Bonus d’or de fin de vague, en plus du butin des créatures arrêtées.
@export var reward: int = 0
var city_payments := 1
@export var first_spawn: float = 0.32
## Durée du flux d’ennemis. À zéro, utiliser directement les intervalles des groupes.
@export var spawn_span := 0.0
@export var groups: Array[SpawnGroup]

func validation_error() -> String:
	if regen_percent < 0 or armor < 0 or momentum_armor < 0 or haste_percent < 0:
		return "Pression de vague invalide."
	if groups.is_empty() or power <= 0 or first_spawn < 0 or spawn_span < 0 or reward < 0:
		return "Vague vide ou paramètres de vague invalides."
	for i in groups.size():
		var group := groups[i]
		if not group or group.count < 1 or group.interval < 0 or group.delay < 0:
			return "Groupe %d vide ou cadence invalide." % (i + 1)
		if not group.species or not group.species.is_valid():
			return "Espèce absente ou invalide dans le groupe %d." % (i + 1)
	return ""
