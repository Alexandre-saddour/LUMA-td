extends RefCounted
## L'overlay ne retire pas forcément le focus à la fenêtre du jeu.
## Le client Steam relaie aussi les ouvertures déclenchées sans raccourci.

var _steam: Object
var _tree: SceneTree
var _active := false

func _init(api: Object, tree: SceneTree) -> void:
	_steam = api
	_tree = tree
	_steam.connect("overlay_toggled", _toggled)
	_tree.scene_changed.connect(_scene_changed)
	_tree.root.size_changed.connect(_position_notifications)
	_steam.setOverlayNotificationPosition(_steam.POSITION_BOTTOM_LEFT)
	_position_notifications()

func _position_notifications() -> void:
	# Steam attend des pixels de fenêtre. Le canevas du jeu s'étend sur l'axe
	# le plus large. Garder la notification au-dessus du portrait et des tours.
	var ratio := Vector2(_tree.root.size) / HudLayout.REFERENCE_SIZE
	var top := minf(HudLayout.PILOT_PORTRAIT.position.y, HudLayout.TOWER_ROW.position.y)
	var inset := HudLayout.REFERENCE_SIZE.y - top + 16.0
	_steam.setOverlayNotificationInset(0, roundi(inset * minf(ratio.x, ratio.y)))

func _toggled(active: bool, _user_initiated: bool, app_id: int) -> void:
	if active == _active or (app_id != 0 and app_id != _steam.getAppID()):
		return
	_active = active
	_notify_scene()

func _scene_changed() -> void:
	if _active:
		_notify_scene()

func _notify_scene() -> void:
	var scene := _tree.current_scene
	if scene and scene.has_method("set_platform_overlay"):
		scene.set_platform_overlay(_active)

func detach() -> void:
	_steam.disconnect("overlay_toggled", _toggled)
	_tree.scene_changed.disconnect(_scene_changed)
	_tree.root.size_changed.disconnect(_position_notifications)
	if _active:
		_active = false
		_notify_scene()
