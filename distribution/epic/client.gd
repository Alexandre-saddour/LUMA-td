extends RefCounted
## Adaptateur EOSG 3.1.0 chargé exclusivement dans la copie d'export Epic.
## L'ID de compte Epic identifie le profil local. Le Product User ID de
## Connect identifie ce même joueur auprès des services du produit.

signal overlay_changed(exclusive: bool)
signal disconnected

var _account := ""
var _user := ""
var _authenticated := false
var _connecting := false
var _refresh := -1.0
var _active := false

func start(config: Dictionary, account: String, code: String) -> bool:
	var init := EOS.Platform.InitializeOptions.new()
	init.product_name = "LUMA"
	init.product_version = config.product_version
	if not EOS.is_success(EOS.Platform.PlatformInterface.initialize(init)):
		return false
	var options := EOS.Platform.CreateOptions.new()
	options.product_id = config.product_id
	options.sandbox_id = config.sandbox_id
	options.deployment_id = config.deployment_id
	options.client_id = config.client_id
	options.client_secret = config.client_secret
	options.tick_budget_in_milliseconds = 4
	# Le jeu utilise le moteur de rendu de compatibilité OpenGL.
	var windows := OS.get_name() == "Windows"
	options.flags = EOS.Platform.PlatformFlags.WindowsEnableOverlayOpengl if windows else EOS.Platform.PlatformFlags.DisableOverlay
	if not EOS.Platform.PlatformInterface.create(options):
		EOS.Platform.PlatformInterface.shutdown()
		return false
	_active = true
	_account = account
	IEOS.auth_interface_login_status_changed.connect(_auth_changed)
	IEOS.connect_interface_login_status_changed.connect(_connect_changed)
	IEOS.connect_interface_auth_expiration.connect(_expiring)
	if windows and EOS.Platform.PlatformInterface.get_interface_availability().get("UI", false):
		IEOS.ui_interface_display_settings_updated.connect(_display)
		var preference := EOS.UI.SetDisplayPreferenceOptions.new()
		# EOS offre quatre coins, sans décalage. Éviter les commandes à droite.
		preference.notification_location = EOS.UI.NotificationLocation.BottomLeft
		EOS.UI.UIInterface.set_display_preference(preference)
	_login(code)
	return true

func _login(code: String) -> void:
	var options := EOS.Auth.LoginOptions.new()
	options.credentials = EOS.Auth.Credentials.new()
	options.credentials.type = EOS.Auth.LoginCredentialType.ExchangeCode
	options.credentials.token = code
	options.scope_flags = EOS.Auth.AuthScopeFlags.BasicProfile
	var result := await EOS.wait(EOS.Auth.AuthInterface.login(options))
	if not _active:
		return
	if not EOS.is_success(result) or result.local_user_id != _account:
		push_warning("Compte Epic non confirmé. Synchronisation reportée au prochain lancement.")
		return
	_authenticated = true
	_refresh = 0.0

func _connect_user() -> void:
	_refresh = 60.0
	var token := EOS.Auth.CopyIdTokenOptions.new()
	token.account_id = _account
	var auth := EOS.Auth.AuthInterface.copy_id_token(token)
	if not EOS.is_success(auth):
		return
	_connecting = true
	var options := EOS.Connect.LoginOptions.new()
	options.credentials = EOS.Connect.Credentials.new()
	options.credentials.type = EOS.ExternalCredentialType.EpicIdToken
	options.credentials.token = auth.id_token.json_web_token
	var result := await EOS.wait(EOS.Connect.ConnectInterface.login(options))
	# Premier lancement du jeu pour ce compte authentifié.
	if _authenticated and result.result_code == EOS.Result.InvalidUser and result.get("continuance_token"):
		var create := EOS.Connect.CreateUserOptions.new()
		create.continuance_token = result.continuance_token
		result = await EOS.wait(EOS.Connect.ConnectInterface.create_user(create))
	_connecting = false
	if not _authenticated or not EOS.is_success(result):
		return
	if not _user.is_empty() and _user != result.local_user_id:
		_auth_lost()
		return
	_user = result.local_user_id
	_refresh = -1.0

