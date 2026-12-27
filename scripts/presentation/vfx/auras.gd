extends RefCounted
## Chaque motif associe un arc, des traits anticrénelés et des contours nets.
## Les polygones nets restent en triangles. Les sommets, les UV et les couleurs gardent
## l'ordre de peinture d'une seule tour, derrière ses sprites.
const Traits := preload("traits.gd")
const EMBLEMES := [
	TowerRank.BLAZE, TowerRank.FIRE_RING, TowerRank.SKY_EYE, TowerRank.HEADHUNTER,
	TowerRank.TRANSFER, TowerRank.MAGNET, TowerRank.SHORT_CIRCUIT, TowerRank.CRUSHER,
	TowerRank.CARPET, TowerRank.IMPALE, TowerRank.WALL_BOUNCE, TowerRank.GUIDED_SHOT,
]
const ANNEAUX := [TowerRank.DOUBLE_SHOT, TowerRank.TEAMWORK]
const SIGNES := EMBLEMES + ANNEAUX + [TowerRank.INVERSION, TowerRank.ROADBLOCK, TowerRank.ICE_PRISON]
const TAILLES := 16
const MINI := 11.0
const MAXI := 14.0 + 7.0 * TowerSkin.FLASH_TIME
const BORD := 1.4
const CASE := 128
const COTE := CASE * TAILLES
const CADRE := Rect2(0, -80, 84, 84)
const ARC := Rect2(32, 1568, 448, 448)
const SOIN := Rect2(952, 1678, 96, 96)
const BLANC := Vector2(1024, 1792)
const QUAD := Rect2(-BORD, -BORD, BORD * 2, BORD * 2)
const FACES := [0, 1, 2, 0, 2, 3]

const ARC_DOUBLE := Rect2(1072, 1568, 448, 448)
const CERCLE_DUO := Rect2(1552, 1568, 448, 448)
const CADRE_DOUBLE := Rect2(-20, -80, 100, 100)
const CADRE_DUO := Rect2(-58, -58, 116, 116)
const ECLAT := Rect2(940, 1856, 116, 116)
const RAYON_ECLAT := 12.0
const BORD_ECLAT := 1.6

# Masques des badges de module dans la dernière bande de la planche.
enum { FOND, BORDURE, CHARGE, REFLET, HALO }
const BADGES: Array[Rect2] = [
	Rect2(488, 1568, 216, 216), Rect2(720, 1568, 216, 216),
	Rect2(488, 1800, 216, 216), Rect2(952, 1568, 96, 96), Rect2(732, 1812, 192, 192),
]
const DEMI_BADGE := 27.0
const DEMI_REFLET := 6.0

static var regions_badges := _regions_badges()

class Segment:
	var debut: int
	var a: Vector2
	var b: Vector2
	var epaisseur: float

var _segments: Array[Segment] = []
var choix: String
var _atlas: Texture2D
var _teinte: Color
var _ligne: int
var _cellule := -1
var _emblemes := PackedInt32Array()
var _contour := PackedVector2Array()
var _faces := PackedInt32Array()
var _teintes := PackedColorArray()
var _points := PackedVector2Array()
var _indices := PackedInt32Array()
var _uv := PackedVector2Array()
var _couleurs := PackedColorArray()
var _arc := _coins(CADRE)
var _quad := _coins(QUAD)

static func _regions_badges() -> Array[Rect2]:
	var regions: Array[Rect2] = []
	for cadre in BADGES:
		regions.append(Rect2(cadre.position / COTE, cadre.size / COTE))
	return regions

func _init(texture: Texture2D, id: String, couleur: Color) -> void:
	_atlas = texture
	choix = id
	_ligne = EMBLEMES.find(id)
	if id in ANNEAUX:
		_arc = _coins(CADRE_DOUBLE if id == TowerRank.DOUBLE_SHOT else CADRE_DUO)
		_quad = _coins(Rect2(-BORD_ECLAT, -BORD_ECLAT, BORD_ECLAT * 2, BORD_ECLAT * 2))
	_teinte = couleur

static func zone(ligne: int, i: int) -> Rect2:
	return Rect2(Vector2(i, ligne) * CASE + Vector2.ONE * 8, Vector2.ONE * (CASE - 16))

static func _coins(cadre: Rect2) -> PackedVector2Array:
	return PackedVector2Array([cadre.position, Vector2(cadre.end.x, cadre.position.y),
			cadre.end, Vector2(cadre.position.x, cadre.end.y)])

