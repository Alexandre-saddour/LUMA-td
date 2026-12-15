class_name BoardLayout
extends RefCounted
## Géométrie locale extraite une fois de la carte. Aucune référence aux nœuds.

var route: GroundPath
var slots: Array[Vector2] = []
var starters: Dictionary[int, String] = {}

func _init(path: GroundPath) -> void:
	route = path

func add_slot(position: Vector2, starter := "") -> void:
	if not starter.is_empty():
		starters[slots.size()] = starter
	slots.append(position)

func validation_error(level: LevelDefinition) -> String:
	if not route or route.length <= 0:
		return "Le chemin doit comporter au moins deux points distincts."
	if slots.is_empty():
		return "La carte doit contenir au moins un socle."
	for index in starters:
		if index < 0 or index >= slots.size() or not level.tower(starters[index]):
			return "Tour de départ inconnue au socle %d (%s)." % [index + 1, starters[index]]
	return ""
