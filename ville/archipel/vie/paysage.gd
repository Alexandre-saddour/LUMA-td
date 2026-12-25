extends RefCounted
## Le ciel reste lié au champ de la caméra. Les oiseaux, l'eau et le vent
## suivent les îles dans les coordonnées de l'archipel.
const DESSIN := preload("res://ville/archipel/illustrations.gd")
const DUVET := Color("b1e6ff")
const PETALES := [Color("ff78ad"), Color("ffcae2"), Color("ffeff9")]
const ETOILE := [
	Vector2(0, -1.34),
	Vector2(.23, -.27),
	Vector2(1, 0),
	Vector2(.23, .27),
	Vector2(0, 1.34),
	Vector2(-.23, .27),
	Vector2(-1, 0),
	Vector2(-.23, -.27)
]


static func eclat(c: CanvasItem, p: Vector2, rayon: float, couleur := Color.WHITE) -> void:
	if rayon < .3:
		return
	var pts := PackedVector2Array()
	for v: Vector2 in ETOILE:
		pts.append(p + rayon * v)
	c.draw_colored_polygon(pts, couleur)
	c.draw_circle(p, rayon * .39, Color(Color.WHITE, couleur.a), true, -1, true)


static func ciel(c: CanvasItem, pinceau: DESSIN, vue: Rect2, t: float) -> void:
	var fond := vue.grow_individual(vue.size.x * .026, vue.size.y * .019, vue.size.x * .026, vue.size.y * .019)
	fond.position += vue.size * Vector2(.025 * sin(.132 * t), .013 * sin(.22 * t))
	pinceau.ciel(c, fond)
	var k := vue.size.x / 1800.
	for i in 16:
		var p := vue.position + vue.size * Vector2(fposmod(.08 + .372 * i, 1.), .04 + .26 * fposmod(.525 * i, 1.))
		var scintillement := maxf(0., cos(1.37 * t + .42 * i * i)) ** 8
		eclat(c, p, (1. + 5. * scintillement) * k, Color(1., .97, .8, .42 + scintillement * .57))
	# Deux traversées différentes, séparées de longs moments de calme.
	var age := fposmod(t + 14., 21.)
	if age < 1.38:
		var u := age / 1.38
		var impair := floori((t + 14.) / 21.) % 2 == 1
		var depart := Vector2(.93, .04) if impair else Vector2(.53, .07)
		var pointe := vue.position + vue.size * (depart + Vector2(-.32, .32) * u)
		var fin := pointe + vue.size * Vector2(.142, -.142) * sin(PI * u)
		var a := sin(PI * u)
		var n := (fin - pointe).normalized().orthogonal() * k * 2.7
		if a > .02:
			c.draw_polygon(
				PackedVector2Array([pointe - n, pointe + n, fin]),
				PackedColorArray([Color(1, 1, 1, a), Color(.61, .97, 1, a), Color(.42, .79, 1, 0)])
			)
			eclat(c, pointe, 8. * k * a)
	_vol(c, vue, t, Vector2(1010, 801), Vector2(420, 81), .121, 0., 5)
	_vol(c, vue, t, Vector2(306, 514), Vector2(160, 84), .216, 1.16, 3)
	_vol(c, vue, t, Vector2(1706, 576), Vector2(220, 65), .176, 2.1, 3)


static func _vol(
	c: CanvasItem, vue: Rect2, t: float, foyer: Vector2, rayons: Vector2, vitesse: float, phase: float, nombre: int
) -> void:
	var a := t * vitesse + phase
	var tete := foyer + rayons * Vector2(sin(a), cos(a) + .21 * sin(4 * a))
	if not vue.grow(180).has_point(tete):
		return
	for i in nombre:
		var rang := float((i + 1) / 2)
		var sens := -1. if i % 2 == 0 else 1.
		var battement := t * (4.6 + .23 * i) + i * 2.05
		var amplitude := smoothstep(-.4, .52, cos(1.6 * t + .38 * i))
		var aile := -.44 + (.15 + sin(battement) * .85) * amplitude
		var p := (
			tete
			+ Vector2(
				-rang * 43 * cos(a) + 6 * sin(battement * .39), sens * rang * 18 + 5 * cos(battement * .45) + aile * 1.5
			)
		)
		var k := (1.03 + .19 * cos(a) - .11 * rang) * (.54 + .46 * absf(cos(a)))
		c.draw_set_transform(p, -.16 * sin(a) + .12 * sin(.92 * t + i), Vector2(k, k * .95))
		# La rémige extérieure reste en retard sur le battement de l'aile.
		var pointe := aile * 9. - 3.2 * cos(battement) * amplitude
		for cote: float in [-1., 1.]:
			var bord := Vector2(15. * cote, pointe)
			var coude := Vector2(7. * cote, -4. + aile * 5.)
			c.draw_colored_polygon(
				PackedVector2Array([Vector2(0, 3.8), coude + Vector2(0, 3.), bord, coude, Vector2(0, -1)]), DUVET
			)
			c.draw_colored_polygon(
				PackedVector2Array([Vector2(0, 2.5), coude + Vector2(0, 2.5), bord, coude, Vector2(0, -2)]), Color.WHITE
			)
		c.draw_circle(Vector2.ZERO, 2.8, Color.WHITE, true, -1, true)
	c.draw_set_transform(Vector2.ZERO)


