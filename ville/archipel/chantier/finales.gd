extends "res://ville/archipel/chantier/dessin.gd"
## Le dernier geste utilise les vrais calques du lieu, indépendamment de la mise en scène.


func _piece(p: DECOUPE.Piece) -> void:
	if id == "port-2" and p.mouvement == P.POUSSE and temps > p.debut + DUREE_POSE:
		var point := p.cadre.get_center()
		var age := temps - .872 - (point.x - 44.) * .0018 - (.042 if point.y > 130. else 0.)
		var vague := sin(PI * clampf(age / .202, 0., 1.))
		var pos := point - Vector2(0, 3.8 if point.y > 130. else 8.) * vague
		_poser(p, point, pos, Vector2(1. - .05 * vague, 1. + .11 * vague), 0., 1.)
		return
	if id == "port-4" and p.mouvement == P.HAUT and temps > .91:
		var t := clampf((temps - .92 - (p.debut - .39) * .67) / .38, 0., 1.)
		var base := Vector2(p.cadre.get_center().x, p.cadre.end.y)
		_poser(p, base, base, Vector2(1., 1. + .11 * sin(t * PI)), .18 * sin(PI * t), 1.)
		return
	if id == "ecume-4" and p.mouvement in [P.POUSSE, P.PENDULE] and temps > p.debut + DUREE_POSE:
		var base := p.cadre.get_center()
		if p.mouvement == P.POUSSE:
			var u := clampf((temps - .87 - (p.debut - .51) * .96) / .34, 0., 1.)
			var k: float = sin(PI * u)
			_poser(p, base, base - Vector2(0, 14 * k), Vector2(1. - .04 * k, 1. + k * .20), .21 * sin(TAU * u), 1.)
		else:
			_enseigne(p)
		return
	if temps >= p.debut + DUREE_POSE and _geste(p):
		return
	super._piece(p)


