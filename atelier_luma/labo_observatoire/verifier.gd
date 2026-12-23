extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-observatoire/", preload("labo.tscn"), 9,
			preload("res://assets/atlas/nacre/socle.svg"))


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage du modèle")
	_verifier(plan.z_index + plan.couches.Ile.z_index >= 0 and labo.masque.z_index > plan.z_index + 2,
			"Superposition du fond, de la scène et du comparateur")
	_verifier(plan.couches.Ile.get_child(1).texture == preload("res://assets/atlas/nacre/planete.svg"),
			"Planète de Nacre")
	_verifier(plan.lunettes.size() == 1, "Nombre de télescopes")
	var lunette: Node2D = plan.lunettes[0]
	var axe: Vector2 = lunette.global_position
	_touche(KEY_P)
	var t: float = plan.secondes
	plan._process(.5)
	_verifier(plan.en_pause and plan.secondes == t, "Arrêt du mouvement")
	labo.bouton_pause.pressed.emit()
	plan._process(.5)
	_verifier(plan.secondes > t and plan.reflets.secondes == plan.secondes, "Reprise du mouvement")
	_verifier(lunette.global_position.is_equal_approx(axe), "Centre de rotation")
	# La lentille doit rester dans le cadre aux deux extrêmes.
	for sens in [-1., 1.]:
		plan.placer(plan.visee.periode * (.5 + sens * .25))
		var lentille: Vector2 = lunette.to_global(Vector2(74, 0))
		_verifier(plan.to_local(lentille).y >= 16., "Lentille hors cadre")
		_verifier(lunette.global_position.is_equal_approx(axe), "Déplacement du pivot")
	_touche(KEY_R)
	_verifier(plan.secondes == 0. and is_equal_approx(lunette.rotation, deg_to_rad(-27.)), "Retour à l’origine de la lunette")
	var avant: Vector2 = plan._ombres[4].position
	var positions: Array = plan._supports.map(func(s: BuildSlot): return s.position)
	var decalage := Vector2(17, 7)
	positions[4] += decalage
	plan._placer_socles(positions)
	_verifier(plan._ombres[4].position.is_equal_approx(avant + decalage), "Ancrage de l’ombre")
	positions[4] -= decalage
	plan._placer_socles(positions)


func _captures(vue: SubViewport) -> void:
	vue.texture_mipmap_bias = -.68
	var carte := preload("observatoire.tscn").instantiate()
	vue.add_child(carte)
	carte.en_pause = true
	carte.placer(0.)
	await _photo("Reconstruction", vue)
	var depart := vue.get_texture().get_image()
	carte.placer(1.37)
	await _photo("Mouvement", vue)
	var suite := vue.get_texture().get_image()
	for zone in [Rect2i(500, 7, 86, 66), Rect2i(582, 504, 114, 39),
			Rect2i(819, 663, 84, 121), Rect2i(208, 622, 187, 111), Rect2i(997, 11, 64, 86)]:
		_verifier(depart.get_region(zone).get_data() != suite.get_region(zone).get_data(),
				"Animation immobile en %s" % zone)
	for zone in [Rect2i(400, 82, 133, 87), Rect2i(1024, 341, 53, 166),
			Rect2i(883, 420, 116, 65), Rect2i(709, 480, 108, 73), Rect2i(1145, 632, 171, 146),
			Rect2i(1295, 262, 340, 222), Rect2i(24, 242, 307, 248)]:
		_verifier(depart.get_region(zone).get_data() == suite.get_region(zone).get_data(),
				"Débordement sur un élément fixe à %s" % zone)
	carte.placer(3.43)
	await _photo("Lecture", vue)
	var lecture := vue.get_texture().get_image()
	var livre := Rect2i(1027, 724, 59, 42)
	_verifier(depart.get_region(livre).get_data() != lecture.get_region(livre).get_data(),
			"Feuillet immobile")
	carte.placer(0.)
	carte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for cle in ["Details", "Acces", "Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain", vue)
	var eau := vue.get_texture().get_image()
	carte.couches.Piste.show()
	carte.couches.Piste.position = Vector2(-33, -10)
	await _photo("Traversee", vue)
	var essai := vue.get_texture().get_image()
	var sous_pont := Rect2i(902, 328, 12, 12)
	_verifier(eau.get_region(sous_pont).get_data() == essai.get_region(sous_pont).get_data(),
			"L'ancienne traversée laisse une empreinte sur le lac")
	carte.couches.Piste.position = Vector2.ZERO
	await _photo("Appuis", vue)
	var en_place := vue.get_texture().get_image()
	_verifier(eau.get_region(sous_pont).get_data() != en_place.get_region(sous_pont).get_data(),
			"Ombre absente sous la traversée")
	for cle in carte.couches:
		carte.couches[cle].show()
	vue.size = Vector2i(1470, 864)
	carte.scale = Vector2.ONE * 3.
	carte.position = -3. * Vector2(220,0)
	await _photo("Observatoire", vue)
	carte.position = -3. * Vector2(765,289)
	await _photo("Bassin", vue)
	carte.position = -3. * Vector2(917,564)
	await _photo("Bibliotheque", vue)
