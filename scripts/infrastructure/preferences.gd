class_name Preferences
extends RefCounted
## Le fichier existant reste compatible. Chaque niveau possède sa propre section.

var _path: String

func _init(path := "user://jardin.cfg") -> void:
	_path = path

func read(session: GameSession, level_id: String) -> void:
	var config := ConfigFile.new()
	if config.load(_path) == OK:
		session.sound = config.get_value("audio", "sons", true)
		session.music = config.get_value("audio", "musique", false)
		session.best = config.get_value(level_id, "etoiles", 0)

func save(session: GameSession, level_id: String) -> Error:
	var config := ConfigFile.new()
	var result := config.load(_path)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		return result
	config.set_value("audio", "sons", session.sound)
	config.set_value("audio", "musique", session.music)
	config.set_value(level_id, "etoiles", session.best)
	return config.save(_path)
