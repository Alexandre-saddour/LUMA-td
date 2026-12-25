extends "res://scripts/presentation/vfx/pose/famille.gd"
## Les plis du vent. La feuille se referme sur son sceau, puis s'ouvre
## en éventail. Les pièces de la tour se redressent comme un livre animé.
const PAPIER := Color("fff4d5")
const DORE := Color("ffcb47")
const LAQUE := Color("ff3d61")
const NUIT := Color("242279")
const PIVOT := Vector2(0, -6)
const PLIS := 24


func _init() -> void:
	super(Color("ffcb68"), Vector3(.35, -.84, .22))


func poser(p: Piece, t: float) -> void:
	var u := phase(t, .205 + .032 * p.indice, .25)
	if u >= 1.:
		return
	# Tous les pieds partent de la reliure. Le bord supérieur décrit un
	# quart de tour et dépasse la verticale avant de se caler.
	var s := sens if p.indice % 2 else -sens
	var ancre := p.centre + Vector2(0, p.demi.y)
	var reste := 1. - COURBE.sample(u)
	var rabat := cos(PI * .5 * smoothstep(0., .78, u))
	var d := (PIVOT - ancre) * rabat ** 2
	var taille := Vector2(1. - .52 * rabat, 1. - .91 * reste)
	p.appliquer(ancre, d, s * .37 * reste, taille, smoothstep(.03, .37, u), -s * .52 * rabat)


func _descente(t: float) -> float:
	return smoothstep(.195, .34, t)


func _feuille(c: CanvasItem, t: float) -> void:
	var entree := 1. - (1. - phase(t, 0., .117)) ** 3
	var chute := _descente(t)
	var k := entree * (1. - .76 * chute) * (1. - smoothstep(.325, .385, t))
	if k < .015:
		return
	var p := PIVOT + Vector2.UP * (1. - chute) * (71. + 25. * (1. - entree))
	c.draw_set_transform(p, sens * (-.62 * (1. - entree) + .78 * chute), Vector2(k, k * (1. - .53 * chute)))
	c.draw_rect(Rect2(-38, -38, 76, 76), PAPIER)
	c.draw_circle(Vector2.ZERO, 25., DORE, true, -1., true)
	c.draw_circle(Vector2.ZERO, 22., LAQUE, true, -1., true)
	for i in 5:
		c.draw_circle(Vector2.UP.rotated(TAU * i / 5.) * 10., 6.2, PAPIER, true, -1., true)
	c.draw_circle(Vector2.ZERO, 5., DORE, true, -1., true)
	# Charnière fixe au milieu de chaque côté. Le verso devient visible
	# quand la pointe dépasse le plan de la tranche.
	for i in 4:
		var n := Vector2.UP.rotated(PI * .5 * i)
		var a := (n - n.orthogonal()) * 38.
		var b := (n + n.orthogonal()) * 38.
		var u := smoothstep(.062 + .037 * (i % 2), .198 + .037 * (i % 2), t)
		var angle := PI * u
		var pointe := n * 38. * (1. + cos(angle)) + Vector2.DOWN * 5. * sin(angle)
		var verso := u > .5
		var ton: Color = (
			Color("fffdf3") if not verso else [Color("38ece2"), Color("0273ea"), Color("1742bf"), Color("16b8ef")][i]
		)
		triangle(c, a, b, pointe, ton.darkened(.21 * sin(angle)))
		c.draw_line(a, b, DORE if verso else Color("f6d69d"), 1.8, true)
		c.draw_polyline(PackedVector2Array([a, pointe, b]), DORE if not verso else PAPIER, 2.4, true)
	c.draw_set_transform(Vector2.ZERO)
	EFFETS.lueur(c, p, 13. * sin(PI * phase(t, .184, .146)), DORE)


func _soleil(c: CanvasItem, t: float) -> void:
	var u := phase(t, .281, .424)
	var k := sin(PI * u)
	if k < .015:
		return
	var p := Vector2(15. * sens * (u - .5), -64. - 77. * sin(PI * u) ** .56)
	halo(c, p, Vector2.ONE * 74. * k, Color("ffb429", k))
	c.draw_circle(p, 35. * k, DORE, true, -1., true)
	c.draw_circle(p, 30. * k, LAQUE, true, -1., true)
	c.draw_arc(p, 32. * k, 0., TAU, 42, PAPIER, 2.6 * k, true)
	for s: float in [-1., 1.]:
		var origine := p + Vector2(s * (25. + 27. * u), -s * 13. + 8.)
		for i in 3:
			var a := origine + Vector2(s * [-6., -16., 9.][i], i * 7.)
			var b := a + Vector2(s * [28., 64., 37.][i] * k, 0.)
			var rayon := 3.8 * k
			c.draw_line(a, b, PAPIER, rayon * 2., true)
			c.draw_circle(a, rayon, PAPIER, true, -1., true)
			c.draw_circle(b, rayon, PAPIER, true, -1., true)


