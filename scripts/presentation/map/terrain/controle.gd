extends RefCounted
## Contrôles hors combat, dans le repère du dessin. Les marges utilisent le
## plan du sol pour tenir compte de la perspective des pistes et des socles.
const Pont := preload("pont.gd")
const Terrasse := preload("terrasse.gd")
const Ancrage := preload("ancrage.gd")

static func _tablier(pont: Pont) -> PackedVector2Array:
	var coin := Vector2(pont.demi_longueur, pont.demi_largeur)
	var oppose := Vector2(coin.x, -coin.y)
	return pont.pose * PackedVector2Array([coin, oppose, -coin, -oppose])

static func verifier(chemin: Path2D, plateau: BoardLayout) -> PackedStringArray:
	var erreurs := PackedStringArray()
	var k := 1.0 / absf(chemin.scale.x)
	var projection := Vector2(1.0, chemin.projection_y)
	var traces: Array[Curve2D] = chemin.courbes()
	var decor := chemin.get_node_or_null("../Decor")
	if decor:
		for piece in decor.get_children():
			if piece is Terrasse and chemin.relief_dynamique():
				_terrasse(piece, chemin, traces, plateau, erreurs)
			if piece is Ancrage:
				_accessoire(piece, chemin, traces, plateau, erreurs)
	if chemin.relief_actif and chemin.relief_precalcule and not chemin.relief_precalcule.valable(chemin):
		erreurs.append("Relief précalculé périmé. Recomposer le décor après le changement de voie ou de socle.")
	if not chemin.relief_dynamique():
		return erreurs
	for i in chemin.ponts.size():
		var pont: Pont = chemin.ponts[i]
		var prefixe := "Pont %d à %s • " % [i + 1, pont.pose.origin.round()]
		if pont.anomalie:
			erreurs.append(prefixe + pont.anomalie)
		for j in i:
			if not Geometry2D.intersect_polygons(_tablier(pont), _tablier(chemin.ponts[j])).is_empty():
				erreurs.append(prefixe + "chevauche le pont %d" % (j + 1))
	for lit in chemin.cours:
		if not lit or not lit.courbe or lit.courbe.point_count < 2:
			erreurs.append("Lit sans courbe exploitable")
			continue
		for i in plateau.slots.size():
			var p := chemin.transform.affine_inverse() * plateau.slots[i]
			var delta: Vector2 = p - lit.courbe.get_closest_point(p)
			if (delta / projection).length() < 54.0 * k + lit.largeur * 0.5:
				erreurs.append("Berge sous le socle %d à %s" % [i + 1, p.round()])
		# Une tangence peut masquer une rive sans produire de croisement d'axes.
		for i in traces.size():
			var trace := traces[i]
			var marge: float = (lit.largeur + chemin.largeur * k) * 0.5
			for s in range(0, ceili(trace.get_baked_length()), 3):
				var p := trace.sample_baked(s)
				var delta: Vector2 = p - lit.courbe.get_closest_point(p)
				if (delta / projection).length() >= marge:
					continue
				var sur_pont := false
				for pont: Pont in chemin.ponts:
					if pont.voie == i and pont.cours == lit and absf(pont.abscisse - s) < marge * 2.0 + pont.demi_longueur:
						sur_pont = true
						break
				if not sur_pont:
					erreurs.append("Voie %d au contact d'une rive sans pont à %s" % [i + 1, p.round()])
					break
	return erreurs

static func _accessoire(piece: Ancrage, chemin: Path2D, traces: Array[Curve2D], plateau: BoardLayout, erreurs: PackedStringArray) -> void:
	var prefixe := str(piece.name) + " • "
	if piece.anomalie:
		erreurs.append(prefixe + piece.anomalie)
		return
	if piece.degagement <= 0:
		return
	var pivot := chemin.to_local(piece.global_position)
	var k := 1.0 / absf(chemin.scale.x)
	for trace in traces:
		if pivot.distance_to(trace.get_closest_point(pivot)) < piece.degagement + chemin.largeur * k * 0.5:
			erreurs.append(prefixe + "accessoire sur la piste")
	for i in plateau.slots.size():
		if pivot.distance_to(chemin.transform.affine_inverse() * plateau.slots[i]) < piece.degagement + 54.0 * k:
			erreurs.append(prefixe + "accessoire sur " + plateau.slot_ids[i])

static func _terrasse(piece: Terrasse, chemin: Path2D, traces: Array[Curve2D], plateau: BoardLayout, erreurs: PackedStringArray) -> void:
	var prefixe := str(piece.name) + " • "
	if not piece.manquants.is_empty():
		erreurs.append(prefixe + "socles introuvables " + ", ".join(piece.manquants))
	var contour := (chemin.global_transform.affine_inverse() * piece.global_transform) * piece.sommets
	if contour.size() < 3 or Geometry2D.triangulate_polygon(contour).is_empty():
		erreurs.append(prefixe + "contour invalide")
		return
	for trace in traces:
		if not Geometry2D.intersect_polyline_with_polygon(trace.get_baked_points(), contour).is_empty():
			erreurs.append(prefixe + "la piste traverse le plateau")
	for lit in chemin.cours:
		if lit and lit.courbe and not Geometry2D.intersect_polyline_with_polygon(lit.courbe.get_baked_points(), contour).is_empty():
			erreurs.append(prefixe + "le lit traverse le plateau")
	for i in plateau.slots.size():
		if plateau.slot_ids[i] not in piece.supports and Geometry2D.is_point_in_polygon(chemin.transform.affine_inverse() * plateau.slots[i], contour):
			erreurs.append(prefixe + "socle étranger " + plateau.slot_ids[i])
