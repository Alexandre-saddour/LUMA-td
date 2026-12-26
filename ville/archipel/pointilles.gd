extends RefCounted
## Un disque à frange anticrénelée partagé par toutes les routes.
const RAYON := 2.4
const FRANGE := 1.25
const SEGMENTS := 64
const COULEUR := Color(1, 1, 1, .91)

var _points := MultiMesh.new()
var _vue := Rect2()


func _disque() -> ArrayMesh:
	# La frange de draw_circle commence un quart de sa largeur à l'intérieur.
	var interieur := RAYON - FRANGE * .25
	var sommets := PackedVector2Array([Vector2.ZERO])
	var couleurs := PackedColorArray([COULEUR])
	var indices := PackedInt32Array()
	for i in SEGMENTS:
		var direction := Vector2.from_angle(i * TAU / SEGMENTS)
		sommets.append(direction * interieur)
		sommets.append(direction * (interieur + FRANGE))
		couleurs.append(COULEUR)
		couleurs.append(Color(COULEUR, 0.))
		var a := 1 + 2 * i
		var b := 1 + 2 * ((i + 1) % SEGMENTS)
		indices.append_array(PackedInt32Array([0, a, b, a, a + 1, b, b, a + 1, b + 1]))
	var donnees := []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = sommets
	donnees[Mesh.ARRAY_COLOR] = couleurs
	donnees[Mesh.ARRAY_INDEX] = indices
	var disque := ArrayMesh.new()
	disque.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	return disque


func configurer(nombre: int) -> void:
	_vue = Rect2()
	_points.instance_count = nombre


func dessiner(canvas: CanvasItem, points: PackedVector2Array, vue: Rect2) -> void:
	if points.is_empty():
		return
	if not _points.mesh:
		_points.mesh = _disque()
	if vue != _vue:
		_vue = vue
		var n := 0
		for point in points:
			if vue.has_point(point):
				_points.set_instance_transform_2d(n, Transform2D(0., point))
				n += 1
		_points.visible_instance_count = n
	if _points.visible_instance_count > 0:
		canvas.draw_multimesh(_points, null)
