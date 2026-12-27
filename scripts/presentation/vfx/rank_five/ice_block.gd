extends Node2D
## Le corps de la créature reste visible derrière la face transparente.
## Tout est exprimé dans un cadre de 100 × 100, pieds à l'origine.
const NEIGE := Color("efffff")
const GIVRE := Color("89f7ff")
const BLEU := Color("3899fa")
const OMBRE := Color("275bcc")
const BRIS := .24

const Motif := preload("../motif.gd")
const QUAD := [0, 1, 2, 0, 2, 3]
static var _faces := Motif.new()
static var _lueurs := Motif.new()
static var _bris := Motif.new()
static var _directions := PackedVector2Array()
static var _branches := PackedVector2Array()
static var _triangles := PackedInt32Array()
static var _contour := PackedVector2Array()

var _age := 0.0
var _reste := 0.0

func afficher(temps: float, marques: Dictionary, taille: Vector2, saut: float) -> void:
	_reste = marques.get("ice_until", -INF) - temps
	visible = _reste > -BRIS
	if not visible:
		return
	_age = temps - marques.ice_start
	position = Vector2(0, -saut)
	scale = taille / 100.0
	queue_redraw()

static func _face(lot: Motif, points: PackedVector2Array, couleur: Color, force: float) -> void:
	lot.polygone(points, Geometry2D.triangulate_polygon(points), Color(couleur, force))

static func _reflet(lot: Motif, p: Vector2, r: float, alpha: float) -> void:
	# Conserver l'arrondi du rayon avant la multiplication par chaque direction.
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + _branches[i] * (r * .26 if i % 2 else r))
	lot.polygone(points, _triangles, Color(NEIGE, alpha))

func _draw() -> void:
	var ouverture := clampf(1.0 - _age / .105, 0.0, 1.0)
	var fin := 1 - smoothstep(0.0, .13, _reste)
	if _reste > 0.0:
		# La glace monte depuis le sol, puis se fissure avant de céder.
		draw_set_transform(Vector2.ZERO, 0, Vector2(1 + .09 * ouverture, 1 - .78 * ouverture * ouverture))
		_bloc(1.0 - .38 * fin)
		draw_set_transform(Vector2.ZERO)
	if _reste < .075:
		_eclats(clampf((.075 - _reste) / (.075 + BRIS), 0.0, 1.0))

static func _static_init() -> void:
	for j in 11:
		_directions.append(Vector2.from_angle(j * 2.4))
	var etoile := PackedVector2Array()
	for j in 8:
		_branches.append(Vector2.from_angle(PI * .25 * j))
		etoile.append(_branches[j] * (.26 if j % 2 else 1.0))
	_triangles = Geometry2D.triangulate_polygon(etoile)
	var a := Vector2(-48, -78)
	var b := Vector2(-20, -94)
	var c := Vector2(42, -89)
	var d := Vector2(50, -81)
	var e := Vector2(48, -9)
	var f := Vector2(19, 9)
	var g := Vector2(-40, 4)
	var h := Vector2(-47, -3)
	var i := Vector2(21, -71)
	_contour = PackedVector2Array([a, b, c, d, e, f, g, h, a])
	_faces.courbe(_contour, 6, Color(OMBRE, .75))
	_face(_faces, [a, i, f, g, h], Color("64ccff"), .30)
	_face(_faces, [i, d, e, f], Color("3884ed"), .58)
	_face(_faces, [a, b, c, d, i], Color("80eaff"), .86)
	# Biseaux et facettes du fond.
	_face(_faces, [a, b, c, i], NEIGE, .34)
	_face(_faces, [a, Vector2(-40, -70), Vector2(-41, -10), h], GIVRE, .67)
	_face(_faces, [h, Vector2(-35, -13), Vector2(12, -9), f, g], BLEU, .68)
	_face(_faces, [g, Vector2(-18, -5), f], GIVRE, .63)
	_face(_faces, [e, f, Vector2(23, -10), Vector2(44, -33)], BLEU, .81)
	_face(_faces, [d, e, Vector2(41, -29)], GIVRE, .73)
	_face(_faces, [i, Vector2(42, -66), Vector2(23, -22)], NEIGE, .37)
	_face(_faces, [a, i, Vector2(11, -63), Vector2(-38, -70)], GIVRE, .37)
	# Deux reflets obliques passent de la face avant à la face droite.
	_face(_faces, [Vector2(-45, -49), Vector2(-23, -73), Vector2(-12, -72), Vector2(-45, -35)], NEIGE, .46)
	_face(_faces, [Vector2(-45, -29), Vector2(-7, -71), Vector2(-3, -71), Vector2(-45, -23)], NEIGE, .48)
	_face(_faces, [Vector2(-13, 0), Vector2(18, -33), Vector2(18, -21), Vector2(-3, 1)], NEIGE, .24)
	_face(_faces, [Vector2(23, -52), Vector2(47, -76), Vector2(46, -61), Vector2(23, -39)], GIVRE, .54)
	_faces.courbe(_contour, 2.8, GIVRE)
	_faces.courbe([a, i, d], 3.5, NEIGE)
	_faces.segment(i, f, 2.7, Color(GIVRE, .93))
	# Givre accumulé sur le bord supérieur et fins glaçons.
	_face(_faces, [a, b, c, Vector2(20, -84), Vector2(-22, -86), Vector2(-34, -76)], NEIGE, .9)
	_face(_faces, [a, Vector2(-21, -76), Vector2(-27, -72), Vector2(-30, -61),
			Vector2(-33, -72), Vector2(-38, -70), Vector2(-41, -58), Vector2(-44, -72)], NEIGE, .94)

func _bloc(alpha: float) -> void:
	_faces.dessiner_fixe(self, alpha)
	for p in [Vector2(-36, -21), Vector2(-30, -17), Vector2(31, -23), Vector2(37, -56)]:
		_lueurs.disque(p, 1.7, Color(NEIGE, .81 * alpha))
	_reflet(_lueurs, Vector2(39, -87), 8 + 5 * sin(_age * 15), alpha)
	_reflet(_lueurs, Vector2(-45, -9), 6 - 4 * sin(_age * 15), alpha)
	_reflet(_lueurs, Vector2(21, -45), 4 + 3 * cos(_age * 12), alpha)
	_lueurs.dessiner(self)
	if _reste < .18:
		var encre := Color(NEIGE, 1.0 - _reste / .18)
		draw_polyline(PackedVector2Array([_contour[0], Vector2(-21, -48), Vector2(-25, -40), Vector2(-8, -24)]), encre, 2, true)
		draw_polyline(PackedVector2Array([_contour[4], Vector2(24, -23), Vector2(15, -20), Vector2(10, -34)]), encre, 2, true)

func _eclats(u: float) -> void:
	var alpha := 1.0 - smoothstep(.3, 1.0, u)
	for i in 11:
		var dir := _directions[i]
		var p := Vector2(0, -39) + dir * (32 + (31 + i * 4) * u) + Vector2.DOWN * u * (94 * u - 53)
		var r := (1.0 - u * .76) * minf(u * 7.0, 1.0) * (8.0 + i % 3 * 3)
		var x := dir.rotated(u * (i % 5 + 2)) * r
		var y := x.orthogonal() * .5
		_bris.polygone([p + x, p - y, p - x, p + y], QUAD, Color(BLEU, alpha))
		_bris.polygone([p + x, p + y, p - x], [0, 1, 2], Color(GIVRE, alpha))
		_reflet(_bris, p + x, r * .34, alpha)
	_bris.dessiner(self)
