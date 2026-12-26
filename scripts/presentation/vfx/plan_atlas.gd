extends RefCounted
## Rectangles d'un même atlas, dans l'ordre de peinture d'un seul CanvasItem.
## Conserver indices et UV quand seuls les centres et les couleurs changent.

var _points := PackedVector2Array()
var _uv := PackedVector2Array()
var _couleurs := PackedColorArray()
var _indices := PackedInt32Array()
var _motifs := PackedInt32Array()
var _taille := 0
var _atlas: Texture2D
var _regions: Array[Rect2]

func _init(atlas: Texture2D, regions: Array[Rect2]) -> void:
	_atlas = atlas
	_regions = regions

func _ajouter(motif: int, couleur: Color) -> int:
	var i := _taille
	var j := i * 4
	_taille += 1
	if i == _motifs.size():
		_motifs.append(-1)
		_points.resize(j + 4)
		_uv.resize(j + 4)
		_couleurs.resize(j + 4)
		_indices.append_array(PackedInt32Array([j, j + 1, j + 2, j, j + 2, j + 3]))
	if _motifs[i] != motif:
		_motifs[i] = motif
		var cadre := _regions[motif]
		_uv[j] = cadre.position
		_uv[j + 1] = Vector2(cadre.end.x, cadre.position.y)
		_uv[j + 2] = cadre.end
		_uv[j + 3] = Vector2(cadre.position.x, cadre.end.y)
	_couleurs[j] = couleur
	_couleurs[j + 1] = couleur
	_couleurs[j + 2] = couleur
	_couleurs[j + 3] = couleur
	return j

func quad(motif: int, p: Vector2, demi: Vector2, couleur: Color) -> void:
	var j := _ajouter(motif, couleur)
	_points[j] = p - demi
	_points[j + 1] = Vector2(p.x + demi.x, p.y - demi.y)
	_points[j + 2] = p + demi
	_points[j + 3] = Vector2(p.x - demi.x, p.y + demi.y)

func dessiner(plan: CanvasItem) -> void:
	if _taille == 0:
		return
	if _taille != _motifs.size():
		_motifs.resize(_taille)
		_points.resize(4 * _taille)
		_uv.resize(4 * _taille)
		_couleurs.resize(4 * _taille)
		_indices.resize(6 * _taille)
	RenderingServer.canvas_item_add_triangle_array(plan.get_canvas_item(), _indices,
			_points, _couleurs, _uv, PackedInt32Array(), PackedFloat32Array(), _atlas.get_rid())
	_taille = 0
