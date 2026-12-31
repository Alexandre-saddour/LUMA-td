extends "res://tests/cartes_bis.gd"
## Vagues ordinaires, transition, reprise en plein combat et victoire du 5 bis.

const NIVEAU := preload("res://scenes/niveau_05_bis.tscn")
const DUREE_SACRE := 11.7
const PAS_SACRE := 0.1
const ETAPES := roundi(DUREE_SACRE / PAS_SACRE)
var _portails := {}
var _rois := 0


## Suit la croix dorée sur le rayon issu du portail, sur l'image rendue.
## Le seul passage du halo lumineux ne doit pas suffire à valider l'onde.
func _deplacement_croix(image: Image, socle: Dictionary) -> float:
	var origine := Vector2(socle.x, socle.y)
	var axe := Vector2(836, 200).direction_to(origine)
	var somme := 0.0
	var pixels := 0
	for distance in range(-42, 43):
		var couleur := image.get_pixelv(Vector2i((origine + axe * distance).round()))
		if couleur.r - couleur.b > 0.25 and couleur.g - couleur.b > 0.16:
			somme += distance
			pixels += 1
	return somme / pixels if pixels else NAN


func _propagation(jeu: Node, vue: SubViewport, socles: Array) -> void:
	for i in ETAPES:
		jeu.actualiser(PAS_SACRE)
		var dixieme := roundi((i + 1) * PAS_SACRE * 10)
		if dixieme not in [58, 60, 62, 64, 70]:
			continue
		await process_frame
		RenderingServer.force_draw(false)
		var rendu := vue.get_texture().get_image()
		var proche := _deplacement_croix(rendu, socles[2])
		var loin := _deplacement_croix(rendu, socles[15])
		match dixieme:
			58: _verifier(proche > 18 and absf(loin) < 4, "Poussée locale du portail")
			60: _verifier(proche < -10, "Reflux sur le socle proche")
			62: _verifier(loin > 18, "Propagation de l'onde au loin")
			64: _verifier(loin < -10, "Reflux au loin")
			70: _verifier(absf(proche) < 4 and absf(loin) < 4, "Fin de la déformation")


func _references(dossier: String) -> void:
	var vue := SubViewport.new()
	vue.size = Vector2i(FORMAT)
	vue.size_2d_override = Vector2i(TerrainCamera.ECRAN)
	vue.size_2d_override_stretch = true
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var jeu := NIVEAU.instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	vue.add_child(jeu)
	jeu.set_process(false)
	jeu.get_node("Interface").hide()
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var sacre: Node = carte.get_node("Sacre")
	var donnees: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dossier.path_join("05-donnees/calques.json")))
	var echelle := TerrainCamera.ECRAN / FORMAT
	var maximum := 0.0
	for i in donnees.paths.size():
		var courbe: Curve2D = chemin.courbes()[i]
		for p in donnees.paths[i].path_px:
			var point := Vector2(p[0], p[1])
			maximum = maxf(maximum, point.distance_to(courbe.get_closest_point(point * echelle) / echelle))
	_verifier(maximum < 0.16, "Fidélité des trois axes")
	print("Écart maximal aux relevés %.4f px" % maximum)
	for socle in donnees.pads:
		var place: Vector2 = jeu.session.game.board.slots[int(socle.id) - 1]
		var p := carte.to_global(place) / echelle
		_verifier(p.distance_to(Vector2(socle.x, socle.y)) < 0.01, "Emplacement " + socle.id)
	for etat in ["vagues", "boss"]:
		if etat == "boss":
			sacre.jouer()
			await _propagation(jeu, vue, donnees.pads)
		for i in 3:
			await process_frame
			RenderingServer.force_draw(false)
		var attendu := Image.load_from_file(dossier.path_join("06-variantes/%s.png" % etat))
		var image := vue.get_texture().get_image()
		attendu.convert(Image.FORMAT_RGB8)
		image.convert(Image.FORMAT_RGB8)
		var ok := attendu.get_data() == image.get_data()
		_verifier(ok, "Écart RVB sur la variante " + etat)
		if ok:
			print("%s • %d pixels RVB identiques" % [etat, image.get_width() * image.get_height()])
	vue.free()


func _apparition(mob: MobState) -> void:
	var portail := mob.route.portal
	var vague: int = current_scene.session.game.wave
	_verifier(portail == 2 if vague == 15 else portail in [0, 1], "Portail incohérent à la vague %d" % vague)
	_portails[portail] = true
	if mob.species.boss:
		_rois += 1
		_verifier(vague == 15 and portail == 2, "Départ du Roi Pom")


func _transition(jeu: Node) -> void:
	var s: GameSession = jeu.session
	var g := s.game
	var sacre: Node = jeu.carte.get_node("Sacre")
	var tours := g.towers.duplicate()
	_verifier(g.open_portals == 1 and g.portal_open(2) and sacre.en_cours, "Bascule à la fin de la vague 14")
	jeu.hud.camera.agrandir(2.0, TerrainCamera.ECRAN * 0.5, g.board.slots[6])
	jeu.actualiser(PAS_SACRE)
	_verifier(jeu.hud.differer_avis and not jeu.hud.achievement_toast.visible, "Vue dégagée pendant le sacre")
	s.menu("pause")
	var temps: float = sacre.temps
	jeu._process(0.1)
	_verifier(sacre.temps == temps and sacre._carillon.stream_paused, "Suspension de l’animation et du son")
	s.back()
	s.speed = GameSession.MAX_SPEED
	s.launch()
	var debut := g.time
	# Un pas a déjà été joué avant la pause. La vitesse de combat ne doit
	# avancer ni l'ouverture du portail ni la sortie du premier ennemi.
	for i in ETAPES - 2:
		jeu._process(PAS_SACRE)
	_verifier(sacre.en_cours and g.state == "wave" and g.mobs.is_empty() and g.time == debut, "Lancement réservé")
	_verifier(jeu.hud.camera.zoom == TerrainCamera.INITIAL, "Retour progressif à la vue d’ensemble")
	jeu._process(PAS_SACRE)
	_verifier(sacre.royal and not sacre.en_cours and g.time == debut, "Durée du sacre à vitesse maximale")
	jeu._process(PAS_SACRE)
	_verifier(sacre.royal and not sacre.en_cours and g.time > debut, "Départ une fois la traversée terminée")
	_verifier(not jeu.hud.differer_avis, "Retour des notifications")
	_verifier(g.towers == tours and g.open_routes == [g.board.routes[2]], "Tours et parcours du boss")
	s.speed = 1


