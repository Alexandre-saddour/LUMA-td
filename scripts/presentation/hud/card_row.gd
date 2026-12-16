@tool
@abstract
class_name CardRow
extends HudCanvas
## Défilement borné, en largeurs de fiche, commun au bandeau de jeu et à l’usine.

var offset := 0.0
var last_offset := 0
var _stride := 0.0
var _target := 0.0
var _pan_delay := 0.0

func _ready() -> void:
	set_process(false)

func configure(frame_rect: Rect2, capacity: int, count: int, reset: bool) -> void:
	var frame := get_parent() as Control
	frame.position = frame_rect.position
	frame.size = frame_rect.size
	# Le cadre découpe la rangée. Le dessin garde les coordonnées des zones de clic du HUD.
	position = -frame.position
	size = frame_rect.end
	_stride = frame.size.x / capacity
	last_offset = maxi(0, count - capacity)
	if reset:
		_target = 0.0
	stop_scroll()

func _move(value: float) -> void:
	offset = clampf(value, 0.0, last_offset)
	_arrange()
	queue_redraw()

@abstract func _arrange() -> void

func stop_scroll() -> void:
	set_process(false)
	_pan_delay = 0.0
	if _stride > 0.0:
		_move(roundf(_target))
		_target = offset

func _scroll_to(value: float) -> void:
	_target = clampf(value, 0.0, last_offset)
	_pan_delay = 0.0
	set_process(_target != offset)

func scroll(step: int) -> void:
	_scroll_to(roundf(_target) + step)

func begin_drag(_point: Vector2) -> float:
	set_process(false)
	_pan_delay = 0.0
	_target = offset
	return _target

func drag(origin: float, distance: float, _scrollbar: bool) -> void:
	_move(origin - distance / _stride)

func end_drag() -> void:
	# Un balayage court suffit. Une petite imprécision du doigt garde la carte en place.
	var distance := offset - _target
	var nearest := roundf(offset)
	if absf(distance) >= 0.25 and nearest == roundf(_target):
		nearest += signf(distance)
	_scroll_to(nearest)

func pan(amount: float) -> void:
	_move(offset + amount)
	_target = offset
	_pan_delay = 0.12
	set_process(_target != roundf(_target))

func _process(delta: float) -> void:
	if _pan_delay > 0.0:
		_pan_delay -= delta
		if _pan_delay <= 0.0:
			end_drag()
		return
	var next := lerpf(offset, _target, 1.0 - exp(-24.0 * minf(delta, 0.04)))
	if absf(next - _target) * _stride < 0.5:
		stop_scroll()
	else:
		_move(next)
