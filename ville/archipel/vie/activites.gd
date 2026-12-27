extends RefCounted
## Petites scènes locales. Chaque point est ancré au dessin du lieu, de sorte
## que la lumière et les accessoires restent alignés pendant les zooms.
const DETAIL := preload("res://ville/archipel/vie/paysage.gd")
const ENCRE := Color("061763")
const OR := Color("ffdd19")
const PAPILLONS := [Color("ffbf16"), Color("33e6ff"), Color("ff629e")]
const REFLETS := {
	"port-5": Vector2(78, 93),
	"port-15": Vector2(77, 57),
	"port-17": Vector2(141, 136),
	"ecume-1": Vector2(90, 86),
	"ecume-2": Vector2(108, 53),
	"ecume-3": Vector2(93, 92),
	"ecume-4": Vector2(108, 79),
	"ecume-5": Vector2(74, 76),
	"alizes-2": Vector2(148, 130),
	"alizes-3": Vector2(70, 98),
	"alizes-4": Vector2(146, 144),
	"petales-1": Vector2(135, 116),
	"petales-3": Vector2(76, 120),
	"petales-5": Vector2(78, 75),
	"veille-2": Vector2(99, 64),
	"veille-3": Vector2(100, 83),
	"veille-4": Vector2(51, 99),
	"veille-5": Vector2(107, 83)
}


static func dessiner(c: CanvasItem, d: Dictionary, t: float) -> void:
	var r: Rect2 = d.cadre
	var k := r.size.x / 200.
	var id: String = d.id
	c.draw_set_transform(r.position, 0., Vector2.ONE * k)
	match id:
		"port-1":
			lanterne(c, t, Vector2(100, 66))
			DETAIL.eclat(c, Vector2(98, 14), 7. * maxf(0., sin(1.9 * t)) ** 7)
		"port-2":
			_vapeur(c, Vector2(106, 114), t, 3, 24.)
		"port-4":
			for i in 3:
				DETAIL.eclat(c, Vector2(55 + 40 * i, 148), 6. * maxf(0., cos(3. * t - i)) ** 4, Color("79faff"))
		"port-8":
			c.draw_set_transform(r.get_center() - Vector2(0, 16 * k), 0., Vector2(k, k * .26))
			c.draw_arc(Vector2.ZERO, 39., t * 3., t * 3. + 1.45, 12, Color("89f9ff"), 5., true)
		"port-10":
			if not d.cle.ends_with("-canopee"):
				_fumee(c, Vector2(32, 42), t)
				_fumee(c, Vector2(72, 58), t + 1.63)
		"port-12":
			_horloge(c, t)
		"port-13":
			if d.cle.ends_with("-construit"):
				_orbite(c, Vector2(100, 77), Vector2(53, 14), t * 1.58, OR)
				_orbite(c, Vector2(100, 121), Vector2(63, 13), -t * 1.26, Color("39f4ff"))
			else:
				DETAIL.eclat(c, Vector2(96, 32), maxf(0., sin(t * 1.8)) ** 5 * 10.)
		"port-14":
			if d.cle.ends_with("-construit"):
				var u := fposmod(t * .54, 1.)
				var pt := Vector2(83, 69).bezier_interpolate(Vector2(83, 94), Vector2(117, 94), Vector2(117, 121), u)
				for x: float in [pt.x, 200. - pt.x]:
					c.draw_circle(Vector2(x, pt.y), 5. * sin(PI * u), Color.WHITE, true, -1, true)
		"port-18":
			_vapeur(c, Vector2(112, 60), t, 2, 58.)
		"port-19":
			_papillons(c, r, t)
		"port-20":
			_musique(c, t)
		_:
			if id in REFLETS:
				var scintillement := maxf(0., cos(t * .91 + float(id.hash() % 113))) ** 17
				DETAIL.eclat(c, REFLETS[id], 15. * scintillement)
	c.draw_set_transform(Vector2.ZERO)


## Même mouvement dans le port et dans la baie. Chaque scène place sa lentille
## au centre des vitres et choisit la portée en fonction du panorama.
static func lanterne(c: CanvasItem, t: float, source: Vector2, portee := 176., intensite := 1.) -> void:
	var tour := t * .95 + .31
	var face := sin(tour)
	var flamme := source + Vector2(16 * cos(tour), 0)
	var force := .68 + .29 * face
	# La lentille tourne dans la lanterne. La portée du faisceau se raccourcit
	# quand il passe face à la caméra, le coeur prend alors le relais.
	for sens: float in [1., -1.]:
		var cote := cos(tour) * sens
		var puissance := smoothstep(.07, .51, absf(cote)) * (.74 + .26 * face * sens)
		if puissance < .005:
			continue
		var bord := source + Vector2(21. * signf(cote), 0.)
		var loin := bord + Vector2(176. * cote, 37. * face * sens) * (portee / 176.)
		var largeur := Vector2(0, 20. + 18. * absf(cote))
		puissance *= intensite
		_faisceau(c, bord, loin, largeur, puissance * .31)
		_faisceau(c, bord, loin, largeur * .57, puissance * .38)
		_faisceau(c, bord, loin, largeur * .12, puissance * .42)
	for i in 6:
		c.draw_circle(flamme, 33. - i * 4.4, Color(1., .89, .32, force * (.04 + i * .017)), true, -1, true)
	c.draw_circle(flamme, 5. + force * 2., Color(1., 1., .82, force), true, -1, true)
	DETAIL.eclat(c, flamme, 3. + 7. * maxf(0., face) ** 12)


