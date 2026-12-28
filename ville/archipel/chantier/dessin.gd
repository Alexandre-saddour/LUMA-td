extends RefCounted
## Animation éphémère d'un achat validé. Les coordonnées des pièces et des
## effets sont celles de la boîte 200 × 200 du SVG, avant le zoom de la ville.
const DECOUPE := preload("res://ville/archipel/pieces_reconstruction.gd")
const P := preload("res://ville/archipel/plans_reconstruction.gd")
const AssemblyMotion := preload("res://scripts/presentation/vfx/assembly_motion.gd")
const OR := Color("ffce32")
const IVOIRE := Color("fffddd")
const CIEL := Color("69f7ff")

const PACK := DECOUPE.PACK
const CREME := Color("fff7d6")
const ENCRE := Color("20144a")
const MENTHE := Color("69fce3")
const DUREE_POSE := .27
const EFFETS := preload("res://ville/archipel/chantier/assemblage.gdshader")

var id: String
var cle: String
var pieces: Array[DECOUPE.Piece]
var limites: Rect2
var temps: float
var filtre: ShaderMaterial
var ambiance := Color("020e35")
var contraste := .76
var astre: Texture2D
var variation: float
var direction: float
var _halo := GradientTexture2D.new()
var _cible: Rect2
var _echelle: float
var _canvas: CanvasItem


# Préparation côté CPU sur les images avant leur transfert à la carte graphique.
func preparer() -> void:
	pass


func installer(planete: Texture2D) -> void:
	astre = planete
	# Une seule variation locale par achat. Aucun tirage pendant le dessin.
	var alea := RandomNumberGenerator.new()
	alea.randomize()
	variation = alea.randf_range(-1., 1.)
	direction = 1. if variation > 0. else -1.
	filtre = ShaderMaterial.new()
	filtre.shader = EFFETS
	installer_lueur()


func installer_lueur() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.15, 0.50, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.77), Color(1, 1, 1, 0.21), Color(1, 1, 1, 0)])
	_halo.gradient = gradient
	_halo.width = 128
	_halo.height = 128
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1, 0.5)


func assombrissement() -> float:
	return contraste * smoothstep(-.17, .16, temps) * (1. - smoothstep(1.13, 1.58, temps))


func actualiser() -> void:
	filtre.set_shader_parameter("temps", temps)


func tracer(canvas: CanvasItem, dessiner: Callable, tampon := false) -> void:
	_canvas = canvas
	_cible = Rect2(180, 180, 600, 600) if tampon else Rect2(0, 0, 200, 200)
	_echelle = _cible.size.x / 200.
	_repere()
	dessiner.call()
	_canvas.draw_set_transform(Vector2.ZERO)
	_canvas = null


func derriere() -> void:
	_lueur(
		limites.get_center(),
		145.,
		Color("3383ff", .52 * smoothstep(0., .21, temps) * (1. - smoothstep(.73, 1.13, temps)))
	)


func assembler() -> void:
	for p in pieces:
		_piece(p)


func acteurs() -> void:
	pass


func finale() -> void:
	pass


func devant() -> void:
	for p in pieces:
		_finition(p)
	acteurs()
	_repere()
	finale()


func _repere() -> void:
	_canvas.draw_set_transform(_cible.position, 0, Vector2.ONE * _echelle)


func _lueur(point: Vector2, rayon: float, couleur: Color) -> void:
	_canvas.draw_texture_rect(_halo, Rect2(point - Vector2.ONE * rayon, Vector2.ONE * rayon * 2), false, couleur)


func _etoile(point: Vector2, rayon: float, couleur: Color, angle := 0.0) -> void:
	if rayon < 0.48:
		return
	var pts := PackedVector2Array()
	for i in 8:
		var r := 0.26 if i % 2 else (1.22 if i % 4 else 0.87)
		pts.append(point + Vector2.from_angle(angle + i * TAU / 8) * r * rayon)
	_canvas.draw_colored_polygon(pts, couleur)


func _etincelles(point: Vector2, age: float) -> void:
	var t := age / 0.27
	if t < 0 or t > 1:
		return
	_lueur(point, 21, Color(OR, 0.45 * (1.0 - t)))
	for i in 5:
		var dir := Vector2.from_angle(i * TAU / 5 - 0.47 + variation * .37)
		var q := point + dir * (3 + 13 * (1.0 - pow(1.0 - t, 2)))
		var couleur := IVOIRE if i % 2 else OR
		_canvas.draw_line(q, q + dir * 5 * (1.0 - t), Color(couleur, 1.0 - t * t), 1.6 * (1.0 - t) + 0.15, true)


