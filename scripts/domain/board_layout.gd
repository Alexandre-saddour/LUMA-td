@tool
class_name BoardLayout
extends RefCounted
## Géométrie locale extraite une fois de la carte. Aucune référence aux nœuds.

const TERRAIN := Rect2(0, 108, 1920, 810)
var bounds := TERRAIN
var routes: Array[GroundPath] = []
var route: GroundPath:
	get:
		return routes[0]
var slots: Array[Vector2] = []
var starters: Dictionary[int, String] = {}

func _init(path: GroundPath) -> void:
	routes.append(path)

func add_route(branch: GroundPath, opening: int) -> void:
	branch.portal = routes.size()
	branch.opens_at = opening
	routes.append(branch)

func open_portals(wave: int) -> int:
	var count := 1
	while count < routes.size() and routes[count].opens_at <= wave:
		count += 1
	return count

func add_slot(position: Vector2, starter := "") -> void:
	if not starter.is_empty():
		starters[slots.size()] = starter
	slots.append(position)

func validation_error(level: LevelDefinition) -> String:
	if not route or route.length <= 0:
		return "Le chemin doit comporter au moins deux points distincts."
	if routes.size() > 4:
		return "Une carte accepte au maximum quatre portails."
	for i in range(1, routes.size()):
		var branch := routes[i]
		if branch.opens_at < routes[i - 1].opens_at or branch.opens_at > level.waves.size():
			return "Vague d’ouverture invalide ou portails dans le désordre."
		if branch.length <= 0 or not branch.sample(INF).origin.is_equal_approx(route.sample(INF).origin):
			return "La voie du portail %d doit se terminer à la serre." % (i + 1)
	if slots.is_empty():
		return "La carte doit contenir au moins un socle."
	for index in starters:
		if index < 0 or index >= slots.size() or not level.tower(starters[index]):
			return "Tour de départ inconnue au socle %d (%s)." % [index + 1, starters[index]]
	return ""
