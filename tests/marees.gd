extends SceneTree
## Parcours, accès depuis le jardin et équilibre de La lune des marées.

const JARDIN := preload("res://scenes/niveau_01.tscn")
# Une action avant chaque vague, avec les indices des socles à partir de zéro.
const PLAN := [
	[3, "comete"], [4, "luciole"], [4], [3], [4], [6, "givre"],
	[3], [6], [7, "comete"], [7], [7], [6],
]
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(point: Vector2) -> void:
	for presse in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = presse
		root.push_input(event, true)

func _parcours(carte: MapView, plateau: BoardLayout, longueur: float) -> void:
	var route := plateau.route
	_verifier(absf(route.length - 2 * longueur) < 0.01, "Le trajet doit mesurer deux fois celui du jardin.")
	_verifier(route.sample(0).origin.is_equal_approx(carte.get_node("Acces/Entree").position), "Portail")
	_verifier(route.sample(route.length).origin.is_equal_approx(carte.get_node("Acces/Sortie").position), "Serre")
	_verifier(plateau.starters.is_empty() and plateau.slots.size() == 9, "Neuf socles libres au départ")
	var marge := INF
	for s in ceili(route.length):
		var point := route.sample(s).origin
		for socle in plateau.slots:
			marge = minf(marge, route.distance(point, socle))
	_verifier(marge > carte.get_node("Chemin").largeur * 0.5 + 57, "Un socle empiète sur la piste.")
	print("Jardin %.2f px • Marées %.2f px • Socle le plus proche à %.2f px de l’axe." % [longueur, route.length, marge])

func _vagues(jeu: Simulation, plan: Array) -> void:
	for i in jeu.waves.size():
		if not jeu.ongoing:
			break
		if i < plan.size():
			var action: Array = plan[i]
			if action.size() == 2:
				_verifier(jeu.build(action[0], action[1]), "Construction avant la vague %d" % (i + 1))
			elif action.size() == 1:
				_verifier(jeu.improve(action[0]), "Amélioration avant la vague %d" % (i + 1))
		_verifier(jeu.launch(), "Lancement de la vague %d" % (i + 1))
		for tick in 9000:
			jeu.step(GameSession.STEP)
			if jeu.state != "wave":
				break
		_verifier(jeu.state != "wave", "La vague %d ne se termine pas." % (i + 1))

func _jouer() -> void:
	var jardin := JARDIN.instantiate()
	jardin.preferences = false
	jardin.session.sound = false
	jardin.session.city = preload("res://tests/balance.gd").ville_equipee()
	root.add_child(jardin)
	current_scene = jardin
	await process_frame
	var premier: LevelDefinition = jardin.level
	var longueur: float = jardin.session.game.board.route.length
	_clic(Vector2(1840, 57))
	_clic(HudLayout.MENUS.pause.atlas.get_center())
	_clic(Vector2(960, 257))
	_clic(Vector2(490, 936))
	_verifier(jardin.session.modal == "switch", "Confirmation du changement de niveau")
	_clic(Vector2(775, 626))
	_verifier(jardin.session.modal == "atlas", "Retour aux cartes")
	_clic(Vector2(490, 936))
	_clic(Vector2(1140, 626))
	await process_frame
	await process_frame
	var niveau = current_scene
	if not niveau or niveau.level.number != 2:
		push_error("Le niveau 2 est inaccessible.")
		quit(1)
		return
	var jeu: Simulation = niveau.session.game
	_verifier(jeu.gold == 150 and jeu.towers.count(null) == 9 and niveau.carte.acteurs.get_child_count() == 0, "Départ sans tour avec 150 pièces d’or")
	_verifier(jeu.level.id != premier.id and jeu.level.towers == premier.towers, "Record distinct et tours identiques")
	_verifier(jeu.waves.size() == 12 and jeu.waves.back().boss != null, "Douze vagues avec un boss final")
	_parcours(niveau.carte, jeu.board, longueur)
	var sans_achat := Simulation.new(jeu.level, jeu.board)
	_vagues(sans_achat, [])
	_verifier(sans_achat.state == "lost", "Défaite sans renforts")
	_vagues(jeu, PLAN)
	_verifier(niveau.session.modal == "won" and jeu.life == 12 and niveau.session.best == 3, "Victoire parfaite")
	_verifier(jeu.gold == 854 + 12 * 2 and jeu.defeated == 262, "Récompenses des marées")
	niveau.actualiser(0.0)
	_clic(Vector2(990, 790))
	await process_frame
	await process_frame
	_verifier(current_scene != null and current_scene.level == premier and current_scene.session.best == 0, "Retour au jardin avec un record indépendant")
	_verifier(current_scene.session.game.gold == 854 + 12 * 2, "L’or revient au jardin")
	print("La lune des marées • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