# Pour les ornements mobiles, le pivot est celui de la fixation dans le SVG.
# La pose à l'arrivée et à la fin doit être celle de l'illustration complète.
func _geste(p: DECOUPE.Piece) -> bool:
	var j := pieces.find(p)
	var pivot := p.cadre.get_center()
	var decal := Vector2.ZERO
	var taille := Vector2.ONE
	var angle := 0.
	var depart := 1.055 if id == "alizes-6" else maxf(.91, p.debut + DUREE_POSE)
	var u := smoothstep(depart, 1.57, temps)
	if u <= 0. or u >= 1.:
		return false
	var a := sin(PI * u)
	match id:
		"port-6":
			if not cle.ends_with("-construit") or j not in [6, 7]:
				return false
			pivot = Vector2(123, 102)
			angle = .48 * sin(TAU * u)
			decal.y = -10. * a
		"port-8":
			if p.mouvement != P.FLOTTE:
				return false
			angle = .26 * sin(TAU * u)
			decal.y = -15. * a
			taille.x = 1. - .41 * sin(2. * PI * u) ** 2
		"port-11":
			if j not in [4, 8]:
				return false
			pivot = Vector2(146, 26)
			angle = .21 * a * sin(TAU * u)
			if j == 4:
				taille.y = 1. - .24 * a
			else:
				decal.y = -20. * a
		"port-16":
			if j != 9:
				return false
			pivot.y = p.cadre.position.y
			angle = .49 * sin(2. * TAU * u) * a
			taille = Vector2.ONE * (1. + .26 * a)
		"port-17":
			if j < 9:
				return false
			var pas := sin(PI * clampf((temps - 1.024 - .075 * (j - 9)) / .26, 0., 1.))
			decal.y = -6. * pas
			taille.x = 1. + .07 * pas
		"port-18", "petales-3", "veille-4":
			if j < 2 or j > 5 or (j == 2 and id == "port-18"):
				return false
			var phase := clampf((temps - .935 - (j - 2) * .082) / .34, 0., 1.)
			var bond := sin(PI * phase)
			decal.y = -(9. if id == "port-18" else 14.) * bond
			angle = .21 * sin(TAU * phase) if id != "veille-4" else 0.
			taille.y = 1. + (.52 if id == "veille-4" else .13) * bond
		"port-20":
			if j not in [5, 6, 7, 9]:
				return false
			if j == 9:
				decal.y = -12. * a
				angle = .12 * sin(TAU * u)
			else:
				pivot.y = p.cadre.end.y
				taille.y = 1. + .22 * sin(3. * TAU * u) * a
		"ecume-2":
			if j != 0:
				return false
			decal.y = -29. * a
			taille *= 1. + .18 * a
		"ecume-3":
			if j != 2:
				return false
			pivot.y = p.cadre.end.y
			taille = Vector2(1. + .12 * a, 1. - .17 * sin(TAU * u))
		"alizes-2":
			if j not in [9, 10]:
				return false
			pivot = Vector2(55, 174)
			angle = .27 * a * sin(TAU * u)
		"alizes-5":
			if j != 1:
				return false
			pivot.x = p.cadre.position.x
			angle = .31 * a * sin(2. * TAU * u)
			taille.x = 1. - .21 * sin(TAU * u) ** 2
		"alizes-6":
			# La nacelle suit l'enveloppe, cordages tendus.
			var vol := sin(PI * smoothstep(1.05, 1.59, temps))
			decal = Vector2(6. * vol, -19. * vol)
			pivot = Vector2(100, 109)
			angle = .079 * vol
		"petales-2":
			if j != 8:
				return false
			angle = TAU * u
			taille *= 1. + .14 * a
		"petales-4":
			if j in [6, 7]:
				var cote: float = 1. if j == 6 else -1.
				decal = Vector2(cote * (1. - cos(TAU * u)) * 27., -37. * sin(TAU * u))
				angle = .47 * sin(TAU * u)
			elif j == 3:
				angle = .31 * sin(TAU * u)
			else:
				return false
		"petales-5":
			if j < 8:
				return false
			pivot.y = p.cadre.end.y
			angle = (pivot.x - 127.) * .009 * a
			taille.y = 1. + .21 * a
		"petales-6":
			if j != 9:
				return false
			decal = Vector2(16. * sin(TAU * u), -26. * a)
			taille.x = 1. - .76 * absf(sin(3. * TAU * u)) * a
			angle = .28 * sin(TAU * u)
		"veille-5":
			if j != 7:
				return false
			decal.y = -18. * a
			angle = .49 * sin(TAU * u)
		"veille-6":
			if j not in [4, 5, 6, 7, 8]:
				return false
			pivot = Vector2(100, 89)
			if j in [4, 5, 8]:
				taille.x = cos(TAU * u)
				if absf(taille.x) < .015:
					return true
			else:
				angle = (.44 if j == 6 else -.52) * sin(TAU * u)
		_:
			return false
	_poser(p, pivot, pivot + decal, taille, angle, 1.)
	return true


