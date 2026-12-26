extends SceneTree
## Générer sur le rendu graphique de Godot après l'import des cartes.
## Les variantes conservent le rectangle final de la serre, avec tous ses
## recouvrements, pour ne jamais modifier l'ordre des calques en jeu.
const Cache := preload("res://scripts/presentation/hud/preview_cache.gd")
const CAMPAIGN := preload("res://scenes/campagne.tscn")
var _file: FileAccess

func _initialize() -> void:
	_run.call_deferred()

func _signatures(paths: Array) -> Dictionary:
	var result := {}
	for path: String in paths:
		result[path] = FileAccess.get_md5(path)
	return result

func _shared() -> Dictionary:
	var paths := [
		"res://scenes/ile.tscn", "res://scenes/carte.tscn", "res://scenes/socle.tscn",
		"res://scenes/terrasse.tscn", "res://content/styles/orbital.tres",
		"res://assets/skins/tours_modulaires/D04_cassee.png", "res://assets/particules.png",
	]
	for folder in ["res://scripts/presentation/map", "res://scripts/presentation/map/terrain",
			"res://assets/skins/serres"]:
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() in ["gd", "gdshader", "png"]:
				paths.append(folder.path_join(file))
	return _signatures(paths)

func _store(image: Image) -> PackedInt64Array:
	var data := image.get_data()
	var block := PackedInt64Array([_file.get_position(), hash(data)])
	_file.store_buffer(data)
	return block

func _capture(viewport: SubViewport) -> Image:
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	if image:
		image.convert(Image.FORMAT_RGBA8)
	return image

func _generate(scene: String) -> Dictionary:
	var level = load(scene).instantiate()
	var definition: LevelDefinition = level.level
	var map: MapView = level.carte
	map.owner = null
	level.remove_child(map)
	level.free()
	var skins := SkinCollection.new()
	skins.unlock_all()
	var simulation := MapAtlas.render_preview(root, definition, map, Luma.campaign(), skins)
	var viewport := map.get_viewport() as SubViewport
	var greenhouse := map.get_node("Acces/Sortie/Serre_01") as Sprite2D
	var world := greenhouse.global_transform * greenhouse.get_rect()
	var factor := Vector2(Cache.SIZE) / Vector2(viewport.size_2d_override)
	var area := Rect2i(Rect2(world.position * factor, world.size * factor).grow(3))
	area = area.intersection(Rect2i(Vector2i.ZERO, Cache.SIZE))
	var base := await _capture(viewport)
	if not base or base.get_size() != Cache.SIZE or not area.has_area():
		viewport.free()
		return {}
	var row := {
		"scene": scene, "map": map.scene_file_path, "level": definition.resource_path,
		"id": definition.id, "slot": map.slot_texture.resource_path,
		"count": simulation.board.slots.size(), "starters": simulation.board.starters,
		"wrecks": simulation.board.wrecks, "base": _store(base), "area": area, "variants": {},
	}
	var paths := [scene, row.map, row.level]
	for dependency in ResourceLoader.get_dependencies(row.map):
		var path := dependency.split("::")[-1] as String
		if path.begins_with("res://assets/") or path.begins_with("res://content/terrains/"):
			paths.append(path)
	row.source = _signatures(paths)
	for id in SkinCollection.VARIANTS.serre:
		skins.toggle(id)
		map.equip(skins, simulation)
		map.actualiser(simulation, -1, -1, "", 0.0)
		var image := await _capture(viewport)
		var piece := image.get_region(area)
		var check := base.duplicate() as Image
		check.blit_rect(piece, Rect2i(Vector2i.ZERO, area.size), area.position)
		if greenhouse.texture != map.skin.outfits[id] or check.get_data() != image.get_data():
			push_error("La zone de la serre ne couvre pas ce changement • %s • %s" % [scene, id])
			viewport.free()
			return {}
		row.variants[id] = _store(piece)
	viewport.free()
	return row

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("La génération des aperçus nécessite le rendu graphique.")
		quit(1)
		return
	var campaign := CAMPAIGN.instantiate()
	var destinations: Dictionary = campaign.destinations
	campaign.free()
	var path := Cache.PATH + ".tmp"
	_file = FileAccess.open(path, FileAccess.WRITE)
	if not _file:
		quit(1)
		return
	_file.store_buffer(Cache.VERSION.to_ascii_buffer())
	_file.store_64(0)
	_file.store_32(0)
	var maps := {}
	for number in destinations:
		var row := await _generate(destinations[number])
		if row.is_empty():
			push_error("Aperçu impossible • %s" % destinations[number])
			quit(1)
			return
		maps[number] = row
		print("Aperçu %02d • %s • %s" % [number, row.id, row.area])
	var offset := _file.get_position()
	var index := var_to_bytes({"maps": maps, "size": Cache.SIZE, "shared": _shared()})
	_file.store_buffer(index)
	_file.seek(4)
	_file.store_64(offset)
	_file.store_32(hash(index))
	var ok := _file.get_error() == OK
	_file.close()
	if ok:
		ok = DirAccess.rename_absolute(path, Cache.PATH) == OK
	print("Aperçus • %d cartes • %d octets" % [maps.size(), offset + index.size()])
	quit(0 if ok else 1)
