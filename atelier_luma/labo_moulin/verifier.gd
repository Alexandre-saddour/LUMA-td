extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-moulin/", preload("labo.tscn"), 9,
			preload("res://assets/atlas/nacre/socle.svg"))


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage du modèle")
	_verifier(plan.couches.Ile.get_child(1).texture == preload("res://assets/atlas/nacre/planete.svg"),
			"Planète de Nacre")
	_verifier(plan.rotors.size() == 1, "Nombre de moulins")
	var rotor: Node2D = plan.rotors[0]
	var axe: Vector2 = rotor.global_position
	_touche(KEY_P)
	var t: float = plan.secondes
	plan._process(.5)
	_verifier(plan.en_pause and plan.secondes == t, "Arrêt du mouvement")
	labo.bouton_pause.pressed.emit()
	plan._process(.5)
	_verifier(plan.secondes > t and plan.reflets.secondes == plan.secondes, "Reprise du mouvement")
	_verifier(rotor.global_position.is_equal_approx(axe), "Centre de rotation")
	_touche(KEY_R)
	_verifier(plan.secondes == 0. and rotor.rotation == 0., "Retour à l’origine du moulin")
	var avant: Vector2 = plan._ombres[4].position
	var positions: Array = plan._supports.map(func(s: BuildSlot): return s.position)
	var decalage := Vector2(17, 7)
	positions[4] += decalage
	plan._placer_socles(positions)
	_verifier(plan._ombres[4].position.is_equal_approx(avant + decalage), "Ancrage de l’ombre")
	positions[4] -= decalage
	plan._placer_socles(positions)


func _captures(vue: SubViewport) -> void:
	vue.texture_mipmap_bias = -.32
	var carte := preload("moulin.tscn").instantiate()
	vue.add_child(carte)
	carte.en_pause = true
	carte.placer(0.)
	await _photo("Reconstruction", vue)
	var depart := vue.get_texture().get_image()
	carte.placer(1.37)
	await _photo("Mouvement", vue)
	var suite := vue.get_texture().get_image()
	for zone in [Rect2i(962, 4, 142, 113), Rect2i(1101, 637, 286, 86)]:
		_verifier(depart.get_region(zone).get_data() != suite.get_region(zone).get_data(),
				"Animation immobile en %s" % zone)
	for zone in [Rect2i(1029, 59, 7, 7), Rect2i(1010, 123, 46, 39),
			Rect2i(1341, 683, 96, 65), Rect2i(0, 186, 1672, 448), Rect2i(729, 702, 150, 113)]:
		_verifier(depart.get_region(zone).get_data() == suite.get_region(zone).get_data(),
				"Débordement sur un élément fixe à %s" % zone)
	carte.placer(0.)
	carte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for cle in ["Details", "Acces", "Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain", vue)
	for cle in carte.couches:
		carte.couches[cle].show()
	vue.size = Vector2i(1470, 864)
	carte.scale = Vector2.ONE * 3.
	carte.position = -3. * Vector2(935, 0)
	await _photo("Moulin", vue)
	carte.position = -3. * Vector2(967, 544)
	await _photo("Bassin", vue)
	carte.position = -3. * Vector2(54, 554)
	await _photo("Hameau", vue)
