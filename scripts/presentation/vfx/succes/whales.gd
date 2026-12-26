extends "gold_light.gd"
## Baleines célestes. Les queues et les nageoires sont articulées autour
## de leurs attaches. Le souffle des deux baleines lance le portrait.
const ATLAS := preload("res://assets/succes/baleines.svg")


static func _whale(c: HudCanvas, side: float, t: float) -> void:
	var age := t - (.07 if side > 0. else 0.)
	var u := clampf((age - .035) / 1.32, 0., 1.)
	var enter := smoothstep(.0, .39, u)
	var dive := smoothstep(.68, 1., u)
	var k := enter * (1. - dive)
	if k < .001:
		return
	var jump := sin(PI * u)
	# Garder un couloir de 300 px au centre, même pour les portraits qui déploient des ailes.
	var pos := Vector2(side * (409. - 127. * enter - 55. * u), 123. - 106. * jump + 26. * dive)
	var heading := -.95 * cos(PI * u) + .13 * sin(2. * PI * u)
	var hue := MINT if side < 0. else Color("ffaa5c")
	var size := k * (.79 + .18 * jump)
	var pose := Transform2D(0., Vector2(-side, 1.) * size, 0., c._draw_offset + pos).rotated_local(heading)
	var uv := Vector2(0., 128. if side > 0. else 0.)
	FX.glow(c, pos, Vector2(174., 96.) * size, Color(hue, .65))
	# Les trois pièces du même dessin ont une marge dans la planche.
	var tail := pose.translated_local(Vector2(-96., -2.)).rotated_local(.38 * sin(age * 11.) - .3 * cos(PI * u))
	c.draw_set_transform_matrix(tail)
	c.draw_texture_rect_region(ATLAS, Rect2(-72, -65, 88, 128), Rect2((uv + Vector2(222, 0)) * 3., Vector2(88, 128) * 3.))
	c.draw_set_transform_matrix(pose)
	c.draw_texture_rect_region(ATLAS, Rect2(-120, -64, 220, 128), Rect2(uv * 3., Vector2(220, 128) * 3.))
	var fin := pose.translated_local(Vector2(-14., 18.)).rotated_local(.33 * cos(age * 10.))
	c.draw_set_transform_matrix(fin)
	c.draw_texture_rect_region(ATLAS, Rect2(-55, -12, 75, 67), Rect2((uv + Vector2(309, 25)) * 3., Vector2(75, 67) * 3.))
	c.local_draw_transform(Vector2.ZERO)
	var spout := pose * Vector2(5., -40.) - c._draw_offset
	for i in 3:
		var s := float(i - 1)
		var spray := FX.phase(age, .29 + .06 * i, .6)
		var path := PackedVector2Array([
			spout, spout + Vector2(-side * 12., -39.), Vector2(95. * side, -65. + s * 23.),
			CENTER + Vector2(46. * side, -25. + s * 51.)
		])
		FX.comet(c, spray, path, 9. - absf(s) * 3., hue if i % 2 else HONEY)
	var flick := tail * Vector2(-60., 35.) - c._draw_offset
	FX.star(c, flick, (7. + 2. * sin(t * 11.)) * k, HONEY, heading)


static func _tide(c: CanvasItem, t: float, life: float, front: bool) -> void:
	var wave := PackedVector2Array()
	var crest := PackedVector2Array()
	var height := 108. if front else 71.
	var period := 3.6 * t + (0. if front else 1.9)
	for i in 85:
		var x := i / 42. - 1.
		var y := 27. * sin(x * 8. + period) * absf(x) + 32. * cos(x * 6. - period)
		y -= 28. * x * x
		wave.append(Vector2(496. * x, height + y))
		crest.append(Vector2(486. * x, height + y + 14. * sin(x * 14. - 8. * t)))
	silk(c, wave, 58., Color("189dfb"), Color("7c57fa"), .94 * life, t * 5.)
	thread(c, wave, MINT, 3.6, life)
	silk(c, crest, 20., MINT, HONEY, life, -t * 6.)
	thread(c, crest, SUN, 2.4, life)


static func reveal(c: HudCanvas, t: float) -> void:
	if t >= 1.66:
		return
	var life := smoothstep(.0, .28, t) * (1. - smoothstep(1.13, 1.66, t))
	backdrop(c, life, Color("192779"))
	_tide(c, t, life, false)
	for side: float in [-1., 1.]:
		_whale(c, side, t)
	_tide(c, t, life, true)
	for i in 44:
		var u := FX.phase(t, i * .018, .77)
		if u <= 0. or u >= 1.:
			continue
		var k := sin(PI * u)
		var x := (1. if i % 2 else -1.) * (113. + (i * 43 % 345) - 53. * u)
		var p := Vector2(x, 109. - k * (32. + i * 87 % 154))
		if i % 3 == 0:
			var r := (4. + i % 8) * k
			c.draw_circle(p, r, Color(MINT, .33), true, -1., true)
			c.draw_arc(p, r, -2.96, -1.32, 12, MILK, 1.9, true)
		else:
			twinkle(c, p, k * (3. + i % 6), SUN, t + i)


static func deliver(c: HudCanvas, id: String, t: float) -> void:
	var leap := smoothstep(.33, .71, t)
	var dock := smoothstep(1.15, 1.65, t)
	var p := CENTER + Vector2(0., 53. - 59. * leap - sin(PI * leap) * 33. + 6. * sin(8. * t))
	p = p.lerp(Banner.SEAT, dock) + Vector2(0., 22. * sin(TAU * dock))
	var r := lerpf((81. + 16. * sin(PI * leap)) * leap, 44., dock)
	hero(c, id, p, r, t, -.12 * sin(TAU * leap) - .22 * sin(PI * dock), dock)
	flare(c, CENTER + Vector2(0, 42), 258., sin(PI * FX.phase(t, .255, .232)))
	var u := FX.phase(t, 1.52, .64)
	if u > 0. and u < 1.:
		for i in 9:
			var a := i * TAU / 9. + u
			var q := Banner.SEAT + Medal.INSET + Vector2.from_angle(a) * Vector2(59, 49) * (.8 + .6 * u)
			twinkle(c, q, (4. + i % 4) * sin(PI * u), MINT, t + i)