func polygone(points: PackedVector2Array, teinte: Color, triangles: PackedInt32Array) -> void:
	for i in triangles:
		_faces.append(_contour.size() + i)
	_contour.append_array(points)
	for i in points.size():
		_teintes.append(teinte)

# L'épaisseur minimale reste en unités de jeu malgré la pulsation du motif.
func segment(a: Vector2, b: Vector2, couleur: Color, epaisseur: float) -> void:
	var ligne := Segment.new()
	ligne.debut = _contour.size()
	ligne.a = a
	ligne.b = b
	ligne.epaisseur = epaisseur
	_segments.append(ligne)
	for i in Traits.FACES:
		_faces.append(ligne.debut + i)
	_teintes.append_array(Traits.couleurs(couleur))
	_contour.resize(ligne.debut + 8)

func _tracer_segments(rayon: float) -> void:
	var largeur := maxf(2, rayon * .14)
	for ligne in _segments:
		var bord := Traits.points(ligne.a * rayon, ligne.b * rayon, largeur * ligne.epaisseur)
		for i in bord.size():
			_contour[ligne.debut + i] = bord[i] / rayon

func _rectangle(cadre: Rect2, teinte: Color) -> void:
	for i in FACES:
		_indices.append(_uv.size() + i)
	_uv.append_array(Transform2D.IDENTITY.scaled(Vector2.ONE / COTE) * _coins(cadre))
	for i in 4:
		_couleurs.append(teinte)

func _preparer(compte: int) -> void:
	for j in compte:
		if choix in ANNEAUX:
			_rectangle(ARC_DOUBLE if choix == TowerRank.DOUBLE_SHOT else CERCLE_DUO, _teinte)
			_rectangle(ECLAT, Color(_teinte, .25))
		elif choix != TowerRank.ICE_PRISON:
			_rectangle(ARC, Color(_teinte, .8))
			if _ligne >= 0 and choix != TowerRank.BLAZE:
				_emblemes.append(_uv.size())
				_rectangle(Rect2(), Color.WHITE)
		for i in _faces:
			_indices.append(_uv.size() + i)
		_couleurs.append_array(_teintes)
		for i in _contour.size():
			_uv.append(BLANC / COTE)

func _choisir_trait(rayon: float) -> void:
	var position := inverse_lerp(MINI, MAXI, rayon)
	var cellule := clampi(roundi(position * (TAILLES - 1)), 0, TAILLES - 1)
	if cellule == _cellule:
		return
	_cellule = cellule
	var coins := _coins(zone(_ligne, cellule))
	for debut in _emblemes:
		for i in 4:
			_uv[debut + i] = coins[i] / COTE

func dessiner(plan: CanvasItem, compte: int, temps: float, pulsation: float, rayon: float) -> void:
	if _indices.is_empty():
		_preparer(compte)
	if not _emblemes.is_empty():
		_choisir_trait(rayon)
	if not _segments.is_empty():
		_tracer_segments(rayon)
	for j in compte:
		var angle := temps * 1.5 + TAU * j / compte
		var p := Vector2.from_angle(angle) * Vector2(76, 31) - Vector2(0, 7 * pulsation)
		var pose := Transform2D(0, Vector2.ONE * rayon, 0, p)
		_points.append_array(Transform2D(angle, Vector2.ZERO).scaled(Vector2(1, .41)) * _arc)
		if _ligne >= 0 and choix != TowerRank.BLAZE:
			_points.append_array(pose * _quad)
		if not _contour.is_empty():
			_points.append_array(pose * _contour)
	envoyer(plan)

# L'angle s'applique avant la projection elliptique. Conserver les deux
# étoiles en triangles nets au-dessus de leur reflet, pour chaque côté.
func anneau(pose: Transform2D, p: Vector2, rayon: float) -> void:
	if _indices.is_empty():
		_preparer(2)
	_points.append_array(pose * _arc)
	var etoile := Transform2D(0, Vector2.ONE * rayon, 0, p)
	_points.append_array(etoile * _quad)
	_points.append_array(etoile * _contour)

func cristal(p: Vector2, hauteur: float) -> void:
	if _indices.is_empty():
		_preparer(3)
	_points.append_array(Transform2D(0, Vector2(7, hauteur), 0, p) * _contour)

func envoyer(plan: CanvasItem) -> void:
	RenderingServer.canvas_item_add_triangle_array(plan.get_canvas_item(), _indices, _points,
			_couleurs, _uv, PackedInt32Array(), PackedFloat32Array(), _atlas.get_rid())
	_points.clear()
