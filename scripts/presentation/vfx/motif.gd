extends RefCounted
## Un dessin récurrent, toujours dans le même ordre de peinture. Les indices
## et les UV restent fixes. Une animation peut s'arrêter après le dernier
## élément visible, par exemple quand les bulles disparaissent une à une.
const Traits := preload("traits.gd")
const Disques := preload("disques.gd")
const Auras := preload("auras.gd")
const ATLAS := preload("res://assets/auras.png")

var _disques := Disques.new()
var _points := PackedVector2Array()
var _couleurs := PackedColorArray()
var _indices := PackedInt32Array()
var _uv := PackedVector2Array()
var _atlas: bool
var _fin := 0
var _directions := PackedVector2Array()
var _ecarts := PackedVector2Array()
var _rayon := -1.0
var _encre := Color.TRANSPARENT

func _init(atlas := false) -> void:
	_atlas = atlas

func _blanc(n: int) -> void:
	if _atlas:
		for i in n:
			_uv.append(Auras.BLANC / Auras.COTE)

func _faces(faces: PackedInt32Array, n: int) -> void:
	if _fin == _indices.size():
		var debut := _points.size()
		for i in faces:
			_indices.append(debut + i)
		_blanc(n)
	_fin += faces.size()

func segment(a: Vector2, b: Vector2, epaisseur: float, couleur: Color) -> void:
	_faces(Traits.FACES, 8)
	_points.append_array(Traits.points(a, b, epaisseur))
	_couleurs.append_array(Traits.couleurs(couleur))

func disque(p: Vector2, rayon: float, couleur: Color) -> void:
	if _fin == _indices.size():
		Disques.indices(_indices, _points.size())
		_blanc(Disques.SOMMETS)
	_fin += 9 * Disques.COTES
	_disques.ajouter(_points, _couleurs, p, rayon, couleur)

func polygone(points: PackedVector2Array, faces: PackedInt32Array, couleur: Color) -> void:
	_faces(faces, points.size())
	_points.append_array(points)
	for i in points.size():
		_couleurs.append(couleur)

func image(region: Rect2, p: Vector2, r: float, couleur: Color, angle := 0.0) -> void:
	if _fin == _indices.size():
		var debut := _points.size()
		for i in Auras.FACES:
			_indices.append(debut + i)
		_uv.append_array(Auras._coins(region))
	_fin += Auras.FACES.size()
	var x := Vector2.from_angle(angle) * r
	var y := -x.orthogonal()
	_points.append_array(PackedVector2Array([p - x - y, p + x - y, p + x + y, p - x + y]))
	_couleurs.append_array(PackedColorArray([couleur, couleur, couleur, couleur]))

func halo(p: Vector2, r: float, couleur: Color) -> void:
	image(Auras.regions_badges[Auras.HALO], p, r, couleur)

func dessiner(canvas: CanvasItem) -> void:
	if not _fin:
		return
	var indices := _indices if _fin == _indices.size() else _indices.slice(0, _fin)
	if _atlas:
		var uv := _uv if _uv.size() == _points.size() else _uv.slice(0, _points.size())
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices,
				_points, _couleurs, uv, PackedInt32Array(), PackedFloat32Array(), ATLAS.get_rid())
	else:
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, _points, _couleurs)
	_points.clear()
	_couleurs.clear()
	_fin = 0

## Un tracé fixe peut servir plusieurs fois avec des opacités différentes.
## Garder intactes les couleurs du modèle, même pendant la fonte de la glace.
func _teintes(alpha: float) -> PackedColorArray:
	if alpha == 1.0:
		return _couleurs
	var teintes := _couleurs.duplicate()
	for i in teintes.size():
		teintes[i].a *= alpha
	return teintes

func dessiner_fixe(canvas: CanvasItem, alpha: float) -> void:
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _indices, _points, _teintes(alpha))

func placer(lot, pose: Transform2D, alpha := 1.0) -> void:
	lot._faces(_indices, _points.size())
	lot._points.append_array(pose * _points)
	lot._couleurs.append_array(_teintes(alpha))

## Contour à épaisseur fixe. Construire une fois les biseaux et les deux
## franges transparentes avant de déplacer le tracé entier.
func courbe(ligne: PackedVector2Array, largeur: float, couleur: Color) -> void:
	var frange := 1.25 * minf(1, largeur * .5)
	var demi := Traits.demi_largeur(largeur)
	var dernier := ligne.size() - 1
	var ferme := ligne[0] == ligne[dernier]
	var depart := ligne[0].direction_to(ligne[1])
	var axe := ligne[-2].direction_to(ligne[0]) if ferme else depart
	var vide := Color(couleur, 0)
	var debut := _points.size()
	for i in ligne.size():
		var p := ligne[i]
		var suivant := p.direction_to(ligne[i + 1]) if i < dernier else (depart if ferme else axe)
		var normale := (axe + suivant).orthogonal() / maxf(.001, 1.0 + axe.dot(suivant))
		var bord := p
		if not ferme and i == 0:
			bord -= axe * frange
		elif not ferme and i == dernier:
			bord += axe * frange
		_points.append_array(PackedVector2Array([bord - normale * (demi + frange), p - normale * demi,
				p + normale * demi, bord + normale * (demi + frange)]))
		_couleurs.append_array(PackedColorArray([vide, couleur, couleur, vide]))
		axe = suivant
		if i:
			for j in 3:
				var a := debut + (i - 1) * 4 + j
				_indices.append_array(PackedInt32Array([a, a + 1, a + 4, a + 1, a + 5, a + 4]))
	if not ferme:
		for a in [debut, debut + 4 * dernier]:
			_indices.append_array(PackedInt32Array([a, a + 1, a + 3, a + 1, a + 2, a + 3]))
	_fin = _indices.size()

## Un changement de rayon déplace la ligne médiane, sans épaissir son liseré.
func preparer_arc(debut: float, fin: float, compte: int, epaisseur: float) -> void:
	for i in compte:
		_directions.append(Vector2.from_angle(lerpf(debut, fin, float(i) / (compte - 1))))
	if is_equal_approx(fin - debut, TAU):
		_directions[-1] = _directions[0]
	courbe(_directions, epaisseur, Color.WHITE)
	for i in _points.size():
		_ecarts.append(_points[i] - _directions[i >> 2])

func arc(lot, p: Vector2, rayon: float, encre: Color) -> void:
	if _rayon != rayon:
		_rayon = rayon
		for i in _directions.size():
			var centre := _directions[i] * rayon
			for j in 4:
				_points[4 * i + j] = centre + _ecarts[4 * i + j]
	if _encre != encre:
		_encre = encre
		var vide := Color(encre, 0)
		var bande := PackedColorArray([vide, encre, encre, vide])
		_couleurs.clear()
		for i in _directions.size():
			_couleurs.append_array(bande)
	placer(lot, Transform2D(0, p))
