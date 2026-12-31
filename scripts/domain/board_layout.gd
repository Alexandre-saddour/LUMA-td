@tool
class_name BoardLayout
extends RefCounted
## Géométrie locale extraite une fois de la carte. Aucune référence aux nœuds.

const TERRAIN := Rect2(0, 108, 1920, 810)
var bounds := TERRAIN
var routes: Array[GroundPath] = []
## Cette entrée remplace les précédentes à son ouverture. Conserver les
## indices physiques des trois voies, notamment dans les sauvegardes.
var exclusive_portal := -1
var route_ids := PackedStringArray()
var slot_ids := PackedStringArray()
var route: GroundPath:
	get:
		return routes[0]
var slots: Array[Vector2] = []
var starters: Dictionary[int, String] = {}
var wrecks: Dictionary[int, String] = {}

func _init(path: GroundPath, id := "Portail_01") -> void:
	routes.append(path)
	route_ids.append(id)

func add_route(branch: GroundPath, opening: int, id := "") -> void:
	branch.portal = routes.size()
	branch.opens_at = opening
	routes.append(branch)
	route_ids.append(id if id else "Portail_%02d" % routes.size())

func first_portal(wave: int) -> int:
	if exclusive_portal >= 0 and routes[exclusive_portal].opens_at <= wave:
		return exclusive_portal
	return 0

func open_portals(wave: int) -> int:
	if first_portal(wave) > 0:
		return 1
	var count := 1
	while count < routes.size() and routes[count].opens_at <= wave:
		count += 1
	return count

func add_slot(position: Vector2, starter := "", id := "", broken := false) -> void:
	if not starter.is_empty():
		if broken:
			wrecks[slots.size()] = starter
		else:
			starters[slots.size()] = starter
	slots.append(position)
	slot_ids.append(id if id else "Socle_%02d" % slots.size())

func validation_error(level: LevelDefinition) -> String:
	if route_ids.size() != routes.size() or slot_ids.size() != slots.size():
		return "Chaque voie et chaque socle doivent avoir un identifiant."
	for ids in [route_ids, slot_ids]:
		for id in ids:
			if id.is_empty() or ids.count(id) != 1:
				return "Identifiant de voie ou de socle vide ou répété (%s)." % id
	if not route or route.length <= 0:
		return "Le chemin doit comporter au moins deux points distincts."
	if routes.size() > 4:
		return "Une carte accepte au maximum quatre portails."
	if exclusive_portal != -1 and exclusive_portal != routes.size() - 1:
		return "Seul le dernier portail peut remplacer les autres."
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
	for index in wrecks:
		if index < 0 or index >= slots.size() or starters.has(index) or not level.tower(wrecks[index]):
			return "Tour cassée inconnue au socle %d (%s)." % [index + 1, wrecks[index]]
	return ""
