extends "res://tests/cartographie.gd"
## Accès par le menu, partie sauvegardée hors campagne et défense des six vagues.

const ESSAI := preload("res://scenes/niveau_01_bis.tscn")
const JARDIN := preload("res://scenes/niveau_01.tscn")
const FORMAT := Vector2(1672, 941)
const SOCLES := [
	Vector2(1270, 234), Vector2(452, 290), Vector2(1419, 336), Vector2(260, 373),
	Vector2(891, 437), Vector2(789, 523), Vector2(400, 541), Vector2(1249, 568),
]

func _verifier(ok: bool, message: String) -> void:
	if not ok:
		_erreur(message)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)

func _geometrie(jeu: Node) -> void:
	var carte: MapView = jeu.carte
	var plateau: BoardLayout = jeu.session.game.board
	var echelle := TerrainCamera.ECRAN / FORMAT
	var mesure := _mesurer(carte, jeu.level)
	_verifier(mesure.voies.size() == 1 and mesure.socles.size() == 8, "Nombre de voies et de socles")
	var chemin := carte.get_node("Chemin")
	_verifier(chemin.illustration_active, "Signature de la route")
	_verifier(carte.to_global(plateau.route.sample(0).origin).distance_to(Vector2(1480, 651) * echelle) < .01,
		"Départ du portail à droite")
	_verifier(carte.to_global(plateau.route.sample(INF).origin).distance_to(Vector2(182, 637) * echelle) < .01,
		"Arrivée à la serre")
	for i in SOCLES.size():
		var p: Vector2 = SOCLES[i] * echelle
		_verifier(carte.to_global(plateau.slots[i]).distance_to(p) < .01 and carte.slot_at(p, jeu.session.game) == i,
			"Centre de la croix %d" % (i + 1))
	var camera: TerrainCamera = jeu.hud.camera
	camera.agrandir(2.0, TerrainCamera.ECRAN / 2, plateau.slots[5])
	_verifier(carte.slot_at(TerrainCamera.ECRAN / 2, jeu.session.game) == 5, "Clic après zoom")
	camera.agrandir(TerrainCamera.MINIMUM, Vector2.ZERO, Vector2.ZERO)
	_verifier(camera.zoom == TerrainCamera.INITIAL and carte.position.is_zero_approx(), "Recul limité au panorama")
	camera.ensemble()
	print("Perséides • voie %.2f • hors portée Luciole %d" % [mesure.voies[0].longueur, mesure.voies[0].sans_couverture])

func _defendre(s: GameSession) -> void:
	var g := s.game
	for achats in [[], [[0, "luciole"]], [[4, "givre"], [3, "luciole"]], [[7, "comete"], [6, "luciole"]],
			[[1, "sniper"], [2]], [[5], [7]]]:
		for action in achats:
			var ok := g.build(action[0], action[1]) if action.size() == 2 else g.improve(action[0])
			_verifier(ok, "Achat %s avant la vague %d" % [action, g.wave + 1])
		if g.state == "ready":
			s.launch()
		for i in 2000:
			s.advance(0.1)
			if g.state != "wave":
				break
		_verifier(g.state in ["ready", "won"], "Vague %d terminée" % g.wave)
	_verifier(g.state == "won" and g.wave == 6 and g.life == 12 and not g.auto_won, "Victoire sur les six vagues")
	print("Défense • %d vagues • %d éliminations • %d vies" % [g.wave, g.defeated, g.life])

## Contrôle facultatif en mode graphique. La référence reste en dehors du jeu.
func _comparer(fichier: String, niveau: PackedScene = ESSAI, taille := Vector2i(FORMAT)) -> void:
	var modele := Image.load_from_file(fichier)
	if not modele or modele.get_size() != taille or DisplayServer.get_name() == "headless":
		_erreur("Fournir le PNG %d × %d avec un affichage actif" % [taille.x, taille.y])
		return
	var vue := SubViewport.new()
	vue.size = taille
	vue.size_2d_override = Vector2i(TerrainCamera.ECRAN)
	vue.size_2d_override_stretch = true
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var jeu := niveau.instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	vue.add_child(jeu)
	jeu.set_process(false)
	var touche := InputEventKey.new()
	touche.pressed = true
	touche.keycode = KEY_I
	jeu._input(touche)
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var image := vue.get_texture().get_image()
	vue.free()
	modele.convert(Image.FORMAT_RGB8)
	image.convert(Image.FORMAT_RGB8)
	_verifier(image.get_data() == modele.get_data(), "Écart RVB entre le plateau en préparation et la référence")
	if erreurs == 0:
		print("%s • %d pixels RVB identiques" % [niveau.resource_path.get_file(), image.get_width() * image.get_height()])