func _poussiere() -> void:
	if temps > 0.56:
		return
	var largeur := limites.size.x * .46
	for i in 16:
		var t := (temps - (i % 5) * 0.021) / 0.47
		if t < 0 or t > 1:
			continue
		var point := Vector2(
			100 + largeur * sin(i * 7.9 + variation) * (0.8 + 0.55 * t),
			184 + 4 * cos(i * 97.0) - sin(t * PI * 0.72) * (6 + i % 4 * 5)
		)
		var r := (1.0 - t) * (2.4 + i % 4) * 1.55 * smoothstep(0, 0.15, t)
		_canvas.draw_circle(point, r, Color("fff3dc", 0.85 * (1.0 - t)), true, -1, true)


# Les emblèmes en vol reviennent exactement à leur place sur la façade.
func _vol(u: float) -> Vector2:
	match id:
		"port-9":
			return Vector2(63. * sin(TAU * u), -76. * sin(PI * u))
		"alizes-4":
			return Vector2(80. * sin(PI * u) - 13. * sin(TAU * u), -30. * sin(TAU * u))
		_:
			return Vector2(22. * sin(TAU * u), -42. * sin(PI * u))


func _piece(piece: DECOUPE.Piece) -> void:
	var age := temps - piece.debut
	if age <= 0:
		return
	var u := minf(1, age / DUREE_POSE)
	var r := piece.cadre
	var centre := r.get_center()
	var pivot := centre
	var mouvement := piece.mouvement
	var decalage := Vector2.ZERO
	var angle := 0.0
	var taille := 0.85
	var progression := AssemblyMotion.sample(u)
	var reste := 1.0 - progression
	var alpha := minf(1.0, u * 4.0)
	# La phase finale revient exactement sur le dessin de référence.
	var fin := smoothstep(0.82, 1.49, temps)
	var impulsion := sin(PI * fin)
	match mouvement:
		P.MUR:
			decalage = Vector2(0, 6)
			taille = 0.97
		P.GAUCHE, P.DROITE:
			var sens := -1.0 if mouvement == P.GAUCHE else 1.0
			decalage = Vector2(sens * 43, -9)
			angle = sens * 0.09
		P.TOIT, P.HAUT, P.VAPEUR:
			decalage = Vector2((centre.x - 100) * 0.21, -47 if mouvement == P.TOIT else -34)
			angle = (centre.x - 100) * 0.002
		P.BAS:
			decalage = Vector2(0, 19)
			taille = 0.65
		P.STORE:
			decalage = Vector2(-9, -32)
			angle = -0.11
			taille = 0.68
		P.POUSSE, P.FLEUR, P.LUMIERE:
			taille = 0.05
			if mouvement == P.FLEUR:
				angle = -0.84
			elif mouvement == P.POUSSE:
				decalage = Vector2(0, -8)
		P.VITRE:
			decalage = Vector2(0, -24)
			taille = 1.0
			alpha = smoothstep(0, AssemblyMotion.IMPACT, u)
		P.FEU:
			taille = 1.0
			alpha = smoothstep(0.07, 0.9, u)
		P.PIGNON, P.AILE, P.ROUE:
			decalage = Vector2(48, -23) if mouvement == P.PIGNON else Vector2(0, -34)
			taille = 0.5
			angle = -1.55
			if mouvement == P.AILE:
				pivot = Vector2(100, 81.2)
			elif mouvement == P.ROUE:
				pivot = Vector2(130, 129.2)
		P.PENDULE:
			decalage = Vector2(0, 32 if id == "port-11" else -30)
			pivot.y = r.position.y
			angle = -0.25
		P.VOL:
			decalage = Vector2(-48, -28)
			angle = -0.49
		P.FLOTTE:
			decalage = Vector2(0, 25)
			taille = 0.25
		P.LENTILLE:
			pivot = Vector2(97, 81)
			decalage = Vector2(-30, 18)
			taille = 0.24
			angle = 0.52
	var pos := pivot + decalage * reste
	var rotation := angle * reste
	var k := lerpf(taille, 1.0, progression)
	match mouvement:
		P.PIGNON:
			rotation += PI * 0.5 * fin
		P.AILE:
			rotation += TAU * fin
		P.ROUE:
			rotation -= TAU * fin
		P.PENDULE:
			if id not in ["port-11", "alizes-5", "ecume-4"]:
				rotation += 0.19 * sin(3 * PI * fin) * (1.0 - fin)
		P.VOL:
			if id not in ["petales-4", "petales-6"]:
				var envol := smoothstep(1.02, 1.58, temps)
				pos += _vol(envol)
				rotation += .3 * sin(TAU * envol)
		P.FLOTTE:
			if id not in ["port-8", "port-20", "alizes-6"]:
				pos.y -= 9 * impulsion
		P.LENTILLE:
			rotation -= 0.17 * impulsion
	_canvas.draw_set_transform(_cible.position + pos * _echelle, rotation, Vector2.ONE * _echelle * k)
	_canvas.draw_texture_rect(piece.texture, Rect2(r.position - pivot, r.size), false, Color(1, 1, 1, alpha))
	_repere()


