extends "res://ville/archipel/chantier/finales.gd"

const BRAS := preload("res://scripts/presentation/hud/factory_arms.gd")
const SATIN := Color("fff5bf")
# Indices de trois prises et des trois soudures, dans l'ordre de la découpe.
const PRISES := {
	"port-8": [0, 4, 6, 0, 4, 7],
	"port-10": [2, 6, 9, 2, 5, 8],
	"port-20": [2, 4, 9, 2, 3, 7],
	"ecume-6": [0, 2, 5, 0, 2, 5],
	"alizes-1": [0, 4, 5, 0, 4, 5],
	"petales-4": [0, 4, 3, 0, 5, 3],
	"veille-4": [0, 7, 15, 0, 7, 14],
}
var saisies: Array[DECOUPE.Piece] = []
var points: PackedVector2Array
var lampes: PackedVector2Array


func preparer() -> void:
	var indices: Array = PRISES[id]
	if not cle.ends_with("-construit"):
		if id == "port-8":
			indices = [0, 5, 7, 0, 5, 8]
		elif id == "port-10":
			var mur := 0
			while pieces[mur].mouvement != P.MUR:
				mur += 1
			indices = [mur, mur + 1, mur + 2, mur, mur + 4, mur + 3]
	for i in 3:
		var p := pieces[indices[i]]
		saisies.append(p)
		points.append(_bord(p, false, [.52, .47, .45][i]))
		lampes.append(_bord(pieces[indices[i + 3]], true, [.70, .57, .45][i]))


func installer(planete: Texture2D) -> void:
	super.installer(planete)
	ambiance = Color("001234")
	contraste = .74


func actualiser() -> void:
	super.actualiser()
	var soudure := _souffle(temps)
	filtre.set_shader_parameter("contact", soudure.point)
	filtre.set_shader_parameter("force", soudure.force)


func assembler() -> void:
	for p in pieces:
		var j := saisies.find(p)
		if j >= 0:
			_lever(p, j)
		else:
			_piece(p)


func acteurs() -> void:
	_robot(temps, false)
	_robot(temps, true)
	_souder(temps)


func _heure(j: int) -> float:
	return .104 + j * .289


func _charge(j: int, t: float) -> Dictionary:
	var u := clampf((t - _heure(j)) / .225, 0., 1.)
	var k := 1. - AssemblyMotion.sample(u)
	var delta := Vector2(-13. - 7. * (j % 2), -34. - 6. * (j % 2)) * k
	var angle: float = (.106 if j != 1 else -.099) * k
	return {"point": points[j] + delta, "angle": angle, "u": u}


func _lever(p: DECOUPE.Piece, j: int):
	var pose := _charge(j, temps)
	if pose.u >= 1.:
		_fixe(p)
		return
	var apparition := smoothstep(-.047, .048, temps - _heure(j))
	_poser(p, points[j], pose.point, Vector2.ONE * (.83 + .17 * apparition), pose.angle, apparition)


func _pince(t: float) -> Dictionary:
	var index := clampi(floori((t - .044) / .289), 0, 2)
	var debut := _heure(index)
	var a := t - debut
	var pos: Vector2 = _charge(index, t).point
	if a < 0. and index > 0:
		var u := smoothstep(-.072, 0., a)
		pos = points[index - 1].lerp(pos, u) - Vector2(6., 7.) * sin(u * PI)
	if a > .213 and index < 2:
		var u := smoothstep(.213, .29, a)
		pos = pos.lerp(_charge(index + 1, t).point, u) - Vector2(6., 7.) * sin(u * PI)
	var fermeture := smoothstep(-.03, .044, a) * (1. - smoothstep(.16, .244, a))
	return {"point": pos, "ferme": fermeture}


func _souffle(t: float) -> Dictionary:
	var i := clampi(floori((t - .185) / .289), 0, 2)
	var debut := _heure(i) + .153
	var age := t - debut
	var p: Vector2 = lampes[i]
	var phase := clampf(age / .152, 0., 1.)
	var a := smoothstep(-.014, .028, age) * (1. - smoothstep(.102, .161, age))
	var v: Vector2 = p + Vector2(-3. * sin(phase * PI), 7. - 14. * phase)
	if age < 0 and i > 0:
		v = (lampes[i - 1] - Vector2(0, 7)).lerp(v, smoothstep(-.139, 0., age))
	if age > .152 and i < 2:
		v = v.lerp(lampes[i + 1] + Vector2(0, 7), smoothstep(.152, .289, age))
	return {"point": v, "force": a, "age": age}


func _membre(scene: Transform2D, depart: Vector2, fin: Vector2, art: int, taille: float):
	var diff := fin - depart
	var longueur: float = [128.7, 147.65, 118.93, 116.76][art]
	var pose := Transform2D(diff.angle(), Vector2(diff.length() / longueur, taille), 0., depart)
	BRAS._part(_canvas, scene * pose, art)


