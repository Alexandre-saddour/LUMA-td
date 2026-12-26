extends MultiMeshInstance2D
## Une instance par tiret. L'anneau tourne dans le plan du sol, avant projection.
const FRANGE := 1.25
const DEMI_TRAIT := 1.41421356 # Cœur opaque du trait anticrénelé de largeur 4.
const FRACTION_DU_PAS := 0.56

var _rayon := 0.0

func configurer(rayon: float, couleur: Color) -> void:
	modulate = couleur
	if _rayon == rayon:
		return
	_rayon = rayon
	var nombre := maxi(1, roundi(TAU * rayon / 25.0))
	var pas := TAU / nombre
	if not multimesh:
		multimesh = MultiMesh.new()
	multimesh.mesh = _tiret(pas * FRACTION_DU_PAS)
	multimesh.instance_count = nombre
	for i in nombre:
		multimesh.set_instance_transform_2d(i, Transform2D(i * pas, Vector2.ZERO))

func _tiret(angle: float) -> ArrayMesh:
	# Quatre points comme draw_arc. Aux deux extrémités, la frange dépasse
	# aussi dans le sens de la tangente pour adoucir les coins.
	var sommets := PackedVector2Array()
	var couleurs := PackedColorArray()
	var indices := PackedInt32Array()
	var demi_pas := angle / 6.0
	for i in 4:
		var a := i * angle / 3.0
		var point := Vector2.from_angle(a) * _rayon
		var normale := Vector2.from_angle(a) / cos(demi_pas)
		var bout := Vector2.ZERO
		if i == 0 or i == 3:
			var sens := 1.0 if i == 0 else -1.0
			normale = Vector2.from_angle(a + sens * demi_pas)
			bout = normale.orthogonal() * sens * FRANGE
		for signe: float in [1.0, -1.0]:
			var bord := point + normale * signe * DEMI_TRAIT
			sommets.append(bord)
			sommets.append(bord + normale * signe * FRANGE + bout)
			couleurs.append(Color.WHITE)
			couleurs.append(Color(Color.WHITE, 0.0))
		var k := 4 * i
		if i == 0 or i == 3:
			indices.append_array(PackedInt32Array([k, k+1, k+2, k+1, k+2, k+3]))
		if i > 0:
			# Partie opaque et ses deux lisières.
			for j in [Vector2i(0, 2), Vector2i(1, 0), Vector2i(2, 3)]:
				var p: int = k + j.x
				var q: int = k + j.y
				indices.append_array(PackedInt32Array([p-4, q-4, p, q-4, p, q]))
	var donnees := []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = sommets
	donnees[Mesh.ARRAY_COLOR] = couleurs
	donnees[Mesh.ARRAY_INDEX] = indices
	var tiret := ArrayMesh.new()
	tiret.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	return tiret
