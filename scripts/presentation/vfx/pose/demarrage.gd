extends RefCounted
## Chaque départ reste concentré autour de l'optique, de l'antenne ou du fût.
const HALO := preload("res://scripts/presentation/vfx/pose/halo.tres")
const OR := Color("ffcd23")
const CIEL := Color("53ecff")
const ROSE := Color("ff4b93")
const BRANCHES := [
	Vector2(0, -1.34),
	Vector2(.19, -.25),
	Vector2(1, 0),
	Vector2(.19, .25),
	Vector2(0, 1.34),
	Vector2(-.19, .25),
	Vector2(-1, 0),
	Vector2(-.19, -.25)
]


static func dessiner(c: CanvasItem, id: String, teinte: Color, source: Vector2, u: float, tir: bool) -> void:
	var a := sin(PI * u)
	var sens := -1. if source.x < 0. else 1.
	if tir:
		# Dégager l'axe du tir. Deux témoins s'allument au ras de la base.
		for s: float in [-1., 1.]:
			lueur(c, Vector2(45. * s, -15. - 12. * u), a * 9., teinte)
		return
	var elan := 1. - (1. - u) ** 2
	var intensite := sin(PI * clampf(u * 1.72, 0., 1.))
	lueur(c, source, 15. * intensite, teinte)
	match id:
		"luciole":
			for i in 3:
				var age := clampf((u - .085 * i) * 1.21, 0., 1.)
				var fin := Vector2(sens * (52. - 44 * i), -127. - 29 * (i % 2))
				var p := source.bezier_interpolate(
					source + Vector2(sens * 41., -36.), fin + Vector2(-32. * sens, 38.), fin, age
				)
				var k := sin(PI * age) ** .55
				lueur(c, p, 8. * k, Color("d4ff45"))
				for s: float in [-1., 1.]:
					var aile := p + Vector2(s * (3. + 3. * sin(age * 31.)), -4.) * k
					c.draw_circle(aile, 2.4 * k, Color(1., 1., .98, k), true, -1, true)
		"givre":
			for i in 5:
				var d := Vector2.from_angle(lerpf(-2.87, -.27, i / 4.))
				var p := source + d * (20. + elan * 53.)
				var pointe := d * (14. - (i % 2) * 5.) * a
				var n := pointe.orthogonal() * .44
				if a < .03:
					continue
				c.draw_colored_polygon(PackedVector2Array([p + pointe, p + n, p - pointe, p - n]), Color("39daff"))
				c.draw_colored_polygon(PackedVector2Array([p + pointe, p + n, p - pointe]), Color.WHITE)
		"comete":
			_comete(c, source, sens, elan, a)
		"canon":
			for s: float in [-1., 1.]:
				for i in 4:
					var v := clampf((u - .09 * i) * 1.38, 0., 1.)
					var p := Vector2(s * (41. + 49. * v), -11. - v * (24. + 8 * i))
					var k := sin(PI * v)
					c.draw_circle(p, 12. * k, Color("b8e4ff", .62 * k), true, -1, true)
					c.draw_circle(p - Vector2(1, 3), 9. * k, Color(1, 1, 1, .91 * k), true, -1, true)
		"sniper":
			for i in 4:
				var angle := i * PI * .5 + elan * PI * .5
				c.draw_arc(source, 9. + 33. * (1. - elan), angle, angle + .87, 10, Color(CIEL, a), 3.7, true)
			var n := Vector2(51. * a * a, 0.)
			c.draw_polyline_colors(
				PackedVector2Array([source - n, source, source + n]),
				PackedColorArray([Color(CIEL, 0.), Color(1, 1, 1, a), Color(CIEL, 0.)]),
				3.,
				true
			)
		"railgun":
			for s: float in [-1., 1.]:
				var pts := PackedVector2Array()
				for i in 10:
					var v := i / 9.
					var p := Vector2(-41. * sens, -54.).lerp(source, v)
					p.y += s * (10. + a * 9. + sin(i * 4.8 + u * 30.) * 5.) * sin(v * PI)
					pts.append(p)
				c.draw_polyline(pts, Color("1586ff", a), 6., true)
				c.draw_polyline(pts, Color("bffffc", a), 2.5, true)
		"artillerie":
			for i in 3:
				var v := clampf((u - i * .08) * 1.19, 0., 1.)
				var p := Vector2(0, -77) + Vector2((i - 1) * 60. * v, -(i % 2 * 28. + 62.) * sin(v * 2.15))
				lueur(c, p, 13. * sin(PI * v), OR)
		"iem":
			for i in 2:
				var v := u + i * .24
				c.draw_set_transform(source + Vector2(0, 24. - 52. * u + 16. * i), 0., Vector2(1., .34))
				c.draw_arc(Vector2.ZERO, 39., v * TAU, v * TAU + PI * 1.6, 40, Color("bf74ff", a), 10., true)
				c.draw_arc(Vector2.ZERO, 39., v * TAU, v * TAU + PI * 1.4, 40, Color(Color.WHITE, a), 4., true)
			c.draw_set_transform(Vector2.ZERO)
		"inhibitrice":
			for s: float in [-1., 1.]:
				var pts := PackedVector2Array()
				for i in 16:
					var v := u - i * .019
					pts.append(source + Vector2(s * sin(v * TAU * 1.28) * 44., 21. - 88. * v))
				c.draw_polyline(pts, Color(ROSE, a), 6., true)
				c.draw_polyline(pts, Color(Color.WHITE, a), 2., true)
				lueur(c, pts[0], 13. * a, ROSE)


static func _comete(c: CanvasItem, source: Vector2, sens: float, elan: float, a: float) -> void:
	if a < .025:
		return
	var arrivee := Vector2(-68. * sens, -129.)
	var debut := source + Vector2(50. * sens, -40.)
	var fin := Vector2(16. * sens, -161.)
	var trace := PackedVector2Array()
	var couleurs := PackedColorArray()
	# Une bande de triangles garde la traînée continue même lorsque le
	# canon pointe vers le haut et que l'intérieur du virage se replie.
	var ruban := PackedVector2Array()
	var tons := PackedColorArray()
	var indices := PackedInt32Array()
	var precedent := source
	for i in 18:
		var v := i / 17.
		var t := lerpf(maxf(0., elan - .42), elan, v)
		var point := source.bezier_interpolate(debut, fin, arrivee, t)
		trace.append(point)
		couleurs.append(Color("fffbab", a * v))
		var cote := (point - precedent).normalized().orthogonal() * (v * a * 7.)
		ruban.append(point + cote)
		ruban.append(point - cote)
		var couleur := Color("ff8e1c", a * smoothstep(0., .34, v))
		tons.append(couleur)
		tons.append(couleur)
		if i > 0:
			var j := i * 2
			indices.append_array(PackedInt32Array([j - 2, j - 1, j, j, j - 1, j + 1]))
		precedent = point
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), indices, ruban, tons)
	c.draw_polyline_colors(trace, couleurs, 3.4, true)
	lueur(c, trace[-1], a * 15., OR)


static func lueur(c: CanvasItem, p: Vector2, r: float, couleur: Color) -> void:
	if r < .4:
		return
	var taille := Vector2.ONE * r * 2.1
	c.draw_texture_rect(HALO, Rect2(p - taille, taille * 2.), false, couleur)
	var pts := PackedVector2Array()
	for d: Vector2 in BRANCHES:
		pts.append(p + d * r)
	c.draw_colored_polygon(pts, Color.WHITE)
	c.draw_circle(p, .32 * r, Color.WHITE, true, -1, true)
