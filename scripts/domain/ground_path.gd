class_name GroundPath
extends RefCounted
## Le déplacement, la portée et les explosions partagent la métrique du sol.

const SAMPLES_PER_SEGMENT := 90

var length := 0.0
var y_scale: float
var _points := PackedVector2Array()
var _distances := PackedFloat64Array()

func _init(curve: Curve2D, projection: float, transform := Transform2D.IDENTITY) -> void:
	y_scale = projection
	if not curve or curve.point_count < 2 or y_scale <= 0:
		return
	var last := transform * curve.get_point_position(0)
	_points.append(last)
	_distances.append(0.0)
	for segment in range(curve.point_count - 1):
		for i in range(1, SAMPLES_PER_SEGMENT + 1):
			var point := transform * curve.sample(segment, float(i) / SAMPLES_PER_SEGMENT)
			var delta := ground_delta(last, point)
			if delta.length_squared() <= 0.00000001:
				continue
			length += delta.length()
			_points.append(point)
			_distances.append(length)
			last = point

func ground_delta(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(b.x - a.x, (b.y - a.y) / y_scale)

func distance(a: Vector2, b: Vector2) -> float:
	return ground_delta(a, b).length()

func sample(s: float) -> Transform2D:
	if _points.size() < 2:
		return Transform2D.IDENTITY
	s = clampf(s, 0.0, length)
	var i := mini(_distances.bsearch(s, false), _points.size() - 1)
	var t := inverse_lerp(_distances[i - 1], _distances[i], s)
	var p := _points[i - 1].lerp(_points[i], t)
	return Transform2D(_points[i - 1].angle_to_point(_points[i]), p)
