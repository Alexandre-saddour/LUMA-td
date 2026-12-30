class_name Preferences
extends RefCounted
## Les records suivent l’identifiant stable de la carte, même si son numéro
## change dans la campagne. La ville et le portefeuille restent communs.

const PROFILE := "user://citadelle.cfg"
const RunSnapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
# Une plateforme peut sélectionner son dossier avant la création du menu.
# Un chemin fourni explicitement reste autonome (outils, tests, profils locaux).
static var account_directory := ""
var _path: String
var _settings_path: String
var _account_stats: AccountStats

func _init(path := "") -> void:
	if path.is_empty() and not account_directory.is_empty():
		_path = account_directory.path_join(PROFILE.get_file())
		_settings_path = account_directory.path_join("reglages.cfg")
	else:
		_path = PROFILE if path.is_empty() else path
		_settings_path = _path

## Conserver le dossier du compte et isoler la partie, réglages compris.
func profil_essai(numero := 1) -> Preferences:
	return Preferences.new(_path.get_basename() + "-%d-bis.cfg" % numero)

## Au premier lancement, copier seulement les réglages. Le profil de campagne
## et les compteurs du compte restent détachés de cette partie.
func initialiser_essai(session: GameSession, level_id: String) -> void:
	session.prepare_profile(level_id)
	_read_settings(session)
	session.wallet.admin = false
	session.auto_victory = false

## Les magasins choisissent le compte au lancement, avant le premier menu.
## Les dossiers racines des versions distribuées sont indépendants.
static func select_account(id: String, base := "user://") -> void:
	account_directory = ""
	if id.is_empty() or not id.is_valid_filename() or id in [".", ".."]:
		return
	var directory := base.path_join(id)
	# Ne jamais basculer sur la partie d'un autre joueur en cas d'erreur disque.
	account_directory = directory
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK:
		push_warning("Impossible de créer le dossier de sauvegarde du compte.")
		return
	# Le joueur peut déposer une copie dans ce dossier pour récupérer un ancien
	# profil. Ne jamais collecter automatiquement la sauvegarde d'un autre magasin.
	var source := directory.path_join("import.cfg")
	var archive := directory.path_join("importe.cfg")
	if not FileAccess.file_exists(source) or FileAccess.file_exists(archive):
		return
	var result := Preferences.new().import_progress(source)
	if result == OK:
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(source), ProjectSettings.globalize_path(archive)) != OK:
			push_warning("Profil importé, mais la copie locale n’a pas pu être renommée.")
	elif result != ERR_ALREADY_EXISTS:
		push_warning("Impossible d’importer la sauvegarde locale (%s)." % error_string(result))

## Import explicite d'une copie de l'ancien profil, sans écraser une partie
## déjà présente sur la machine ou téléchargée avant le démarrage.
func import_progress(source: String) -> Error:
	if FileAccess.file_exists(_path):
		return ERR_ALREADY_EXISTS
	var config := ConfigFile.new()
	var result := config.load(source)
	if result != OK:
		return result
	if not _has_progress(config):
		return ERR_INVALID_DATA
	for section in config.get_sections():
		if section not in ["collection", "partie", "succes"] and not config.has_section_key(section, "etoiles"):
			config.erase_section(section)
	return _write(config, _path)

func records() -> Dictionary[String, int]:
	var config := ConfigFile.new()
	config.load(_path)
	return _records(config)

func _records(config: ConfigFile) -> Dictionary[String, int]:
	var scores: Dictionary[String, int] = {}
	for section in config.get_sections():
		if config.has_section_key(section, "etoiles"):
			var stars: Variant = config.get_value(section, "etoiles")
			if stars is int:
				scores[section] = stars
	return scores

func _full_records(config: ConfigFile, session: GameSession, scores: Dictionary[String, int]) -> Dictionary:
	if config.has_section_key("succes", "etoiles_completes"):
		var saved: Variant = config.get_value("succes", "etoiles_completes")
		return saved if saved is Dictionary else {}
	# Avant les succès, seuls les records existaient. Avec les succès, une
	# victoire complète donne toujours Premier rempart, et à 3 étoiles Serre intacte.
	if not config.has_section("succes"):
		return {} if session.auto_victory else scores
	var completed := {}
	if session.achievements.is_unlocked("premiere_victoire"):
		for id in scores:
			if scores[id] < 3 or session.achievements.is_unlocked("sans_faute"):
				completed[id] = scores[id]
	return completed

func active_run() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(_path) != OK or not config.has_section("partie"):
		return {}
	return {"id": config.get_value("partie", "niveau", ""),
		"number": config.get_value("partie", "numero", 0),
		"data": config.get_value("partie", "simulation", {})}

func has_progress() -> bool:
	var config := ConfigFile.new()
	return config.load(_path) == OK and _has_progress(config)

func _has_progress(config: ConfigFile) -> bool:
	if config.has_section("partie") or config.has_section("succes") or not _records(config).is_empty():
		return true
	if not config.has_section("collection"):
		return false
	# Le premier enregistrement des réglages initialise uniquement le prologue.
	return config.get_section_keys("collection").size() > 1 \
		or config.get_value("collection", "prologue", "") != "intro"

