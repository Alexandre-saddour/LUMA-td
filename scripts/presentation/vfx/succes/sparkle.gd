extends RefCounted
## Tracés de la cérémonie, dans le repère du bandeau. Aucun état de particule
## à conserver entre deux succès ou après un redimensionnement de la fenêtre.
const AA := preload("contour.gd")
const LIGHT := preload("../pose/halo.tres")
const WHITE := Color("fffef3")
const GOLD := Color("ffc236")


static func phase(t: float, start: float, duration: float) -> float:
	return clampf((t - start) / duration, 0., 1.)


static func glow(c: CanvasItem, p: Vector2, radius: Vector2, color: Color) -> void:
	if radius.x > .2 and radius.y > .2:
		c.draw_texture_rect(LIGHT, Rect2(p - radius, 2. * radius), false, color)


static func star(c: CanvasItem, p: Vector2, r: float, hue: Color, angle := 0.) -> void:
	if r < .45:
		return
	glow(c, p, Vector2.ONE * r * 2.35, hue)
	var points := PackedVector2Array()
	for i in 8:
		var ray := Vector2.from_angle(angle + i * PI * .25)
		points.append(p + ray * r * (.23 if i % 2 else (1.25 if i % 4 else .88)))
	AA.solid(c, points, WHITE)


static func line(c: CanvasItem, a: Vector2, b: Vector2, width: float, color: Color) -> void:
	c.draw_line(a, b, color, width, true)
	c.draw_circle(a, width * .5, color, true, -1, true)
	c.draw_circle(b, width * .5, color, true, -1, true)


static func gem(c: CanvasItem, p: Vector2, v: Vector2, color: Color, scale := Vector2.ONE) -> void:
	if v.length_squared() < .3:
		return
	var n := v.orthogonal() * .54
	var mid := color.lerp(WHITE, .3)
	AA.gradient(
		c,
		PackedVector2Array([p - v, p + n, p + v, p - n]),
		PackedColorArray([mid, color, mid, color.lerp(WHITE, .68)]),
		scale
	)


# Les quatre points de contrôle déterminent aussi l'orientation de la traîne.
static func comet(c: CanvasItem, u: float, path: PackedVector2Array, r: float, color: Color) -> void:
	if u <= 0. or u >= 1.:
		return
	var pts := PackedVector2Array()
	var tones := PackedColorArray()
	var strength := sin(PI * u) ** .52
	for i in 18:
		var v := i / 17.
		var t := lerpf(maxf(0., u - .4), u, v)
		pts.append(path[0].bezier_interpolate(path[1], path[2], path[3], t))
		tones.append(Color(color, v * v * strength))
	c.draw_polyline_colors(pts, tones, r * 1.12 * strength, true)
	for i in tones.size():
		tones[i] = Color(WHITE, tones[i].a)
	c.draw_polyline_colors(pts, tones, r * .26 * strength, true)
	star(c, pts[-1], r * strength, color, u * .72)


static func burst(c: CanvasItem, p: Vector2, u: float, r: float, color: Color, count: int, tilt := 0.) -> void:
	if u <= 0. or u >= 1.:
		return
	var reach := 1. - (1. - u) ** 3
	var alpha := 1. - smoothstep(.37, 1., u)
	for i in count:
		var dir := Vector2.from_angle(i * TAU / count + tilt)
		var d := r * (.64 + .36 * absf(sin(i * 11.7 + tilt)))
		var end := p + dir * d * reach + Vector2.DOWN * u * u * r * .48
		var tail := end - dir * d * .36 * sin(PI * u)
		c.draw_polyline_colors(
			PackedVector2Array([tail, end]), PackedColorArray([Color(color, 0.), Color(color, alpha)]), 4., true
		)
		c.draw_circle(end, (1.6 + i % 3) * alpha, WHITE, true, -1., true)
		if i % 4 == 0:
			star(c, end, 6. * sin(PI * u), color, u)
