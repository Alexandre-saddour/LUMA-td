extends "res://atelier_luma/commun/controle.gd"

const VISIONNEUSE := preload("labo.tscn")
const RACINE := "res://build/labo-desert/"
const NOMBRES := [9, 11, 10, 12, 10, 10]
const DETAILS := {
	"arche":[Vector2(1072,0),Vector2(189,570)],
	"dunes":[Vector2(915,14),Vector2(1016,525)],
	"mirages":[Vector2(291,275),Vector2(935,302)],
	"aiguilles":[Vector2(533,336),Vector2(1124,441)],
	"vallee":[Vector2(506,342),Vector2(34,558)],
	"salines":[Vector2(1100,202),Vector2(1096,422)]
}


func _initialize() -> void:
	_controler.call_deferred(RACINE, VISIONNEUSE, NOMBRES[0], preload("res://assets/atlas/desert/socle.svg"))


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage du modèle")
	_verifier(plan.couches.Ile.get_child(1).texture == preload("calques/sieste.svg"),
			"Planète du Désert solaire")
	_touche(KEY_P)
	var t: float = plan.secondes
	plan._process(.5)
	_verifier(plan.en_pause and plan.secondes == t, "Arrêt du mouvement")
	labo.bouton_pause.pressed.emit()
	plan._process(.5)
	_verifier(plan.secondes > t and plan.mouvement.secondes == plan.secondes, "Reprise du mouvement")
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
			_verifier(s is BuildSlot and s.texture == preload("res://assets/atlas/desert/socle.svg"),
					cle + " • vrai socle du désert")
		_verifier(labo.cible.texture.resource_path.ends_with("/" + cle + ".png"), "Comparaison désynchronisée")
		_touche(KEY_R)
		_touche(KEY_P)
		_touche(KEY_2)
		_touche(KEY_T)
		_verifier(not carte.couches.Details.visible, cle + " • décor masqué")
		_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
		var k: float = labo.echelle
		labo.suivant.pressed.emit()
		_verifier(labo.index == (i+1)%NOMBRES.size() and labo.plan.en_pause and labo.masque.visible and
				labo.echelle == k and not labo.plan.couches.Piste.visible, "Changement de carte")
		_touche(KEY_T)
		_verifier(labo.plan.couches.Piste.visible and labo.plan.couches.Details.visible, "Restauration des calques")
	_touche(KEY_LEFT)
	_verifier(labo.plan.cle == "salines", "Carte précédente")
	_touche(KEY_RIGHT)
	_verifier(labo.plan.cle == "arche", "Bouclage")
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
		var mobiles := []
		for motif in ["sable", "eclats", "pierres", "filets", "fleurs", "vent"]:
			for p in carte.carte.get(motif, []):
				if motif == "vent":
					mobiles.append([p[0] + p[2]*.59, p[1]-26.])
				else:
					mobiles.append(p)
		_verifier(not mobiles.is_empty(), carte.cle + " • mouvement attendu")
		for point in mobiles:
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
		print("%s • %d socles • captures et mouvements" % [carte.cle, carte._supports.size()])
		vue.remove_child(carte)
		carte.free()
	sortie = RACINE
