extends RefCounted
## Miniatures de l'éditeur de campagne. Chaque image reste indépendante du
## bestiaire et des droits de visite. L'absence du fichier active la vue Godot.

const PATH := "res://assets/atlas/apercus.bin"
const VERSION := "LMA1"
const SIZE := Vector2i(832, 468)
const HEADER := 16
var _date := 0
var _validated := {}
var _file: FileAccess
var _entries := {}
var _end := 0

func open(path := PATH) -> void:
	_entries.clear()
	_validated.clear()
	_file = FileAccess.open(path, FileAccess.READ)
	if not _file or _file.get_length() < HEADER or _file.get_buffer(4).get_string_from_ascii() != VERSION:
		return
	_end = _file.get_64()
	var checksum := _file.get_32()
	var length := _file.get_length() - _end
	if _end < HEADER or length <= 0 or length > 1024 * 1024:
		return
	_file.seek(_end)
	var data := _file.get_buffer(length)
	if hash(data) != checksum:
		return
	var index = bytes_to_var(data)
	if not index is Dictionary or index.get("size") != SIZE or not index.get("maps") is Dictionary:
		return
	_date = FileAccess.get_modified_time(path)
	if not _current(index.get("shared", {})):
		return
	_entries = index.maps

func _current(sources: Dictionary) -> bool:
	# Dans le paquet, les scènes sont converties en binaire. Les empreintes
	# de leurs fichiers texte concernent le projet source, avant export.
	if FileAccess.file_exists("res://scenes/ile.tscn.remap"):
		return true
	for path: String in sources:
		# Ne pas relire les grandes images déjà importées à la génération.
		if path.get_extension() in ["png", "webp"]:
			var modified := FileAccess.get_modified_time(path)
			if modified > 0 and modified < _date:
				continue
		if not FileAccess.file_exists(path) or FileAccess.get_md5(path) != sources[path]:
			return false
	return not sources.is_empty()

func entry(number: int, scene: String) -> Dictionary:
	var data: Dictionary = _entries.get(number, {})
	if data.is_empty() or data.scene != scene:
		return {}
	if not _validated.has(number):
		if not _current(data.source):
			_entries.erase(number)
			return {}
		_validated[number] = true
	return data

func _read(block: PackedInt64Array, size: Vector2i) -> Image:
	var length := size.x * size.y * 4
	if block.size() != 2 or block[0] < HEADER or block[0] > _end - length:
		return null
	_file.seek(block[0])
	var data := _file.get_buffer(length)
	if data.size() != length or hash(data) != block[1]:
		return null
	return Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGBA8, data)

func texture(data: Dictionary, collection: SkinCollection) -> Texture2D:
	for model in data.starters.values():
		if not SkinCollection.is_classic(collection.current(model)):
			return null
	var variant := collection.current("serre")
	if variant != "serre" and not data.variants.has(variant):
		return null
	var image := _read(data.base, SIZE)
	if not image:
		return null
	if variant != "serre":
		var area: Rect2i = data.area
		if not area.has_area() or not Rect2i(Vector2i.ZERO, SIZE).encloses(area):
			return null
		var piece := _read(data.variants[variant], area.size)
		if not piece:
			return null
		image.blit_rect(piece, Rect2i(Vector2i.ZERO, area.size), area.position)
	return ImageTexture.create_from_image(image)
