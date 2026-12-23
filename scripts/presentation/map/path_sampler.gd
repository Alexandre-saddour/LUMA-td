@tool
class_name PathSampler
extends RefCounted
## Convertit les Bézier de la scène en points du plateau. La densité et l’ordre
## des opérations déterminent aussi la signature des anciennes sauvegardes.

const SAMPLES_PER_SEGMENT := 90

static func from_curve(curve: Curve2D, projection: float, transform := Transform2D.IDENTITY) -> GroundPath:
	var points := PackedVector2Array()
	if curve and curve.point_count >= 2 and projection > 0:
		points.append(transform * curve.get_point_position(0))
		for segment in range(curve.point_count - 1):
			for i in range(1, SAMPLES_PER_SEGMENT + 1):
				points.append(transform * curve.sample(segment, float(i) / SAMPLES_PER_SEGMENT))
	return GroundPath.new(points, projection)
