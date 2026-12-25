class_name MenuNavigation
extends SessionFlow
## Les menus propres à l’interface et la vue qui reste visible derrière eux.

func enter(session: GameSession, name: String) -> void:
	if name == "reset_error" and current == "new_game":
		replace(name)
	else:
		super.enter(session, name)

func allows(session: GameSession, name: String) -> bool:
	match name:
		"settings": return current == "pause"
		"atlas", "achievements", "new_game": return true
	return super.allows(session, name)

static func backdrop(flow: SessionFlow) -> String:
	if flow.current in ["settings", "admin", "switch", "new_game", "reset_error"]:
		return flow.parent()
	return flow.current

static func visiting_city(flow: SessionFlow) -> bool:
	return flow.includes("city") or flow.current == "rebuild" or flow.current in CityActions.CITY_MENUS
