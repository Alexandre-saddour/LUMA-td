extends RefCounted
## Les polygones remplis du HUD ont besoin de leur propre anticrénelage.
## Une frange transparente suit le contour, sans retracer les arêtes internes.
const HALF_FRINGE := .62


static func solid(c: CanvasItem, points: PackedVector2Array, tint: Color, scale := Vector2.ONE) -> void:
	var colors := PackedColorArray()
	colors.resize(points.size())
	colors.fill(tint)
	gradient(c, points, colors, scale)


static func gradient(c: CanvasItem, points: PackedVector2Array, colors: PackedColorArray, scale := Vector2.ONE) -> void:
	var indices := Geometry2D.triangulate_polygon(points)
	if indices.is_empty():
		return
	# draw_set_transform est local aux commandes de dessin. Inclure son échelle,
	# notamment quand la médaille pivote sur la tranche.
	var pixels: Vector2 = (c.get_screen_transform().get_scale() * scale).abs().max(Vector2.ONE * .001)
	var sign_out: float = -1. if Geometry2D.is_polygon_clockwise(points) else 1.
	var n := points.size()
	var base := indices.size()
	indices.resize(base + 6 * n)
	var vertices := PackedVector2Array()
	vertices.resize(2 * n)
	var shades := colors.duplicate()
	shades.resize(2 * n)
	var prev: Vector2 = (points[0] - points[-1]) * pixels
	for i in n:
		var j := (i + 1) % n
		var edge: Vector2 = (points[j] - points[i]) * pixels
		var a := prev.normalized()
		var b := edge.normalized()
		var bisector: Vector2 = (a + b).orthogonal() * sign_out / maxf(.001, 1. + a.dot(b))
		# Limiter le retrait aux pointes des étoiles et aux plus petits éclats.
		var limit := minf(2., .4 * minf(prev.length(), edge.length()))
		var offset: Vector2 = (bisector * HALF_FRINGE).limit_length(limit) / pixels
		vertices[i] = points[i] - offset
		vertices[i + n] = points[i] + offset
		shades[i + n] = Color(colors[i], 0.)
		var at := base + 6 * i
		indices[at] = i
		indices[at + 1] = j
		indices[at + 2] = i + n
		indices[at + 3] = j
		indices[at + 4] = j + n
		indices[at + 5] = i + n
		prev = edge
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), indices, vertices, shades)
