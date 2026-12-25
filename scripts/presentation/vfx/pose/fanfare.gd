extends "res://scripts/presentation/vfx/pose/famille.gd"
## La baguette écrit une portée et donne cinq départs décalés.
## L'instrument saute sur chaque accent avant la pluie de confettis.
const VERMILLON := Color("ff385b")
const NUIT := Color("3420a4")
const PAPIERS := [OR, VERMILLON, Color("0cedeb"), Color("fa75d2"), BLANC]


func _init() -> void:
	super(OR, Vector3(1., .16, 0.))


func poser(p: Piece, t: float) -> void:
	var u := phase(t, .028 + .078 * p.indice, .247)
	if u >= 1.:
		return
	var s := sens if p.indice % 2 == 0 else -sens
	var rebond := sin(PI * u)
	var choc := sin(PI * phase(u, .67, .33))
	var d := Vector2(
		(p.indice * 28. - 56.) * sens * (1. - u) ** 2, (-p.centre.y + 8.) * (1. - u) ** 3 - 61. * rebond ** 2
	)
	var pivot := p.centre + Vector2(0, p.demi.y)
	var taille := Vector2(1. - .26 * rebond + .17 * choc, 1. + .18 * rebond - .23 * choc)
	p.appliquer(pivot, d, .55 * s * rebond, taille, smoothstep(.0, .32, u))


func _portee(v: float, t: float) -> Vector2:
	return Vector2(sens * (v - .5) * 223., -62. - 62. * v + 25. * sin(TAU * v + 2. - 6. * t))


func _note(c: CanvasItem, p: Vector2, k: float, angle: float, ton: Color) -> void:
	if k < .03:
		return
	var dir := Vector2.UP.rotated(angle)
	var n := dir.orthogonal()
	var a := p + 6. * n * k
	var b := a + 27. * dir * k
	c.draw_line(a, b, NUIT, 6. * k, true)
	c.draw_line(a, b, ton, 3.8 * k, true)
	var queue := PackedVector2Array()
	for i in 10:
		var v := i / 9.
		queue.append(b + (-dir * 14. * v + n * 12. * sin(v * 2.49)) * k)
	c.draw_polyline(queue, NUIT, 7. * k, true)
	c.draw_polyline(queue, ton, 5. * k, true)
	ellipse(c, p, Vector2(11, 8) * k, NUIT, angle - .48)
	ellipse(c, p, Vector2(9, 6) * k, ton, angle - .48)
	ellipse(c, p + Vector2(-2, -2) * k, Vector2(3, 1.5) * k, BLANC, angle - .48)


func dessous(c: CanvasItem, t: float) -> void:
	var u := phase(t, 0., .81)
	var k := sin(PI * u)
	if k < .015:
		return
	var fin := smoothstep(0., .39, u)
	var debut := smoothstep(.53, 1., u)
	for i in 5:
		var ligne := PackedVector2Array()
		for j in 35:
			var v := lerpf(debut, fin, j / 34.)
			ligne.append(_portee(v, t) + Vector2(0, (i - 2) * 9.))
		c.draw_polyline(ligne, Color(NUIT, k * .7), 4.3, true)
		c.draw_polyline(ligne, Color(OR, k), 2.6, true)
	for j in 8:
		var v := (j + .5) / 8.
		if v > fin or v < debut:
			continue
		var a := k * smoothstep(0., .13, minf(fin - v, v - debut))
		var p := _portee(v, t) + Vector2(0, (j * 7 % 5 - 2) * 9.)
		_note(c, p, a, .17 + .35 * sin(t * 16. + j), PAPIERS[j % 5])
	for j in 13:
		var hauteur := (23. + 16. * sin(t * 37. - j * 2.)) * k
		var pied := Vector2((j - 6) * 14., 2.)
		c.draw_line(pied, pied + Vector2.UP * hauteur, Color(PAPIERS[j % 4], k), 9., true)
		c.draw_rect(Rect2(pied + Vector2(-4, -hauteur), Vector2(8, 3)), BLANC)


func dessus(c: CanvasItem, t: float) -> void:
	var u := phase(t, 0., .49)
	var k := sin(PI * u)
	if k > .025:
		var bout := _portee(smoothstep(0., .39, t / .81), t)
		var bas := bout + Vector2(sens * 52. * sin(PI * (u - .5)), 57.)
		c.draw_line(bas, bout, NUIT, 6. * k, true)
		c.draw_line(bas, bout, BLANC, 3.7 * k, true)
		c.draw_line(bas, bas.lerp(bout, .28), OR, 9. * k, true)
		EFFETS.lueur(c, bout, 13. * k, OR)
	for i in 28:
		var v := phase(t, .31 + .026 * (i % 6), .54)
		var force := sin(PI * v)
		if force < .02:
			continue
		var s := 1. if i % 2 else -1.
		var p := Vector2(s * (23. + (49. + 44. * sin(i * 1.51)) * v), -64. - (73. + i % 5 * 35.) * v + 178. * v * v)
		c.draw_set_transform(p, i + v * 12. * s, Vector2(.23 + .77 * absf(sin(i + 19. * v)), 1.) * force)
		c.draw_rect(Rect2(-4, -7, 8, 14), PAPIERS[i % 5])
	c.draw_set_transform(Vector2.ZERO)
