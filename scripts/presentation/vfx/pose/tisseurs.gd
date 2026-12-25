extends "res://scripts/presentation/vfx/pose/famille.gd"
## Les pièces montent dans un fuseau de vent. Le dernier tour du fil
## traverse les nuages et se déploie en arc-en-ciel.
const SPECTRE := [Color("ff5687"), Color("ffce32"), Color("37e8cd"), Color("5883fd")]


func _init() -> void:
	super(Color("9beeff"), Vector3(.58, -.8, 0.))


func poser(p: Piece, t: float) -> void:
	var u := phase(t, .042 * p.indice, .415)
	if u >= 1.:
		return
	var angle := t * 17. - p.indice * 1.35
	var profondeur := sin(angle)
	var vent := sin(PI * u)
	var d := Vector2(
		sens * cos(angle) * 67. * vent, (-p.centre.y + 9.) * (1. - u) ** 2 - 52. * vent ** 2 + profondeur * 13. * vent
	)
	var k := 1. - (1. - u) ** 3 * .72 + profondeur * .2 * vent
	p.appliquer(p.centre, d, .42 * sens * sin(angle) * vent, Vector2.ONE * k, smoothstep(.04, .34, u))


func _nuage(c: CanvasItem, pos: Vector2, k: float) -> void:
	if k < .03:
		return
	for i in 3:
		var r := (25. if i == 1 else 14.) * k
		var p := pos + Vector2((i - 1) * 23. * k, -r * .49)
		c.draw_circle(p, r, Color("729df4"), true, -1., true)
		c.draw_circle(p + Vector2.UP * r * .24, r * .92, BLANC, true, -1., true)
	ellipse(c, pos, Vector2(35., 10.) * k, Color("c3e3ff"))
	ellipse(c, pos + Vector2.UP * 5. * k, Vector2(34., 10.) * k, BLANC)


func _fils(c: CanvasItem, t: float, devant: bool) -> void:
	var vie := phase(t, 0., .61)
	var force := sin(PI * vie)
	if force < .02:
		return
	# Découpage en demi-tours pour assurer l'occlusion par les vrais calques.
	for j in 6:
		if (j % 2 == 0) != devant:
			continue
		var haut := PackedVector2Array()
		var bas := PackedVector2Array()
		var fil := PackedVector2Array()
		for i in 19:
			var u := (j + i / 18.) / 6.
			var angle := u * 3. * TAU
			var h := lerpf(smoothstep(.52, 1., vie) * .93, smoothstep(0., .53, vie), u)
			var largeur := sin(PI * u) * force * (.12 + .88 * absf(sin(angle)) ** .65)
			var p := Vector2(sens * cos(angle) * (24. + 68. * h) * force ** .4, 2. - 151. * h + sin(angle) * 3.8)
			var dy := Vector2.DOWN * largeur * (6. + 5. * h)
			haut.append(p - dy)
			bas.append(p + dy)
			fil.append(p + dy * 1.48)
		var ton: Color = SPECTRE[j % 4]
		ruban(c, haut, bas, Color(ton, force), Color("87efff", force * .72))
		c.draw_polyline(haut, Color(BLANC, force), 2.8, true)
		c.draw_polyline(fil, Color(OR, force), 2., true)
		var avance := fposmod(t * 3.2, 1.)
		var point := fil[int(avance * 18.)]
		EFFETS.lueur(c, point, 6. * force * sin(PI * avance), OR)


func dessous(c: CanvasItem, t: float) -> void:
	_fils(c, t, false)
	var u := phase(t, .28, .63)
	var k := sin(PI * u)
	if k < .01:
		return
	var p := Vector2(-54. * sens, -70. - 53. * (1. - (1. - u) ** 3))
	halo(c, p, Vector2.ONE * 61., Color("ffdc43", k))
	c.draw_circle(p, 23. * k, Color("ffce1d"), true, -1., true)
	for i in 9:
		var dir := Vector2.from_angle(i * TAU / 9. + t * 2.)
		c.draw_line(p + dir * 27. * k, p + dir * 37. * k, Color("ffb322", k), 4. * k, true)
	for j in 4:
		var a := PI + smoothstep(.48, 1., u) * PI
		var b := PI + smoothstep(0., .54, u) * PI
		c.draw_arc(Vector2(0, -49), 99. - j * 6., a, b, 52, Color(SPECTRE[j], k), 6.5, true)
	EFFETS.lueur(
		c,
		Vector2(0, -49) + Vector2.from_angle(PI + smoothstep(0., .54, u) * PI) * 90.,
		12. * sin(PI * phase(u, 0., .54)),
		OR
	)
	for s: float in [-1., 1.]:
		_nuage(c, Vector2(83. * s, -27. - 29. * u), k * .86)


func dessus(c: CanvasItem, t: float) -> void:
	_fils(c, t, true)
	for i in 5:
		var u := phase(t, .018 * absf(i - 2.), .57)
		var p := Vector2((i - 2) * (22. + u * 26.), -3. - u * u * (17. + i % 2 * 20.))
		_nuage(c, p, sin(PI * u) * (.61 if i % 2 else .85))
