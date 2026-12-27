extends "res://atelier_luma/commun/controle.gd"
const RACINE := "res://build/labo-couchant/"
const CARTES := [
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
		if i == 0:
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
			labo.interrupteurs[nom].pressed.emit()
			_verifier(not plan.couches[nom].visible, "Interrupteur inactif")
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
	sortie = RACINE + "lanternes/"
	await _jardin(vue, preload("lanternes.tscn"), "Lanternes",
			[Rect2i(12, 208, 99, 91), Rect2i(914, 10, 312, 194), Rect2i(633, 346, 290, 381)],
			[Rect2i(665, 225, 350, 112), Rect2i(18, 320, 572, 474), Rect2i(1010, 315, 650, 505)])
	sortie = RACINE + "bambous/"
	await _jardin(vue, preload("bambous.tscn"), "Petales",
			[Rect2i(750, 99, 242, 149)], [Rect2i(0, 250, 1672, 691)])
	sortie = RACINE
	await _captures(vue)
	print("Lanternes, Bambous et Étang • 28 socles • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)


func _controler_plan(plan: Node2D) -> void:
	_verifier(labo.taille_carte == plan.TAILLE, "Cadrage de la référence")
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
	if mouvement == "Lanternes":
		_verifier(pont != null, "Pont manquant")
		if pont:
			_verifier_pont(pont, initiale, suite)
	carte.placer(0.)
	await process_frame
	RenderingServer.force_draw(false)
	_verifier(initiale.get_data() == vue.get_texture().get_image().get_data(), "Retour à la pose du modèle")
	carte.couches.Piste.hide()
	await _photo("Sans-piste", vue)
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
