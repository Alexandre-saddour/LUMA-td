extends "res://atelier_luma/commun/controle.gd"

const VISIONNEUSE := preload("labo.tscn")
const RACINE := "res://build/labo-lucioles/"
const NOMBRES := [8, 11, 11, 10, 11, 11]
const CANOPEE := {
	"saule": Rect2(0, 0, 792, 355),
	"spores": Rect2(490, 0, 1110, 264),
	"minuit": Rect2(130, 53, 1170, 215)
}
const DETAILS := {
	"saule":[Vector2(70,0),Vector2(0,600)],
	"cascades":[Vector2(0,200),Vector2(0,565)],
	"racines":[Vector2(581,313),Vector2(111,476)],
	"marais":[Vector2(604,136),Vector2(1138,567)],
	"spores":[Vector2(27,0),Vector2(514,343)],
	"minuit":[Vector2(548,272),Vector2(85,462)]
}


func _initialize() -> void:
	_controler.call_deferred(RACINE, VISIONNEUSE, NOMBRES[0], preload("res://assets/atlas/bois/socle.svg"))


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage du modèle")
	_verifier(plan.couches.Ile.get_child(1).texture == preload("res://assets/atlas/bois/planete.svg"),
			"Planète des lucioles")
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
	for i in NOMBRES.size():
		var carte: Node2D = labo.plan
		_verifier(labo.taille_carte == carte.format, "Format de la carte")
		var cle: String = carte.cle
		_verifier(carte._supports.size() == NOMBRES[i], cle + " • nombre de socles")
		for s in carte._supports:
			_verifier(s is BuildSlot and s.texture == preload("res://assets/atlas/bois/socle.svg"),
					cle + " • vrai socle des lucioles")
		_verifier(labo.cible.texture.resource_path.ends_with("/" + cle + ".png"), "Comparaison désynchronisée")
		_touche(KEY_R)
		_touche(KEY_P)
		_touche(KEY_2)
		_touche(KEY_T)
		_verifier(not carte.eau.sous_lucioles, cle + " • reflets du décor masqué")
		_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
		var k: float = labo.echelle
		labo.suivant.pressed.emit()
		_verifier(labo.index == (i+1)%NOMBRES.size() and labo.plan.en_pause and labo.masque.visible and
				labo.echelle == k and not labo.plan.couches.Piste.visible, "Changement de carte")
		_touche(KEY_T)
		_verifier(labo.plan.couches.Piste.visible and labo.plan.eau.sous_lucioles, "Restauration des calques")
	_touche(KEY_LEFT)
	_verifier(labo.plan.cle == "minuit", "Carte précédente")
	_touche(KEY_RIGHT)
	_verifier(labo.plan.cle == "saule", "Bouclage")
	root.remove_child(labo)
	labo.free()
	for scene in preload("labo.gd").SCENES:
		var carte: Node2D = scene.instantiate()
		vue.add_child(carte)
		sortie = RACINE + carte.cle + "/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sortie))
		vue.size = Vector2i(carte.format)
		carte.en_pause = true
		carte.placer(0.)
		await _photo("Reconstruction", vue)
		var depart := vue.get_texture().get_image()
		carte.placer(1.33)
		await _photo("Mouvement", vue)
		var suite := vue.get_texture().get_image()
		var echelle: Vector2 = carte.format / carte.DESSIN
		var mobiles: Array = carte.carte.lucioles + carte.carte.get("chutes", []) + carte.carte.get("ondes", [])
		for point in mobiles + carte.carte.get("sporulation", []):
			var centre := Vector2(point[0],point[1]) * echelle
			var zone := Rect2i(Vector2i(centre)-Vector2i(23,23),Vector2i(46,46))
			_verifier(depart.get_region(zone).get_data() != suite.get_region(zone).get_data(),
					carte.cle + " • animation immobile en %s" % zone)
		for point in carte.carte.socles + carte.carte.fleches:
			var centre := Vector2(point[0],point[1]) * echelle
			var zone := Rect2i(Vector2i(centre)-Vector2i(8,6),Vector2i(16,12))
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
		if CANOPEE.has(carte.cle):
			var fenetre: Rect2 = CANOPEE[carte.cle]
			var facteur := 1728. / fenetre.size.x
			vue.size = Vector2i(1728, roundi(fenetre.size.y * facteur))
			carte.scale = Vector2.ONE * facteur
			carte.position = -fenetre.position * facteur
			await _photo("Cimes", vue)
		print("%s • %d socles • captures et mouvements" % [carte.cle, carte._supports.size()])
		vue.remove_child(carte)
		carte.free()
	sortie = RACINE
