extends SceneTree
## Partie pilotée par événements Godot, avec souris, écran tactile et clavier.
## Ce scénario ne change pas les réglages ni le meilleur score du joueur.

const SCENE := preload("res://scenes/niveau_01.tscn")
var jeu
var erreurs := 0
var vus := {}

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(valide: bool, texte: String) -> void:
	if not valide:
		erreurs += 1
		push_error(texte)

func _clic(p: Vector2, touche := false) -> void:
	for presse in [true, false]:
		if touche:
			var doigt := InputEventScreenTouch.new()
			doigt.position = p
			doigt.pressed = presse
			root.push_input(doigt, true)
		else:
			var souris := InputEventMouseButton.new()
			souris.position = p
			souris.button_index = MOUSE_BUTTON_LEFT
			souris.pressed = presse
			root.push_input(souris, true)
	jeu.actualiser(0.0)

func _touche(code: int) -> void:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	evenement.pressed = true
	root.push_input(evenement, true)
	jeu.actualiser(0.0)

func _glisser(debut: Vector2, fin: Vector2) -> void:
	var appui := InputEventScreenTouch.new()
	appui.position = debut
	appui.pressed = true
	root.push_input(appui, true)
	var glisse := InputEventScreenDrag.new()
	glisse.position = fin
	root.push_input(glisse, true)
	jeu.actualiser(0.0)
	_verifier(jeu.session.buy == "comete" and jeu.controls.hover_slot == 1, "Aperçu de la Comète")
	var relache := InputEventScreenTouch.new()
	relache.position = fin
	root.push_input(relache, true)
	jeu.actualiser(0.0)

func _fin_vague() -> void:
	var cycles := 0
	while jeu.session.game.state == "wave" and cycles < 750:
		jeu.session.advance(0.1)
		jeu.actualiser(0.1)
		for c in jeu.session.game.mobs:
			vus[c.species.id] = true
		cycles += 1
		if cycles % 12 == 0:
			await process_frame
	_verifier(cycles < 750, "Vague non terminée")
	await process_frame

