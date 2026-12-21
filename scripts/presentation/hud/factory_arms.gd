extends RefCounted
## Articulations du décor de l'usine, exprimées dans son viewBox SVG.

const ART := preload("res://assets/recherche/hud/usine_bras.svg")
const CELL := Vector2(256, 144)
const PIVOT := Vector2(88, 72)
const ATLAS_SCALE := 2.0
const SHOULDER := Vector2(167, 348)
enum { LOWER_LEFT, LOWER_RIGHT, UPPER_LEFT, UPPER_RIGHT, ELBOW, WRIST, CLAW, JAW, TOOL, BASE }

static func draw(canvas: CanvasItem, backdrop: Rect2, reach: float) -> void:
	var scale := backdrop.size.x / 1280.0
	var scene := Transform2D(0.0, Vector2.ONE * scale, 0.0,
		backdrop.position + Vector2(205, 0) * scale)
	_arm(canvas, scene, false, reach)
	# Le bras droit utilise les coordonnées locales du gauche, comme le SVG.
	var mirror := Transform2D(0.0, Vector2(-1, 1), 0.0, Vector2(870, 0))
	_arm(canvas, scene * mirror, true, reach)
	canvas.draw_set_transform(Vector2.ZERO)

static func _part(canvas: CanvasItem, pose: Transform2D, index: int) -> void:
	var cell := Vector2(index % 4, floori(index / 4.0)) * CELL * ATLAS_SCALE
	canvas.draw_set_transform_matrix(pose)
	canvas.draw_texture_rect_region(ART, Rect2(-PIVOT, CELL), Rect2(cell, CELL * ATLAS_SCALE))

static func _arm(canvas: CanvasItem, scene: Transform2D, right: bool, reach: float) -> void:
	var rest_elbow := Vector2(97, 218 if right else 240)
	var rest_wrist := Vector2(209, 185 if right else 200)
	var lower := rest_elbow - SHOULDER
	var upper := rest_wrist - rest_elbow
	var shoulder_turn := deg_to_rad(23.0 * reach)
	var elbow_turn := deg_to_rad(23.0 * reach)
	var elbow := SHOULDER + lower.rotated(shoulder_turn)
	var wrist := elbow + upper.rotated(elbow_turn)
	_cable(canvas, scene, rest_elbow, rest_wrist, elbow, wrist)
	_part(canvas, scene * Transform2D(lower.angle() + shoulder_turn, SHOULDER), LOWER_RIGHT if right else LOWER_LEFT)
	_part(canvas, scene * Transform2D(upper.angle() + elbow_turn, elbow), UPPER_RIGHT if right else UPPER_LEFT)
	_part(canvas, scene * Transform2D(0.0, elbow), ELBOW)
	var wrist_angle := deg_to_rad((25.0 if right else 22.0) + 16.0 * reach)
	var tool := scene * Transform2D(wrist_angle, wrist)
	if right:
		_part(canvas, tool, TOOL)
	else:
		var closure := deg_to_rad(13.0 * reach)
		_part(canvas, tool * Transform2D(closure, Vector2(19, 0)), JAW)
		_part(canvas, tool * Transform2D(-closure, Vector2(1, -1), 0.0, Vector2(19, 0)), JAW)
		_part(canvas, tool, CLAW)
	_part(canvas, scene * Transform2D(0.0, wrist), WRIST)
	_part(canvas, scene * Transform2D(0.0, SHOULDER), BASE)

static func _cable(canvas: CanvasItem, scene: Transform2D, rest_elbow: Vector2, rest_wrist: Vector2,
		elbow: Vector2, wrist: Vector2) -> void:
	var start := Vector2(192, 360)
	var shift := elbow - rest_elbow
	var bend := Vector2(52, 217) + shift * 0.65
	var middle := Vector2(169, rest_elbow.y - 21) + shift
	var end := Vector2(245, rest_wrist.y) + wrist - rest_wrist
	var next_bend := 2.0 * middle - bend
	var points := PackedVector2Array()
	for i in 17:
		var t := i / 16.0
		points.append(start.lerp(bend, t).lerp(bend.lerp(middle, t), t))
	for i in range(1, 17):
		var t := i / 16.0
		points.append(middle.lerp(next_bend, t).lerp(next_bend.lerp(end, t), t))
	canvas.draw_set_transform_matrix(scene)
	canvas.draw_polyline(points, Color("0b3265"), 9.0, true)
	canvas.draw_polyline(points, Color("19a0d5"), 3.0, true)
