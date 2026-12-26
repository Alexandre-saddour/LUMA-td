class_name AchievementToast
extends HudCanvas
## Bannière animée affichée au déblocage d’un succès, au-dessus de tous les écrans.
## Indépendante de la pause et de la vitesse de simulation ; n’intercepte jamais les clics.

signal replay_started
signal awarded(tier: String)

const Ceremony := preload("../vfx/succes/ceremony.gd")
const DISPLAY_DURATION := 4.2
const QUEUED_DURATION := 3.1
const EXIT_TIME := .42
const CENTER_Y := 160.

var _replaying := false
var _session: GameSession
var _source: Achievements
var _queue: Array[String] = []
var _current := ""
var _elapsed := 0.0
var _duration := DISPLAY_DURATION

var active: bool:
	get:
		return not _current.is_empty()

var current_id: String:
	get:
		return _current

var queued_count: int:
	get:
		return _queue.size()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	visible = false


func bind(session: GameSession) -> void:
	if _source and _source != session.achievements and _source.unlocked.is_connected(_on_unlocked):
		_source.unlocked.disconnect(_on_unlocked)
		clear()
	_session = session
	_source = session.achievements
	if _source and not _source.unlocked.is_connected(_on_unlocked):
		_source.unlocked.connect(_on_unlocked)


func replay(id: String) -> void:
	# La consultation ne doit jamais prendre la place d'un vrai déblocage.
	if not _source or _session.modal != "achievements" or not _source.is_unlocked(id) or (active and not _replaying):
		return
	_replaying = true
	_queue.append(id)
	_next()
	replay_started.emit()


func clear() -> void:
	_replaying = false
	_queue.clear()
	_current = ""
	_elapsed = 0.0
	visible = false
	queue_redraw()


func _on_unlocked(id: String) -> void:
	if _replaying:
		clear()
	if id == _current or id in _queue or not Achievements.CATALOG.has(id):
		return
	_queue.append(id)
	if _current.is_empty():
		_next()
	else:
		# Accélérer légèrement le défilement lorsque plusieurs succès s’enchaînent.
		_duration = minf(_duration, maxf(_length(true), _elapsed + EXIT_TIME + 0.35))


func _length(queued: bool) -> float:
	var info := _source.entry(_current)
	var base := QUEUED_DURATION if queued else DISPLAY_DURATION
	# Réserver le temps du couronnement et de l'ouverture du cadenas.
	return base + (.6 if info.tier == "or" else 0.) + (.2 if info.hidden else 0.)


func _next() -> void:
	if _queue.is_empty():
		clear()
		return
	_current = _queue.pop_front()
	_elapsed = 0.0
	_duration = _length(not _queue.is_empty())
	self_modulate.a = 1.
	visible = true
	queue_redraw()


func advance(dt: float) -> void:
	if _current.is_empty():
		if not _queue.is_empty():
			_next()
		return
	if _replaying and _session.modal != "achievements":
		clear()
		return
	var previous := _elapsed
	_elapsed += minf(dt, 0.05)
	if not _replaying:
		var info := _source.entry(_current)
		var arrival := Ceremony.start_time(info)
		if previous < arrival and _elapsed >= arrival:
			awarded.emit(info.tier)
	if _elapsed >= _duration:
		_next()
		return
	self_modulate.a = 1. - smoothstep(_duration - EXIT_TIME, _duration, _elapsed)
	queue_redraw()


func _exit_tree() -> void:
	if _source and _source.unlocked.is_connected(_on_unlocked):
		_source.unlocked.disconnect(_on_unlocked)


## L'avis courant suit le repli de la médaille, sans changer sa durée.
func notice_y() -> float:
	if not active:
		return 100.
	var info := _source.entry(_current)
	var extra := 119. if info.tier == "or" else 68. if info.tier == "argent" or info.hidden else 0.
	var age := _elapsed - Ceremony.start_time(info)
	return 224. + extra * (1. - smoothstep(-.12, .29, age))


func _draw() -> void:
	if not active or not _session:
		return
	var backdrop := MenuNavigation.backdrop(_session.flow)
	var side := backdrop in HudLayout.SIDE_MENUS
	var x := 640. if side else 960.
	var y := CENTER_Y - screen_margin().y - 32. * smoothstep(_duration - EXIT_TIME, _duration, _elapsed)
	if backdrop == "achievements":
		var summary := AchievementsPanel.SUMMARY_BOX.get_center()
		var age := _elapsed - Ceremony.start_time(_source.entry(_current))
		x = summary.x
		y = lerpf(CENTER_Y, summary.y, smoothstep(-.05, .26, age))
	move_draw(Vector2(x, y))
	var count := "%d / %d" % [_source.unlocked_count(), _source.total_count()]
	Ceremony.draw(self, _current, _elapsed, 1. - _elapsed / _duration, count, _replaying)
	move_draw(Vector2.ZERO)