func _enseigne(p: DECOUPE.Piece):
	var u := clampf((temps - 1.225) / .401, 0., 1.)
	if u <= 0 or u >= 1.:
		_poser(p, p.cadre.position, p.cadre.position, Vector2.ONE, 0., 1.)
		return
	# Le cornet jongle avec ses trois boules et les rattrape une à une.
	var pied := Vector2(108.71, 92.58)
	_canvas.draw_set_transform(_cible.position + pied * _echelle, -.14 * sin(TAU * u), Vector2(.96739, .93671) * _echelle)
	var cone := PackedVector2Array([Vector2(-15, -32), Vector2(17, -32), Vector2(0, 0)])
	_canvas.draw_colored_polygon(cone, Color("ee9521"))
	_canvas.draw_colored_polygon(
		PackedVector2Array([Vector2(-15, -32), Vector2(4, -32), Vector2(0, -1)]), Color("ffdb00")
	)
	_repere()
	for j in 3:
		var retard: float = [.17, .0, .08][j]
		var v := clampf((u - retard) / .75, 0., 1.)
		var pos: Vector2 = [Vector2(8, -33), Vector2(0, -42), Vector2(-8, -32)][j]
		var teinte: Color = [Color("fff797"), Color("fffbec"), Color("ff527d")][j]
		var vol := 4. * v * (1. - v)
		var depart := pied + (pos * Vector2(.96739, .93671)).rotated(-.14 * sin(TAU * u))
		var sommet: Vector2 = [Vector2(39., -57.), Vector2(0, -86.), Vector2(-39., -57.)][j]
		var q := depart.lerp(pied + sommet, vol)
		var k: float = 1. + .14 * vol
		_canvas.draw_circle(q, (11.4 if j == 2 else 12.35) * k, teinte, true, -1, true)
		if vol > .05:
			_canvas.draw_circle(q - Vector2(4., 4.), 3.8, Color(Color.WHITE, .79 * vol), true, -1, true)
		if v > .77 and v < 1.:
			_eclat(q + Vector2(9. - j * 9., -11.), 6. * sin((v - .77) * PI / .23), OR, .23)


func _coeur(t: float):
	if t < .84 or t > 1.61:
		return
	var u := clampf((t - .86) / .73, 0., 1.)
	var c := Vector2(50. + 46. * u, 18. - 43. * u)
	var feuillage := cle.ends_with("-canopee")
	for j in 2:
		var pied := Vector2(32., 42.) if j == 0 else Vector2(72., 59.)
		if feuillage:
			pied += Vector2(20, 31)
		for i in 4:
			var v := clampf((u - .078 * i) / .42, 0., 1.)
			var q: Vector2 = pied.lerp(c, v) + Vector2((j * 2 - 1) * 7. * sin(v * PI), 0.)
			var rayon: float = (8. - i) * sin(PI * v)
			if rayon < .2:
				continue
			_canvas.draw_circle(q, rayon, MENTHE if feuillage else CREME, true, -1, true)
	var k: float = AssemblyMotion.sample(smoothstep(.22, .62, u)) * (1. - smoothstep(.72, 1., u))
	if k < .025:
		return
	var pts := PackedVector2Array()
	for i in 64:
		var a: float = TAU * i / 64
		var x: float = 16. * sin(a) * sin(a) * sin(a)
		var y: float = -13 * cos(a) + 5 * cos(2 * a) + 2 * cos(3 * a) + cos(4 * a)
		pts.append(Vector2(x, y).rotated(.105) * 1.69 * k)
	_lueur(c, 51. * k, Color("ff5486", .79))
	for couche in 3:
		var taille: float = [1.10, 1., .77][couche]
		var col: Color = [Color("ccacfa"), CREME, Color("ff5078")][couche]
		var bord := PackedVector2Array()
		for q in pts:
			bord.append(c + q * taille + Vector2(0, 2. if not couche else 0.))
		_canvas.draw_colored_polygon(bord, col)
	_canvas.draw_circle(c + Vector2(-10, -8) * k, 3.8 * k, Color("ffdeed"), true, -1, true)
	_eclat(c + Vector2(29, 3), 9. * k, OR)
	_eclat(c + Vector2(-29, -18), 7. * k, OR)


