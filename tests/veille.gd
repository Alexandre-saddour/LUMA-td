extends SceneTree
## Carte 2. Vérifier le cratère et les animations dans la scène de campagne.
const Controle := preload("res://scripts/presentation/map/terrain/controle.gd")
var erreurs := 0


func _initialize() -> void:
	_essayer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _essayer() -> void:
	var jeu := preload("res://scenes/niveau_02.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	jeu.session.profile.prologue = "complete"
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	chemin.curve = chemin.curve.duplicate(true)
	root.add_child(jeu)
	jeu.set_process(false)
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var veille := carte.get_node("Decor/Veille")
	var lunette := veille.get_node("Lunette") as Sprite2D
	var lampe := veille.get_node("Lanterne2") as Sprite2D
	_verifier(veille.visible and ile.texture == veille.CIEL and ile.get_node("Collines").visible
			and chemin.illustration_active and Controle.verifier(chemin, carte.layout()).is_empty(),
			"La spirale et les terrasses correspondent")
	_verifier(veille.chutes.size() == 2, "Les deux cascades du cratère sont actives")
	for chute: Vector4 in veille.chutes:
		var libre := true
		for i in range(0, ceili(chute.w) + 1, 4):
			var point := Vector2(chute.x, chute.y + i)
			var proche: Vector2 = chemin.curve.get_closest_point(point)
			libre = libre and point.distance_to(proche) > chemin.largeur / (2.0 * chemin.scale.x)
		_verifier(libre, "La chute reste entre les spires de la route")
	for cote in ["CielOuest", "CielEst"]:
		var nuages := ile.get_node(cote) as Sprite2D
		_verifier(nuages.visible and nuages.show_behind_parent, "Les nuages restent derrière les falaises")
	var visee := lunette.transform
	var origine := lampe.position
	var depart := lampe.rotation
	jeu.actualiser(2.5)
	_verifier(not visee.is_equal_approx(lunette.transform) and not is_equal_approx(depart, lampe.rotation)
			and lampe.position == origine, "La lunette et les lanternes pivotent en préparation")
	var pose := lunette.transform
	var suspension := lampe.transform
	var heure: float = veille._temps
	jeu.session.menu("pause")
	jeu.actualiser(1.7)
	_verifier(veille._temps == heure and lunette.transform.is_equal_approx(pose)
			and lampe.transform.is_equal_approx(suspension), "La pause arrête la veillée")
	jeu.session.back()
	jeu.actualiser(1.95)
	_verifier(is_equal_approx(veille._temps, heure + 1.95) and not lunette.transform.is_equal_approx(pose)
			and lampe.position == origine, "La lunette reprend sa course et la lanterne reste ancrée")
	var ancre: Vector2 = chemin.curve.get_point_position(1)
	chemin.curve.set_point_position(1, ancre + Vector2.UP * 5.)
	await process_frame
	_verifier(not veille.visible and not ile.get_node("Collines").visible
			and not ile.get_node("CielEst").visible and ile.texture.resource_path == ExtendedSky.NACRE,
			"Une route déplacée retire l'illustration périmée")
	chemin.curve.set_point_position(1, ancre)
	await process_frame
	_verifier(veille.visible and ile.texture == veille.CIEL and chemin.illustration_active,
			"Rétablir la spirale restaure la veillée")
	jeu.free()
	print("Opale • ciel, cascades, pause et tracé • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
