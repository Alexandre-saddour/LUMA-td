class_name Preferences
extends RefCounted
## L’archipel a son propre profil. Seuls les réglages audio de l’ancienne
## version sont repris au premier lancement. L’ancien fichier reste intact.

const PROFILE := "user://archipel.cfg"
const PREVIOUS := "user://jardin.cfg"
var _path: String

func _init(path := PROFILE) -> void:
	_path = path

func _load_profile(config: ConfigFile) -> Error:
	var result := config.load(_path)
	if result != ERR_FILE_NOT_FOUND or _path != PROFILE:
		return result
	# Nouvelle partie peut être choisie avant la toute première sauvegarde.
	var previous := ConfigFile.new()
	if previous.load(PREVIOUS) == OK:
		config.set_value("audio", "sons", previous.get_value("audio", "sons", true))
		config.set_value("audio", "musique", previous.get_value("audio", "musique", false))
	return OK

func records() -> Dictionary[String, int]:
	var scores: Dictionary[String, int] = {}
	var config := ConfigFile.new()
	if config.load(_path) == OK:
		for section in config.get_sections():
			if config.has_section_key(section, "etoiles"):
				scores[section] = config.get_value(section, "etoiles")
	return scores

func reset_progress() -> Error:
	var config := ConfigFile.new()
	var result := _load_profile(config)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	if config.has_section("collection"):
		config.erase_section("collection")
	for section in config.get_sections():
		if config.has_section_key(section, "etoiles"):
			config.erase_section_key(section, "etoiles")
	config.set_value("collection", "or", 0)
	var temporary := _path + ".tmp"
	result = config.save(temporary)
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path))

func read(session: GameSession, level_id: String) -> void:
	var config := ConfigFile.new()
	session.wallet = GoldWallet.new(0)
	if _load_profile(config) != OK:
		return
	session.best = config.get_value(level_id, "etoiles", 0)
	session.sound = config.get_value("audio", "sons", true)
	session.music = config.get_value("audio", "musique", false)
	var saved: Variant = config.get_value("collection", "or", 0)
	if saved is int:
		session.wallet.credit(saved)
	session.city.restore(config.get_value("collection", "ville", PackedStringArray()),
			config.get_value("collection", "technologies", false),
			config.get_value("collection", "usine", {}),
			config.get_value("collection", "recherches", PackedStringArray()))
	session.collection.restore(
		config.get_value("collection", "skins", config.get_value("collection", "bois", PackedStringArray())),
		config.get_value("collection", "equipes", PackedStringArray()),
		config.get_value("collection", "tenues_pilotes", {}))

func save(session: GameSession, level_id: String) -> Error:
	var config := ConfigFile.new()
	var result := config.load(_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	config.set_value("audio", "sons", session.sound)
	config.set_value("audio", "musique", session.music)
	if session.wallet:
		config.set_value("collection", "or", session.wallet.balance)
	config.set_value("collection", "skins", session.collection.owned)
	config.set_value("collection", "equipes", session.collection.equipped)
	config.set_value("collection", "tenues_pilotes", session.collection.pilot_outfits)
	config.set_value("collection", "ville", session.city.built)
	if config.has_section_key("collection", "commerces"):
		config.erase_section_key("collection", "commerces")
	# Les achats de l’ancien Centre ont été intégrés à l’arbre à la lecture.
	if config.has_section_key("collection", "technologies"):
		config.erase_section_key("collection", "technologies")
	config.set_value("collection", "usine", session.city.factory)
	config.set_value("collection", "recherches", session.city.research.learned)
	config.set_value(level_id, "etoiles", session.best)
	return config.save(_path)