func _robot(t: float, droite: bool):
	var taille := smoothstep(.0, .13, t) * (1. - smoothstep(1., 1.24, t))
	if taille <= .01:
		return
	var x0 := minf(limites.position.x - 36., -11.)
	var socle := Vector2(x0, 175.)
	var local := Transform2D.IDENTITY
	if droite:
		local = Transform2D(0., Vector2(-1, 1), 0., Vector2(200, 0))
	var transforme := Transform2D(0., Vector2.ONE * taille, 0., socle * (1. - taille))
	var scene := Transform2D(0., Vector2.ONE * _echelle, 0., _cible.position) * local * transforme
	var vis := _souffle(t)
	var prise := _pince(t)
	var contact: Vector2 = local * vis.point if droite else prise.point
	var repos := socle + Vector2(-2, -51)
	var activite := (
		smoothstep(-.05, .118 if not droite else .24, t) * (1. - smoothstep(.96 if not droite else .997, 1.225, t))
	)
	var base := .45
	var inclinaison := clampf(.54 + .0098 * (contact.y - 125.), .13, 1.12)
	var angle: float = lerpf(-1.28, inclinaison, activite) + .036 * sin(t * 24.)
	var dir := Vector2.from_angle(angle)
	var longe: float = 65 * base + (12. if droite else -2.)
	var poignet := repos.lerp(contact - Vector2.from_angle(inclinaison) * longe, activite)
	var delta := poignet - socle
	var demi := delta.length() * .5
	var coude := socle + delta * .5 + delta.normalized().orthogonal() * sqrt(maxf(15. * 15., 65. * 65. - demi * demi))
	coude.x = maxf(-80., coude.x)
	coude.y = minf(149., coude.y)
	var fil := PackedVector2Array()
	for i in 18:
		var u := i / 17.
		fil.append(_quad(socle + Vector2(0, -7), coude + Vector2(-32, -3), coude, u))
	for i in range(1, 18):
		var u := i / 17.
		fil.append(_quad(coude, (coude + poignet) / 2 + Vector2(2, -32.), poignet, u))
	_canvas.draw_set_transform_matrix(scene)
	_canvas.draw_polyline(fil, Color("08295e"), 4.4, true)
	_canvas.draw_polyline(fil, Color("20bee8"), 1.35, true)
	_membre(scene, socle, coude, BRAS.LOWER_RIGHT if droite else BRAS.LOWER_LEFT, base)
	_membre(scene, coude, poignet, BRAS.UPPER_RIGHT if droite else BRAS.UPPER_LEFT, base)
	BRAS._part(_canvas, scene * Transform2D(0., Vector2.ONE * base, 0., coude), BRAS.ELBOW)
	var outil := scene * Transform2D(angle, Vector2.ONE * base, 0., poignet)
	if droite:
		BRAS._part(_canvas, outil, BRAS.TOOL)
	else:
		var fermeture := deg_to_rad(13.5 * prise.ferme - 3.)
		BRAS._part(_canvas, outil * Transform2D(fermeture, Vector2(19, 0)), BRAS.JAW)
		BRAS._part(_canvas, outil * Transform2D(-fermeture, Vector2(1, -1), 0., Vector2(19, 0)), BRAS.JAW)
		BRAS._part(_canvas, outil, BRAS.CLAW)
	BRAS._part(_canvas, scene * Transform2D(0., Vector2.ONE * base, 0., poignet), BRAS.WRIST)
	BRAS._part(_canvas, scene * Transform2D(0., Vector2.ONE * .415, 0., socle), BRAS.BASE)
	_repere()
	if droite and vis.force > .001:
		var pointe: Vector2 = local * (poignet + dir * base * 65)
		_canvas.draw_line(pointe, vis.point, Color(CIEL, vis.force * .52), 7., true)
		_canvas.draw_line(pointe, vis.point, Color(CREME, vis.force), 2.6, true)


func _souder(t: float):
	var v := _souffle(t)
	var f: float = v.force
	var point: Vector2 = v.point
	if f > .0:
		_lueur(point, 38., Color("ffa42e", f * .78))
		_eclat(point, (13. + 3. * sin(t * 113.)) * f, OR, t * 6.)
		_etoile(point, 9. * f, Color.WHITE, .2 - t * 4.)
	for j in 3:
		var age := t - _heure(j) - .145
		if age < 0 or age > .34:
			continue
		for i in 8:
			var u := clampf((age - .012 * (i % 4)) / .223, 0., 1.)
			if u <= 0 or u >= 1:
				continue
			var angle: float = TAU * i / 8. + .8 * j + variation * .35
			var d := Vector2.from_angle(angle)
			var g: Vector2 = lampes[j] + d * (6. + u * (24. + i % 3 * 8.)) + Vector2(0, 32. * u * u - 11. * u)
			var c := CIEL if i % 3 == 0 else OR
			_canvas.draw_line(g, g + d * 10. * (1. - u), Color(c, 1. - u * u), 2.6 * (1. - u) + .25, true)
			_canvas.draw_circle(g, 1.82 * (1. - u), SATIN, true, -1, true)


func _quad(a: Vector2, b: Vector2, c: Vector2, u: float) -> Vector2:
	return a.lerp(b, u).lerp(b.lerp(c, u), u)
