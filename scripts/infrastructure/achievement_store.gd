@abstract
class_name AchievementStore
extends Node
## Autoload facultatif « PlatformAchievements ». La sauvegarde reste la source
## des succès, y compris ceux restaurés ou accordés silencieusement en migration.

var _source: Achievements

func follow(source: Achievements) -> void:
	if source == _source:
		return
	if _source:
		_source.unlocked.disconnect(unlock)
	_source = source
	_source.unlocked.connect(unlock)
	for id in _source.unlocked_ids():
		unlock(id)

## Les identifiants sont ceux du catalogue. Ne jamais révoquer un succès
## du compte quand le joueur commence une nouvelle partie locale.
@abstract func unlock(id: String) -> void