func _envol(t: float):
	for j in 3:
		var v := clampf((t - .79 - .082 * j) / .654, 0., 1.)
		if v <= 0 or v >= 1:
			continue
		var depart: Vector2 = [Vector2(38, 155), Vector2(88, 80), Vector2(66, 160)][j]
		var arrivee: Vector2 = [Vector2(-46, 38), Vector2(191, 29), Vector2(224, 103)][j]
		var sens: float = -1. if j == 0 else 1.
		var p := depart.lerp(arrivee, v) + Vector2(15. * sin(v * TAU), -31. * sin(v * PI) + 8. * sin(v * TAU * 1.6))
		var echelle: float = (1.03 if j == 1 else .82) * smoothstep(0, .27, v) * (1. - smoothstep(.70, 1., v))
		if echelle < .015:
			continue
		_lueur(p, 30 * echelle, Color("ffe590", .54))
		var couleur: Color = [Color("ffba26"), Color("53f3ff"), Color("ff76b3")][j]
		var angle: float = sens * (.35 + .63 * sin(v * PI * .54))
		for s in [-1, 1]:
			var antenne := p + Vector2(s * 5, -12).rotated(angle) * echelle
			_canvas.draw_line(p - Vector2(0, 5).rotated(angle) * echelle, antenne, ENCRE, echelle * 1.1, true)
			_canvas.draw_circle(antenne, 1.3 * echelle, ENCRE, true, -1, true)
			var largeur: float = (.19 + .81 * absf(sin(v * PI * 4.2))) * s
			for i in 2:
				var axe := Vector2(11 * largeur, -4) if not i else Vector2(7 * largeur, 7)
				var taille := Vector2(10.5, 8.) if not i else Vector2(7., 6.)
				var centre := p + (axe * echelle).rotated(angle)
				_canvas.draw_set_transform(
					_cible.position + centre * _echelle,
					angle + (-.46 if not i else .45) * s,
					Vector2(absf(largeur), 1.) * taille * _echelle * echelle / 12.
				)
				_canvas.draw_circle(Vector2.ZERO, 12., ENCRE, true, -1, true)
				_canvas.draw_circle(Vector2.ZERO, 10., CREME, true, -1, true)
				_canvas.draw_circle(Vector2.ZERO, 8.5, couleur, true, -1, true)
				_canvas.draw_circle(Vector2(3. * s, -3.), 2.75, CREME, true, -1, true)
		_repere()
		_canvas.draw_line(
			p - Vector2(0, 7).rotated(angle) * echelle,
			p + Vector2(0, 10).rotated(angle) * echelle,
			ENCRE,
			3.4 * echelle,
			true
		)


func _vent(t: float):
	var phase := smoothstep(.82, 1.49, t)
	var a: float = sin(PI * phase)
	if a < .01:
		return
	var moyeu := Vector2(100, 81.2)
	for j in 4:
		var angle := TAU * phase + j * PI / 2 - .80
		for i in 2:
			var points := PackedVector2Array()
			var tailles := PackedFloat32Array()
			var longueur := .96 if not i else .62
			for n in 26:
				var u: float = n / 25.
				var dir := Vector2.from_angle(angle - u * longueur * a)
				points.append(moyeu + dir * (99. + 8. * i - 6. * u))
				tailles.append((6.4 if not i else 2.) * a * sin(PI * pow(u, .63)))
			_bande(points, tailles, Color(CREME if j % 2 else CIEL, .92 * a))
	for j in 3:
		var u: float = clampf((t - .89 - j * .075) / .51, 0., 1.)
		if u <= 0 or u >= 1:
			continue
		var points := PackedVector2Array()
		var tailles := PackedFloat32Array()
		for i in 22:
			var f: float = i / 21.
			var x: float = lerpf(-51., 251., u) + 63. * (f - .5) * sin(PI * u)
			points.append(Vector2(x, 144. + j * 13. + 6. * sin(x * .025 + j * .84) - 25 * u))
			tailles.append((2.3 if j != 1 else 4.) * sin(f * PI) * sin(u * PI))
		_bande(points, tailles, Color(CREME, .76 * a))


