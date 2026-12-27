extends SceneTree
## Pont de fabrication pour les compositions dessinées hors du moteur.
## Le repère, les Bézier et la signature proviennent de la scène, sans copie du tracé.
const Precalcul := preload("res://scripts/presentation/map/terrain/relief_precalcule.gd")
const Reliefs := preload("reliefs.gd")
const Pont := preload("res://scripts/presentation/map/terrain/pont.gd")


func _initialize() -> void:
	_relever.call_deferred()


func _relever() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_valid_identifier():
		quit(1)
		return
	var carte: Node2D = load("res://scenes/%s.tscn" % args[0]).instantiate()
	var releve := Reliefs.new()
	releve.installer(carte)
	if not releve.erreurs.is_empty():
		push_error(", ".join(releve.erreurs))
		carte.free()
		releve.free()
		quit(1)
		return
	var chemin := releve.chemin
	var plan := {
		"signature": Precalcul.mesurer(chemin),
		"largeur": chemin.largeur / absf(chemin.scale.x),
		"projection": chemin.projection_y,
		"socles": {}, "voies": []
	}
	for id in releve.supports:
		var p: Vector2 = releve.supports[id]
		plan.socles[id] = [p.x, p.y]
	for courbe: Curve2D in chemin.courbes():
		var segments := []
		for i in courbe.point_count:
			var p := courbe.get_point_position(i)
			var a := p + courbe.get_point_in(i)
			var b := p + courbe.get_point_out(i)
			segments.append([p.x, p.y, a.x, a.y, b.x, b.y])
		plan.voies.append(segments)
	# Les ouvrages d'un relief illustré ont les mêmes appuis qu'en mode dynamique.
	plan["signature_cours"] = Precalcul.mesurer_cours(chemin)
	plan["cours"] = []
	for lit in chemin.cours:
		if not lit or not lit.courbe or lit.courbe.point_count < 2:
			push_error("Cours incomplet dans " + args[0])
			carte.free()
			releve.free()
			quit(1)
			return
		var points := []
		for p in lit.courbe.get_baked_points():
			points.append([p.x, p.y])
		var ponts := []
		for pont in Pont.trouver(chemin.courbes(), lit, plan.largeur, plan.projection):
			var t: Transform2D = pont.pose
			ponts.append({
				"pose": [t.x.x, t.x.y, t.y.x, t.y.y, t.origin.x, t.origin.y],
				"longueur": pont.demi_longueur, "largeur": pont.demi_largeur,
				"anomalie": pont.anomalie
			})
		plan.cours.append({"points": points, "largeur": lit.largeur, "ponts": ponts})
	print(JSON.stringify(plan, "", true, true))
	carte.free()
	releve.free()
	quit()
