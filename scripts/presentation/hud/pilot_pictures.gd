extends RefCounted
## Portraits HD propres à la boutique. La comparaison et la vitrine mobile
## utilisent ces mêmes références, indépendantes des sprites de combat.
const BackgroundLoad := preload("res://scripts/presentation/background_load.gd")
const PATHS := preload("res://scripts/presentation/hud/menu_thumbnails.gd").PORTRAITS

var ready: Dictionary[String, Texture2D] = {}
var _wanted: Array[String] = []
var _loading := ""
var _frame := 0

func choose(preview: String, compared: String, equipped: String, next: String) -> void:
	_wanted.clear()
	for id in [equipped, preview, next]:
		if id in PATHS and id not in _wanted:
			_wanted.append(id)
	for id in ready.keys():
		if id not in _wanted:
			ready.erase(id)
	# Si la sélection devance la prélecture, charger immédiatement le portrait
	# pour afficher sa pleine définition dès le premier agrandissement.
	for id in [preview, compared]:
		if id in PATHS and not ready.has(id):
			var path := PATHS[id]
			if id == _loading:
				ready[id] = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			else:
				ready[id] = load(path)
	_frame = Engine.get_process_frames()

func advance(tree: SceneTree) -> void:
	if _loading or ready.size() >= _wanted.size() or Engine.get_process_frames() == _frame:
		return
	for id in _wanted:
		if ready.has(id):
			continue
		var path := PATHS[id]
		if ResourceLoader.load_threaded_request(path) != OK:
			return
		_loading = id
		var texture := await BackgroundLoad.finish(tree, path) as Texture2D
		_loading = ""
		if texture and id in _wanted:
			ready[id] = texture
		return

func clear() -> void:
	_wanted.clear()
	ready.clear()