func resume(session: GameSession, level: LevelDefinition, board: BoardLayout, run: Dictionary) -> bool:
	return run.get("id") == level.id and RunSnapshot.resume(session, level, board, run.get("data"))

func reset_progress() -> Error:
	var config := ConfigFile.new()
	var result := config.load(_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	if config.has_section("collection"):
		config.erase_section("collection")
	if config.has_section("partie"):
		config.erase_section("partie")
	if config.has_section("succes"):
		config.erase_section("succes")
	for section in config.get_sections():
		if config.has_section_key(section, "etoiles"):
			config.erase_section_key(section, "etoiles")
	config.set_value("collection", "or", 0)
	config.set_value("collection", "prologue", "intro")
	_write_stats(config)
	return _write(config, _path)

func _write_stats(config: ConfigFile) -> void:
	if _account_stats:
		config.set_value("statistiques", "totaux", _account_stats.totals)
		config.set_value("statistiques", "cartes_parfaites", _account_stats.perfect_ids)

func _write(config: ConfigFile, path: String) -> Error:
	var temporary := path + ".tmp"
	var result := config.save(temporary)
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))

func _read_settings(session: GameSession, config: ConfigFile = null, loaded := false) -> void:
	if not config or _settings_path != _path:
		config = ConfigFile.new()
		loaded = config.load(_settings_path) == OK
	var mode: Variant = config.get_value("parametres", "mode_affichage", "auto")
	session.mode_affichage = mode if mode is String and mode in GameSession.DISPLAY_MODES else "auto"
	session.wallet.admin = config.get_value("parametres", "admin", false)
	if loaded:
		var sound_on: bool = config.get_value("audio", "sons", true) == true
		var music_on: bool = config.get_value("audio", "musique", false) == true
		var sound_vol: Variant = config.get_value("audio", "volume_sons", GameSession.DEFAULT_VOLUME)
		var music_vol: Variant = config.get_value("audio", "volume_musique", GameSession.DEFAULT_VOLUME)
		session.restore_audio(
			sound_on,
			float(sound_vol) if sound_vol is float or sound_vol is int else GameSession.DEFAULT_VOLUME,
			music_on,
			float(music_vol) if music_vol is float or music_vol is int else GameSession.DEFAULT_VOLUME,
		)
		session.run_in_background = config.get_value("parametres", "arriere_plan", false)
		session.mute_in_background = config.get_value("parametres", "muet_arriere_plan", false) == true
		session.fullscreen = config.get_value("parametres", "plein_ecran", false) == true
		session.skip_story = config.get_value("parametres", "skip_story", false)
		session.auto_victory = config.get_value("parametres", "auto_victory", config.get_value("parametres", "one_wave_victory", false))

func read(session: GameSession, level_id: String) -> void:
	var config := ConfigFile.new()
	session.prepare_profile(level_id)
	var profile := session.profile
	profile.achievements.account_stats = null
	var loaded := config.load(_path) == OK
	_read_settings(session, config, loaded)
	var default_stage := "intro" if not loaded and level_id == session.campaign.level_ids.get(1) else "complete"
	profile.achievements.restore_profile(
		config.get_value("succes", "debloques", {}),
		config.get_value("succes", "compteurs", {}))
	var scores := _records(config)
	profile.restore_progress(config.get_value("collection", "prologue", default_stage),
		config.get_value("collection", "cartes_visitees", PackedStringArray()), scores,
		config.get_value("partie", "niveau", ""), config.get_value("collection", "cartes_debloquees", false) == true,
		_full_records(config, session, scores))
	profile.restore_targeting(config.get_value("collection", "ciblage", {}),
		config.get_value("collection", "ciblage_strategique", PackedStringArray()))
	var saved: Variant = config.get_value("collection", "or", 0)
	profile.wallet.balance = saved if saved is int else 0
	profile.city.restore(config.get_value("collection", "ville", PackedStringArray()),
			config.get_value("collection", "technologies", false),
			config.get_value("collection", "usine", {}),
			config.get_value("collection", "recherches", PackedStringArray()))
	# Les paliers de l’Atelier dépendent des achats de tours déjà normalisés.
	profile.collection.restore(
		config.get_value("collection", "skins", config.get_value("collection", "bois", PackedStringArray())),
		config.get_value("collection", "equipes", PackedStringArray()),
		config.get_value("collection", "tenues_pilotes", {}), profile.city.happiness.total)
	profile.city.research.restore_collection(config.get_value("collection", "eliminations", {}),
		config.get_value("collection", "genetique", PackedStringArray()),
		config.get_value("collection", "modules", PackedStringArray()),
		config.get_value("collection", "etude_active", ""))
	profile.city.research.restore_equipment(config.get_value("collection", "montage", {}), profile.city.module_slots)
	profile.restore_module_access(config.get_value("collection", "assembly_discovered", false) == true)
	profile.city.chemistry_pending = CityState.STRATEGIC.genetique in profile.city.built \
			and config.get_value("collection", "chemistry_pending", false) == true
	if config.has_section_key("collection", "histoire"):
		profile.restore_stories(config.get_value("collection", "histoire", PackedStringArray()))
	elif loaded and profile.prologue == "complete":
		profile.seed_legacy_stories()
	profile.sync_achievements(not profile.all_maps_unlocked and not session.auto_victory)
	# Le menu et les niveaux partagent le même historique, même si le
	# joueur relance une campagne avant la prochaine sauvegarde.
	if _settings_path != _path and not _account_stats:
		_account_stats = AccountStats.new()
		_account_stats.restore(config.get_value("statistiques", "totaux", {}),
			config.get_value("statistiques", "cartes_parfaites", PackedStringArray()),
			profile.achievements.counters, profile.full_records, session.campaign)
	profile.achievements.account_stats = _account_stats

