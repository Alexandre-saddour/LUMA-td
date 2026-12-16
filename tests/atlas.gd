extends SceneTree
## L'atlas s'ouvre en cours de vague, avec les records d'un profil temporaire.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var erreurs := 0
var fichier := "user://atlas_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _clic(x: int, y: int, tactile := false) -> void:
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = Vector2(x, y)
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _cartes(atlas: MapAtlas) -> void:
	_verifier(atlas.pages.size() == 9, "Les neuf niveaux")
	for i in atlas.pages.size():
		atlas.select_map(i)
		var page := atlas.current
		var livre := page.book
		_verifier(livre.level.number == i + 1 and page.preview != null, "Ordre et aperçu des cartes")
		_verifier(page.theme.images.socle_plus == preload("res://assets/socle_plus.webp"), "Socle violet commun • " + livre.level.title)
		_verifier(page.stars == 3 - i % 4, "Record de chaque carte")
		_verifier(livre.total == [244, 262, 296, 305, 306, 304, 305, 305, 305][i] and livre.gold == [2141, 2319, 2561, 2634, 2641, 2644, 2676, 2680, 2694][i], "Créatures et or maximum de la carte")
		var noms := []
		for fiche in livre.entries:
			noms.append(fiche.species.id)
			_verifier(page.theme.creatures[fiche.species.id].right != null and not fiche.species.guide.is_empty(), "Portrait et conseil")
			_verifier(fiche.counts.size() == 12, "Douze vagues par fiche")
		var attendus := ["pom", "filou", "carapace", "meduse", "roi"] if i == 0 else ["pom", "filou", "meduse", "carapace", "mycelios" if i == 2 else "roi"]
		_verifier(noms == attendus, "Espèces par ordre d’apparition • " + livre.level.title)
		for v in livre.level.waves.size():
			var total := 0
			for fiche in livre.entries:
				total += fiche.counts[v]
			_verifier(total == WaveRun.new(livre.level.waves[v]).size, "Effectif conforme au calendrier de jeu")

func _jouer() -> void:
	var profil := ConfigFile.new()
	for i in 9:
		profil.set_value("niveau_%d" % (i + 1), "etoiles", 3 - i % 4)
	profil.set_value("audio", "sons", false)
	profil.set_value("collection", "or", 80)
	_verifier(profil.save(fichier) == OK, "Création du profil")
	var jardin := JARDIN.instantiate()
	jardin._storage = Preferences.new(fichier)
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var atlas: MapAtlas = jardin.hud.atlas
	var s: GameSession = jardin.session
	_verifier(atlas.pages.is_empty(), "Aucun aperçu avant la première consultation")
	s.launch()
	s.advance(0.5)
	var temps := s.game.time
	_clic(1840, 57)
	_clic(810, 647)
	await process_frame
	_verifier(s.modal == "atlas" and atlas.visible, "Ouverture depuis la pause")
	_verifier(atlas.pages.count(null) == 6, "Seules les trois cartes visibles sont chargées")
	for x in [863, 1019, 1175]:
		_verifier(jardin.hud.hit(Vector2(x, 72)).is_empty(), "Aucun ancien bouton de page dans le bandeau")
	_touche(KEY_5)
	_verifier(atlas.map_index == 4 and atlas.pages.count(null) == 3, "Sélection directe de la lune XL")
	_clic(1510, 267)
	_verifier(atlas.map_index == 5, "Accès au désert")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 6 and atlas.pages.count(null) == 2, "Passage à la forêt sans charger le glacier ni le volcan")
	_touche(KEY_8)
	_clic(1510, 267, true)
	_verifier(atlas.map_index == 8 and atlas.pages.count(null) == 0, "Carte du volcan et neuf aperçus disponibles")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 0, "Retour à la première carte")
	_cartes(atlas)
	_touche(KEY_1)
	_verifier(atlas.current.book.level == s.game.level and atlas.entry.species.id == "roi", "Boss de la carte en cours")
	_clic(190, 684, true)
	_verifier(atlas.entry.species.id == "pom" and atlas.entry.min_hp == s.game.mobs[0].max_hp, "PV identiques au jeu")
	_clic(1100, 965)
	_verifier(atlas.wave_index == 2 and atlas.entry.counts[2] == 13, "Les deux groupes de Poms de la troisième vague")
	_verifier(atlas.entry.species.health_at(s.game.level.waves[2].power) == 53, "Puissance de la troisième vague")
	_clic(1648, 901)
	_verifier(atlas.wave_index == -1, "Retour à toutes les vagues")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 1 and atlas.entry.species.id == "roi", "Roi Pom sur la lune")
	_touche(KEY_DOWN)
	_verifier(atlas.entry.species.id == "pom", "Navigation par espèce")
	_clic(1500, 210, true)
	_verifier(atlas.entry.species.id == "mycelios" and atlas.entry.total == 1 and atlas.entry.max_hp == 4250, "Mycélios dans le bois")
	_clic(970, 966)
	_verifier(atlas.wave_index == -1, "Vague sans boss désactivée")
	_touche(KEY_PAGEDOWN)
	_verifier(atlas.wave_index == 11 and atlas.entry.counts[11] == 1, "Accès direct à la vague du boss")
	_clic(490, 936)
	_verifier(s.modal == "switch" and jardin.hud.layout.pending_level == 3, "Changement soumis à confirmation")
	_clic(775, 620)
	_verifier(s.modal == "atlas" and atlas.map_index == 2 and atlas.wave_index == 11, "Annulation sans perdre la fiche")
	s.advance(2.0)
	_verifier(s.game.time == temps and s.game.gold == 80, "Consultation sans avancer la partie ni toucher à l’or")
	_clic(1710, 69)
	_verifier(s.modal == "pause", "Retour au menu précédent")
	_touche(KEY_SPACE)
	_touche(KEY_B)
	_verifier(atlas.pages.size() == 9 and s.modal == "atlas", "Réouverture directe sans dupliquer les cartes")
	_touche(KEY_ENTER)
	_clic(1140, 626)
	await process_frame
	await process_frame
	_touche(KEY_B)
	_verifier(current_scene.level.number == 3 and current_scene.hud.atlas.map_index == 2, "Sélection initiale depuis le bois")
	_clic(490, 936)
	_verifier(current_scene.session.modal.is_empty() and current_scene.session.game.gold == 80, "Reprise de la partie")
	for numero in range(4, 10):
		_touche(KEY_B)
		_verifier(current_scene.hud.hit(Vector2(960, 257)) == "map_%d" % (numero - 2), "Carte en cours au centre de la rangée")
		_clic(1546, 257, true)
		_clic(490, 936, true)
		_verifier(current_scene.session.modal == "switch" and current_scene.hud.layout.pending_level == numero, "Choix du niveau %d depuis l’atlas" % numero)
		_touche(KEY_ENTER)
		await process_frame
		await process_frame
		_verifier(current_scene.level.number == numero and current_scene.session.game.gold == 80, "Accès au niveau %d avec le solde d’origine" % numero)
		_verifier(current_scene.session.best == 3 - (numero - 1) % 4, "Record de la carte choisie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Cartes et bestiaire • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