func _finition(piece: DECOUPE.Piece) -> void:
	var age := temps - piece.debut - DUREE_POSE * AssemblyMotion.IMPACT
	var r := piece.cadre
	match piece.mouvement:
		P.LUMIERE, P.VITRE, P.FLEUR:
			var t := clampf((age + 0.09) / 0.49, 0.0, 1.0)
			if t <= 0.0 or t >= 1.0:
				return
			var point := r.get_center()
			var couleur := OR
			if piece.mouvement == P.VITRE:
				point.x = lerpf(r.position.x, r.end.x, t)
				couleur = CIEL
			elif piece.mouvement == P.FLEUR:
				couleur = Color("ffadd4")
			_lueur(point, clampf(r.size.x * 0.67, 12, 34), Color(couleur, 0.72 * sin(PI * t)))
			_etoile(point, 6.0 * sin(PI * t), IVOIRE, 0.4 - t)
		P.VAPEUR:
			for i in 4:
				var u := (temps - 0.81 - i * 0.125 - piece.debut * 0.25) / 0.42
				if u <= 0 or u >= 1:
					continue
				var point := Vector2(r.get_center().x - 25 * u * u, r.position.y - 43 * u)
				var rayon := (5.5 + 3 * (i % 3)) * sin(PI * pow(u, 0.72))
				_canvas.draw_circle(point, rayon, Color(IVOIRE, 0.92 * (1 - u * u)), true, -1, true)


func _eclat(centre: Vector2, r: float, teinte: Color, angle := 0.):
	if r < .48:
		return
	_lueur(centre, r * 2.9, Color(teinte, .65))
	_etoile(centre, r * 1.22, teinte, angle)
	_etoile(centre, r * .82, CREME, angle)


func _bande(points: PackedVector2Array, largeurs: PackedFloat32Array, couleur: Color, biais: float = 0.):
	var sommets := PackedVector2Array()
	for i in points.size():
		var n: Vector2 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized().orthogonal()
		sommets.append(points[i] + n * (biais + .5) * largeurs[i])
		sommets.append(points[i] + n * (biais - .5) * largeurs[i])
		if i:
			var j := 2 * i
			_canvas.draw_primitive(
				PackedVector2Array([sommets[j - 2], sommets[j - 1], sommets[j + 1], sommets[j]]),
				PackedColorArray([couleur]),
				PackedVector2Array()
			)


func _poser(p: DECOUPE.Piece, pivot: Vector2, pos: Vector2, k: Vector2, rot: float, a: float):
	if a <= .001:
		return
	_canvas.draw_set_transform(_cible.position + pos * _echelle, rot, k * _echelle)
	_canvas.draw_texture_rect(p.texture, Rect2(p.cadre.position - pivot, p.cadre.size), false, Color(1., 1., 1., a))
	_repere()


func _fixe(p: DECOUPE.Piece):
	if temps >= p.debut + DUREE_POSE:
		_piece(p)
	else:
		_poser(p, p.cadre.position, p.cadre.position, Vector2.ONE, 0., 1.)


# Les coordonnées de contact suivent la découpe visible de la pièce tenue.
func _bord(p: DECOUPE.Piece, droite: bool, proportion: float) -> Vector2:
	var image := p.image
	var largeur := image.get_width()
	var hauteur := image.get_height()
	var sens: float = 1. if droite else -1.
	var x0 := 0
	var y0 := 0
	var score: float = -1e9
	for y in range(1, hauteur - 1, 2):
		for z in range(1, largeur - 1, 2):
			var x: int = largeur - z - 1 if droite else z
			if image.get_pixel(x, y).a < .6:
				continue
			var valeur: float = sens * x - absf(y - proportion * hauteur) * .71
			if valeur > score:
				score = valeur
				x0 = x
				y0 = y
			break
	return p.cadre.position + p.cadre.size * Vector2(float(x0) / largeur, float(y0) / hauteur)
