extends "res://ville/archipel/chantier/finales.gd"

var vaisseau: Texture2D
var cabine: Image


func preparer() -> void:
	cabine = Image.new()
	var coque: String = PACK.svg["decor/navette-0"]
	var pilote: String = PACK.svg["decor/pilote-0"]
	var casque := pilote.split("</defs>")[1].trim_suffix("</svg>")
	var defs := pilote.split("<defs>")[1].split("</defs>")[0]
	coque = coque.replace("</defs>", defs + "</defs>")
	var vitre := coque.find("M65 45C70")
	var index := coque.rfind("<path", vitre)
	coque = coque.insert(index, '<g transform="translate(95 5) scale(.46)">' + casque + "</g>")
	cabine.load_svg_from_string(coque, 480. / 2352.)
	cabine.fix_alpha_edges()
	cabine.generate_mipmaps()


func installer(planete: Texture2D) -> void:
	super.installer(planete)
	vaisseau = ImageTexture.create_from_image(cabine)
	cabine = null
	contraste = .81
	filtre.set_shader_parameter("livraison", true)


func assembler() -> void:
	for p in pieces:
		_livrer(p)


func derriere() -> void:
	_rayon(temps)


func acteurs() -> void:
	_astronef(temps)


func _navette(t: float) -> Vector2:
	var arrivee := 1. - pow(1. - clampf((t + .04) / .31, 0., 1.), 2.7)
	var depart := pow(clampf((t - .97) / .45, 0., 1.), 2.65)
	var x: float = lerpf(-138., 100., arrivee) + 234. * depart + sin((t - .21) * TAU * 1.3) * 19.
	var y: float = limites.position.y - 38. + sin(t * TAU * 2.1) * 4. - 36. * (1. - arrivee) - 44. * depart
	return Vector2(100. + (x - 100.) * direction, y)


func _livrer(p: DECOUPE.Piece):
	var debut := .156 + p.debut * .748
	var u := clampf((temps - debut) / .305, 0., 1.)
	if u <= 0:
		return
	if u >= 1:
		_fixe(p)
		return
	var f := AssemblyMotion.sample(u)
	var base := p.cadre.get_center()
	var depart := _navette(debut) + Vector2(0, 21)
	var cible := base.lerp(depart, (1. - f) * .87)
	if f < 1.:
		cible.y = lerpf(depart.y, base.y, .44 * smoothstep(0., .70, u) + .56 * f)
	else:
		cible.y = lerpf(depart.y, base.y, 1. + (f - 1.) * .39)
	var k := lerpf(minf(.64, 28. / maxf(p.cadre.size.x, p.cadre.size.y)), 1., smoothstep(.04, .77, u))
	_poser(p, base, cible, Vector2.ONE * k, (base.x - 100.) * .003 * (1. - f), smoothstep(0., .19, u))


func _rayon(t: float):
	var a := smoothstep(.075, .236, t) * (1. - smoothstep(.89, 1.085, t))
	if a <= 0:
		return
	var v := _navette(t) + Vector2(0, 12.)
	var bas := Vector2(100, limites.end.y - 4)
	var portee := limites.size.x * .62 + 6.
	var teint := Color("3bf9ff")
	_lueur(bas, 109., Color(teint, .31 * a))
	for i in 4:
		var haut := 22. - i * 4.5
		var fin := portee * (1. - .21 * i)
		var p := PackedVector2Array(
			[v + Vector2(-haut, 0), bas + Vector2(-fin, 0), bas + Vector2(fin, 0), v + Vector2(haut, 0)]
		)
		_canvas.draw_polygon(
			p,
			PackedColorArray([Color(teint, a * .51), Color(teint, a * .12), Color(teint, a * .12), Color(teint, a * .51)])
		)
	for s in [-1, 1]:
		var depart := v + Vector2(22 * s, 0)
		var fin := bas + Vector2(s * portee, 0)
		_canvas.draw_line(depart, fin, Color(MENTHE, a * .67), 1.33, true)
		for j in 3:
			var progress := fposmod(t * 1.7 + j * .333, 1.)
			var milieu := depart.lerp(fin, progress)
			var dir := depart.direction_to(fin)
			_canvas.draw_line(milieu - dir * 10., milieu + dir * 6., Color(CREME, a * sin(PI * progress)), 2.68, true)


func _astronef(t: float):
	if t < 0 or t > 1.45:
		return
	var v := _navette(t)
	var presence := smoothstep(-.02, .16, t) * (1. - smoothstep(1.06, 1.38, t))
	var moteur: float = 1. - smoothstep(.08, .25, t) + smoothstep(.98, 1.33, t)
	var angle: float = (
		.22 * (1. - smoothstep(.0, .24, t)) - .37 * smoothstep(.98, 1.35, t) + .064 * cos((t - .21) * TAU * 1.3)
	)
	angle *= direction
	var k := presence * (.97 - .32 * moteur)
	if k < .003:
		return
	var rayon := smoothstep(.08, .21, t) * (1. - smoothstep(.88, 1.08, t))
	if rayon > 0.:
		_lueur(v + Vector2(0, 17), 37., Color(MENTHE, rayon * .92))
		for j in 4:
			var u := fposmod(t * 2.7 + j * .25, 1.)
			var p := v.lerp(Vector2(100, limites.end.y), u * u)
			var portee := lerpf(14., limites.size.x * .56, u * u)
			var c := Color(CIEL, rayon * pow(1. - u, 2) * .82)
			_canvas.draw_line(p - Vector2(portee, 0), p + Vector2(portee, 0), c, 1.56, true)
	for j in 3:
		if moteur < .01:
			continue
		var f := v + Vector2(-27. * direction, -5. + 6 * j).rotated(angle) * k
		var g := f + Vector2(-direction, 0.).rotated(angle * .60) * k * (55. + j % 2 * 36.) * moteur
		_canvas.draw_line(f, g, Color(CIEL, .48), 3.7, true)
		_canvas.draw_line(f, g, CREME, 1.25, true)
	_canvas.draw_set_transform(_cible.position + v * _echelle, angle, Vector2(direction, 1.) * _echelle * k)
	_canvas.draw_texture_rect(vaisseau, Rect2(-55, -25.2, 110, 50.4), false)
	_repere()
	_eclat(v + Vector2(-17, 15) * k, 8. * rayon, CIEL, .3)
	_eclat(v + Vector2(21, 15) * k, 6. * rayon, CIEL, .3)
