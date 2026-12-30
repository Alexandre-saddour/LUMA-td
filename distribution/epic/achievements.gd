extends AchievementStore
## Autoload du build Epic uniquement. Les lectures et écritures EOS sont
## asynchrones. Un refus des succès ne bloque pas les statistiques, et inversement.

const Definitions := preload("definitions.gd")
const Launcher := preload("launcher.gd")
const INTERVAL := 120.0
const RETRY := 60.0
const TIMEOUT := 45.0
const CLOSE_BUDGET_MS := 350

var _api: Object
var _pending := {}
var _owned := {}
var _queried := false
var _stats: AccountStats
var _initial: Dictionary = {}
var _confirmed := {}
var _matches := 0
var _overlay := false
var _urgent := false

# Une génération invalide une réponse tardive après expiration ou déconnexion.
class Request:
	var serial := 0
	var busy := false
	var delay := 0.0

	func due(delta: float) -> bool:
		delay -= delta
		if delay <= 0.0 and busy:
			cancel()
			delay = RETRY
		return delay <= 0.0

	func start() -> int:
		serial += 1
		busy = true
		delay = TIMEOUT
		return serial

	func finish(ticket: int, wait_time: float) -> bool:
		if ticket != serial:
			return false
		busy = false
		delay = wait_time
		return true

	func cancel() -> void:
		serial += 1
		busy = false
		delay = 0.0

var _achievement_request := Request.new()
var _stat_request := Request.new()

func _ready() -> void:
	set_process(false)
	if not OS.has_feature("store_epic") or OS.has_feature("store_steam"):
		return
	var args := Launcher.arguments(OS.get_cmdline_args() + OS.get_cmdline_user_args())
	Preferences.select_account(args.get("id", ""))
	if args.get("code", "").is_empty():
		return
	var config := Launcher.configuration()
	if config.is_empty() or not Engine.has_singleton("IEOS"):
		push_warning("Services Epic indisponibles. La progression reste enregistrée localement.")
		return
	# Cette ressource dépend de la GDExtension, absente du projet de travail.
	var client := load("res://addons/epic-online-services-godot/client.gd") as GDScript
	if not client or not _start(client.new(), config, args.id, args.code):
		push_warning("Initialisation Epic impossible. La progression reste enregistrée localement.")

func _start(api: Object, config: Dictionary, account: String, code: String) -> bool:
	_api = api
	_api.overlay_changed.connect(_toggle)
	_api.disconnected.connect(_disconnected)
	if not _api.start(config, account, code):
		_api = null
		return false
	get_tree().scene_changed.connect(_notify_scene)
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	return true

func follow(source: Achievements) -> void:
	super.follow(source)
	if source.account_stats and source.account_stats != _stats:
		_stats = source.account_stats
		_initial = _stats.totals.duplicate()
		_confirmed.clear()
		_stat_request.cancel()

func unlock(id: String) -> void:
	if not Achievements.CATALOG.has(id):
		return
	var name_id := Definitions.achievement_id(id)
	if not _owned.has(name_id) and not _pending.has(name_id):
		_pending[name_id] = true
		_urgent = true

func _process(delta: float) -> void:
	_api.tick(delta)
	if not _api.online():
		return
	if _achievement_request.due(delta) and (not _queried or not _pending.is_empty()):
		_sync_achievements()
	if not _stats:
		return
	if not _stat_request.busy and (_urgent or _matches != _stats.totals.wins + _stats.totals.losses):
		_stat_request.delay = 0.0
	if _stat_request.due(delta):
		_sync_stats()

func _sync_achievements() -> void:
	var ticket := _achievement_request.start()
	if not _queried:
		var result: Dictionary = await _api.achievements()
		var loaded := result.has("owned")
		if not _achievement_request.finish(ticket, 0.0 if loaded else RETRY) or not loaded:
			return
		_owned.merge(result.owned)
		_queried = true
		for id in _owned:
			_pending.erase(id)
		if _pending.is_empty():
			return
		ticket = _achievement_request.start()
	var ids := PackedStringArray(_pending.keys())
	var ok: bool = await _api.unlock(ids)
	if _achievement_request.finish(ticket, 0.0 if ok else RETRY) and ok:
		for id in ids:
			_owned[id] = true
			_pending.erase(id)

func _sync_stats() -> void:
	_urgent = false
	_matches = _stats.totals.wins + _stats.totals.losses
	var ticket := _stat_request.start()
	if _confirmed.is_empty():
		var result: Dictionary = await _api.stats()
		var loaded := result.has("values")
		if not _stat_request.finish(ticket, 0.0 if loaded else RETRY) or not loaded:
			return
		for key in Definitions.STATS:
			var remote: int = result.values.get(Definitions.STATS[key], 0)
			_confirmed[key] = remote
			# Le jeu a pu avancer pendant l'authentification. Seules les
			# actions de cette session s'ajoutent à un historique plus récent.
			var delta: int = 0 if key in ["perfect_maps", "max_gold"] else _stats.totals[key] - _initial[key]
			_stats.keep_best(key, remote + delta)
		ticket = _stat_request.start()
	var sent := {}
	for key in Definitions.STATS:
		if _stats.totals[key] > _confirmed[key]:
			sent[key] = _stats.totals[key]
	_matches = _stats.totals.wins + _stats.totals.losses
	if sent.is_empty():
		_stat_request.finish(ticket, INTERVAL)
		return
	var payload := {}
	for key in sent:
		payload[Definitions.STATS[key]] = sent[key]
	var ok: bool = await _api.ingest(payload)
	if _stat_request.finish(ticket, INTERVAL if ok else RETRY) and ok:
		_confirmed.merge(sent, true)

func _disconnected() -> void:
	_achievement_request.cancel()
	_stat_request.cancel()
	_queried = false
	if _stats and not _confirmed.is_empty():
		_initial = _stats.totals.duplicate()
		_confirmed.clear()
	_toggle(false)

func _toggle(exclusive: bool) -> void:
	if _overlay != exclusive:
		_overlay = exclusive
		_notify_scene()

func _notify_scene() -> void:
	var scene := get_tree().current_scene
	if scene and scene.has_method("set_platform_overlay"):
		scene.set_platform_overlay(_overlay)

func _flush_on_exit() -> void:
	if not _api.online():
		return
	if _queried and not _pending.is_empty() and not _achievement_request.busy:
		_sync_achievements()
	if not _confirmed.is_empty() and not _stat_request.busy:
		_sync_stats()
	# Il n'y aura plus de _process. Donner au SDK le temps de confirmer les
	# derniers envois. Au-delà, la sauvegarde permettra le rattrapage.
	var deadline := Time.get_ticks_msec() + CLOSE_BUDGET_MS
	while (_stat_request.busy or _achievement_request.busy) and Time.get_ticks_msec() < deadline:
		OS.delay_msec(5)
		_api.tick(0.0)

func _exit_tree() -> void:
	if _api:
		_flush_on_exit()
		_disconnected()
		get_tree().scene_changed.disconnect(_notify_scene)
		_api.stop()
		_api = null
	if OS.has_feature("store_epic"):
		Preferences.account_directory = ""
