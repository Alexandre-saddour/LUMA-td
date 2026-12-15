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
	_verifier(jeu.session.buy == "comete" and jeu.controls.hover_slot == 6, "Aperçu de la Comète")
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
	root.add_child(jeu)
	jeu.set_process(false)
	await process_frame
	var places: Array = jeu.session.game.board.slots
	_verifier(jeu.carte.acteurs.get_child_count() == 2, "Les deux tours de départ")
	_clic(Vector2(1540, 57))
	_verifier(jeu.session.modal == "help", "Ouverture de l’aide")
	await process_frame
	_clic(Vector2(960, 884))
	_clic(places[1])
	_clic(Vector2(1207, 959))
	_verifier(jeu.session.confirm_sell and jeu.session.game.gold == 150, "Vente à confirmer")
	_clic(Vector2(1207, 959))
	_verifier(jeu.session.game.towers[1] == null and jeu.session.game.gold == 225, "Vente au prix initial")
	_clic(Vector2(600, 965))
	_clic(places[1])
	_verifier(jeu.session.game.towers[1] != null and jeu.session.game.gold == 150, "Achat à la souris")
	_glisser(Vector2(1280, 967), places[6])
	_verifier(jeu.session.game.gold == 0 and jeu.session.game.towers[6] != null, "Achat tactile")
	_touche(KEY_1)
	_verifier(jeu.session.buy == "" and jeu.session.game.gold == 0, "Fonds insuffisants")
	_clic(Vector2(1630, 966))
	_verifier(jeu.session.game.state == "wave", "Démarrage à la souris")
	jeu.session.advance(0.7)
	_clic(Vector2(1840, 56))
	var horloge: float = jeu.session.game.time
	jeu.session.advance(1.0)
	_verifier(jeu.session.game.time == horloge and jeu.session.modal == "pause", "Pause")
	await process_frame
	_clic(Vector2(780, 694))
	_verifier(jeu.session.modal == "help", "Aide en pause")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "pause", "Retour au menu pause")
	_touche(KEY_SPACE)
	_clic(Vector2(1730, 57), true)
	_verifier(jeu.session.speed == 2, "Vitesse double")
	await _fin_vague()
	_verifier(jeu.session.game.gold == 70 and jeu.session.game.life == 12, "Fin de la vague 1")
	for i in [null, [4, 0], [6], [4], [7], [8, 0], [6]]:
		if i != null:
			_clic(places[i[0]], true)
			if i.size() == 1:
				_touche(KEY_A)
			else:
				_clic(Vector2(600, 965), true)
		_touche(KEY_SPACE)
		await _fin_vague()
		print("Vague %d • %d cœurs • %d cristaux" % [jeu.session.game.wave, jeu.session.game.life, jeu.session.game.gold])
	_verifier(jeu.session.modal == "won" and jeu.session.game.life == 12 and jeu.session.game.gold == 855 and jeu.session.best == 3, "Victoire parfaite")
	_verifier(vus.size() == 5 and jeu.session.game.defeated == 139, "Les cinq espèces et les 139 créatures")
	_clic(Vector2(960, 790))
	_verifier(jeu.session.game.wave == 0 and jeu.session.game.gold == 150 and jeu.session.speed == 1, "Nouvelle partie")
	_touche(KEY_P)
	_clic(Vector2(960, 789))
	_verifier(jeu.session.modal == "retry", "Demande de confirmation")
	_clic(Vector2(1100, 627))
	_verifier(jeu.session.modal == "" and jeu.session.game.wave == 0, "Recommencer")
	_touche(KEY_V)
	for i in 4:
		_touche(KEY_SPACE)
		await _fin_vague()
	_verifier(jeu.session.modal == "lost" and jeu.session.game.life == 0 and jeu.session.game.wave == 4, "Défaite sans renforts")
	_touche(KEY_ENTER)
	_verifier(jeu.session.game.gold == 150 and jeu.session.game.life == 12, "Relance après la défaite")
	await process_frame
	print("Fin du test du niveau • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

