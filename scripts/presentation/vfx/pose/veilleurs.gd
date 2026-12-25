extends "res://scripts/presentation/vfx/pose/famille.gd"
## Deux lames se brisent en sens inverse. La lanterne s'allume à marée basse.


func _init() -> void:
	super(Color("49faff"), Vector3(0., -1., .28))


func poser(p: Piece, t: float) -> void:
	var u := phase(t, .03 + .057 * p.indice, .35)
	if u >= 1.:
		return
	var cote := sens if p.indice % 2 else -sens
	var reste := (1. - u) ** 2
	var vague := sin(u * PI)
	var choc := sin(PI * phase(u, .67, .33))
	var d := Vector2(cote * (83. * reste - 9. * vague), (14. - p.centre.y) * reste - 43. * vague ** 2 - 11. * choc)
	p.appliquer(
		p.centre,
		d,
		cote * (.72 * reste - .15 * vague),
		Vector2(1. + .07 * choc, 1. - .14 * choc) * (1. - .44 * reste),
		smoothstep(.07, .38, u)
	)


func _lame(c: CanvasItem, u: float, s: float, taille: float) -> void:
	if u <= .01 or u >= .99:
		return
	var k := sin(u * PI) ** .7
	var centre := Vector2(lerpf(-51., 55., u) * s, 0.)
	var echelle := Vector2(s * (.55 + .45 * k), k) * taille
	var bord := PackedVector2Array()
	var creux := PackedVector2Array()
	# Terrasse de la vague, puis spirale d'écume rentrante.
	for i in 16:
		var v := i / 15.
		bord.append(
			(
				centre
				+ echelle * Vector2(-87, 0).bezier_interpolate(Vector2(-34, -8), Vector2(-68, -123), Vector2(24, -123), v)
			)
		)
		creux.append(
			centre + echelle * Vector2(-59, 9).bezier_interpolate(Vector2(51, 17), Vector2(-38, -81), Vector2(24, -81), v)
		)
	for i in range(1, 23):
		var v := i / 22.
		var dir := Vector2.from_angle(lerpf(-PI * .5, PI * 1.04, v))
		var pivot := Vector2(24, -84)
		bord.append(centre + echelle * (pivot + dir * (39. - 29. * v * v)))
		creux.append(centre + echelle * (pivot + dir * (3. + 7. * v * (1. - v))))
	ruban(c, bord, creux, Color("25f6f1"), Color("1350dc"))
	c.draw_polyline(creux, Color("1543b9"), 2.8 * k, true)
	c.draw_polyline(bord, BLANC, 6.8 * k, true)
	for j in 17:
		var pos := bord[10 + j]
		var r := (6. + 3. * sin(4.5 * j + u * 12.)) * k * taille
		c.draw_circle(pos, r, BLANC, true, -1., true)
		c.draw_circle(pos + Vector2(-s, 3.) * k, .65 * r, Color("b1ffff"), true, -1., true)
	for i in 4:
		var filet := PackedVector2Array()
		for j in 7:
			var idx := j + i * 3
			filet.append(bord[idx].lerp(creux[idx], .27 + i * .15))
		c.draw_polyline(filet, Color("bcffff", .76), 2.6 * k, true)


func dessous(c: CanvasItem, t: float) -> void:
	var a := sin(PI * phase(t, 0., .77))
	if a > .02:
		var r := a ** .43
		ellipse(c, Vector2(0, -1), Vector2(92, 19) * r, Color("1441af", .73 * a))
		ellipse(c, Vector2(0, -5), Vector2(89, 15) * r, Color("1fdcef", a))
		# L'écume se retire en filets concentriques.
		c.draw_set_transform(Vector2(0, -5), 0., Vector2(1., .18))
		for i in 6:
			var angle := PI * (i / 3.) + t * 4.
			var rayon := (83. - (i % 2) * 18.) * r
			c.draw_arc(Vector2.ZERO, rayon, angle, angle + .65, 16, Color(BLANC, a), 5. * r, true)
		c.draw_set_transform(Vector2.ZERO)
	_lame(c, phase(t, 0., .49), sens, 1.16)
	var u := phase(t, .34, .55)
	var k := sin(u * PI)
	if k < .01:
		return
	var p := Vector2(0, -76)
	for s: float in [-1., 1.]:
		var dir := Vector2.from_angle(lerpf(-.98, .2, u) if s == 1. else lerpf(3., 4.22, u))
		var bout := p + dir * 148. * k ** .38
		var n := dir.orthogonal() * 32. * k
		var faisceau := PackedVector2Array([p, bout - n, bout + n])
		var teintes := PackedColorArray([Color("ffcc36", .9 * k), Color("fff79e", 0.), Color("fff79e", 0.)])
		c.draw_polygon(faisceau, teintes)
		c.draw_polyline_colors(PackedVector2Array([p, bout]), PackedColorArray([BLANC, Color(BLANC, 0.)]), 5. * k, true)
	halo(c, p, Vector2.ONE * 87., Color("ffda35", k))


func dessus(c: CanvasItem, t: float) -> void:
	_lame(c, phase(t, .08, .37), -sens, .79)
	for i in 16:
		var u := phase(t, .16 + i % 5 * .039, .45)
		var k := sin(u * PI)
		if k < .03:
			continue
		var s := -1. if i % 2 else 1.
		var p := Vector2(s * (25. + (55. + i % 3 * 20.) * u), -8. - (46. + (i * 7 % 5) * 18.) * k)
		var angle := s * atan2(1. - u * 2., .38)
		ellipse(c, p, Vector2(10, 4) * k, Color("149afa"), -angle)
		ellipse(c, p - Vector2(0, 2), Vector2(8, 3) * k, BLANC, -angle)
	for i in 2:
		var u := phase(t, .42 + i * .08, .45)
		var k := sin(PI * u)
		if k < .02:
			continue
		var p := Vector2(sens * (34. + 78. * u - i * 27.), -112. - 51. * u + i * 11. - 11. * k)
		var ailes := PackedVector2Array()
		for j in range(-8, 9):
			var x := j / 8.
			ailes.append(p + Vector2(x * 19., -absf(x) * (17. * sin(14. * u) + 7.) + 12. * x * x) * k)
		c.draw_polyline(ailes, Color("184489"), 5. * k, true)
		c.draw_polyline(ailes, BLANC, 3. * k, true)