func _projection(t: float):
	var u := clampf((t - .937) / .71, 0., 1.)
	if u <= 0 or u >= 1 or not astre:
		return
	var lentille := Vector2(160, 47)
	var cible := Vector2(266, 4 - 11 * u)
	var fin := 1. - smoothstep(.66, 1., u)
	var k := smoothstep(.0, .21, u) * fin
	var dir := (cible - lentille).normalized()
	var n := dir.orthogonal()
	_lueur(lentille, 41. * k, Color(OR, .82))
	for i in 3:
		var jaune := Color(CREME, k * .64) if i == 0 else Color(CIEL, .48 * k)
		var demi: float = [12., 8., 3.][i]
		var loin: float = [64., 39., 23.][i]
		var bout := lentille.lerp(cible, smoothstep(0., .26, u))
		if bout.distance_to(lentille) > .1:
			_canvas.draw_polygon(
				PackedVector2Array([lentille - n * demi, bout - n * loin, bout + n * loin, lentille + n * demi]),
				PackedColorArray([jaune, Color(CIEL, 0.), Color(CIEL, 0.), jaune])
			)
	_eclat(lentille, 14 * k, OR, .22)
	var q: float = AssemblyMotion.sample(smoothstep(.14, .46, u)) * fin
	if q < .01:
		return
	var taille := Vector2(118, 86) * q
	_lueur(cible, 87 * q, Color(CIEL, .82))
	_canvas.draw_texture_rect(astre, Rect2(cible - taille * .5, taille), false)
	for j in 5:
		var p := cible + Vector2.from_angle(.25 + j * .68) * Vector2(70, 50)
		var h: float = sin(PI * clampf((u - .23 - j * .058) / .42, 0., 1.))
		_eclat(p, (9. + j % 2 * 4) * h, OR, u)


# Le signal propre à chaque lieu complète le mouvement de son illustration.
func finale() -> void:
	if temps < .78:
		return
	var u := clampf((temps - .935) / .69, 0., 1.)
	var a := sin(PI * u)
	if u >= 1. and id != "veille-1":
		return
	match id:
		"port-3":
			_vapeur(Vector2(54, 81), u, 3)
		"port-4":
			for j in 3:
				var t := clampf((temps - .96 - j * .084) / .32, 0., 1.)
				_eclat([Vector2(42, 59), Vector2(89, 52), Vector2(134, 49)][j], 9. * sin(t * PI), CIEL, t * .43)
		"port-5":
			_floraison(Vector2(24, 166), u, Vector2(141, -13), Color("ff6a8c"))
		"port-6":
			_ciel(Vector2(122, 101), u, 39., OR)
		"port-7":
			_trainee(Vector2(59, 84), CIEL)
		"port-8":
			_orbite(Vector2(100, 67), Vector2(59, 13), u, CIEL)
		"port-9":
			_trainee(Vector2(98, 101), OR)
		"port-10":
			_coeur(temps)
		"port-11":
			_eclat(Vector2(146, 26), 13. * a, OR, TAU * u)
		"port-12":
			_horloge(u)
		"port-13":
			_orbite(Vector2(100, 87), Vector2(72, 21), u, OR)
		"port-14":
			_helice(u)
		"port-15":
			_pages(u)
		"port-16":
			_petales(Vector2(60, 97), u, Color("ff84b4"), 49.)
		"port-17":
			for i in 4:
				var v := clampf((temps - 1.024 - i * .075) / .33, 0., 1.)
				_eclat(Vector2(42 + i * 16, 187 - i * 3), 8. * sin(PI * v), OR, .4 * v)
		"port-18":
			_vapeur(Vector2(108, 64), clampf((temps - 1.153) / .49, 0., 1.), 2)
		"port-19":
			_envol(temps)
		"port-20":
			_musique(u)
		"ecume-1":
			_gouttes(Vector2(100, 110), u, 46., CIEL)
		"ecume-2":
			_eclat(Vector2(115, 45. - 29. * sin(PI * smoothstep(1.06, 1.57, temps))), 18. * a, CREME, .75 * u)
		"ecume-3":
			_gouttes(Vector2(100, 169), u, 104., Color("ffabda"))
		"ecume-5":
			_vague(u)
		"ecume-6":
			_gouttes(Vector2(135, 184), u, 64., CIEL)
		"alizes-1":
			_vent(temps)
		"alizes-2":
			_petales(Vector2(55, 147), u, OR, 44.)
		"alizes-3":
			_moisson(u)
		"alizes-4":
			_trainee(Vector2(72, 64), CREME)
		"alizes-5":
			_brise(u)
		"alizes-6":
			var vol := sin(PI * smoothstep(1.05, 1.59, temps))
			_lueur(Vector2(100. + 6. * vol, 138. - 19. * vol), 38. * a, Color(OR, a * .78))
			_eclat(Vector2(100. + 6. * vol, 146. - 19. * vol), 12. * a, OR)
		"petales-1":
			_floraison(Vector2(105, 107), u, Vector2(60, 0), Color("ff94af"))
		"petales-2":
			_petales(Vector2(100, 59), clampf((temps - 1.138) / .49, 0., 1.), CREME, 66.)
		"petales-3":
			_gouttes(Vector2(113, 131), u, 47., Color("ff4066"))
		"petales-4":
			_pollen(u)
		"petales-5":
			_petales(Vector2(135, 88), u, Color("ff658e"), 55.)
		"petales-6":
			_floraison(Vector2(43, 138), u, Vector2(115, -9), Color("e481ff"))
		"veille-1":
			_projection(temps)
		"veille-2":
			_ciel(Vector2(103, 69), u, 71., CIEL)
		"veille-3":
			_constellation(u)
		"veille-4":
			_prisme(u)
		"veille-5":
			_ciel(Vector2(120, 74), u, 54., Color("ffcf55"))
		"veille-6":
			_orbite(Vector2(100, 87), Vector2(96, 44), u, CREME)


