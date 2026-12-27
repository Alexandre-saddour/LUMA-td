extends "res://atelier_luma/commun/controle.gd"
## Vérifie la visionneuse puis capture les scènes sans le moindre calque de référence.
const SORTIE := "res://build/labo-etudes/"


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("La vérification du rendu du labo nécessite un affichage.")
		quit(1)
		return
	_examiner.call_deferred()


func _examiner() -> void:
	sortie = SORTIE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sortie))
	labo = preload("labo.tscn").instantiate()
	root.add_child(labo)
	await process_frame
	var cartes: Array = labo.cartes
	_verifier(cartes.size() == 21, "Nombre d’études")
	_verifier(labo.masque.visible and labo.separateur.visible and labo.plan.visible, "Vue initiale")
	_verifier(labo.plan.cle == labo.etude_initiale, "Ouverture sur l’étude choisie")
	await _photo("Comparaison", root)
	var p := Vector2(labo._coupe(), labo.cadre.size.y * .5)
	_clic(p, MOUSE_BUTTON_LEFT, true)
	var geste := InputEventMouseMotion.new()
	geste.position = p * Vector2(1.38, 1.)
	labo._input(geste)
	_clic(geste.position, MOUSE_BUTTON_LEFT, false)
	_verifier(labo.partage > .6, "Séparateur immobile")
	_touche(KEY_SPACE)
	_verifier(not labo.plan.visible and labo.masque.size.x == labo.cadre.size.x, "Référence incomplète")
	_touche(KEY_SPACE, false)
	_verifier(labo.plan.visible and labo.separateur.visible, "Retour de la référence")
	_touche(KEY_1)
	_verifier(not labo.masque.visible and labo.plan.visible, "Reconstruction")
	_touche(KEY_3)
	_verifier(not labo.plan.visible and labo.masque.visible, "Référence")
	_touche(KEY_2)
	_touche(KEY_TAB)
	_verifier(not labo.outils.visible, "Masquage de l’interface")
	_touche(KEY_TAB)
	labo._ouvrir(0)
	for i in cartes.size():
		var carte: Node2D = labo.plan
		var cle: String = cartes[i].cle
		_verifier(carte.cle == cle and labo.taille_carte == carte.format, cle + " • cadrage")
		var image: Image = labo.cible.texture.get_image()
		image.clear_mipmaps()
		var modele := Image.load_from_file(cartes[i].source)
		modele.convert(image.get_format())
		_verifier(image.get_data() == modele.get_data(), cle + " • comparaison désynchronisée")
		var socle := load("res://assets/atlas/" + cartes[i].profil + "/socle.svg")
		_verifier(carte._supports.size() == carte.carte.socles.size(), cle + " • nombre de socles")
		for s in carte._supports:
			_verifier(s is BuildSlot and s.texture == socle, cle + " • vrai socle du biome")
		_touche(KEY_R)
		_touche(KEY_P)
		carte._process(.5)
		_verifier(carte.en_pause and carte.secondes == 0., cle + " • pause")
		labo.bouton_pause.pressed.emit()
		carte._process(.5)
		_verifier(carte.secondes > 0. and carte.mouvement.secondes == carte.secondes, cle + " • reprise")
		_touche(KEY_P)
		_touche(KEY_T)
		_verifier(not carte.couches.Details.visible and carte.couches.Terrasses.visible, cle + " • relief")
		_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
		var k: float = labo.echelle
		labo.suivant.pressed.emit()
		_verifier(labo.index == (i+1)%cartes.size() and labo.plan.en_pause and labo.masque.visible and
				labo.echelle == k and k > 1. and not labo.plan.couches.Piste.visible, "Changement de carte")
		_verifier(labo.plan.position == labo.cible.position and labo.plan.scale == labo.cible.scale, "Zoom")
		_touche(KEY_T)
		_verifier(labo.plan.couches.Piste.visible and labo.plan.couches.Details.visible, "Calques")
	_touche(KEY_LEFT)
	_verifier(labo.plan.cle == cartes.back().cle, "Carte précédente")
	_touche(KEY_RIGHT)
	_verifier(labo.plan.cle == cartes.front().cle, "Bouclage")
	labo.selection.get_popup().id_pressed.emit(13)
	_verifier(labo.index == 13 and labo.plan.cle == "bambous", "Menu des études")
	root.remove_child(labo)
	labo.free()
	var vue := SubViewport.new()
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vue.texture_mipmap_bias = -.68
	root.add_child(vue)
	var apercu := []
	for fiche in cartes:
		var carte: Node2D = load(fiche.scene).instantiate()
		vue.add_child(carte)
		sortie = SORTIE + fiche.cle + "/"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sortie))
		vue.size = Vector2i(carte.format)
		apercu.append({
			"cle": fiche.cle, "biome": fiche.biome, "nom": fiche.nom,
			"source": fiche.source.replace("res://", "../../"),
			"ratio": carte.format.x / carte.format.y,
		})
		carte.en_pause = true
		carte.placer(0.)
		await _photo("Reconstruction", vue)
		var depart := vue.get_texture().get_image()
		carte.placer(1.33)
		await _photo("Mouvement", vue)
		var suite := vue.get_texture().get_image()
		var echelle: Vector2 = carte.format / carte.DESSIN
		var mobiles: Array = carte.carte.mesures
		_verifier(not mobiles.is_empty(), carte.cle + " • mouvement attendu")
		for point in mobiles:
			var centre := Vector2(point[0],point[1]) * echelle
			var zone := Rect2i(Vector2i(centre)-Vector2i(23,23),Vector2i(46,46))
			_verifier(depart.get_region(zone).get_data() != suite.get_region(zone).get_data(),
					carte.cle + " • animation immobile en %s" % zone)
		for point in carte.carte.socles + carte.carte.get("fleches", []):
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
		print("%s • %d socles • captures et mouvements" % [carte.cle, carte._supports.size()])
		vue.remove_child(carte)
		carte.free()
	if erreurs == 0:
		var modele := FileAccess.get_file_as_string("res://atelier_luma/labo_etudes/comparateur.html.in")
		var page := FileAccess.open(SORTIE + "index.html", FileAccess.WRITE)
		_verifier(page != null and modele.contains("/*ETUDES*/[]"), "Création du comparateur hors ligne")
		if page:
			page.store_string(modele.replace("/*ETUDES*/[]", JSON.stringify(apercu)))
			page.close()
	print("%d études • %d erreur(s)" % [cartes.size(), erreurs])
	quit(1 if erreurs else 0)