static func _faisceau(c: CanvasItem, depart: Vector2, fin: Vector2, v: Vector2, alpha: float) -> void:
	var ouverture := v * .22
	var chaud := Color(1., .95, .49, alpha)
	var air := Color(1., .99, .84, 0.)
	c.draw_polygon(
		PackedVector2Array([depart - ouverture, depart + ouverture, fin + v, fin - v]),
		PackedColorArray([chaud, chaud, air, air])
	)


static func _vapeur(c: CanvasItem, source: Vector2, t: float, nombre: int, h: float) -> void:
	for i in nombre:
		var u := fposmod(t * .45 + .36 * i, 1.)
		var pts := PackedVector2Array()
		for j in 15:
			var v := j / 14.
			var x := 5. * sin(v * 5.8 - t * 3.4 + i) + v * v * 12. + (i - (nombre - 1) * .5) * 17.
			pts.append(source + Vector2(x, -h * (v * .72 + .46 * u)))
		c.draw_polyline(pts, Color(1., .98, .91, .85 * sin(PI * u)), 3.7, true)


static func _fumee(c: CanvasItem, source: Vector2, t: float) -> void:
	for i in 5:
		var u := fposmod(t * .38 + i * .2, 1.)
		var p := source + Vector2(42. * u * u + 5. * sin(u * 9. + t), -6. - 83. * u)
		var rayon := 6. + 16. * u
		c.draw_circle(p, rayon, Color(.81, .94, 1., .74 * (1. - u)), true, -1, true)
		c.draw_circle(p - Vector2(3, 3), rayon * .74, Color(1, 1, 1, .82 * (1. - u)), true, -1, true)


static func _horloge(c: CanvasItem, t: float) -> void:
	var centre := Vector2(97, 96)
	c.draw_circle(centre, 13., Color("fffbed"), true, -1, true)
	c.draw_line(centre, centre + Vector2.UP.rotated(1.98 + t * .042) * 7.5, ENCRE, 3.1, true)
	c.draw_line(centre, centre + Vector2.UP.rotated(t * .504) * 11., ENCRE, 2.4, true)
	c.draw_circle(centre, 2.8, Color("ff527d"), true, -1, true)


static func _orbite(c: CanvasItem, p: Vector2, r: Vector2, a: float, couleur: Color) -> void:
	var force := smoothstep(-.92, -.27, sin(a))
	for i in 6:
		var pt := p + r * Vector2.from_angle(a - .042 * i)
		c.draw_circle(pt, (5.2 - .74 * i) * force, couleur, true, -1, true)
	DETAIL.eclat(c, p + r * Vector2.from_angle(a), 6. * force)


static func _musique(c: CanvasItem, t: float) -> void:
	for i in 2:
		var u := fposmod(t * .51 + .5 * i, 1.)
		var p := Vector2(51. + 79 * i + 11 * sin(u * 6. + i), 114. - 65 * u)
		var couleur := Color(OR if i == 0 else Color("21ebff"), sin(u * PI))
		c.draw_circle(p, 5., couleur, true, -1, true)
		c.draw_polyline(
			PackedVector2Array([p + Vector2(3, 0), p + Vector2(3, -16), p + Vector2(11, -12)]), couleur, 3., true
		)


static func _papillons(c: CanvasItem, r: Rect2, t: float) -> void:
	for i in 3:
		var a := t * (1.15 + .22 * i) + i * 2.7
		var vol := smoothstep(-.8, .4, sin(.61 * t + 2. * i))
		var p := Vector2(30. + 36 * i, 111. - 24 * i) + Vector2(34. * cos(a), 18. * sin(2.2 * a) - 22.) * vol
		var k := r.size.x / 200. * (.7 + .24 * vol)
		var angle := sin(a) * .58
		var base := Transform2D(angle, Vector2.ONE * k, 0., r.position + p * r.size.x / 200.)
		var ouverture := .21 + .79 * absf(sin(t * (8. + i)))
		for cote: float in [-1., 1.]:
			var aile := Transform2D(cote * .55, Vector2(ouverture * .72, 1.), 0., Vector2(cote * ouverture * 5., -2))
			c.draw_set_transform_matrix(base * aile)
			c.draw_circle(Vector2.ZERO, 7.8, ENCRE, true, -1, true)
			c.draw_circle(Vector2.ZERO, 6.6, PAPILLONS[i], true, -1, true)
			c.draw_circle(Vector2(0, -3.6), 1.8, Color.WHITE, true, -1, true)
		c.draw_set_transform_matrix(base)
		c.draw_line(Vector2(0, 4), Vector2(0, -5), ENCRE, 2.3, true)