func _jouer() -> void:
	jeu = SCENE.instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.city = preload("res://tests/balance.gd").ville_equipee()
	root.add_child(jeu)
	jeu.set_process(false)
	await process_frame
	var initial: Simulation = jeu.session.game
	_touche(KEY_P)
	_clic(HudLayout.MENUS.pause.close.get_center(), true)
	_verifier(jeu.session.modal.is_empty() and jeu.session.game == initial, "La croix reprend la partie")
	_touche(KEY_P)
	_touche(KEY_TAB)
	_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(jeu.session.modal.is_empty() and jeu.session.game != initial and jeu.session.game.gold == 150 and jeu.session.city.income_per_wave == 2, "Recommencer au clavier conserve le profil")
	_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(jeu.session.modal == "city", "La navigation au clavier ouvre Ma ville")
	_touche(KEY_ESCAPE)
	var places: Array = jeu.session.game.board.slots
	_verifier(jeu.carte.acteurs.get_child_count() == 0, "Aucune tour au départ")
	for touche in [KEY_F1, KEY_QUESTION]:
		_touche(touche)
		_verifier(jeu.session.modal.is_empty(), "La touche %s laisse le jeu actif" % OS.get_keycode_string(touche))
	_clic(Vector2(600, 965))
	_clic(places[2])
	_verifier(jeu.session.game.towers[2] != null and jeu.session.game.gold == 75, "Achat à la souris")
	_clic(places[2])
	_clic(Vector2(1207, 959))
	_verifier(jeu.session.confirm_sell and jeu.session.game.gold == 75, "Vente à confirmer")
	_clic(Vector2(1207, 959))
	_verifier(jeu.session.game.towers[2] == null and jeu.session.game.gold == 150, "Vente au prix initial")
	_glisser(Vector2(1280, 967), places[1])
	_verifier(jeu.session.game.gold == 0 and jeu.session.game.towers[1] != null, "Achat tactile")
	_touche(KEY_1)
	_verifier(jeu.session.buy == "" and jeu.session.game.gold == 0, "Fonds insuffisants")
	_clic(Vector2(1630, 966))
	_verifier(jeu.session.game.state == "wave", "Démarrage à la souris")
	_verifier("city" not in jeu.hud.combat_actions() and "start" not in jeu.hud.combat_actions(), "Le clavier ignore les commandes indisponibles pendant une vague")
	jeu.session.advance(0.7)
	_clic(Vector2(1840, 56))
	var horloge: float = jeu.session.game.time
	jeu.session.advance(1.0)
	_verifier(jeu.session.game.time == horloge and jeu.session.modal == "pause", "Pause")
	await process_frame
	var boutons: Dictionary = jeu.hud.layout.menu_buttons("pause")
	_verifier(boutons.size() == 9 and jeu.hud.hit(boutons.close.get_center()) == "back", "Neuf commandes en pause")
	for action in ["resume", "restart", "atlas", "skins", "sound", "music", "full", "new_game"]:
		_verifier(boutons.has(action) and jeu.hud.hit(boutons[action].get_center()) == action, "Bouton en pause • " + action)
	_clic(boutons.skins.get_center())
	_verifier(jeu.session.modal == "skins", "Boutique en pause")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "pause", "Retour au menu pause")
	_touche(KEY_SPACE)
	var vitesse := HudLayout.HEADER.speed.get_center()
	for facteur in [2, 3, 4, 5]:
		if facteur % 2 == 0:
			_clic(vitesse, facteur == 2)
		else:
			_touche(KEY_V)
		_verifier(jeu.session.speed == facteur, "Sélection de la vitesse ×%d" % facteur)
		horloge = jeu.session.game.time
		jeu.session.advance(0.1)
		_verifier(is_equal_approx(jeu.session.game.time - horloge, 0.1 * facteur), "Temps de vague à ×%d" % facteur)
	_touche(KEY_V)
	_verifier(jeu.session.speed == 1, "Retour à la vitesse normale après ×5")
	for i in 4:
		_clic(vitesse, true)
	_verifier(jeu.session.speed == 5, "Vitesse ×5 au tactile")
	await _fin_vague()
	_verifier(jeu.session.game.gold == 82 and jeu.session.game.life == 12, "Fin de la vague 1")
	_verifier(jeu.session.game.current_wave.income == 28 + 52 + 2, "Butin, bonus et revenu de ville de la première vague")
	var cartes := {"luciole": 600, "givre": 960, "comete": 1280}
	for action in preload("res://tests/balance.gd").COMET_FIRST.slice(1):
		if not action.is_empty():
			_clic(places[action[0]], true)
			if action.size() == 1:
				_touche(KEY_A)
			else:
				_clic(Vector2(cartes[action[1]], 965), true)
		_touche(KEY_SPACE)
		await _fin_vague()
		print("Vague %d • %d cœurs • %d or" % [jeu.session.game.wave, jeu.session.game.life, jeu.session.game.gold])
	_verifier(jeu.session.modal == "won" and jeu.session.game.life == 12 and jeu.session.game.gold == 855 and jeu.session.best == 3, "Victoire parfaite")
	_verifier(vus.size() == 5 and jeu.session.game.defeated == 244, "Les cinq espèces et les 244 créatures")
	_clic(Vector2(1245, 684))
	_verifier(jeu.session.modal == "city", "Ville depuis la victoire")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "won" and jeu.session.game.gold == 855, "Retour à la victoire sans construire")
	_clic(Vector2(1025, 684))
	_verifier(jeu.session.modal == "skins", "Boutique depuis la victoire")
	_touche(KEY_1)
	_touche(KEY_ENTER)
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "won" and jeu.session.game.gold == 735, "Achat après la victoire")
	_clic(Vector2(960, 892))
	_verifier(jeu.session.modal == "atlas" and jeu.hud.atlas.current.stars == 3, "Bestiaire et nouveau record après la victoire")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "won", "Retour au résultat après le bestiaire")
	_clic(Vector2(770, 790))
	_verifier(jeu.session.game.wave == 0 and jeu.session.game.gold == 735 and jeu.session.speed == 1, "Relance avec le solde après achat")
	_verifier(jeu.session.game.towers.count(null) == 9, "Tous les socles libres après une victoire")
	_touche(KEY_P)
	for point in [Vector2(795, 699), Vector2(762, 789), Vector2(992, 789), Vector2(1189, 789)]:
		_verifier(jeu.hud.hit(point).is_empty(), "Aucune zone invisible à l’emplacement des anciens boutons")
	var avant_pause: Simulation = jeu.session.game
	_clic(boutons.resume.get_center(), true)
	_verifier(jeu.session.modal == "" and jeu.session.game == avant_pause, "Reprise tactile de la même partie")
	_touche(KEY_V)
	for i in 2:
		_touche(KEY_SPACE)
		await _fin_vague()
	_verifier(jeu.session.modal == "lost" and jeu.session.game.life == 0 and jeu.session.game.wave == 2, "Défaite sans tours")
	_verifier(jeu.session.game.gold == 735, "La défaite annule le bonus de la première vague")
	_clic(Vector2(1160, 890))
	_verifier(jeu.session.modal == "new_game", "Nouvelle partie depuis la défaite")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "lost" and jeu.session.game.gold == 735, "Annuler conserve le résultat et l’or restauré")
	_touche(KEY_C)
	_verifier(jeu.session.modal == "city", "Ville après une défaite")
	_clic(CityView.RETOUR.get_center(), true)
	_verifier(jeu.session.modal == "lost", "Retour au résultat après la visite")
	_clic(Vector2(1025, 684), true)
	_touche(KEY_S)
	_verifier(jeu.session.modal == "lost", "Retour à la défaite")
	_clic(Vector2(960, 892), true)
	_verifier(jeu.session.modal == "atlas" and jeu.hud.atlas.current.stars == 3, "Bestiaire après la défaite et record conservé")
	_touche(KEY_B)
	_verifier(jeu.session.modal == "lost", "Retour au résultat depuis le bestiaire")
	_touche(KEY_ENTER)
	_verifier(jeu.session.game.gold == 735 and jeu.session.game.life == 12, "Relance après la défaite")
	_verifier(jeu.session.game.towers.count(null) == 9, "Tous les socles libres après une défaite")
	await process_frame
	print("Fin du test du niveau • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

