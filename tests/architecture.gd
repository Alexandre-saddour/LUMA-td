extends SceneTree
## Ce scénario doit aussi fonctionner avec seulement scripts/domain et
## scripts/application. Voir tests/isolation.sh pour l’exécuter hors du projet.

var erreurs := 0

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	var empty := GameSession.new(CampaignData.new(), func(): return 42)
	empty.prepare_profile("essai")
	empty.profile.sync_achievements(true)
	_verifier(not empty.achievements.is_unlocked("explorateur_archipel")
		and not empty.achievements.is_unlocked("bestiaire_complet"), "Un catalogue vide ne donne aucun succès de collection")

	var data := CampaignData.new()
	data.level_ids = {1: "depart", 4: "escale", 8: "arrivee"}
	var unit := Species.new()
	unit.id = "essai"
	unit.display_name = "Essai"
	unit.hp = 5
	data.species[unit.id] = unit
	var tower := TowerDefinition.new()
	tower.id = "luciole"
	tower.display_name = "Luciole"
	tower.attack = DirectAttack.new()
	tower.ranks = [TowerRank.new()]
	data.luciole = tower

	var group := SpawnGroup.new()
	group.species = unit
	var wave := WaveDefinition.new()
	wave.groups = [group]
	var level := LevelDefinition.new()
	level.id = "depart"
	level.title = "Départ"
	level.towers = [tower]
	level.waves = [wave]
	var points := PackedVector2Array([Vector2.ZERO, Vector2(800, 0)])
	var board := BoardLayout.new(GroundPath.new(points, 1.0))
	board.add_slot(Vector2(50, 0))
	_verifier(level.validation_error().is_empty() and board.validation_error(level).is_empty(), "Données en mémoire")

	var session := GameSession.new(data, func(): return 42)
	_verifier(session.profile.visited_maps == PackedStringArray(["depart"]), "Départ fourni par la campagne")
	session.configure_destinations(1, [8, 1, 4])
	session.start(level, board)
	var destinations: Array[int] = []
	session.level_requested.connect(func(number: int): destinations.append(number))
	session.menu("pause")
	session.menu("settings")
	_verifier(session.modal == "pause", "Les paramètres sont fournis par la présentation")
	session.back()
	session.request_level(4)
	_verifier(session.modal == "" and destinations.is_empty(), "Refus d’une escale non visitée")
	session.profile.record_visit("arrivee")
	session.request_level(8)
	_verifier(session.modal == "switch" and session.pending_level == 8, "Confirmation sans interface")
	session.back()
	session.confirm_level()
	_verifier(destinations.is_empty() and session.pending_level == 0, "Annulation définitive du changement")

	var achats: Array[int] = []
	session.tower_placed.connect(func(_model: TowerDefinition, loan: int): achats.append(loan))
	session.select_card(0)
	session.select_slot(0)
	_instantanes(session)
	session.launch()
	session.advance(1.0)
	_verifier(achats == [0] and session.game.gold == level.start_gold - tower.ranks[0].cost + unit.loot,
		"Transaction et butin sans gestionnaire graphique")
	_verifier(session.game.state == "won" and session.best == 3, "Victoire et enregistrement des étoiles")
	_verifier(session.achievements.timestamp("premiere_victoire") == 42, "Horloge fournie par l’appelant")
	_verifier(session.city.research.discovered(unit.id), "Bestiaire fourni par la campagne")
	session.continue_campaign()
	_verifier(destinations == [4], "Destination suivante dans un registre non consécutif")
	session.menu("city")
	_verifier(session.modal == "city", "Visite de la ville depuis la victoire")
	session.back()
	_verifier(destinations == [4, 4], "Quitter la ville après une victoire passe à la carte suivante")
	session.configure_destinations(8, [8, 1, 4])
	session.back()
	_verifier(session.modal == "won" and destinations == [4, 4], "Sans carte suivante, quitter la ville revient au bilan")
	session.configure_destinations(1, [8, 1, 4])

	var next := GameSession.new(data, func(): return 43)
	session.set_sound_volume(0.72)
	session.set_music_volume(0.35)
	session.skip_story = true
	session.toggle_run_in_background()
	session.toggle_mute_in_background()
	next.inherit_from(session)
	_verifier(next.profile == session.profile and next.game == null and next.skip_story and next.run_in_background and next.mute_in_background
		and is_equal_approx(next.sound_volume, 0.72) and is_equal_approx(next.music_volume, 0.35), "Transfert du profil seul")
	var fresh := GameSession.new(data, func(): return 44)
	fresh.inherit_from(session, true)
	_verifier(fresh.profile != session.profile and fresh.profile.records.is_empty() and fresh.wallet.balance == 0
		and fresh.skip_story and fresh.run_in_background and fresh.mute_in_background and session.best == 3
		and is_equal_approx(fresh.sound_volume, 0.72) and is_equal_approx(fresh.music_volume, 0.35), "Nouvelle partie indépendante avec préférences conservées")
	print("Architecture • partie en mémoire • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _instantanes(session: GameSession) -> void:
	var tour := session.game.towers[0]
	var etat := tour.capture_state()
	var copie := TowerState.new(0, tour.position, tour.definition, session.city)
	_verifier(copie.restore_state(etat), "Tour rechargeable sans stockage")
	tour.custom_modules.append("M004")
	copie.fitted.append("M001")
	_verifier(etat.custom_modules.is_empty() and etat.fitted.is_empty(), "Équipements indépendants de la copie")
	tour.custom_modules.clear()

	var entree := session.capture_checkpoint()
	var sauvegarde := LevelCheckpoint.new(session.wallet, session.city, session.collection)
	_verifier(sauvegarde.restore_state(entree), "Point de reprise rechargeable sans stockage")
	entree._modules.append("M001")
	_verifier(session.capture_checkpoint()._modules.is_empty() and sauvegarde.capture_state()._modules.is_empty(),
		"Modifier l’instantané ne change aucun des deux points de reprise")