func _executer() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		await _references(args[0])
		quit(int(erreurs > 0))
		return
	root.size = Vector2i(TerrainCamera.ECRAN)
	var fichier := "user://test_couronne_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(fichier)
	var menu := preload("res://scenes/accueil.tscn").instantiate()
	menu.stockage = stockage
	root.add_child(menu)
	current_scene = menu
	menu.session.skip_story = true
	menu.session.sound = false
	stockage.save_settings(menu.session)
	var temoin := FileAccess.get_file_as_bytes(fichier)
	menu.get_node("Menu/CarteBis").pressed.emit()
	menu.cartes_bis.get_child(5).pressed.emit()
	var sacre: Node = menu.apercu.get_node("Couronne/Sacre")
	_verifier(absf(sacre._carillon.stream.get_length() - DUREE_SACRE) < 0.05, "Durée du carillon")
	for i in ETAPES - 1:
		menu._process(PAS_SACRE)
	_verifier(sacre.en_cours and not sacre.royal, "Aperçu encore actif avant la dernière étape")
	menu._process(PAS_SACRE)
	_verifier(sacre.royal and not sacre.en_cours, "Aperçu jusqu'au portail royal")
	menu.apercu.get_child(-1).pressed.emit()
	_verifier(sacre.en_cours and not sacre.royal, "Relecture de l’animation")
	menu.apercu.get_child(1).pressed.emit()
	_verifier(not stockage.profil_essai(5).has_progress(), "Aperçu sans création de partie")
	await _ouvrir_carte(5)
	var s: GameSession = current_scene.session
	var g := s.game
	var carte: MapView = current_scene.carte
	var mesure := _mesurer(carte, g.level)
	_verifier(mesure.voies.size() == 3 and mesure.socles.size() == 16, "Trois voies et seize socles")
	_verifier(g.open_portals == 2 and not g.portal_open(2) and s.skip_story, "Deux petites arches")
	for i in g.board.slots.size():
		var centre := carte.to_global(g.board.slots[i])
		_verifier(carte.slot_at(centre, g) == i, "Sélection du socle %d" % (i + 1))
	for voie in g.board.routes:
		for d in range(0, ceili(voie.length), 8):
			_verifier(BoardLayout.TERRAIN.has_point(carte.to_global(voie.sample(d).origin)), "Axe hors interface")
	var ordres := []
	for rang in 3:
		for i in [6, 7, 9, 10, 8, 11, 4, 5, 12, 13, 14, 15, 2, 3, 0, 1]:
			ordres.append([i, "luciole"] if rang == 0 else [i])
	g.events.spawned.connect(_apparition)
	for numero in range(1, 15):
		while not ordres.is_empty():
			var a: Array = ordres.front()
			var ok := g.build(a[0], a[1]) if a.size() == 2 else g.improve(a[0])
			if not ok:
				break
			ordres.pop_front()
		s.launch()
		for i in 2000:
			s.advance(0.1)
			if g.state != "wave":
				break
		_verifier(g.state == "ready" and g.wave == numero, "Défense de la vague %d" % numero)
	_verifier(_portails.size() == 2 and _portails.has(0) and _portails.has(1), "Deux voies parcourues")
	_transition(current_scene)
	s.advance(2.0)
	var temps := g.time
	_verifier(g.mobs.size() > 0 and _portails.has(2), "Escorte en marche")
	var invalide := Preferences.RunSnapshot.capture(s)
	invalide.mobs[invalide.active_mobs.front()].portal = 0
	_verifier(not Preferences.RunSnapshot.resume(s, g.level, g.board, invalide), "Rejet d’une entrée fermée dans la sauvegarde")
	s.menu("pause")
	current_scene.controls.main_menu_requested.emit()
	await scene_changed
	await _ouvrir_carte(5)
	s = current_scene.session
	g = s.game
	sacre = current_scene.carte.get_node("Sacre")
	_verifier(s.modal == "pause" and is_equal_approx(g.time, temps) and g.wave == 15, "Reprise à la même seconde")
	_verifier(sacre.royal and not sacre.en_cours and not g.mobs.is_empty(), "Reprise sans rejouer le sacre")
	for mob in g.mobs:
		_verifier(mob.route == g.board.routes[2], "Voie royale restaurée")
	g.events.spawned.connect(_apparition)
	s.back()
	for i in 2000:
		s.advance(0.1)
		if g.state != "wave":
			break
	_verifier(_rois == 1 and g.full_victory and g.life == 12, "Un seul Roi Pom, victoire sans fuite")
	print("Couronne • %d vagues • %d éliminations • %d vies" % [g.wave, g.defeated, g.life])
	s.skip_story = false
	current_scene.recommencer()
	_verifier(s.game.open_portals == 2 and not sacre.royal and not sacre.en_cours, "Réouverture des petites arches")
	current_scene.free()
	_verifier(temoin == FileAccess.get_file_as_bytes(fichier), "Profil de campagne intact")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(stockage.profil_essai(5)._path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Couronne • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
