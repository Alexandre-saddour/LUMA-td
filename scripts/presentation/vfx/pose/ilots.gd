extends "res://scripts/presentation/vfx/pose/famille.gd"
## Le socle et le visage flottent ensemble. Les paupières se soulèvent
## quand l'archipel se stabilise, puis les satellites retournent sous terre.
const LAGON := Color("39ffeb")
const NUIT := Color("212493")


func _init() -> void:
	super(LAGON, Vector3(0., -1., -.39))


func poser(p: Piece, t: float) -> void:
	var visage := p.couche == "detail"
	var roche := visage or p.couche == "socle"
	var u := phase(t, .036, .51)
	var hauteur := 49. * (1. - u) ** 4 - 39. * sin(PI * u) ** 2
	var angle := sens * .21 * sin(TAU * u) * sin(PI * u)
	var taille := 1. - .7 * (1. - u) ** 3
	var alpha := smoothstep(.055, .25, u)
	var d := Vector2(0, hauteur)
	if not roche:
		var v := phase(t, .073 + p.indice * .061, .334)
		var vol := 1. - COURBE.sample(v)
		d += Vector2(sens * (46. if p.indice % 2 else -46.), -56.) * vol
		angle += .51 * sens * vol
		taille *= 1. - .66 * vol
		alpha *= smoothstep(.12, .48, v)
	var pivot := Vector2(0, -29)
	if visage:
		# Même transformation que le rocher, avec les yeux comme pivot local.
		d += (p.centre - pivot).rotated(angle) * taille - (p.centre - pivot)
		pivot = p.centre
		var reveil := smoothstep(.24, .32, t) - .87 * smoothstep(.376, .415, t) + .87 * smoothstep(.416, .50, t)
		p.appliquer(pivot, d, angle, Vector2(1., .12 + .88 * reveil) * taille, alpha)
	else:
		p.appliquer(pivot, d, angle, Vector2.ONE * taille, alpha)


func _rocher(c: CanvasItem, p: Vector2, k: float, angle: float, herbe: bool) -> void:
	if k < .04:
		return
	c.draw_set_transform(p, angle, Vector2.ONE * k)
	var a := Vector2(-24, -4)
	var b := Vector2(24, -4)
	var d := Vector2(2, 25)
	var m := Vector2(-8, 10)
	triangle(c, a, d, m, NUIT)
	triangle(c, b, m, d, Color("193bca"))
	triangle(c, a, b, m, Color("047eea"))
	triangle(c, a, b, Vector2(-7, -17), Color("2ae0ff"))
	triangle(c, b, Vector2(11, -12), Vector2(-7, -17), Color("aaffff"))
	c.draw_set_transform(Vector2.ZERO)
	if herbe:
		ellipse(c, p - Vector2(0, 6) * k, Vector2(25, 8) * k, Color("1abe88"), angle)
		ellipse(c, p - Vector2(0, 9) * k, Vector2(23, 6) * k, Color("abf535"), angle)
		for s: float in [-1., 1.]:
			ellipse(c, p + Vector2(s * 5, -17) * k, Vector2(5, 11) * k, Color("059773"), s * .72)


func dessous(c: CanvasItem, t: float) -> void:
	var u := phase(t, 0., .86)
	var k := sin(PI * u)
	if k < .01:
		return
	var r := k ** .4
	halo(c, Vector2(0, -15), Vector2(122, 76) * r, Color(LAGON, k))
	ellipse(c, Vector2.ZERO, Vector2(91, 21) * r, Color(NUIT, k))
	ellipse(c, Vector2.ZERO, Vector2(81, 18) * r, Color(LAGON, k))
	ellipse(c, Vector2.ZERO, Vector2(68, 13) * r, Color("1245a6", k))
	c.draw_set_transform(Vector2.ZERO, 0., Vector2(1., .2))
	for j in 4:
		var angle := u * 5. + j * PI * .5
		c.draw_arc(Vector2.ZERO, 78. * r, angle, angle + .84, 20, Color(BLANC, k), 4., true)
	c.draw_set_transform(Vector2.ZERO)
	for i in 12:
		var x := sin(i * 2.39) * 68. * r
		var p := Vector2(x, sqrt(1. - (x / 70.) ** 2) * 11. * k)
		var b := p + Vector2(0, -k * (92. + 61. * sin(i * 7. + t * 11.)))
		var largeur := (6. + 3. * sin(i * 4. + u * 12.)) * k
		# Colonnes ascendantes, pointe transparente vers le ciel.
		c.draw_polyline_colors(
			PackedVector2Array([p, b]), PackedColorArray([Color(LAGON, k), Color(LAGON, 0.)]), largeur, true
		)
		if i % 2:
			EFFETS.lueur(c, b, 5. * k, LAGON)
	for i in 5:
		var v := phase(t, .019 * i, .71)
		var p := Vector2(sin(3. + i * 2.37 + v * 1.7) * 96., -sin(PI * v) * (102. + i * 16.))
		_rocher(c, p, sin(PI * v) * .51, t * 6. + i, false)


func dessus(c: CanvasItem, t: float) -> void:
	for s: float in [-1., 1.]:
		var u := phase(t, .036 + .034 * s, .79)
		var k := sin(PI * u)
		if k < .015:
			continue
		var p := Vector2(s * (36. + 49. * k), -k * (64. + 25. * s + 14. * cos(t * 14.)))
		for i in 3:
			var a := p + Vector2(s * (i - 1) * 6., -7.) * k
			var b := a + Vector2(0, k * (54. + 12. * sin(t * 22. + i) + 15. * s))
			c.draw_polyline_colors(
				PackedVector2Array([a, b]), PackedColorArray([LAGON, Color("39e4ff", .05)]), 6. * k, true
			)
			c.draw_circle(a.lerp(b, fposmod(t * 4. + i * .72, 1.)), 2.3 * k, BLANC, true, -1., true)
		_rocher(c, p, k * .86, s * sin(u * TAU) * .15, true)
		var v := phase(t, .41, .42)
		EFFETS.lueur(c, Vector2(34. * s, -27. - 24. * v), 7. * sin(v * PI), OR)
