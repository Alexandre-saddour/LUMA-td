extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-forges/", preload("labo.tscn"), 15)


func _controler_plan(plan: Node2D) -> void:
	var moteur: Node2D = plan.rouages
	_verifier(moteur.roues.size() == 6, "Nombre de roues")
	moteur.placer(0.)
	var angles := []
	for roue in moteur.roues:
		angles.append(roue.material.get_shader_parameter("angle"))
	moteur._process(.5)
	for i in angles.size():
		var mat: ShaderMaterial = moteur.roues[i].material
		_verifier(mat.get_shader_parameter("angle") != angles[i], "Roue immobile %d" % i)
	_touche(KEY_P)
	moteur._process(.5)
	_verifier(moteur.en_pause and moteur.secondes == .5, "Pause inactive")
	labo.bouton_pause.pressed.emit()
	_verifier(not moteur.en_pause, "Reprise impossible")
	_touche(KEY_G)
	moteur._process(.5)
	_verifier(not moteur.visible and moteur.secondes == .5, "Masquage des roues")
	_touche(KEY_P)
	_touche(KEY_R)
	_verifier(moteur.visible and not moteur.en_pause and moteur.secondes == 0., "Retour à l’origine")


# Vérifier le mouvement sur le rendu, y compris les petites roues presque
# totalement masquées. Un uniforme qui change ne suffit pas à le garantir.
func _controler_mouvement(depart: Image, suite: Image) -> void:
	var fenetres := {
		"acier": Rect2i(530, 600, 125, 97),
		"cuivre": Rect2i(963, 615, 131, 79),
		"renvoi": Rect2i(782, 645, 63, 53),
		"treuil ouest": Rect2i(482, 426, 108, 36),
		"treuil est": Rect2i(1080, 426, 105, 36),
		"couronne": Rect2i(735, 370, 197, 34)
	}
	for nom in fenetres:
		var zone: Rect2i = fenetres[nom]
		var ecarts := 0
		for x in range(zone.position.x, zone.end.x):
			for y in range(zone.position.y, zone.end.y):
				var d := depart.get_pixel(x, y) - suite.get_pixel(x, y)
				if absf(d.r) + absf(d.g) + absf(d.b) > .12:
					ecarts += 1
		_verifier(ecarts > 100, "Rotation invisible dans le rendu du mécanisme " + nom)
		print("%s • %d pixels en mouvement" % [nom, ecarts])
	# Échantillons entièrement opaques. Le lissage du liseré des socles
	# mélange une fraction du fond sur les pixels de contour.
	for zone in [Rect2i(761, 560, 165, 42), Rect2i(808, 420, 53, 27),
			Rect2i(529, 470, 30, 24), Rect2i(1112, 470, 30, 24),
			Rect2i(814, 715, 26, 21), Rect2i(593, 719, 33, 18)]:
		_verifier(depart.get_region(zone).get_data() == suite.get_region(zone).get_data(),
				"Le métal déborde sur un élément fixe à %s" % zone)


func _captures(vue: SubViewport) -> void:
	var carte := preload("forges.tscn").instantiate()
	vue.add_child(carte)
	carte.rouages.en_pause = true
	carte.rouages.placer(0.)
	await _photo("Reconstruction", vue)
	var depart := vue.get_texture().get_image()
	carte.rouages.placer(2.)
	await _photo("Mouvement", vue)
	_controler_mouvement(depart, vue.get_texture().get_image())
	carte.rouages.placer(0.)
	carte.rouages.hide()
	await _photo("Sans-roues", vue)
	carte.rouages.show()
	carte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for cle in ["Details", "Acces", "Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain", vue)
	for cle in carte.couches:
		carte.couches[cle].show()
	vue.size = Vector2i(1900, 914)
	carte.scale = Vector2(2, 2)
	carte.position = -Vector2(350, 321) * 2
	await _photo("Fournaise", vue)