func tick(delta: float) -> void:
	IEOS.tick()
	if _authenticated and not _connecting and _refresh >= 0.0:
		_refresh -= delta
		if _refresh <= 0.0:
			_connect_user()

func online() -> bool:
	return _authenticated and not _user.is_empty() and EOS.Connect.ConnectInterface.get_login_status(_user) == EOS.LoginStatus.LoggedIn

func _expiring(data: Dictionary) -> void:
	if data.local_user_id == _user:
		_refresh = 0.0

func _connect_changed(data: Dictionary) -> void:
	if data.local_user_id == _user and data.current_status != EOS.LoginStatus.LoggedIn:
		_refresh = 0.0
		disconnected.emit()

func _auth_changed(data: Dictionary) -> void:
	if data.local_user_id == _account and data.current_status == EOS.LoginStatus.NotLoggedIn:
		_auth_lost()

func _auth_lost() -> void:
	_authenticated = false
	_user = ""
	disconnected.emit()

func _display(data: Dictionary) -> void:
	# Une notification est visible sans capturer les commandes.
	overlay_changed.emit(data.get("is_exclusive_input", false))

func achievements() -> Dictionary:
	var definitions := EOS.Achievements.QueryDefinitionsOptions.new()
	definitions.local_user_id = _user
	var result := await EOS.wait(EOS.Achievements.AchievementsInterface.query_definitions(definitions))
	if not online() or not EOS.is_success(result):
		return {}
	var query := EOS.Achievements.QueryPlayerAchievementsOptions.new()
	query.local_user_id = _user
	query.target_user_id = _user
	result = await EOS.wait(EOS.Achievements.AchievementsInterface.query_player_achievements(query))
	if not online() or not EOS.is_success(result):
		return {}
	var copy := EOS.Achievements.CopyAllPlayerAchievementsOptions.new()
	copy.local_user_id = _user
	copy.target_user_id = _user
	var owned := {}
	for item in EOS.Achievements.AchievementsInterface.copy_all_player_achievements(copy):
		if item.unlock_time != EOS.Achievements.UNLOCK_TIME_UNDEFINED:
			owned[item.achievement_id] = true
	return {"owned": owned}

func unlock(ids: PackedStringArray) -> bool:
	var options := EOS.Achievements.UnlockAchievementsOptions.new()
	options.user_id = _user
	options.achievement_ids = ids
	var result := await EOS.wait(EOS.Achievements.AchievementsInterface.unlock_achievements(options))
	return online() and EOS.is_success(result)

func stats() -> Dictionary:
	var query := EOS.Stats.QueryStatsOptions.new()
	query.local_user_id = _user
	query.target_user_id = _user
	var result := await EOS.wait(EOS.Stats.StatsInterface.query_stats(query))
	if not online() or not EOS.is_success(result):
		return {}
	var copy := EOS.Stats.CopyAllStatsOptions.new()
	copy.target_user_id = _user
	var values := {}
	for stat in EOS.Stats.StatsInterface.copy_all_stats(copy):
		values[stat.name] = stat.value
	return {"values": values}

func ingest(values: Dictionary) -> bool:
	var options := EOS.Stats.IngestStatOptions.new()
	options.local_user_id = _user
	options.target_user_id = _user
	for key in values:
		options.stats.append({"stat_name": key, "ingest_amount": values[key]})
	var result := await EOS.wait(EOS.Stats.StatsInterface.ingest_stat(options))
	return online() and EOS.is_success(result)

func stop() -> void:
	_active = false
	_authenticated = false
	IEOS.auth_interface_login_status_changed.disconnect(_auth_changed)
	IEOS.connect_interface_login_status_changed.disconnect(_connect_changed)
	IEOS.connect_interface_auth_expiration.disconnect(_expiring)
	if IEOS.ui_interface_display_settings_updated.is_connected(_display):
		IEOS.ui_interface_display_settings_updated.disconnect(_display)
	EOS.Platform.PlatformInterface.shutdown()
