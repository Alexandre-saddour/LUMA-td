extends RefCounted
## Lumière dans le repère du bandeau. Les traînées suivent la trajectoire
## analytique de leur source, même quand on saute plusieurs images.
const FX := preload("sparkle.gd")
const Medal := preload("medal.gd")
const Banner := preload("banner.gd")
const CENTER := Vector2(0, 51)
const HONEY := Color("ffae24")
const SUN := Color("fff490")
const MILK := Color("fffce9")
const MINT := Color("56fff0")


static func backdrop(c: CanvasItem, life: float, hue: Color) -> void:
	FX.glow(c, CENTER, Vector2(562, 205), Color("031335", .97 * life))
	FX.glow(c, CENTER, Vector2(402, 152), Color(hue, .86 * life))


static func flare(c: CanvasItem, p: Vector2, width: float, k: float) -> void:
	if k < .001:
		return
	FX.glow(c, p, Vector2(width, 31.) * k, Color(HONEY, .89))
	FX.glow(c, p, Vector2(width, 5.) * k, MILK)
	FX.glow(c, p, Vector2.ONE * 101. * k, SUN)
	FX.star(c, p, 37. * k, MILK)


static func hero(c: HudCanvas, id: String, p: Vector2, r: float, t: float, tilt: float, dock: float) -> void:
	if r < 1.:
		return
	var center := p + Medal.INSET * dock
	FX.glow(c, center, Vector2.ONE * r * 1.66, Color(HONEY, .51))
	Medal.draw(c, id, p, r, t, 1., tilt, true, dock)


## Bande à bords fondus. Le maillage suit la normale du tracé et garde
## un reflet décentré, comme un ruban de soie qui pivote dans la lumière.
static func silk(
	c: CanvasItem, path: PackedVector2Array, width: float, a: Color, b: Color, alpha: float, twist := 0.
) -> void:
	if alpha < .01 or width < .1 or path.size() < 3:
		return
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var n := path.size()
	points.resize(5 * n)
	colors.resize(5 * n)
	indices.resize(24 * (n - 1))
	for i in n:
		var u := float(i) / (n - 1)
		var d := path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]
		var normal := d.normalized().orthogonal()
		var fold := sin(twist + TAU * u)
		var k := pow(maxf(0., sin(PI * u)), .62)
		var side := normal * width * (.38 + .62 * absf(fold)) * k
		var hue := a.lerp(b, u)
		var base := i * 5
		points[base] = path[i] - side
		points[base + 1] = path[i] - side * .32
		points[base + 2] = path[i] + side * (.24 * fold)
		points[base + 3] = path[i] + side * .32
		points[base + 4] = path[i] + side
		colors[base] = Color(hue, 0.)
		colors[base + 1] = Color(hue, .74 * k * alpha)
		colors[base + 2] = Color(hue.lerp(MILK, .74), alpha * k)
		colors[base + 3] = Color(hue, .61 * k * alpha)
		colors[base + 4] = Color(hue, 0.)
		if i == 0:
			continue
		for j in 4:
			var idx := (i - 1) * 24 + j * 6
			var v := base + j
			indices[idx] = v - 5
			indices[idx + 1] = v
			indices[idx + 2] = v + 1
			indices[idx + 3] = v - 5
			indices[idx + 4] = v + 1
			indices[idx + 5] = v - 4
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), indices, points, colors)


static func thread(c: CanvasItem, path: PackedVector2Array, hue: Color, width: float, life: float) -> void:
	var colors := PackedColorArray()
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		colors.append(Color(hue, life * sin(PI * u) ** 2))
	c.draw_polyline_colors(path, colors, width, true)


static func twinkle(c: CanvasItem, p: Vector2, size: float, hue: Color, angle: float) -> void:
	if size > 3.:
		FX.star(c, p, size, hue, angle)
	elif size > .4:
		c.draw_circle(p, size, hue, true, -1., true)

