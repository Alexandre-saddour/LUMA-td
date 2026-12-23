extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-nacre/", preload("labo.tscn"), 9,
			preload("res://assets/atlas/nacre/socle.svg"))


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage du modèle")
	_verifier(plan.couches.Ile.get_child(1).texture == preload("res://assets/atlas/nacre/planete.svg"),
			"Planète de Nacre")
	_touche(KEY_P)
	var t: float = plan.courant.secondes
	plan.courant._process(.5)
	_verifier(plan.courant.en_pause and plan.courant.secondes == t, "Arrêt du courant")
	labo.bouton_pause.pressed.emit()
	plan.courant._process(.5)
	_verifier(plan.courant.secondes > t, "Reprise du courant")
	_touche(KEY_R)
	_verifier(plan.courant.secondes == 0., "Retour à l’origine du courant")
	var avant: Vector2 = plan._ombres[4].position
	var positions: Array = plan._supports.map(func(s: BuildSlot): return s.position)
	var decalage := Vector2(17, 7)
	positions[4] += decalage
	plan._placer_socles(positions)
	_verifier(plan._ombres[4].position.is_equal_approx(avant + decalage), "Ancrage de l’ombre")
	positions[4] -= decalage
	plan._placer_socles(positions)


func _captures(vue: SubViewport) -> void:
	var carte := preload("nacre.tscn").instantiate()
	vue.add_child(carte)
	carte.courant.en_pause = true
	carte.courant.placer(0.)
	await _photo("Reconstruction", vue)
	var depart := vue.get_texture().get_image()
	carte.courant.placer(.71)
	await _photo("Courant", vue)
	var suite := vue.get_texture().get_image()
	for zone in [Rect2i(802, 159, 83, 34), Rect2i(891, 329, 73, 57),
			Rect2i(781, 670, 76, 80), Rect2i(614, 760, 145, 52)]:
		_verifier(depart.get_region(zone).get_data() != suite.get_region(zone).get_data(),
				"Courant immobile en %s" % zone)
	for zone in [Rect2i(816, 290, 66, 56), Rect2i(801, 565, 96, 55),
			Rect2i(904, 435, 63, 31), Rect2i(1036, 630, 248, 103)]:
		_verifier(depart.get_region(zone).get_data() == suite.get_region(zone).get_data(),
				"Débordement sur un élément fixe à %s" % zone)
	carte.courant.placer(0.)
	carte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for cle in ["Details", "Acces", "Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain", vue)
	# Vérifier les rives en décalant la piste sur la maquette de contrôle.
	carte.couches.Piste.show()
	carte.couches.Piste.position = Vector2(-32, -40)
	await _photo("Traversee-decalee", vue)
	carte.couches.Piste.position = Vector2.ZERO
	for cle in carte.couches:
		carte.couches[cle].show()
	vue.size = Vector2i(1470, 1020)
	carte.scale = Vector2.ONE * 3.
	carte.position = -3. * Vector2(551, 497)
	await _photo("Cascade", vue)
	carte.position = -3. * Vector2(628, 168)
	await _photo("Passage", vue)