static func ile(c: CanvasItem, cle: String, t: float, opacite: float) -> void:
	match cle:
		"ecume/sol":
			_cascade(c, t, opacite)
		"petales/sol":
			_fleurs(c, t, Vector2(132, 111), 12, opacite)
			_fleurs(c, t + 1.4, Vector2(455, 128), 8, opacite)
			_fleurs(c, t + 2.7, Vector2(76, 197), 6, opacite)
		"port/sol":
			_fleurs(c, t, Vector2(488, 616), 5, opacite)
			_fleurs(c, t + 1., Vector2(705, 690), 5, opacite)
			_fleurs(c, t + 1.8, Vector2(911, 352), 7, opacite)
			_fleurs(c, t + 3.4, Vector2(1481, 424), 6, opacite)
		"veille/sol":
			var j := 0.
			for cristal: Vector2 in [
				Vector2(68, 920), Vector2(250, 803), Vector2(397, 927), Vector2(176, 1061), Vector2(288, 1068)
			]:
				eclat(c, cristal, 12. * maxf(0., cos(t * 1.92 + j)) ** 8, Color(Color.WHITE, opacite))
				j += 2.66
		"alizes/sol":
			_bourrasque(c, t, Vector2(1494, 287), opacite)
			_bourrasque(c, t + 2.77, Vector2(1793, 234), opacite)


static func _fleurs(c: CanvasItem, t: float, arbre: Vector2, nombre: int, alpha: float) -> void:
	for i in nombre:
		var u := fposmod(.679 * i + t / (4. + 1.68 * sin(3.1 * i)), 1.)
		var a := t * 2.5 + 3.68 * i
		var p := arbre + Vector2(45 * sin(i * 2.) + 46 * u + 10 * sin(a), 80 * u + 9. * cos(i) + 4 * sin(t * 4. + i))
		var k := .46 * sin(PI * u) ** .52
		c.draw_set_transform(p, a * .53, Vector2(k * (1.15 + .41 * cos(a * 3.)), k * .74))
		c.draw_circle(Vector2.ZERO, 6., Color(PETALES[i % 3], alpha), true, -1, true)
	c.draw_set_transform(Vector2.ZERO)


static func _bourrasque(c: CanvasItem, t: float, p: Vector2, alpha: float) -> void:
	var u := fposmod(t, 6.6) / 3.2
	if u >= 1.:
		return
	for i in 2:
		var pts := PackedVector2Array()
		for j in 17:
			var v := u + j / 58.
			pts.append(p + Vector2(189. * v - 54. - i * 24, -49. * v + 7. * sin(v * 11.) + 10 * i))
		c.draw_polyline(pts, Color(1., .98, .8, .72 * sin(PI * u) ** 2 * alpha), 2., true)


static func _cascade(c: CanvasItem, t: float, alpha: float) -> void:
	for i in 7:
		var u := fposmod(t * .32 + i * .26, 1.)
		var p := Vector2(1546. - 107. * u, 881. + 6 * i + 13. * u * u)
		c.draw_line(p, p + Vector2(19., -1.), Color(.83, .99, 1., alpha * .81 * sin(PI * u)), 2., true)
	for i in 14:
		var u := fposmod(t * (1.1 + .043 * i) + i * .626, 1.)
		var x := 1447. + fposmod(12.8 * i, 43.)
		var p := Vector2(x, 940. + 118. * u * u)
		var col := Color(.88, 1., .99, alpha * sin(PI * u) * .94)
		c.draw_line(p, p + Vector2(0., 7. + 22. * u), col, 2. + i % 3, true)
		var vol := fposmod(t * (.94 + .033 * i) + i * .44, 1.)
		var jet := Vector2(x + (x - 1469.) * vol * 1.72, 1071. - (21 + i % 6 * 5) * sin(vol * PI))
		c.draw_circle(jet, 4.7 * sin(vol * PI), Color(Color.WHITE, alpha), true, -1, true)
	for i in 7:
		var centre := Vector2(1443 + 9 * i, 1071 + 4 * sin(5 * t + i))
		c.draw_circle(centre, 11. + 2.5 * cos(6 * t + i), Color(Color.WHITE, alpha), true, -1, true)