func save_settings(session: GameSession) -> Error:
	var config := ConfigFile.new()
	var result := config.load(_settings_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	if _settings_path == _path and result == ERR_FILE_NOT_FOUND:
		config.set_value("collection", "prologue", "intro")
	# Ne pas réécrire les réglages locaux à chaque sauvegarde de combat.
	var separate := _settings_path != _path
	var previous := config.encode_to_text() if separate else ""
	_write_settings(config, session)
	if separate and session.wallet:
		config.set_value("parametres", "admin", session.wallet.admin)
	if separate and previous == config.encode_to_text():
		return OK
	return _write(config, _settings_path)

func _write_settings(config: ConfigFile, session: GameSession) -> void:
	config.set_value("audio", "sons", session.sound)
	config.set_value("audio", "musique", session.music)
	config.set_value("audio", "volume_sons", session.remembered_sound_volume())
	config.set_value("audio", "volume_musique", session.remembered_music_volume())
	config.set_value("parametres", "arriere_plan", session.run_in_background)
	config.set_value("parametres", "muet_arriere_plan", session.mute_in_background)
	config.set_value("parametres", "plein_ecran", session.fullscreen)
	config.set_value("parametres", "mode_affichage", session.mode_affichage)
	config.set_value("parametres", "skip_story", session.skip_story)
	config.set_value("parametres", "auto_victory", session.auto_victory)
	if config.has_section_key("parametres", "one_wave_victory"):
		config.erase_section_key("parametres", "one_wave_victory")

func save(session: GameSession, level_id: String) -> Error:
	var profile := session.profile
	var config := ConfigFile.new()
	var result := config.load(_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	if _settings_path == _path:
		_write_settings(config, session)
		if profile.wallet:
			config.set_value("parametres", "admin", profile.wallet.admin)
	elif save_settings(session) != OK:
		push_warning("Impossible d’enregistrer les réglages locaux. Sauvegarde de la progression seule.")
	if profile.wallet:
		config.set_value("collection", "or", profile.wallet.balance)
	config.set_value("collection", "skins", profile.collection.owned)
	config.set_value("collection", "equipes", profile.collection.equipped)
	config.set_value("collection", "tenues_pilotes", profile.collection.pilot_outfits)
	config.set_value("collection", "ciblage", profile.target_defaults)
	config.set_value("collection", "ciblage_strategique", profile.strategic_models)
	config.set_value("collection", "ville", profile.city.built)
	config.set_value("collection", "prologue", profile.prologue)
	config.set_value("collection", "histoire", profile.seen_stories)
	config.set_value("collection", "cartes_visitees", profile.visited_maps)
	config.set_value("collection", "cartes_debloquees", profile.all_maps_unlocked)
	if config.has_section_key("collection", "commerces"):
		config.erase_section_key("collection", "commerces")
	# Les achats de l’ancien Centre ont été intégrés à l’arbre à la lecture.
	if config.has_section_key("collection", "technologies"):
		config.erase_section_key("collection", "technologies")
	config.set_value("collection", "usine", profile.city.factory)
	config.set_value("collection", "recherches", profile.city.research.learned)
	config.set_value("collection", "eliminations", profile.city.research.kills)
	config.set_value("collection", "etude_active", profile.city.research.active_study)
	config.set_value("collection", "genetique", profile.city.research.studies)
	config.set_value("collection", "modules", profile.city.research.modules)
	config.set_value("collection", "assembly_discovered", profile.city.modules_revealed)
	config.set_value("collection", "chemistry_pending", profile.city.chemistry_pending)
	config.set_value("collection", "montage", profile.city.research.equipment)
	config.set_value("succes", "debloques", profile.achievements.unlocked_at)
	config.set_value("succes", "compteurs", profile.achievements.counters)
	config.set_value("succes", "etoiles_completes", profile.full_records)
	_write_stats(config)
	var stars: int = profile.records.get(level_id, 0)
	if stars > 0:
		config.set_value(level_id, "etoiles", stars)
	if session.game and session.game.level.id == level_id:
		config.set_value("partie", "niveau", level_id)
		config.set_value("partie", "numero", session.game.level.number)
		# Après une défaite, le profil est déjà revenu au point de départ.
		config.set_value("partie", "simulation", {} if session.game.state == "lost" else RunSnapshot.capture(session))
	return _write(config, _path)
