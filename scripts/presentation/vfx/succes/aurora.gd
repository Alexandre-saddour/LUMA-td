extends "gold_light.gd"
## Aurore boréale. Deux étoiles tracent une double boucle de soie puis
## emportent le succès dans le sillage de la comète dorée.
const Prism := preload("prism.gd")
const ROSE := Color("ff648e")
const BLUE := Color("5160ff")
const TURQUOISE := Color("10e4fa")


static func _knot(a: float, t: float) -> Vector2:
	var s := sin(a)
	return CENTER + Vector2(307. * s, -86. * sin(2. * a + .31 * sin(t * 4.)) - 26. * s)


static func _stream(c: CanvasItem, side: float, t: float, life: float) -> void:
	var start := smoothstep(.0, .45, t)
	var retreat := smoothstep(1.05, 1.53, t)
	var reach := 484. * (1. - retreat)
	var ribbon := PackedVector2Array()
	var crest := PackedVector2Array()
	var wave := PackedVector2Array()
	var cold := side < 0.
	var hue := TURQUOISE if cold else ROSE
	for j in 59:
		var u := j / 58.
		var x := lerpf(1., 1. - start, u)
		var y := 58. * sin(7.7 * x - 5. * t + side) + 32. * sin(11. * x + 3. * t)
		var p := CENTER + Vector2(side * x * reach, y * (.37 + .63 * x) * life)
		ribbon.append(p)
		crest.append(p + Vector2(0, 24. * sin(8. * x + side - 4. * t)))
		wave.append(p - Vector2(0, 36. * sin(5. * x + side + 3. * t)))
	silk(c, ribbon, 67., BLUE if cold else Color("af35e7"), hue, life, t * 5.)
	silk(c, crest, 31., hue, SUN, .88 * life, t * 6. + side)
	thread(c, crest, MILK, 2.6, life)
	thread(c, wave, hue.lerp(MILK, .45), 2., life)
	if start < 1.:
		FX.star(c, ribbon[-1], 23. * life, hue, 2. * t)
	# Points de lumière suspendus dans la matière, avec une dérive verticale.
	for i in 37:
		var u := fposmod(.618 * i + t * .23, 1.)
		var j := mini(57, int(u * 58.))
		var p := ribbon[j].lerp(ribbon[j + 1], u * 58. - j) + Vector2(0, 57. * sin(i * 35.1 - t * 1.4))
		var k := life * sin(PI * u) * (.58 + .42 * sin(t * 7. + i * 31.))
		twinkle(c, p, k * (10. if i % 4 == 0 else 3.), SUN if i % 2 else MINT, t + i)


static func reveal(c: HudCanvas, t: float) -> void:
	var life := smoothstep(.0, .16, t) * (1. - smoothstep(1.13, 1.53, t))
	if life >= .01:
		backdrop(c, life, Color("2a1e72"))
		for side: float in [-1., 1.]:
			_stream(c, side, t, life)
	# Le flash de l'aurore précède celui du prisme de 80 ms. Les éclats
	# passent entre les voiles et les deux étoiles, puis rejoignent le cadre.
	Prism.fragments(c, t + .08)
	var turn := FX.phase(t, .27, 1.03)
	if turn <= 0. or turn >= 1.:
		return
	for i in 2:
		var a := PI * (i + 1.32 * turn)
		var path := PackedVector2Array()
		for j in 57:
			var u := j / 56.
			path.append(_knot(a - (1. - u) * minf(turn * 5., 2.79), t))
		var k := smoothstep(0., .14, turn) * (1. - smoothstep(.81, 1., turn))
		silk(c, path, 34., ROSE if i == 0 else MINT, HONEY, k, t * 4.7)
		thread(c, path, SUN, 5., k)
		thread(c, path, MILK, 2., k)
		FX.star(c, path[-1], 20. * k, HONEY, .34 + t * .38)


static func _flight(t: float) -> Vector2:
	var dock := smoothstep(1.12, 1.612, t)
	var p := CENTER.bezier_interpolate(Vector2(-81, 3), Vector2(-214, 78), Banner.SEAT, dock)
	return p - Vector2(0, (1. - dock) * 6. * sin(t * 6.))


static func deliver(c: HudCanvas, id: String, t: float) -> void:
	var arrive := smoothstep(.32, .58, t)
	var dock := smoothstep(1.12, 1.612, t)
	var p := _flight(t) - Vector2(0., sin(PI * arrive) * 9.)
	if t > 1.12 and t < 1.79:
		var trail := PackedVector2Array()
		for j in 35:
			trail.append(_flight(t - (1. - j / 34.) * .32))
		silk(c, trail, 68., TURQUOISE, SUN, sin(PI * (t - 1.12) / .67), 4. * t)
	var r := arrive * (83. + 13. * sin(PI * arrive) - 39. * dock)
	hero(c, id, p, r, t, -.27 * sin(PI * dock), dock)
	flare(c, CENTER, 325., sin(PI * FX.phase(t, .25, .25)))
	# La comète poursuit son mouvement le long du cadre ouvert.
	for side: float in [-1., 1.]:
		var u := FX.phase(t, 1.56, .57)
		var pos := Vector2(lerpf(-298., 342., smoothstep(0., 1., u)), 56. * side)
		FX.star(c, pos, 12. * sin(PI * u), HONEY, t)

