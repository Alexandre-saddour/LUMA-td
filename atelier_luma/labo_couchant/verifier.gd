extends "res://atelier_luma/commun/controle.gd"
const RACINE := "res://build/labo-couchant/"
const CARTES := [
	["carillons/", preload("modeles/carillons.png"), 8, 0],
	["torii/", preload("modeles/torii.png"), 7, 8],
	["brume/", preload("modeles/brume.png"), 7, 0],
	["fenetre/", preload("modeles/fenetre.png"), 7, 9],
	["eventails/", preload("modeles/eventails.png"), 9, 0],
	["roue/", preload("modeles/roue.png"), 7, 8],
	["lanternes/", preload("modeles/lanternes.png"), 9, 6],
	["bambous/", preload("modeles/bambous.png"), 10, 6],
	["", preload("modeles/etang.png"), 9, 12]
]


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("La vérification du labo nécessite un affichage.")
		quit(1)
		return
	_examiner.call_deferred()


func _examiner() -> void:
	labo = preload("labo.tscn").instantiate()
	root.add_child(labo)
	await process_frame
	_verifier(labo.masque.visible and labo.separateur.visible and labo.plan.visible, "Vue initiale")
	_verifier(labo.CARTES.size() == CARTES.size(), "Nombre de cartes")
	for i in CARTES.size():
		sortie = RACINE + CARTES[i][0]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sortie))
		_verifier(labo.cible.texture == CARTES[i][1], "Référence de la carte")
		var plan: Node2D = labo.plan
		_verifier(plan._supports.size() == CARTES[i][2], "Nombre de socles")
		_verifier(plan._petales.size() == CARTES[i][3], "Nombre de pétales")
		if plan.get_script() == preload("carillons.gd"):
			_verifier(plan._feuilles.size() == 5, "Feuilles d’érable en vol")
			_verifier(plan._cloches.size() == 3 and plan._papiers.size() == 3, "Carillons complets")
		if plan.get_script() == preload("brume.gd"):
			_verifier(plan._lueurs.size() == 5, "Quatre lampions et une lanterne de pierre")
		if plan.get_script() == preload("fenetre.gd"):
			_verifier(plan._lueurs.size() == 2, "Nombre de lanternes de pierre")
		if plan.get_script() == preload("eventails.gd"):
			_verifier(plan._feuilles.size() == 3, "Nombre de feuilles de ginkgo en vol")
		if plan.get_script() == preload("roue.gd"):
			_verifier(plan._carpes.size() == 2, "Nombre de carpes")
			_verifier(plan._tambour.hframes * plan._tambour.vframes == 48, "Nombre de poses de la roue")
		if plan.get_script() == preload("lanternes.gd"):
			_verifier(plan._lanternes.size() == 14, "Nombre de lanternes")
		for s in plan._supports:
			_verifier(s is BuildSlot and s.texture == preload("calques/socle.png"), "Socle du couchant")
		_verifier(plan.couches.Terrasses.get_child_count() == 3, "Relief incomplet")
		_touche(KEY_R)
		_controler_plan(plan)
		await _photo("Labo",root)
		_touche(KEY_2)
		await _photo("Comparaison",root)
		var p := Vector2(labo._coupe(), labo.cadre.size.y * .5)
		_clic(p, MOUSE_BUTTON_LEFT, true)
		var geste := InputEventMouseMotion.new()
		geste.position = p * Vector2(1.38,1.)
		labo._input(geste)
		_clic(geste.position, MOUSE_BUTTON_LEFT, false)
		_verifier(labo.partage > .6, "Séparateur immobile")
		for j in 6:
			_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
		_verifier(labo.echelle > 2. and plan.position == labo.cible.position and plan.scale == labo.cible.scale, "Zoom")
		await _photo("Zoom", root)
		_touche(KEY_SPACE)
		_verifier(not plan.visible and labo.masque.size.x == labo.cadre.size.x, "Référence incomplète")
		_touche(KEY_SPACE, false)
		_verifier(plan.visible and labo.separateur.visible, "Retour de la référence")
		for nom in labo.interrupteurs:
			var calque := "%s • %s" % [labo.CARTES[i].nom, nom]
			_verifier(plan.couches[nom].visible, "Calque déjà masqué • " + calque)
			labo.interrupteurs[nom].pressed.emit()
			_verifier(not plan.couches[nom].visible, "Interrupteur inactif • " + calque)
		_touche(KEY_R)
		_touche(KEY_TAB)
		_verifier(not labo.outils.visible, "Masquage de l’interface")
		_touche(KEY_TAB)
		_touche(KEY_T)
		_touche(KEY_P)
		_touche(KEY_2)
		_clic(Vector2(650, 400), MOUSE_BUTTON_WHEEL_UP, true)
		if i == 0:
			labo.suivant.pressed.emit()
		else:
			_touche(KEY_RIGHT)
		_verifier(labo.index == (i + 1) % CARTES.size() and labo.plan.en_pause and labo.echelle > 1., "Navigation")
		_verifier(labo.plan.couches.Terrasses.visible and not labo.plan.couches.Socles.visible and
				not labo.plan.couches.Piste.visible and labo.separateur.visible, "Calques au changement")
	_touche(KEY_LEFT)
	_verifier(labo.index == CARTES.size() - 1, "Retour à l’étang")
	root.remove_child(labo)
	labo.free()
	var vue := SubViewport.new()
	vue.size = Vector2i(1672, 941)
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	sortie = RACINE + "carillons/"
	await _jardin(vue, preload("carillons.tscn"), "Vent",
			[Rect2i(956, 174, 76, 80), Rect2i(1028, 173, 91, 92), Rect2i(1152, 173, 79, 74),
			Rect2i(404, 96, 51, 47), Rect2i(489, 93, 46, 60), Rect2i(889, 183, 54, 46),
			Rect2i(123, 399, 46, 86)], [Rect2i(0, 0, 395, 348), Rect2i(630, 0, 248, 402),
			Rect2i(203, 329, 1469, 612), Rect2i(0, 540, 190, 401)])
	sortie = RACINE + "torii/"
	await _jardin(vue, preload("torii.tscn"), "Marees",
			[Rect2i(98, 682, 49, 18), Rect2i(1194, 321, 27, 38), Rect2i(1367, 329, 22, 32),
			Rect2i(1004, 560, 57, 34), Rect2i(1221, 693, 116, 28), Rect2i(1370, 704, 50, 15),
			Rect2i(1177, 843, 64, 51), Rect2i(762, 242, 104, 79)],
			[Rect2i(1127, 33, 350, 205), Rect2i(1253, 591, 202, 90),
			Rect2i(84, 321, 668, 274), Rect2i(966, 493, 139, 49), Rect2i(928, 525, 26, 43), Rect2i(1128, 523, 16, 41), Rect2i(1507, 330, 143, 412)])
	vue.size = Vector2i(1670, 941)
	sortie = RACINE + "brume/"
	await _jardin(vue, preload("brume.tscn"), "Cascades",
			[Rect2i(164, 164, 55, 39), Rect2i(254, 126, 54, 41), Rect2i(373, 104, 35, 29),
			Rect2i(467, 96, 29, 22), Rect2i(334, 396, 48, 22), Rect2i(1433, 300, 103, 65),
			Rect2i(1537, 418, 25, 65), Rect2i(1599, 385, 15, 55), Rect2i(1560, 525, 36, 81),
			Rect2i(1618, 467, 16, 95)], [Rect2i(0, 0, 1670, 62), Rect2i(559, 81, 721, 860),
			Rect2i(0, 458, 556, 483), Rect2i(1330, 425, 189, 57), Rect2i(1295, 689, 375, 252)])
	sortie = RACINE + "fenetre/"
	await _jardin(vue, preload("fenetre.tscn"), "Lueurs",
			[Rect2i(140, 216, 50, 21), Rect2i(1446, 652, 75, 30), Rect2i(1142, 11, 86, 51),
			Rect2i(1470, 108, 72, 49)], [Rect2i(902, 40, 226, 267), Rect2i(0, 278, 1670, 314),
			Rect2i(0, 739, 1670, 202), Rect2i(1451, 583, 59, 33), Rect2i(131, 167, 65, 24)])
	vue.size = Vector2i(1672, 941)
	sortie = RACINE + "eventails/"
	await _jardin(vue, preload("eventails.tscn"), "Feuilles",
			[Rect2i(988, 53, 105, 57), Rect2i(951, 139, 89, 61), Rect2i(1041, 108, 108, 75)],
			[Rect2i(0, 0, 945, 941), Rect2i(945, 205, 727, 736), Rect2i(1155, 0, 517, 205)])
	vue.size = Vector2i(1671, 941)
	sortie = RACINE + "roue/"
	await _jardin(vue, preload("roue.tscn"), "Courant",
			[Rect2i(386, 166, 90, 138), Rect2i(551, 163, 72, 81),
			Rect2i(514, 145, 35, 83), Rect2i(305, 253, 37, 73), Rect2i(419, 381, 80, 155),
			Rect2i(563, 774, 89, 72), Rect2i(655, 742, 92, 83), Rect2i(177, 152, 109, 94)],
			[Rect2i(542, 254, 38, 21), Rect2i(520, 285, 30, 78), Rect2i(378, 540, 193, 91),
			Rect2i(727, 191, 731, 493), Rect2i(1443, 365, 193, 99)])
	vue.size = Vector2i(1672, 941)
	sortie = RACINE + "lanternes/"
	await _jardin(vue, preload("lanternes.tscn"), "Lanternes",
			[Rect2i(12, 208, 99, 91), Rect2i(914, 10, 312, 194), Rect2i(633, 346, 290, 381)],
			[Rect2i(665, 225, 350, 112), Rect2i(18, 320, 572, 474), Rect2i(1010, 315, 650, 505)])
	sortie = RACINE + "bambous/"
	await _jardin(vue, preload("bambous.tscn"), "Petales",
			[Rect2i(750, 99, 242, 149)], [Rect2i(0, 250, 1672, 691)])
	sortie = RACINE
	await _captures(vue)
	print("Carillons, Torii, Brume, Fenêtre, Éventails, Roue, Lanternes, Bambous et Étang • 73 socles • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)


func _controler_plan(plan: Node2D) -> void:
	var ciel := plan.couches.Ile.get_child(0) as Sprite2D
	_verifier(labo.taille_carte.is_equal_approx(ciel.texture.get_size() * ciel.scale), "Cadrage de la référence")
	_touche(KEY_P)
	var t: float = plan.secondes
	plan._process(.5)
	_verifier(plan.en_pause and plan.secondes == t, "Arrêt du mouvement")
	labo.bouton_pause.pressed.emit()
	plan._process(.5)
	_verifier(plan.secondes > t, "Reprise du mouvement")
	_touche(KEY_R)
	_verifier(plan.secondes == 0., "Retour à l'origine")
	var positions: Array = plan._supports.map(func(s: BuildSlot): return s.position)
	var decalage := Vector2(-14, 8)
	var ombre: Vector2 = plan._ombres[4].position
	positions[4] += decalage
	plan._placer_socles(positions)
	_verifier(plan._ombres[4].position == ombre + decalage, "Ancrage de l'ombre du socle")
	positions[4] -= decalage
	plan._placer_socles(positions)


func _jardin(vue: SubViewport, scene: PackedScene, mouvement: String, mobiles: Array, fixes: Array) -> void:
	var carte := scene.instantiate()
	carte.en_pause = true
	vue.add_child(carte)
	await _photo("Reconstruction", vue)
	var initiale := vue.get_texture().get_image()
	carte.placer(1.13)
	await _photo(mouvement, vue)
	var suite := vue.get_texture().get_image()
	for zone in mobiles:
		_verifier(initiale.get_region(zone).get_data() != suite.get_region(zone).get_data(), "Mouvement absent en %s" % zone)
	for zone in fixes:
		_verifier(initiale.get_region(zone).get_data() == suite.get_region(zone).get_data(), "Dérive du terrain en %s" % zone)
	var pont := carte.couches.Piste.get_node_or_null("Pont") as Sprite2D
	if mouvement == "Vent":
		for i in carte._papiers.size():
			var papier: Node2D = carte._papiers[i]
			_verifier(papier.position == Vector2(-2, 73 if i == 1 else 67) and
					papier.get_parent().get_parent() == carte._cloches[i], "Attache du papier déplacée")
			var mat := papier.material as ShaderMaterial
			_verifier(absf(mat.get_shader_parameter("vent")) > .01, "Papier immobile")
		var jour := Rect2i(669, 827, 172, 87)
		var sommet := Vector2i(743, 754)
		carte.couches.Terrasses.hide()
		carte.couches.Sol.hide()
		await process_frame
		RenderingServer.force_draw(false)
		var ciel := vue.get_texture().get_image()
		_verifier(ciel.get_region(jour).get_data() == suite.get_region(jour).get_data(),
				"Nuages obstrués sous l’arche")
		_verifier(ciel.get_pixelv(sommet) != suite.get_pixelv(sommet), "Voûte absente")
		carte.couches.Terrasses.show()
		carte.couches.Sol.show()
	if mouvement == "Courant":
		carte.placer(47.1 / carte.PAS_PAR_SECONDE)
		_verifier(carte._tambour.frame == 47, "Fin de la rotation")
		carte.placer(48.1 / carte.PAS_PAR_SECONDE)
		_verifier(carte._tambour.frame == 0, "Bouclage de la roue")
	if mouvement == "Lanternes":
		_verifier(pont != null, "Pont manquant")
		if pont:
			_verifier_pont(pont, initiale, suite)
	carte.placer(0.)
	await process_frame
	RenderingServer.force_draw(false)
	_verifier(initiale.get_data() == vue.get_texture().get_image().get_data(), "Retour à la pose du modèle")
	if mouvement == "Marees":
		_verifier(pont != null, "Pont de pierre manquant")
		var dos := initiale.get_pixel(1368, 602)
		_verifier(dos.r > .9 and dos.g > .8, "La rive masque l'aile de la grue")
		carte.couches.Details.hide()
		await process_frame
		RenderingServer.force_draw(false)
		var lac := vue.get_texture().get_image()
		for jour in [Rect2i(1238, 126, 28, 12), Rect2i(1310, 126, 33, 12), Rect2i(1238, 222, 107, 30)]:
			_verifier(initiale.get_region(jour).get_data() == lac.get_region(jour).get_data(), "Torii obstrué")
		for point in [Vector2i(1205, 226), Vector2i(1378, 235), Vector2i(1204, 334), Vector2i(1376, 331)]:
			_verifier(initiale.get_pixelv(point) != lac.get_pixelv(point), "Pilier ou reflet solidaire du lac")
		carte.couches.Details.show()
	if mouvement == "Lueurs":
		# Contrôler que la baie est transparente jusqu'à la crête et que
		# le mur, lui, s'efface avec les accessoires.
		carte.couches.Details.hide()
		await process_frame
		RenderingServer.force_draw(false)
		var paysage := vue.get_texture().get_image()
		var trou := Rect2i(991, 132, 115, 124)
		_verifier(initiale.get_region(trou).get_data() == paysage.get_region(trou).get_data(), "Baie obstruée")
		_verifier(initiale.get_pixel(1165, 216) != paysage.get_pixel(1165, 216), "Mur solidaire du ciel")
		carte.couches.Details.show()
	carte.couches.Piste.hide()
	await _photo("Sans-piste", vue)
	if mouvement == "Marees":
		var sans_pont := vue.get_texture().get_image()
		var arche := Rect2i(1010, 558, 56, 36)
		_verifier(initiale.get_region(arche).get_data() == sans_pont.get_region(arche).get_data(), "Voûte obstruée")
		_verifier(initiale.get_pixel(1032, 528) != sans_pont.get_pixel(1032, 528), "Tablier solidaire du terrain")
	carte.couches.Piste.show()
	carte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for cle in ["Details", "Acces", "Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain", vue)
	vue.remove_child(carte)
	carte.free()


func _verifier_pont(pont: Sprite2D, avant: Image, apres: Image) -> void:
	# Les halos peuvent changer autour de la voûte, y compris dans les
	# marges transparentes de la texture. Contrôler tout le bois opaque.
	var masque := pont.texture.get_image()
	var taille := Vector2i(pont.texture.get_size() * pont.global_scale)
	masque.resize(taille.x, taille.y, Image.INTERPOLATE_BILINEAR)
	var origine := Vector2i(pont.global_position)
	var bois := 0
	for y in taille.y:
		for x in taille.x:
			if masque.get_pixel(x, y).a < 1.:
				continue
			bois += 1
			var p := origine + Vector2i(x, y)
			if avant.get_pixelv(p) != apres.get_pixelv(p):
				_verifier(false, "Mouvement sur le pont en %s" % p)
				return
	_verifier(bois > 10000, "Tablier incomplet")


func _captures(vue: SubViewport) -> void:
	var carte := preload("etang.tscn").instantiate()
	carte.en_pause = true
	vue.add_child(carte)
	await _photo("Reconstruction", vue)
	var initiale := vue.get_texture().get_image()
	carte.placer(1.13)
	await _photo("Clapot", vue)
	var suite := vue.get_texture().get_image()
	for zone in [Rect2i(956,356,135,130), Rect2i(522,522,117,43),
			Rect2i(1180,455,138,54), Rect2i(742,364,54,24)]:
		_verifier(initiale.get_region(zone).get_data() != suite.get_region(zone).get_data(),
				"Mouvement absent en %s" % zone)
	for zone in [Rect2i(852,5,344,310), Rect2i(1449,310,149,150), Rect2i(120,655,780,173),
			Rect2i(278,317,407,83)]:
		_verifier(initiale.get_region(zone).get_data() == suite.get_region(zone).get_data(),
				"Mouvement hors de l'eau en %s" % zone)
	carte.placer(0.)
	carte.couches.Piste.hide()
	await _photo("Sans-piste", vue)
	carte.couches.Piste.show()
	carte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for cle in ["Details", "Acces", "Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain", vue)
	for cle in carte.couches:
		carte.couches[cle].show()
	var arbre := carte.couches.Details.get_node("Cerisier") as Node2D
	var reflet := arbre.get_node("Rosee") as Sprite2D
	var origine := reflet.global_position
	var decalage := Vector2(30, 2)
	arbre.position += decalage
	_verifier(reflet.global_position == origine + decalage, "Décalage du reflet du cerisier")
	arbre.position -= decalage
	vue.size = Vector2i(1400, 800)
	carte.scale = Vector2.ONE * 2.5
	carte.position = -2.5 * Vector2(156, 275)
	await _photo("Cerisier", vue)
	carte.position = -2.5 * Vector2(1100, 272)
	await _photo("Virage", vue)
	carte.position = -2.5 * Vector2(26, 393)
	await _photo("Serre", vue)
	carte.position = -2.5 * Vector2(702, 374)
	await _photo("Lotus", vue)
