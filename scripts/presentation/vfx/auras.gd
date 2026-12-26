extends RefCounted
## Chaque motif associe un arc, des traits anticrénelés et des contours nets.
## Seuls les traits sont texturés. Les sommets, les UV et les couleurs gardent
## l'ordre de peinture d'une seule tour, derrière ses sprites.
const SIGNES := [
	TowerRank.BLAZE, TowerRank.FIRE_RING, TowerRank.SKY_EYE, TowerRank.HEADHUNTER,
	TowerRank.TRANSFER, TowerRank.MAGNET, TowerRank.SHORT_CIRCUIT, TowerRank.CRUSHER,
	TowerRank.CARPET, TowerRank.IMPALE, TowerRank.WALL_BOUNCE, TowerRank.GUIDED_SHOT,
]
const TAILLES := 16
const MINI := 11.0
const MAXI := 14.0 + 7.0 * TowerSkin.FLASH_TIME
const BORD := 1.4
const CASE := 128
const COTE := CASE * TAILLES
const CADRE := Rect2(0, -80, 84, 84)
const ARC := Rect2(32, 1568, 448, 448)
const BLANC := Vector2(1024, 1792)
const QUAD := Rect2(-BORD, -BORD, BORD * 2, BORD * 2)
const FACES := [0, 1, 2, 0, 2, 3]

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

func _init(texture: Texture2D, id: String, couleur: Color) -> void:
	_atlas = texture
	choix = id
	_ligne = SIGNES.find(id)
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

func _rectangle(cadre: Rect2, teinte: Color) -> void:
	for i in FACES:
		_indices.append(_uv.size() + i)
	_uv.append_array(Transform2D.IDENTITY.scaled(Vector2.ONE / COTE) * _coins(cadre))
	for i in 4:
		_couleurs.append(teinte)

func _preparer(compte: int) -> void:
	for j in compte:
		_rectangle(ARC, Color(_teinte, .8))
		if choix != TowerRank.BLAZE:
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
	_points.clear()
	for j in compte:
		var angle := temps * 1.5 + TAU * j / compte
		var p := Vector2.from_angle(angle) * Vector2(76, 31) - Vector2(0, 7 * pulsation)
		var pose := Transform2D(0, Vector2.ONE * rayon, 0, p)
		_points.append_array(Transform2D(angle, Vector2.ZERO).scaled(Vector2(1, .41)) * _arc)
		if choix != TowerRank.BLAZE:
			_points.append_array(pose * _quad)
		if not _contour.is_empty():
			_points.append_array(pose * _contour)
	RenderingServer.canvas_item_add_triangle_array(plan.get_canvas_item(), _indices, _points,
			_couleurs, _uv, PackedInt32Array(), PackedFloat32Array(), _atlas.get_rid())
