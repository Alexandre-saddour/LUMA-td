extends RefCounted
## Une référence par modèle utilisable dans le niveau. Les acteurs et les
## fantômes récupèrent la même ressource par son chemin dans ResourceLoader.
const BackgroundLoad := preload("res://scripts/presentation/background_load.gd")
const LIMIT := 9
var ready: Dictionary[String, TowerSkin.Rig] = {}
var waiting: Dictionary[String, String] = {}
var loading := ""
var _start_frame := 0

func configure(session: GameSession, theme: GameSkin) -> void:
	var keep: Dictionary[String, TowerSkin.Rig] = {}
	waiting.clear()
	var repairs := session.game.wrecks.values()
	for model in session.game.catalog:
		if keep.size() + waiting.size() >= LIMIT:
			break
		var style := theme.towers[model.id]
		if not style.code or not (session.city.can_build_tower(model.id) or model in repairs):
			continue
		var path := style.rig_path()
		if ready.has(path):
			keep[path] = ready[path]
		else:
			waiting[model.id] = path
	ready = keep
	_start_frame = Engine.get_process_frames()

func advance(session: GameSession, hover: String) -> void:
	if loading:
		if ResourceLoader.load_threaded_get_status(loading) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		var rig := ResourceLoader.load_threaded_get(loading) as TowerSkin.Rig
		var model: Variant = waiting.find_key(loading)
		if model != null:
			if rig:
				ready[loading] = rig
			waiting.erase(model)
		loading = ""
	if waiting.is_empty() or session.modal or Engine.get_process_frames() == _start_frame:
		return
	var priority := session.buy
	if not priority and hover.begins_with("buy"):
		var index := hover.substr(3).to_int()
		if index >= 0 and index < session.game.catalog.size():
			priority = session.game.catalog[index].id
	var id: String = priority if waiting.has(priority) else waiting.keys()[0]
	var path := waiting[id]
	if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS and ResourceLoader.has_cached(path):
		ready[path] = ResourceLoader.get_cached_ref(path) as TowerSkin.Rig
		waiting.erase(id)
	elif id == session.buy and hover.begins_with("pad"):
		# Le fantôme va charger cette ressource au dessin de cette même image.
		return
	elif ResourceLoader.load_threaded_request(path) == OK:
		loading = path
	else:
		waiting.erase(id)

func clear(tree: SceneTree) -> void:
	ready.clear()
	waiting.clear()
	if loading:
		BackgroundLoad.finish(tree, loading)
		loading = ""
