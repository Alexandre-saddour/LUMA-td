class_name SessionFlow
extends RefCounted
## Une activité suspend la simulation et détermine les commandes autorisées.
## Les transitions sont aussi utilisables par les pilotes sans interface.

signal changed

const ROOTS := ["", "pause", "won", "lost"]
var current: String:
	get:
		return _current
var _current := ""
var _parents: Array[String] = []

func allows(session: GameSession, name: String) -> bool:
	match name:
		"targeting":
			return current.is_empty() and session.selected != null and session.selected.can_configure_targeting and session.game.ongoing
		"specialization":
			return current.is_empty() and session.selected != null and not session.selected.specialization_choices.is_empty() and session.game.ongoing
		"city":
			return current in ROOTS and session.can_visit_city
		"lab" when session.can_open_study:
			return true
		_ when name in CityActions.CITY_MENUS:
			return current == "city" and session.can_visit_city and CityActions.CITY_MENUS[name] in session.city.built
		"skins":
			return current == "city" and session.can_visit_city and session.can_open_skin_shop
		"purchase":
			return current == "skins" and session.can_visit_city and session.can_open_skin_shop
		"admin":
			return current == "pause"
		"switch", "pilots":
			return true
	return name in ROOTS

func enter(session: GameSession, name: String) -> void:
	if not allows(session, name):
		return
	if name in ROOTS:
		_parents.clear()
	else:
		_parents.append(current)
	replace(name)

## Les transitions imposées par la partie ne créent pas de retour supplémentaire.
func replace(name: String) -> void:
	_current = name
	changed.emit()

func enter_over(session: GameSession, root: String, name: String) -> void:
	_parents.clear()
	_current = root
	if allows(session, name):
		_parents.append(root)
		replace(name)
	else:
		replace(root)

func back() -> void:
	replace(_parents.pop_back() if _parents else "")

func reset() -> void:
	_current = ""
	_parents.clear()

func parent() -> String:
	return _parents.back() if _parents else ""

func includes(name: String) -> bool:
	return current == name or name in _parents
