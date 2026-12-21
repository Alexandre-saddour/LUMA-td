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
## Les invités sont des espèces ordinaires rencontrées sur les îles précédentes.
@export var visitors: Array[Species]
## Multiplicateur de PV de la dernière vague, hors boss.
@export var final_power := 4.1
## Départ et arrivée de référence du saut de Sautille en fractions de piste.
## Sautille atterrit au plus tard à 85 % du parcours.
@export var shortcut := Vector2.ZERO
## Une carte indépendante peut toujours décrire ses propres vagues.
@export var waves: Array[WaveDefinition]:
	get:
		if not waves.is_empty() or not roster:
			return waves
		if (_generated.is_empty() or _source != roster or _map_number != number
				or _power != final_power or _visitors != visitors):
			_generated = roster.make_waves(number, visitors, final_power)
			_source = roster
			_map_number = number
			_power = final_power
			_visitors.assign(visitors)
		return _generated
@export_multiline var defeat_hint: String = "Renforce tes tours près des virages."

var _generated: Array[WaveDefinition]
var _source: BiomeRoster
var _map_number := -1
var _power := -1.0
var _visitors: Array[Species]

# Les raccourcis numériques utilisent les mêmes identifiants stables que l’atlas.
static var _campaign_ids: Dictionary[int, String] = {}

static func campaign_id(number: int) -> String:
	if _campaign_ids.is_empty():
		for file in ResourceLoader.list_directory("res://content/levels"):
			if file.get_extension() != "tres":
				continue
			var definition := load("res://content/levels/" + file) as LevelDefinition
			if definition:
				_campaign_ids[definition.number] = definition.id
	return _campaign_ids.get(number, "")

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

## Les ressources restent adressables par identifiant (usine, anciennes sauvegardes).
func playable_towers() -> Array[TowerDefinition]:
	return towers.filter(func(t: TowerDefinition) -> bool: return t.id not in CityState.HIDDEN_TOWERS)

func cheapest_tower(city: CityState = null) -> TowerDefinition:
	var cheapest: TowerDefinition
	for definition in towers:
		if definition.id in CityState.HIDDEN_TOWERS or (city and not city.can_build_tower(definition.id)):
			continue
		if not cheapest or definition.ranks[0].cost < cheapest.ranks[0].cost:
			cheapest = definition
	return cheapest

func can_afford_tower(wallet: GoldWallet, city: CityState = null) -> bool:
	var cheapest := cheapest_tower(city)
	return cheapest != null and wallet.can_afford(cheapest.ranks[0].cost)

func validation_error() -> String:
	if id.strip_edges().is_empty() or number < 1 or title.is_empty():
		return "Identifiant, numéro ou titre de niveau invalide."
	if start_life < 1 or start_gold < 0 or resale_factor < 0 or resale_factor > 1:
		return "Vie, budget ou taux de revente invalide."
	if roster and not roster.is_valid():
		return "Un biome doit réunir quatre espèces distinctes et un boss."
	if roster:
		var seen := {}
		for unit in roster.units:
			seen[unit.id] = true
		for guest in visitors:
			if not guest or guest.boss or guest.id in seen:
				return "Invité absent, déjà présent ou réservé aux boss."
			seen[guest.id] = true
		if final_power < 1:
			return "Puissance finale invalide."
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
