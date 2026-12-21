extends RefCounted
## Tracé au sol figé au départ du tir. Le rendu et les impacts partagent
## ces points, même si une cible change de position en recevant le coup.

var points := PackedVector2Array()
var limit := 0.0

func bounce(origin: Vector2, target: Vector2, bounds: Rect2) -> void:
	var direction := origin.direction_to(target)
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	points.append(origin)
	var p := origin
	for i in 2:
		var corner := Vector2(bounds.end.x if direction.x > 0 else bounds.position.x,
				bounds.end.y if direction.y > 0 else bounds.position.y)
		var x := (corner.x - p.x) / direction.x if direction.x else INF
		var y := (corner.y - p.y) / direction.y if direction.y else INF
		p += direction * minf(x, y)
		# Dans un coin, les deux composantes s'inversent au même instant.
		var corner_hit := absf(x - y) < .001
		if x < y or corner_hit:
			p.x = corner.x
			direction.x *= -1
		if y < x or corner_hit:
			p.y = corner.y
			direction.y *= -1
		points.append(p)

func guide(origin: Vector2, first: MobState, radius: float) -> void:
	points.append(origin)
	points.append(first.position)
	var route := first.route
	limit = route.toward_portal(first.distance, origin, radius)
	var steps := ceili((first.distance - limit) / 10.0)
	for i in range(1, steps + 1):
		var s := lerpf(first.distance, limit, float(i) / steps)
		points.append(route.sample(s).origin)

func crosses(path: GroundPath, point: Vector2, segment: int, width: float) -> bool:
	var axis := path.ground_delta(points[segment], points[segment + 1])
	var delta := path.ground_delta(points[segment], point)
	var d := delta.dot(axis)
	return d > 0 and d <= axis.length_squared() and absf(delta.cross(axis)) <= width * axis.length()

func guided_hit(first: MobState, mob: MobState, width: float) -> bool:
	# Un autre bras d'une épingle peut revenir dans le rayon après la sortie.
	if mob.shares_lane(first) and mob.phase != "jump":
		return mob.distance >= limit and mob.distance <= first.distance
	# Sur les portions communes à plusieurs portails ou en plein saut, seule
	# compte la proximité physique du tracé effectivement parcouru.
	for i in range(1, points.size() - 1):
		var a := first.route.ground_delta(mob.position, points[i])
		var b := first.route.ground_delta(mob.position, points[i + 1])
		if Geometry2D.get_closest_point_to_segment(Vector2.ZERO, a, b).length_squared() <= width * width:
			return true
	return false