func _vapeur(source: Vector2, u: float, nombre: int):
	for j in nombre:
		var pts := PackedVector2Array()
		var largeurs := PackedFloat32Array()
		var a := sin(PI * u)
		if a < .02:
			return
		for i in 22:
			var v := i / 21.
			var x := sin(v * TAU * 1.1 - TAU * u + j * .4) * 6. + v * v * 14.
			pts.append(source + Vector2(x + (j - .5) * 17., -v * (41. + 9. * (j % 2)) * smoothstep(.0, .37, u)))
			largeurs.append(a * 5. * sin(PI * pow(v, .64)))
		_bande(pts, largeurs, Color(CREME, .94 * a))


func _floraison(source: Vector2, u: float, largeur: Vector2, couleur: Color):
	for j in 5:
		var phase := clampf((u - j * .098) / .59, 0., 1.)
		var k := sin(phase * PI)
		if k < .04:
			continue
		var point := source + largeur * (j / 4.) - Vector2(0, phase * (36. + 17. * (j % 2)))
		for i in 5:
			var pos := point + Vector2.from_angle(i * TAU / 5. + phase) * k * 6.
			_canvas.draw_circle(pos, 4.7 * k, couleur if j % 2 else CREME, true, -1, true)
		_canvas.draw_circle(point, 4. * k, OR, true, -1, true)
		_eclat(point + Vector2(7, -9), 6. * k, CREME)


func _ciel(source: Vector2, u: float, rayon: float, couleur: Color):
	for i in 7:
		var v := clampf((u - i * .062) / .62, 0., 1.)
		var point := source - Vector2.from_angle(i * .45 + .19) * rayon * (.73 + .36 * v)
		_eclat(point, (7. + i % 3 * 3.) * sin(v * PI), couleur, v * .4)


func _trainee(source: Vector2, couleur: Color):
	var fin := smoothstep(1.02, 1.58, temps)
	if fin <= 0. or fin >= 1.:
		return
	for j in range(3, 14):
		var t := fin - j * .027
		if t <= 0.:
			break
		var point := source + _vol(t)
		_canvas.draw_circle(point, 3.8 * sin(PI * fin) * (1. - j / 14.), couleur, true, -1, true)