func _executer() -> void:
	var arguments := OS.get_cmdline_user_args()
	if not arguments.is_empty():
		await _comparer(arguments[0])
		quit(int(erreurs > 0))
		return
	root.size = Vector2i(1920, 1080)
	var fichier := "user://test_perseides_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(fichier)
	var campagne := JARDIN.instantiate()
	campagne._storage = stockage
	campagne.session.skip_story = true
	campagne.session.sound = false
	root.add_child(campagne)
	campagne.session.select_card(0)
	campagne.session.select_slot(11)
	campagne.free()
	var temoin := FileAccess.get_file_as_bytes(fichier)
	var menu := preload("res://scenes/accueil.tscn").instantiate()
	menu.stockage = stockage
	root.add_child(menu)
	current_scene = menu
	menu.get_node("Menu/CarteBis").pressed.emit()
	menu.cartes_bis.get_child(0).pressed.emit()
	await scene_changed
	var jeu := current_scene
	jeu.set_process(false)
	var s: GameSession = jeu.session
	_verifier(s.skip_story and not s.services_unlocked and not s.story_active, "Préparation sans service ouvert")
	_verifier(s.game.gold == 150 and s.game.towers.count(null) == 8 and s.next_level == 0, "Départ indépendant")
	for tour in s.game.catalog:
		_verifier(s.city.can_build_tower(tour.id), "Modèle disponible " + tour.id)
	_geometrie(jeu)
	_touche(KEY_I)
	_verifier(not jeu.get_node("Interface").visible, "Vue sans HUD")
	_touche(KEY_I)
	for i in [2, 5]:
		_touche(KEY_1)
		for presse in [true, false]:
			var event := InputEventScreenTouch.new()
			event.position = SOCLES[i] * TerrainCamera.ECRAN / FORMAT
			event.pressed = presse
			root.push_input(event, true)
		jeu.actualiser(.016)
		_verifier(s.game.towers[i] != null, "Construction par toucher")
	_touche(KEY_SPACE)
	for i in 120:
		s.advance(.1)
		jeu.actualiser(.1)
	_verifier(s.game.state == "wave" and not s.game.mobs.is_empty(), "Créatures sur la piste")
	var eau: ShaderMaterial = jeu.carte.get_node("Decor/Ile").material
	var temps: float = eau.get_shader_parameter("temps")
	_touche(KEY_P)
	jeu.actualiser(.5)
	_verifier(temps > 0.0 and eau.get_shader_parameter("temps") == temps, "Reflets figés en pause")
	var horloge := s.game.time
	jeu.controls.main_menu_requested.emit()
	await scene_changed
	_verifier(current_scene.stockage == stockage, "Retour au profil de campagne")
	current_scene.get_node("Menu/CarteBis").pressed.emit()
	current_scene.cartes_bis.get_child(0).pressed.emit()
	await scene_changed
	current_scene.set_process(false)
	s = current_scene.session
	_verifier(s.modal == "pause" and is_equal_approx(s.game.time, horloge) and s.game.towers[2] and s.game.towers[5],
		"Reprise de la partie d'essai à la même seconde")
	s.back()
	_defendre(s)
	_verifier(s.services_unlocked and s.modal == "won", "Phare rétabli avec Skip story")
	s.skip_story = false
	current_scene.recommencer()
	s.menu("pause")
	s.menu("new_game")
	current_scene._nouvelle_partie()
	await scene_changed
	current_scene.set_process(false)
	s = current_scene.session
	_verifier(s.game.level.id == "niveau_1_bis" and not s.skip_story and s.game.gold == 150
		and s.game.wave == 0 and not s.services_unlocked, "Nouvel essai avec les réglages locaux")
	s.launch()
	for i in 2000:
		s.advance(.1)
		if s.game.state != "wave":
			break
	_verifier(s.game.state == "lost" and not s.can_visit_city and not s.can_open_skin_shop,
		"Services fermés après une défaite")
	current_scene.recommencer()
	_verifier(s.game.gold == 150 and s.game.towers.count(null) == 8, "Relance après défaite")
	current_scene.free()
	_verifier(FileAccess.get_file_as_bytes(fichier) == temoin, "Profil de campagne inchangé")
	var retour := JARDIN.instantiate()
	retour._storage = stockage
	root.add_child(retour)
	_verifier(retour.session.game.towers.size() == 15 and retour.session.game.towers[11], "Reprise du vrai Jardin")
	retour.free()
	var bis := ESSAI.instantiate()
	bis.preferences = false
	bis.session.sound = false
	root.add_child(bis)
	_verifier(not bis.session.skip_story and not bis.session.services_unlocked, "Verrouillage avec histoire")
	bis.session.game.build(2, "luciole")
	bis.session.game.build(5, "luciole")
	_defendre(bis.session)
	_verifier(bis.session.modal == "rebuild" and not bis.session.services_unlocked, "Reconstruction avec histoire")
	bis.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(stockage.profil_essai()._path))
	print("Perséides • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
