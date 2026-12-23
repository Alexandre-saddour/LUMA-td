extends "res://atelier_luma/commun/controle.gd"

const VISIONNEUSE := preload("labo.tscn")
const RACINE := "res://build/labo-trois-lunes/"
const ANIMATIONS := {
	"voilier": [Rect2i(884,708,42,38), Rect2i(1110,611,122,52)],
	"lotus": [Rect2i(550,684,108,74), Rect2i(258,658,58,66), Rect2i(222,781,88,121)],
	"arches": [Rect2i(319,115,41,52), Rect2i(361,676,41,60), Rect2i(1002,21,202,52),
			Rect2i(1440,672,46,54)]
}
const DETAILS := {
	"voilier": [Vector2(230,0), Vector2(649,528)],
	"lotus": [Vector2(286,0), Vector2(148,603)],
	"arches": [Vector2(273,0), Vector2(87,586)]
}


func _initialize() -> void:
	_controler.call_deferred(RACINE, VISIONNEUSE, 9, preload("res://assets/atlas/nacre/socle.svg"))


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage du modèle")
	_verifier(plan.couches.Ile.get_child(1).texture == preload("res://assets/atlas/nacre/planete.svg"),
			"Planète de Nacre")
	_touche(KEY_P)
	var t: float = plan.secondes
	plan._process(.5)
	_verifier(plan.en_pause and plan.secondes == t, "Arrêt du mouvement")
	labo.bouton_pause.pressed.emit()
	plan._process(.5)
	_verifier(plan.secondes > t and plan.eau.secondes == plan.secondes, "Reprise du mouvement")
	_touche(KEY_R)
	_verifier(plan.secondes == 0., "Retour à l’origine")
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
	labo = VISIONNEUSE.instantiate()
	root.add_child(labo)
	await process_frame
	for i in 3:
		var carte: Node2D = labo.plan
		var cle: String = carte.cle
		_verifier(carte._supports.size() == 9, cle + " • 9 socles")
		for s in carte._supports:
			_verifier(s is BuildSlot and s.texture == preload("res://assets/atlas/nacre/socle.svg"),
					cle + " • vrai socle de Nacre")
		_verifier(labo.cible.texture.resource_path.ends_with("/" + cle + ".png"), "Comparaison désynchronisée")
		_touche(KEY_R)
		_touche(KEY_P)
		_touche(KEY_2)
		_touche(KEY_T)
		_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
		var k: float = labo.echelle
		labo.suivant.pressed.emit()
		_verifier(labo.index == (i+1)%3 and labo.plan.en_pause and labo.masque.visible and
				labo.echelle == k and not labo.plan.couches.Piste.visible, "Changement de carte")
		_touche(KEY_T)
		_verifier(labo.plan.couches.Piste.visible, "Restauration des calques")
	_touche(KEY_LEFT)
	_verifier(labo.plan.cle == "arches", "Carte précédente")
	_touche(KEY_RIGHT)
	_verifier(labo.plan.cle == "voilier", "Bouclage")
	root.remove_child(labo)
	labo.free()
	for scene in [preload("voilier.tscn"), preload("lotus.tscn"), preload("arches.tscn")]:
		var carte: Node2D = scene.instantiate()
		vue.add_child(carte)
		sortie = RACINE + carte.cle + "/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sortie))
		vue.size = Vector2i(carte.TAILLE)
		carte.en_pause = true
		carte.placer(0.)
		await _photo("Reconstruction", vue)
		var depart := vue.get_texture().get_image()
		carte.placer(1.33)
		await _photo("Mouvement", vue)
		var suite := vue.get_texture().get_image()
		if carte.cle == "voilier":
			var ciel := Rect2i(614, 8, 183, 124)
			_verifier(depart.get_region(ciel).get_data() == suite.get_region(ciel).get_data(),
					"Le voilier doit rester immobile, y compris sa voile")
		for zone in ANIMATIONS[carte.cle]:
			_verifier(depart.get_region(zone).get_data() != suite.get_region(zone).get_data(),
					carte.cle + " • animation immobile en %s" % zone)
		for zone in [Rect2i(423,306,105,68),Rect2i(660,565,323,45),Rect2i(1343,305,266,163),
				Rect2i(1009,336,68,186), Rect2i(892,423,97,57)]:
			_verifier(depart.get_region(zone).get_data() == suite.get_region(zone).get_data(),
					carte.cle + " • mouvement sur un élément fixe à %s" % zone)
		carte.placer(0.)
		carte.couches.Socles.hide()
		await _photo("Sans-socles", vue)
		for nom in ["Details","Piste","Acces"]:
			carte.couches[nom].hide()
		await _photo("Terrain", vue)
		carte.couches.Piste.show()
		carte.couches.Piste.position = Vector2(20, -32)
		await _photo("Traversee", vue)
		carte.couches.Piste.position = Vector2.ZERO
		for nom in carte.couches:
			carte.couches[nom].show()
		vue.size = Vector2i(1392, 816)
		carte.scale = Vector2.ONE * 2.65
		for j in 2:
			carte.position = -2.65 * DETAILS[carte.cle][j]
			await _photo(["Hauteurs","Premier-plan"][j], vue)
		if carte.cle == "lotus":
			carte.scale = Vector2.ONE * 5.
			carte.position = -5. * Vector2(258, 351)
			await _photo("Escalier", vue)
		elif carte.cle == "arches":
			carte.scale = Vector2.ONE * 3.
			carte.position = -3. * Vector2(1208, 554)
			await _photo("Bosquet", vue)
		print(carte.cle + " • captures, animations, piste et socles vérifiés")
		vue.remove_child(carte)
		carte.free()
	sortie = RACINE
