extends "res://scripts/presentation/vfx/pose/famille.gd"
## Les pétales du bouton s'écartent sur deux plans. Chaque pousse
## se déroule à partir de sa tige avant le départ des papillons.
const VERT := Color("0ab690")
const CITRON := Color("caff53")
const CORAIL := Color("ff366a")


func _init() -> void:
	super(Color("ffea7b"), Vector3(0., -.25, 1.))


func poser(p: Piece, t: float) -> void:
	var u := phase(t, .075 + p.indice * .048, .32)
	if u >= 1.:
		return
	var k := COURBE.sample(u)
	var pied := p.centre + Vector2(0, p.demi.y)
	var s := sens if p.indice % 2 else -sens
	var angle := (.7 * (1. - k) - .32 * sin(TAU * u)) * s
	p.appliquer(
		pied, Vector2(0, -pied.y * (1. - u) ** 2), angle, Vector2(.23 + .77 * k, .035 + .965 * k), smoothstep(.07, .37, u)
	)


func _petale(c: CanvasItem, p: Vector2, v: Vector2, largeur: float, courbe: float, base: Color, bout: Color) -> void:
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	var pli := PackedVector2Array()
	var n := v.normalized().orthogonal()
	for i in 15:
		var u := i / 14.
		var k := sin(PI * u)
		var pos := p + v * u + n * courbe * k
		var r := n * largeur * k * (.54 + u)
		a.append(pos - r)
		pli.append(pos - r * .13)
		b.append(pos + r)
	ruban(c, a, pli, bout, base)
	ruban(c, pli, b, base, bout.lerp(BLANC, .47))


func _bouton(c: CanvasItem, t: float, devant: bool) -> void:
	var vie := phase(t, 0., .64 if devant else .81)
	var k := smoothstep(0., .18, t) * (1. - smoothstep(.64, 1., vie))
	if k < .016:
		return
	var p := Vector2(0., -5.)
	for i in 5:
		var s := (i - 2) * .5
		var u := smoothstep(.13 + .06 * absf(s), .52, t)
		var angle := s * (.28 + u * (1.15 if devant else .93))
		var v := Vector2.UP.rotated(angle) * (130. - s * s * 24.) * k
		if devant:
			v.y *= .86 - .81 * u
			v.x += s * u * 22. * k
		var rose := CORAIL if i % 2 else Color("ea267f")
		var pointe := Color("ffbd51") if devant else Color("ff93bd")
		_petale(c, p, v, 24. * k * (1. - .63 * u if devant else 1.), s * 19. * k, rose, pointe)


func dessous(c: CanvasItem, t: float) -> void:
	_bouton(c, t, false)
	for s: float in [-1., 1.]:
		var u := phase(t, .035, .83)
		var k := sin(PI * u)
		if k < .025:
			continue
		var pts := PackedVector2Array()
		for i in 25:
			var v := i / 24. * smoothstep(0., .62, u)
			var p := Vector2(-4. * s, 3.).bezier_interpolate(
				Vector2(106. * s, 6.), Vector2(42. * s, -122.), Vector2(94. * s, -129.), v
			)
			p.x += s * 7. * sin(v * 9. + t * 7.) * v
			pts.append(p)
		c.draw_polyline(pts, Color(VERT, k), 5. * k, true)
		for j in 5:
			var v := sin(PI * phase(t, .04 + j * .046, .58))
			if v < .02:
				continue
			var cote := 1. if j % 2 == 0 else -1.
			_petale(c, pts[4 + j * 5], Vector2(s * cote * 36., -25.) * v, 10. * v, 7. * s * v, VERT, CITRON)
		EFFETS.lueur(c, pts[-1], 8. * k, CITRON)


func dessus(c: CanvasItem, t: float) -> void:
	_bouton(c, t, true)
	for j in 14:
		var u := phase(t, .17 + j % 4 * .063, .5)
		var k := sin(PI * u)
		if k < .02:
			continue
		var p := Vector2(sin(j * 2.4) * 102. * u ** .62, -13. - (96. + j % 5 * 21.) * u)
		EFFETS.lueur(c, p, (4. + j % 3) * k, OR)
	for s: float in [-1., 1.]:
		var u := phase(t, .39 + .06 * s, .53)
		var k := sin(PI * u)
		if k < .02:
			continue
		var p := Vector2(s * (46. + 54. * u + 12. * sin(TAU * u)), -28. - 126. * u - 11. * sin(u * 10. + s))
		var ton := OR if s == 1. else CORAIL
		var x := (.2 + .8 * absf(sin(u * 22.))) * k
		for d: float in [-1., 1.]:
			ellipse(c, p + Vector2(d * 9. * x, -6. * k), Vector2(8. * x, 13. * k), ton, d * .57 * x)
			ellipse(c, p + Vector2(d * 6. * x, 6. * k), Vector2(6. * x, 7. * k), Color("fff1a4"), d * -.45)
		ellipse(c, p, Vector2(2, 7) * k, Color("502973"))