func dessous(c: CanvasItem, t: float) -> void:
	var ouverture := smoothstep(.244, .442, t)
	var fermeture := smoothstep(.523, .798, t)
	var k := ouverture * (1. - fermeture)
	if k < .028:
		return
	_soleil(c, t)
	var rayon := 116. * smoothstep(.235, .342, t) * (1. - fermeture ** 2)
	# La charnière accompagne le sceau jusqu'au socle.
	var pivot := PIVOT + Vector2.UP * 71. * (1. - _descente(t))
	var angle := 1.51 * k + .10 * sin(PI * phase(t, .38, .166))
	var axe := sens * fermeture * 1.39
	var bord := PackedVector2Array()
	var galon := PackedVector2Array()
	var ornement := PackedVector2Array()
	# Les creux restent plus courts que les arêtes. Les deux faces d'un pli
	# accrochent alternativement la lumière quand il s'ouvre.
	for i in PLIS + 1:
		var v := 2. * i / PLIS - 1.
		var d := Vector2.UP.rotated(axe + v * angle)
		var r := rayon * (1. if i % 2 == 0 else .956)
		bord.append(pivot + d * r)
		galon.append(pivot + d * (r - 10. * k))
		ornement.append(pivot + d * r * .42)
		if i == 0:
			continue
		var ombre := .21 if i % 2 else 0.
		var fond := Color("0265bc").lerp(NUIT, absf(v)).darkened(ombre)
		var ciel := Color("21dadc").lerp(Color("1776de"), absf(v)).darkened(ombre)
		triangle(c, pivot, bord[i - 1], bord[i], fond)
		c.draw_polygon(PackedVector2Array([pivot, galon[i - 1], galon[i]]), PackedColorArray([PAPIER, ciel, ciel]))
		triangle(c, pivot, ornement[i - 1], ornement[i], PAPIER.darkened(ombre))
		if i % 2 == 0:
			c.draw_line(pivot, bord[i], Color(DORE, k), 1.6, true)
	c.draw_polyline(bord, DORE, 3. * k, true)
	c.draw_polyline(galon, PAPIER, 2. * k, true)
	c.draw_polyline(ornement, DORE, 2.5 * k, true)
	for i in [0, PLIS]:
		c.draw_line(pivot, bord[i], NUIT, 6. * k, true)
		c.draw_line(pivot, bord[i], DORE, 3. * k, true)
		EFFETS.lueur(c, bord[i], 9. * sin(PI * k), DORE)
	halo(c, Vector2(0, -53), Vector2(85., 95.), Color(PAPIER, k * .94))


func _souffle(c: CanvasItem, s: float, u: float) -> void:
	if u <= 0. or u >= 1.:
		return
	var a := Vector2(9. * s, 1.)
	var b := Vector2(12. * s, -132.)
	var gauche := PackedVector2Array()
	var droite := PackedVector2Array()
	for i in 23:
		var v := i / 22.
		var r := lerpf(smoothstep(.22, 1., u), smoothstep(0., .77, u), v)
		var p := a.bezier_interpolate(Vector2(148. * s, -18.), Vector2(137. * s, -166.), b, r)
		var n := Vector2.UP.rotated(-s * PI * r) * sin(PI * v) * sin(PI * u) * 4.
		gauche.append(p + n)
		droite.append(p - n)
	ruban(c, gauche, droite, Color(PAPIER, .92), Color(DORE, .68))


func dessus(c: CanvasItem, t: float) -> void:
	if t < .385:
		_feuille(c, t)
	# Le courant d'air soulève les pétales de part et d'autre du papier.
	_souffle(c, -sens, phase(t, .39, .39))
	_souffle(c, sens, phase(t, .451, .428))
	for i in 12:
		var u := phase(t, .322 + .018 * i, .465)
		var k := sin(PI * u)
		if k < .02:
			continue
		var s := sens if i % 2 else -sens
		var v := i % 3
		var p := PIVOT.bezier_interpolate(
			Vector2((132. + 10. * v) * s, -27.),
			Vector2(s * (135. - v * 33.), -114. - v * 17.),
			Vector2(s * (13. + v * 38.), -172. + v * 35.),
			u
		)
		var pli := .32 + .68 * absf(sin(i + 10. * u))
		c.draw_set_transform(p, s * (i + 6. * u), Vector2(pli, 1.) * k * (1.22 if i % 3 else .83))
		var a := Vector2(0, 9)
		var b := Vector2(0, -4)
		c.draw_colored_polygon(PackedVector2Array([a, Vector2(-7, 0), Vector2(-5, -9), b]), LAQUE)
		c.draw_colored_polygon(PackedVector2Array([a, b, Vector2(5, -9), Vector2(7, 0)]), Color("ff94af"))
	c.draw_set_transform(Vector2.ZERO)
