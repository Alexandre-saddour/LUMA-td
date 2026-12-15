class_name TowerDefinition
extends Resource
## Identifiant stable pour les socles et les apparences. Les rangs sont ordonnés.

@export var id: String
@export var display_name: String
@export var tag: String
@export var summary: String
@export var attack: TowerAttack
@export var ranks: Array[TowerRank]

func validation_error() -> String:
	if id.strip_edges().is_empty() or display_name.is_empty():
		return "Identifiant ou nom de tour invalide."
	if not attack or ranks.is_empty():
		return "%s doit avoir une attaque et au moins un rang." % id
	for i in ranks.size():
		if not ranks[i] or not ranks[i].is_valid() or not attack.supports(ranks[i]):
			return "%s, rang %d incompatible avec l’attaque ou incomplet." % [id, i + 1]
	return ""
