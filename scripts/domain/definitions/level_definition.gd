class_name LevelDefinition
extends Resource
## Données partagées en lecture seule. La partie conserve son propre état.

@export var id: String
@export var number: int = 1
@export var title: String
@export var start_life: int = 12
## Somme initiale du joueur, uniquement si aucun solde n’existe encore.
@export var start_gold: int = 150
## Tour à placer gratuitement si le plateau est vide et qu’aucun achat n’est possible.
@export var fallback_tower: String
@export_range(0.0, 1.0, 0.01) var resale_factor: float = 0.75
@export var towers: Array[TowerDefinition]
@export var waves: Array[WaveDefinition]
@export_multiline var defeat_hint: String = "Renforce tes tours près des virages."

func stars(life: int) -> int:
	if life <= 0:
		return 0
	if life == start_life:
		return 3
	return 2 if life * 2 > start_life else 1

func tower(id_to_find: String) -> TowerDefinition:
	for definition in towers:
		if definition.id == id_to_find:
			return definition
	return null

func can_afford_tower(gold: int) -> bool:
	for definition in towers:
		if gold >= definition.ranks[0].cost:
			return true
	return false

func validation_error() -> String:
	if id.strip_edges().is_empty() or number < 1 or title.is_empty():
		return "Identifiant, numéro ou titre de niveau invalide."
	if start_life < 1 or start_gold < 0 or resale_factor < 0 or resale_factor > 1:
		return "Vie, budget ou taux de revente invalide."
	if towers.is_empty() or waves.is_empty():
		return "Le niveau doit proposer au moins une tour et une vague."
	var ids := {}
	for definition in towers:
		if not definition:
			return "Tour absente du catalogue."
		var error := definition.validation_error()
		if not error.is_empty():
			return error
		if ids.has(definition.id):
			return "Identifiant de tour en double (%s)." % definition.id
		ids[definition.id] = true
	if not fallback_tower.is_empty() and not ids.has(fallback_tower):
		return "Tour de secours absente du catalogue."
	var species := {}
	for i in waves.size():
		var error := waves[i].validation_error() if waves[i] else "Vague absente."
		if not error.is_empty():
			return "Vague %d • %s" % [i + 1, error]
		for group in waves[i].groups:
			var kind := group.species.id
			if species.has(kind) and species[kind] != group.species:
				return "Deux espèces différentes portent l’identifiant %s." % kind
			species[kind] = group.species
	return ""
