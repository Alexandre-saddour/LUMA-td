@tool
class_name LevelDefinition
extends Resource
## Données partagées en lecture seule. La partie conserve son propre état.

@export var id: String
@export var number: int = 1
@export var title: String
@export var biome: String
@export var start_life: int = 12
## Somme initiale du joueur, uniquement si aucun solde n’existe encore.
@export var start_gold: int = 150
## Tour à placer gratuitement si le plateau est vide et qu’aucun achat n’est possible.
@export var fallback_tower: String
@export_range(0.0, 1.0, 0.01) var resale_factor: float = 0.75
@export var towers: Array[TowerDefinition]
## Les cartes de campagne utilisent les cinq rencontres du biome, dans l’ordre.
@export var roster: BiomeRoster
## Départ et arrivée du saut en fractions de la longueur réelle de la piste.
@export var shortcut := Vector2.ZERO
## Une carte indépendante peut toujours décrire ses propres vagues.
@export var waves: Array[WaveDefinition]:
	get:
		if not waves.is_empty() or not roster:
			return waves
		if _generated.is_empty() or _source != roster or _map_number != number:
			_generated = roster.make_waves(number)
			_source = roster
			_map_number = number
		return _generated
@export_multiline var defeat_hint: String = "Renforce tes tours près des virages."

var _generated: Array[WaveDefinition]
var _source: BiomeRoster
var _map_number := -1

var discovery: Species:
	get:
		return roster.units[(number - 1) % 5] if roster and roster.units.size() == 5 else null

func _validate_property(property: Dictionary) -> void:
	# La sauvegarde dans l’éditeur ne doit pas figer la génération de la campagne.
	if property.name == "waves" and roster:
		property.usage = PROPERTY_USAGE_NONE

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
	if roster and not roster.is_valid():
		return "Un biome doit réunir quatre espèces distinctes et un boss."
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
			if kind == "sautille" and not (0 < shortcut.x and shortcut.x < shortcut.y and shortcut.y < 1):
				return "Raccourci de Sautille invalide."
			if species.has(kind) and species[kind] != group.species:
				return "Deux espèces différentes portent l’identifiant %s." % kind
			species[kind] = group.species
	return ""
