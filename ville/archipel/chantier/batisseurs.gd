extends "res://ville/archipel/chantier/finales.gd"
const OUVRIER := preload("res://ville/archipel/chantier/pilotes.gd")
const DEPOT := .615
const POSE := .235
const IMPACT := DEPOT + POSE * AssemblyMotion.IMPACT
const BRAVO := 1.075

var pilote: OUVRIER
var indices: Array
var toit: Rect2
var crochets: PackedVector2Array
var course: float


func preparer() -> void:
	# La toiture emporte ses fenêtres et ses garnitures, mais pas les
	# ornements qui s'animent après la pose.
	if id == "port-2":
		indices = range(11, 18)
		course = 36.
	elif id == "port-6":
		if cle.ends_with("-construit"):
			indices = [5, 8]
		else:
			indices = []
			for i in pieces.size():
				if pieces[i].mouvement == P.TOIT:
					indices.append(i)
		course = 39.
	elif id in ["port-18", "ecume-4"]:
		indices = range(pieces.size() - 10, pieces.size() - 1)
		course = 56.
	else:
		var debut: int = P.MAISONS[id][0].size()
		indices = range(debut + 3, debut + 7)
		if id in ["port-16", "alizes-5", "petales-2", "petales-5"]:
			indices.append(debut + 7)
		if id == "alizes-2":
			indices.append_array([7, 8])
		course = 58.
	toit = pieces[indices.front()].cadre
	for i in indices:
		toit = toit.merge(pieces[i].cadre)
	# Points de fixation sur la matière opaque de chaque toiture.
	for droite in [false, true]:
		var bord: Vector2 = _bord(pieces[indices.front()], droite, .48)
		for j in indices.slice(1):
			var q: Vector2 = _bord(pieces[j], droite, .48)
			if (droite and q.x > bord.x) or (not droite and q.x < bord.x):
				bord = q
		crochets.append(bord.move_toward(toit.get_center(), 5.))
	if id == "port-2":
		crochets[0] = Vector2(25, 88)
		crochets[1] = Vector2(187, 86)


func installer(planete: Texture2D) -> void:
	super.installer(planete)
	ambiance = Color("050f39")
	pilote = OUVRIER.new()
	filtre.set_shader_parameter("reflet", true)


func _levage(t: float) -> Transform2D:
	var u := smoothstep(.20, .567, t)
	var f := AssemblyMotion.sample(clampf((t - DEPOT) / POSE, 0., 1.))
	var bas := 189. - toit.end.y
	var balancement := sin(TAU * u)
	var decal := Vector2(4. * balancement, lerpf(bas, -course, u) + course * f)
	var k := .84 + .16 * AssemblyMotion.sample(clampf((t - .05) / .21, 0., 1.))
	return Transform2D(.056 * balancement, Vector2.ONE * k, 0., toit.get_center() + decal)


# La toile se replie dans le sens des rayures. Chaque bande reste jointive.
func _store(p: DECOUPE.Piece):
	var r := p.cadre
	var pivot := Vector2(r.get_center().x, r.position.y)
	var u := clampf((temps - .872 - (pivot.x - 44.) * .0018) / .202, 0., 1.)
	var retrait := .187 * sin(PI * u)
	var axe := Vector2(-.592 * retrait, 1. - retrait)
	var pose := Transform2D(Vector2.RIGHT * _echelle, axe * _echelle, _cible.position + pivot * _echelle)
	_canvas.draw_set_transform_matrix(pose)
	_canvas.draw_texture_rect(p.texture, Rect2(r.position - pivot, r.size), false)
	_repere()


func assembler() -> void:
	var t := temps
	var prise := _levage(t)
	var pied := Vector2(100, limites.end.y)
	var levee := smoothstep(.29, .682, t)
	var pose := AssemblyMotion.sample(clampf((t - .36) / .47, 0., 1.))
	var hauteur := .03 + .74 * levee + .23 * pose
	hauteur -= .034 * exp(-pow((t - IMPACT) / .035, 2.))
	for j in pieces.size():
		var p := pieces[j]
		if j in indices:
			if t >= DEPOT + POSE:
				if id == "port-2" and p.mouvement == P.STORE:
					_store(p)
				else:
					_fixe(p)
				continue
			var u := clampf((t - .013 - .009 * (j - indices.front())) / .137, 0., 1.)
			var reste := 1. - AssemblyMotion.sample(u)
			var decal := Vector2((p.cadre.get_center().x - 100.) * .62, -16.) * reste
			_poser(p, toit.get_center(), prise * decal, prise.get_scale(), prise.get_rotation(), smoothstep(0., .5, u))
		elif p.mouvement == P.MUR or (id == "port-2" and j == 1):
			_poser(p, pied, pied, Vector2(1., hauteur), 0., smoothstep(.265, .33, t))
		elif id == "alizes-5" and j == 1:
			# Fixer la manche à air après son mât.
			if t > .75:
				_piece(p)
		elif p.mouvement in [P.POUSSE, P.FLEUR, P.PENDULE, P.LUMIERE]:
			_piece(p)
		else:
			var depart := maxf(.441 + .012 * mini(j, 6), p.debut)
			if p.mouvement == P.HAUT:
				depart = .61
			if id == "port-2":
				depart = .389 if j == 2 else .461
			var u := clampf((t - depart) / .245, 0., 1.)
			var pivot := p.cadre.get_center()
			var depart_piece := (
				Vector2(0, 20) if p.mouvement == P.BAS else Vector2(-51 if p.mouvement == P.GAUCHE else 51, -9)
			)
			var reste := 1. - AssemblyMotion.sample(u)
			_poser(
				p,
				pivot,
				pivot + depart_piece * reste,
				Vector2.ONE * (1. - .21 * reste),
				reste * depart_piece.x * .003,
				smoothstep(0., .33, u)
			)