func _orbite(source: Vector2, rayons: Vector2, u: float, couleur: Color):
	for j in 2:
		var a := sin(PI * u)
		if a < .01:
			return
		var phase := TAU * u + j * PI
		var point := source + Vector2.from_angle(phase) * rayons
		_eclat(point, 11. * a, couleur, u)
		for i in 24:
			var suivant := source + Vector2.from_angle(phase - (i + 1) * .059) * rayons
			_canvas.draw_line(point, suivant, Color(couleur, (1. - i / 24.) * a), 3. * a, true)
			point = suivant


func _horloge(u: float):
	if u <= 0. or u >= 1.:
		return
	var pivot := Vector2(97, 96)
	var phase := smoothstep(.0, 1., u)
	_canvas.draw_circle(pivot, 13., CREME, true, -1, true)
	for j in 2:
		var angle := (-PI * .5 if j == 0 else .44) + TAU * phase * (2. - j)
		_canvas.draw_line(pivot, pivot + Vector2.from_angle(angle) * (10. - j * 3.), ENCRE, 2.1, true)
	_canvas.draw_circle(pivot, 2.7, Color("ff4066"), true, -1, true)
	_eclat(pivot + Vector2(12, -15), 11. * sin(PI * u), OR, .25 * u)


func _helice(u: float):
	for j in 16:
		var h := clampf((u - j * .022) / .63, 0., 1.)
		var k := sin(h * PI)
		if k < .025:
			continue
		var centre := Vector2(138, 162) if cle.ends_with("-canopee") else Vector2(100, 134)
		centre.y -= j * 5. + 37. * h
		var d := Vector2(21. * cos(j * .49 - TAU * u), 0)
		_canvas.draw_line(centre - d, centre + d, Color(CREME, k * .83), 1.6, true)
		_canvas.draw_circle(centre + d, 3.8 * k, OR, true, -1, true)
		_canvas.draw_circle(centre - d, 3.8 * k, CIEL, true, -1, true)


func _pages(u: float):
	for i in 3:
		var k := clampf((u - i * .14) / .68, 0., 1.)
		var a := sin(PI * k)
		if a < .01:
			continue
		var pli := Vector2(100, 117)
		var bout := pli + Vector2(75. * cos(PI * k), -15. - 53. * a)
		var p := PackedVector2Array([pli, bout, bout - Vector2(0, 41), pli - Vector2(0, 45)])
		if absf(bout.x - pli.x) > .6:
			_canvas.draw_colored_polygon(p, Color(CREME if i % 2 else CIEL, a))
		_eclat(bout - Vector2(0, 41), 8. * a, OR, .23)


func _petales(source: Vector2, u: float, couleur: Color, largeur: float):
	for i in 11:
		var v := clampf((u - (i % 4) * .073) / .77, 0., 1.)
		var a := sin(v * PI)
		if a < .025:
			continue
		var point := source + Vector2(cos(i * 3.82) * largeur * v, (-36. - (i % 3) * 15.) * a + 11. * v)
		var dir := Vector2.from_angle(v * TAU + i * .74)
		_canvas.draw_line(point - dir * 3. * a, point + dir * 3. * a, couleur, 5. * a, true)
		_canvas.draw_circle(point + dir * 3. * a, 2.5 * a, couleur, true, -1, true)
		_canvas.draw_circle(point - dir * 3. * a, 2.5 * a, CREME, true, -1, true)


