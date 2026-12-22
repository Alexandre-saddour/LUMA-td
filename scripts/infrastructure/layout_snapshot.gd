extends RefCounted
## Traduction des indices d'une partie vers la géométrie actuelle. Usage limité
## au chargement, la simulation conserve ses tableaux compacts pendant le jeu.
const Abilities := preload("res://scripts/domain/abilities.gd")
var slots := PackedInt32Array()
var portals := PackedInt32Array()
var lengths := []
var refund := 0

static func capture(board: BoardLayout) -> Dictionary:
	var routes := []
	for i in board.routes.size():
		var route := board.routes[i]
		routes.append({"id": board.route_ids[i], "length": route.length, "geometry": route.geometry_hash})
	return {"slots": board.slot_ids.duplicate(), "routes": routes}

func match_board(saved: Variant, board: BoardLayout, count: int) -> bool:
	if not saved is Dictionary or not saved.get("slots") is PackedStringArray or not saved.get("routes") is Array:
		return false
	if saved.slots.size() != count or saved.routes.is_empty() or saved.routes.size() > 4:
		return false
	var seen := {}
	for id in saved.slots:
		if id == "" or seen.has(id):
			return false
		seen[id] = true
		slots.append(board.slot_ids.find(id))
	seen.clear()
	for entry in saved.routes:
		if not entry is Dictionary or not entry.get("id") is String or entry.id == "" or seen.has(entry.id):
			return false
		if not entry.get("length") is float or entry.length <= 0 or not is_finite(entry.length) or not entry.get("geometry") is int:
			return false
		seen[entry.id] = true
		var portal := board.route_ids.find(entry.id)
		portals.append(portal)
		var changed: bool = portal >= 0 and (entry.geometry != board.routes[portal].geometry_hash or not is_equal_approx(entry.length, board.routes[portal].length))
		lengths.append(entry.length if changed else 0.0)
	return true

func restore_marks(marks: Dictionary) -> void:
	# Lire toutes les clés avant de les déplacer, y compris lors d'une permutation.
	var moved := {}
	for key in marks.keys():
		if key == "origin" and marks[key] is int:
			var i: int = marks[key]
			if i >= 0 and i < slots.size():
				marks[key] = slots[i]
		elif key is String and (key.begins_with("print_") or key.begins_with("sector_")):
			var suffix: String = key.get_slice("_", 1)
			if not suffix.is_valid_int():
				continue
			var i := int(suffix)
			if i >= 0 and i < slots.size() and i != slots[i]:
				if slots[i] >= 0:
					moved[key.get_slice("_", 0) + "_" + str(slots[i])] = marks[key]
				marks.erase(key)
	marks.merge(moved, true)

func restore_casts(saved: Variant, board: BoardLayout) -> Variant:
	if lengths.is_empty() or not saved is Array:
		return saved
	var casts: Array = saved.duplicate(true)
	for cast in casts:
		if not cast is Dictionary or not cast.get("portal") is int or not cast.get("distance") is float:
			return null
		var old: int = cast.portal
		if old < 0 or old >= portals.size() or old >= lengths.size() or portals[old] < 0:
			return null
		cast.portal = portals[old]
		if lengths[old] > 0.0:
			if not cast.get("points") is PackedVector2Array or not cast.get("radius") is float:
				return null
			var path := board.routes[cast.portal]
			cast.distance *= path.length / lengths[old]
			if not is_finite(cast.distance) or not is_finite(cast.radius):
				return null
			if cast.get("kind") == TowerRank.MAGNET and cast.points.size() == 1:
				cast.points = PackedVector2Array([path.sample(cast.distance).origin])
			elif cast.get("kind") == TowerRank.CARPET and cast.points.size() == TowerRank.CARPET_COUNT:
				cast.points = Abilities.carpet_points(path, cast.distance, cast.radius)
	return casts