func derriere() -> void:
	var intensite := smoothstep(.03, .24, temps) * (1. - smoothstep(.77, 1.29, temps))
	_lueur(Vector2(100, 109), 151., Color("3b9eff", .56 * intensite))
	_poussiere()


func _elingue(main: Vector2, fixation: Vector2, t: float):
	var fil := smoothstep(.09, .19, t) * (1. - smoothstep(IMPACT, .89, t))
	if fil < .017:
		return
	var bout := main.lerp(fixation, fil)
	var mou := sin(fil * PI) * 7.
	var cordon := PackedVector2Array([main, main.lerp(bout, .5) + Vector2(0, mou), bout])
	_canvas.draw_polyline(cordon, Color("07164c"), 4.3, true)
	_canvas.draw_polyline(cordon, Color("8cd6ff"), 2.2, true)
	_canvas.draw_polyline(cordon, Color("e9ffff"), .89, true)
	var axe := main.direction_to(bout)
	_canvas.draw_line(bout - axe * 9., bout, Color("042f7c"), 4.6, true)
	_canvas.draw_line(bout - axe * 8., bout - axe * 5.7, CIEL, 4.7, true)
	var r := smoothstep(.0, .44, fil)
	_canvas.draw_circle(bout, 5.6 * r, Color("172054"), true, -1, true)
	_canvas.draw_circle(bout, 4.6 * r, Color("ff9111"), true, -1, true)
	_canvas.draw_circle(bout - Vector2(.6, .9), 3.7 * r, OR, true, -1, true)
	_canvas.draw_circle(bout, 1.8 * r, Color("203d84"), true, -1, true)
	_eclat(bout, 6. * sin(PI * smoothstep(.166, .326, t)), OR, .24)


func _equipe(cote: int, t: float):
	var filin := crochets[0 if cote < 0 else 1]
	var fixation := _levage(t) * (filin - toit.get_center())
	var arrivee := smoothstep(-.018, .199, t)
	var effort := sin(smoothstep(.19, .62, t) * PI)
	var salut := smoothstep(.88, BRAVO, t)
	var depart := smoothstep(1.154, 1.578, t)
	var distance := maxf(0., t - 1.11)
	var saut := sin(PI * clampf(distance / .253, 0., 1.))
	var taille := .536 * smoothstep(-.004, .126, t) * (1. - smoothstep(1.31, 1.545, t))
	if taille <= .002:
		return
	var traction := smoothstep(.35, .545, t) * (1. - smoothstep(.699, .795, t))
	var pos := fixation + Vector2(cote * (44. + 6. * effort - 6. * traction), -38. - effort * 10. + traction * 7.)
	if id == "port-2" and cote < 0:
		pos.x += 5. * traction
	pos += Vector2(cote * (72. + variation * 18.), -62. + cote * variation * 30.) * (1. - arrivee)
	pos.y += sin(18. * t + cote * .71) * 1.6
	var haut := limites.position.y - 29.
	pos = pos.lerp(Vector2(100. + cote * 54. * taille, haut), salut)
	pos.y -= sin(salut * PI) * 10.
	pos += Vector2(cote * (depart * 192. + 7. * saut), -saut * 11. + 18. * sin(PI * depart) - 12. * depart)
	var bras := smoothstep(.856, 1.05, t) * (1. - smoothstep(1.18, 1.40, t))
	var inclinaison := .56 * (1. - arrivee) - .16 * effort + .19 * sin(salut * PI) - .45 * depart
	var rotation: float = cote * (inclinaison - .18 * saut)
	var base := Transform2D(rotation, Vector2(cote * taille, taille), 0., pos)
	var gant := Vector2(-41, 15).lerp(Vector2(-49, -21), bras)
	var flamme := .76 + .88 * effort - .40 * salut + .97 * depart + .64 * saut
	_elingue(base * gant, fixation, t)
	var reacteur := base * Vector2(29, 36)
	_lueur(reacteur, taille * 43., Color(CIEL, flamme * .49))
	var repere := Transform2D(0., Vector2.ONE * _echelle, 0., _cible.position)
	pilote.dessiner(_canvas, repere * base, gant, t, cote, inclinaison, flamme, effort, bras)
	_repere()


func acteurs() -> void:
	for cote in [-1, 1]:
		_equipe(cote, temps)
		var jonction := Vector2(100. + cote * 74., toit.end.y - 7.)
		_etincelles(jonction, temps - IMPACT)
		_eclat(jonction, 8. * sin(PI * smoothstep(IMPACT - .017, IMPACT + .19, temps)), OR, .31)
	var contact := Vector2(100., limites.position.y - 40.)
	var tape := smoothstep(BRAVO - .024, BRAVO + .044, temps) * (1. - smoothstep(BRAVO + .043, BRAVO + .217, temps))
	if tape > .005:
		_eclat(contact, 14. * tape, OR, .16)
		_etincelles(contact, temps - BRAVO)
