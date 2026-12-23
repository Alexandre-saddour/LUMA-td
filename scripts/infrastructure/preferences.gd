class_name Preferences
extends RefCounted
## Les records suivent l’identifiant stable de la carte, même si son numéro
## change dans la campagne. La ville et le portefeuille restent communs.

const PROFILE := "user://citadelle.cfg"
const RunSnapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var _path: String

func _init(path := PROFILE) -> void:
	_path = path

func records() -> Dictionary[String, int]:
	var scores: Dictionary[String, int] = {}
	var config := ConfigFile.new()
	if config.load(_path) == OK:
		for section in config.get_sections():
			if config.has_section_key(section, "etoiles"):
				scores[section] = config.get_value(section, "etoiles")
	return scores

func active_run() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(_path) != OK or not config.has_section("partie"):
		return {}
	return {"id": config.get_value("partie", "niveau", ""),
		"number": config.get_value("partie", "numero", 0),
		"data": config.get_value("partie", "simulation", {})}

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
	return _write(config)

func _write(config: ConfigFile) -> Error:
	var temporary := _path + ".tmp"
	var result := config.save(temporary)
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(_path))

func read(session: GameSession, level_id: String) -> void:
	var config := ConfigFile.new()
	session.wallet = GoldWallet.new(0)
	session.best = 0
	session.records.clear()
	session.achievements.reset()
	session.target_defaults.clear()
	session.strategic_models.clear()
	session.visited_maps = PackedStringArray(["niveau_1"])
	session.all_maps_unlocked = false
	if config.load(_path) != OK:
		if level_id == "niveau_1":
			session.prologue = "intro"
		return
	var stage: Variant = config.get_value("collection", "prologue", "complete")
	session.prologue = stage if stage in ["intro", "defend", "rebuild", "complete"] else "complete"
	var visited: Variant = config.get_value("collection", "cartes_visitees", PackedStringArray())
	if visited is PackedStringArray:
		for id in visited:
			session.record_visit(id)
	# Les anciens profils ne conservent que les records et la dernière carte jouée.
	for section in config.get_sections():
		if config.has_section_key(section, "etoiles"):
			var stars: Variant = config.get_value(section, "etoiles", 0)
			if stars is int and stars > 0:
				session.records[section] = stars
			session.record_visit(section)
	session.best = session.records.get(level_id, 0)
	var last_map: Variant = config.get_value("partie", "niveau", "")
	if last_map is String:
		session.record_visit(last_map)
	session.all_maps_unlocked = config.get_value("collection", "cartes_debloquees", false) == true
	session.sound = config.get_value("audio", "sons", true)
	session.music = config.get_value("audio", "musique", false)
	session.skip_story = config.get_value("parametres", "skip_story", false)
	session.one_wave_victory = config.get_value("parametres", "one_wave_victory", false)
	session.wallet.admin = config.get_value("parametres", "admin", false)
	var priorities: Variant = config.get_value("collection", "ciblage", {})
	var strategic: Variant = config.get_value("collection", "ciblage_strategique", PackedStringArray())
	if priorities is Dictionary:
		for model in priorities:
			var priority: Variant = priorities[model]
			if model is String and not model.is_empty() and priority is String and priority in TowerState.PRIORITIES:
				session.target_defaults[model] = priority
				if strategic is PackedStringArray and model in strategic:
					session.strategic_models.append(model)
	var saved: Variant = config.get_value("collection", "or", 0)
	if saved is int:
		session.wallet.balance = saved
	session.city.restore(config.get_value("collection", "ville", PackedStringArray()),
			config.get_value("collection", "technologies", false),
			config.get_value("collection", "usine", {}),
			config.get_value("collection", "recherches", PackedStringArray()))
	session.city.research.restore_collection(config.get_value("collection", "eliminations", {}),
		config.get_value("collection", "genetique", PackedStringArray()),
		config.get_value("collection", "modules", PackedStringArray()),
		config.get_value("collection", "etude_active", ""))
	session.city.research.restore_equipment(config.get_value("collection", "montage", {}))
	session.collection.restore(
		config.get_value("collection", "skins", config.get_value("collection", "bois", PackedStringArray())),
		config.get_value("collection", "equipes", PackedStringArray()),
		config.get_value("collection", "tenues_pilotes", {}), session.city.happiness.total)
	session.achievements.restore_profile(
		config.get_value("succes", "debloques", {}),
		config.get_value("succes", "compteurs", {}))
	session.achievements.sync_profile(session.city, session.collection, session.records,
		session.wallet, session.target_defaults, true, not session.all_maps_unlocked and not session.one_wave_victory)

func save(session: GameSession, level_id: String) -> Error:
	var config := ConfigFile.new()
	var result := config.load(_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	config.set_value("audio", "sons", session.sound)
	config.set_value("audio", "musique", session.music)
	config.set_value("parametres", "skip_story", session.skip_story)
	config.set_value("parametres", "one_wave_victory", session.one_wave_victory)
	if session.wallet:
		config.set_value("parametres", "admin", session.wallet.admin)
		config.set_value("collection", "or", session.wallet.balance)
	config.set_value("collection", "skins", session.collection.owned)
	config.set_value("collection", "equipes", session.collection.equipped)
	config.set_value("collection", "tenues_pilotes", session.collection.pilot_outfits)
	config.set_value("collection", "ciblage", session.target_defaults)
	config.set_value("collection", "ciblage_strategique", session.strategic_models)
	config.set_value("collection", "ville", session.city.built)
	config.set_value("collection", "prologue", session.prologue)
	config.set_value("collection", "cartes_visitees", session.visited_maps)
	config.set_value("collection", "cartes_debloquees", session.all_maps_unlocked)
	if config.has_section_key("collection", "commerces"):
		config.erase_section_key("collection", "commerces")
	# Les achats de l’ancien Centre ont été intégrés à l’arbre à la lecture.
	if config.has_section_key("collection", "technologies"):
		config.erase_section_key("collection", "technologies")
	config.set_value("collection", "usine", session.city.factory)
	config.set_value("collection", "recherches", session.city.research.learned)
	config.set_value("collection", "eliminations", session.city.research.kills)
	config.set_value("collection", "etude_active", session.city.research.active_study)
	config.set_value("collection", "genetique", session.city.research.studies)
	config.set_value("collection", "modules", session.city.research.modules)
	config.set_value("collection", "montage", session.city.research.equipment)
	config.set_value("succes", "debloques", session.achievements.unlocked_at)
	config.set_value("succes", "compteurs", session.achievements.counters)
	if session.best > 0:
		session.records[level_id] = maxi(session.records.get(level_id, 0), session.best)
	if session.best > 0 or config.has_section_key(level_id, "etoiles"):
		config.set_value(level_id, "etoiles", session.best)
	if session.game and session.game.level.id == level_id:
		config.set_value("partie", "niveau", level_id)
		config.set_value("partie", "numero", session.game.level.number)
		# Après une défaite, le profil est déjà revenu au point de départ.
		config.set_value("partie", "simulation", {} if session.game.state == "lost" else RunSnapshot.capture(session))
	return _write(config)
