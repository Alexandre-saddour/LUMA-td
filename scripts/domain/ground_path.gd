@tool
class_name GroundPath
extends RefCounted
## Le déplacement, la portée et les explosions partagent la métrique du sol.

const SAMPLES_PER_SEGMENT := 90

var length := 0.0
var geometry_hash: int
var portal := 0
var opens_at := 1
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
	# Deux tracés de même longueur peuvent suivre des courbes différentes.
	geometry_hash = hash([_points, y_scale])

func ground_delta(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(b.x - a.x, (b.y - a.y) / y_scale)

func distance(a: Vector2, b: Vector2) -> float:
	return ground_delta(a, b).length()

## Première sortie du cercle en remontant la voie. Parcourir les sommets
## réels évite de sauter une courte excursion hors du cercle dans un virage.
func toward_portal(start: float, center: Vector2, radius: float) -> float:
	var inside := start
	var current := ground_delta(center, sample(start).origin)
	if current.length_squared() > radius * radius:
		return start
	for i in range(_distances.bsearch(start) - 1, -1, -1):
		var next := ground_delta(center, _points[i])
		if next.length_squared() > radius * radius:
			var t := Geometry2D.segment_intersects_circle(next, current, Vector2.ZERO, radius)
			return lerpf(_distances[i], inside, clampf(t, 0, 1))
		inside = _distances[i]
		current = next
	return 0.0

func sample(s: float) -> Transform2D:
	if _points.size() < 2:
		return Transform2D.IDENTITY
	s = clampf(s, 0.0, length)
	var i := mini(_distances.bsearch(s, false), _points.size() - 1)
	var t := inverse_lerp(_distances[i - 1], _distances[i], s)
	var p := _points[i - 1].lerp(_points[i], t)
	return Transform2D(_points[i - 1].angle_to_point(_points[i]), p)