func _musique(u: float):
	for j in 4:
		var v := clampf((u - .086 * j) / .73, 0., 1.)
		var a := sin(PI * v)
		if a < .01:
			continue
		var p := Vector2(100. + (-1. if j % 2 else 1.) * (24. + 43. * v + j * 4.), 112. - v * 65.)
		var d := Vector2.from_angle(-1.46 + .33 * sin(TAU * v)) * 22. * a
		var col: Color = [OR, Color("ff71ae"), CIEL, CREME][j]
		_canvas.draw_circle(p, 6. * a, col, true, -1, true)
		_canvas.draw_line(p + Vector2.RIGHT * 4. * a, p + d + Vector2.RIGHT * 4. * a, col, 3.1 * a, true)
		_canvas.draw_line(p + d + Vector2.RIGHT * 3. * a, p + d + Vector2(13, 5) * a, col, 5. * a, true)


func _gouttes(source: Vector2, u: float, largeur: float, teinte: Color):
	for j in 14:
		var v := clampf((u - (j % 5) * .069) / .72, 0., 1.)
		var a := sin(PI * v)
		if a < .03:
			continue
		var p := (
			source
			+ Vector2(
				(1. if j % 2 else -1.) * largeur * (.27 + .11 * (j % 7)) * v, -4. * v * (1. - v) * (19. + 12. * (j % 4))
			)
		)
		var r := (2.7 + j % 4) * a
		_canvas.draw_circle(p, r, teinte, true, -1, true)
		_canvas.draw_circle(p - Vector2(.23, .27) * r, r * .41, CREME, true, -1, true)


func _vague(u: float):
	for j in 17:
		var v := clampf((u - j * .02) / .67, 0., 1.)
		var q := Vector2(65, 84) + Vector2.from_angle(v * TAU - PI) * Vector2(60, 41) * (1. - v)
		_canvas.draw_circle(q, (9. - j * .42) * sin(PI * v), CIEL if j > 4 else CREME, true, -1, true)


func _moisson(u: float):
	for j in 16:
		var v := clampf((u - .051 * (j % 8)) / .59, 0., 1.)
		var p := Vector2(100. + (1. if j % 2 else -1.) * 51. * v, 104. - 41. * v - 55. * sin(v * PI))
		_eclat(p, 6.6 * sin(v * PI), OR, v * .83)


func _brise(u: float):
	for j in 3:
		var v := clampf((u - .12 * j) / .73, 0., 1.)
		var p := Vector2(-13. + 225. * v, 36. + j * 14. + sin(TAU * v) * 7.)
		_canvas.draw_line(p, p + Vector2.RIGHT * 45. * sin(PI * v), Color(CREME, sin(PI * v)), 2.8, true)


func _pollen(u: float):
	for j in 6:
		var a := sin(PI * u)
		if a < .01:
			continue
		var p := Vector2(106, 88) + Vector2.from_angle(j * PI / 3. + u) * (20. + 59. * u)
		var contour := PackedVector2Array()
		for i in 7:
			contour.append(p + Vector2.from_angle(i * PI / 3.) * 10. * a)
		_canvas.draw_polyline(contour, Color(OR, a), 2.6, true)


func _constellation(u: float):
	var points := [
		Vector2(51, 76), Vector2(70, 76), Vector2(92, 67), Vector2(113, 78), Vector2(132, 69), Vector2(103, 96)
	]
	for i in range(1, points.size()):
		var h := clampf((u - .116 * (i - 1)) / .21, 0., 1.)
		var courant: Vector2 = points[i - 1].lerp(points[i], h)
		var a := smoothstep(.0, .12, u) * (1. - smoothstep(.77, 1., u))
		_canvas.draw_line(points[i - 1], courant, Color(CREME, a), 1.7, true)
		_eclat(courant, 9. * a * h, OR, .3)


func _prisme(u: float):
	var point := Vector2(104, 63)
	for i in 5:
		var bord := point + Vector2.from_angle(-2.51 + .46 * i) * 74. * sin(PI * u)
		var col: Color = [Color("ff527d"), OR, CREME, CIEL, Color("976aff")][i]
		_canvas.draw_line(point, bord, Color(col, .9 * sin(PI * u)), 4.5, true)
		_eclat(bord, 8. * sin(PI * u), col, u)
