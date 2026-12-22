extends RefCounted
## Variante jouable du labo. Dessiner d’abord les trajectoires dans le repère
## de Chemin, puis ajuster les rives. Aucune ressource de campagne n’est éditée.
## Troisième nombre facultatif = longueur réservée au raccord dans le plan du sol.
const HAUT := [
	[72, 448], [294, 346, 64], [505.12, 431], [420, 474], [331, 417],
	[258, 469], [464, 529], [654, 447], [558, 374], [715, 344, 49],
	[881, 392], [819, 445], [702, 403], [780, 480], [887, 501], [960, 549]
]
const OUEST := [[155.04, 558], [52, 616], [85, 737]]
# En miroir dans la moitié droite. Laisser les commandes de zoom dégagées.
const EST := [[178.81, 553], [52, 600, 29], [149, 675, 30], [153, 732, 26]]
const RETOUR := [
	[275, 819, 54], [403, 754], [257, 670], [351, 613], [508, 706],
	[740, 588], [843, 552], [671, 772], [814, 819], [937, 632], [960, 549]
]


static func _courbe(sommets: Array, est: bool, projection: float) -> Curve2D:
	var trace := Curve2D.new()
	trace.bake_interval = 2.
	var sol := Vector2(1., projection)
	var points := PackedVector2Array()
	for s in sommets:
		points.append(Vector2(1920. - s[0] if est else s[0], s[1]) / sol)
	trace.add_point(points[0] * sol)
	for i in range(1, points.size() - 1):
		var angle := points[i]
		var entree := points[i - 1] - angle
		var sortie := points[i + 1] - angle
		var marge := float(sommets[i][2]) if sommets[i].size() == 3 else 38.
		var rayon := minf(marge, .45 * minf(entree.length(), sortie.length()))
		var a := entree.normalized() * rayon * sol
		var b := sortie.normalized() * rayon * sol
		# Conversion exacte du congé quadratique en Bézier cubique.
		trace.add_point(angle * sol + a, Vector2.ZERO, -a * (2./3.))
		trace.add_point(angle * sol + b, -b * (2./3.))
	trace.add_point(points[-1] * sol)
	return trace


static func appliquer(carte: MapView) -> void:
	var chemin := carte.get_node("Chemin")
	var projection: float = chemin.projection_y
	chemin.curve = _courbe(HAUT, false, projection)
	var branches: Array = chemin.voies.duplicate()
	var sommets := [HAUT, OUEST + RETOUR, EST + RETOUR]
	for i in branches.size():
		var voie: Resource = branches[i].duplicate()
		voie.courbe = _courbe(sommets[i], i != 1, projection)
		branches[i] = voie
	chemin.voies = branches
	_placements(carte, chemin)


static func _placements(carte: MapView, chemin: Path2D) -> void:
	var fichier := "res://atelier_luma/labo_29/dessin/postes.json"
	var postes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(fichier))
	assert(postes.size() == carte.get_node("Socles").get_child_count(), "Remplacer tous les emplacements du labo")
	var repere: Transform2D = carte.get_node("Socles").transform.affine_inverse() * chemin.transform
	for cle in postes:
		var s := carte.socle_par_id(cle)
		var p: Array = postes[cle]
		s.position = repere * Vector2(p[0], p[1])
		s.orientation = p[2]
