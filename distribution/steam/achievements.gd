extends AchievementStore
## GodotSteam 4.24. Les API Names Steamworks sont les clés de sauvegarde.
## Le client fournit l'AppID et charge les succès avant le démarrage du jeu.

const SteamCloud := preload("cloud.gd")
const SteamOverlay := preload("overlay.gd")
const SteamStats := preload("stats.gd")
const RESULT_OK := 1
const RETRY_SECONDS := 60.0
const CALLBACK_TIMEOUT := 30.0

var _steam: Object
var _overlay: SteamOverlay
var _stats: SteamStats
var _app_id: int
# Une écriture refusée peut déjà être visible dans le cache de getAchievement.
# Dans ce cas, réécrire puis rappeler storeStats jusqu'à confirmation du lot.
var _pending: Dictionary[String, bool] = {}
var _batch: Array[String] = []
var _delay := 0.0

func _ready() -> void:
	set_process(false)
	if not OS.has_feature("store_steam") or OS.has_feature("store_epic"):
		return
	if not Engine.has_singleton("Steam") or not _start(Engine.get_singleton("Steam")):
		push_warning("Steam indisponible. Partie et succès enregistrés dans le profil local sans compte.")
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)

func _start(api: Object, base := "user://") -> bool:
	var result: Dictionary = api.steamInitEx(0, false)
	if result.get("status", -1) != 0:
		return false
	_app_id = api.getAppID()
	_steam = api
	var steam_id: int = api.getSteamID()
	SteamCloud.select_account(steam_id, base)
	if steam_id > 0:
		_stats = SteamStats.new(api)
	_steam.connect("user_stats_stored", _stored)
	if is_inside_tree():
		_overlay = SteamOverlay.new(api, get_tree())
	return true

func follow(source: Achievements) -> void:
	super.follow(source)
	if _stats:
		_stats.follow(source.account_stats)

func unlock(id: String) -> void:
	if _steam and Achievements.CATALOG.has(id) and not _pending.has(id) and id not in _batch:
		_pending[id] = false

func _process(delta: float) -> void:
	_steam.run_callbacks()
	_delay -= delta
	if _delay > 0.0:
		return
	if _in_flight():
		_retry()
	elif not _pending.is_empty() or (_stats and _stats.due(delta)):
		_flush()

func _in_flight() -> bool:
	return not _batch.is_empty() or (_stats and _stats.in_flight())

func _flush() -> void:
	for id in _pending.keys():
		if not _pending[id]:
			var status: Dictionary = _steam.getAchievement(id)
			if not status.get("ret", false):
				continue
			if status.get("achieved", false):
				_pending.erase(id)
				continue
		if _steam.setAchievement(id):
			_batch.append(id)
			_pending.erase(id)
	if _stats:
		_stats.prepare()
	if not _in_flight():
		_delay = 0.0 if _pending.is_empty() else RETRY_SECONDS
		return
	_delay = CALLBACK_TIMEOUT
	if not _steam.storeStats():
		_retry()

func _stored(game_id: int, result: int) -> void:
	if game_id != _app_id or not _in_flight():
		return
	if result != RESULT_OK:
		_retry()
		return
	if _stats:
		_stats.complete(true)
	_batch.clear()
	_delay = 0.0

func _retry() -> void:
	if _stats:
		_stats.complete(false)
	for id in _batch:
		_pending[id] = true
	_batch.clear()
	_delay = RETRY_SECONDS

func _exit_tree() -> void:
	if _steam:
		if _overlay:
			_overlay.detach()
		_steam.disconnect("user_stats_stored", _stored)
		if not _in_flight():
			_flush()
		_steam.steamShutdown()
		Preferences.account_directory = ""
