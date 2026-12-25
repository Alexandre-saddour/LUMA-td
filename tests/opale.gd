extends SceneTree
## Parcours, accès depuis le jardin et équilibre de Le sillon d’opale.

const JARDIN := preload("res://scenes/niveau_01.tscn")
# Actions avant chaque vague, avec les indices des socles à partir de zéro.
const PLAN := [
	[[6, "luciole"]], [[8, "luciole"]], [[8], [6]], [[3, "comete"]],
	[[6]], [[8]], [[3], [3]], [[4, "givre"], [7, "luciole"]],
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
	_verifier(roundi(route.length) == 9740 and route.length > longueur, "Longueur du sillon d’opale")
	_verifier(route.sample(0).origin.is_equal_approx(carte.get_node("Acces/Entree").position), "Portail")
	_verifier(route.sample(route.length).origin.is_equal_approx(carte.get_node("Acces/Sortie").position), "Serre")
	_verifier(plateau.starters.is_empty() and plateau.slots.size() == 16, "Seize socles libres au départ")
	var marge := INF
	for s in ceili(route.length):
		var point := route.sample(s).origin
		for socle in plateau.slots:
			marge = minf(marge, route.distance(point, socle))
	_verifier(marge > 94, "Un socle empiète sur la piste.")
	print("Jardin %.2f px • Opale %.2f px • Socle le plus proche à %.2f px de l’axe." % [longueur, route.length, marge])

func _vagues(jeu: Simulation, plan: Array) -> void:
	for i in jeu.waves.size():
		if not jeu.ongoing:
			break
		if i < plan.size():
			for action in plan[i]:
				var ok := jeu.build(action[0], action[1]) if action.size() == 2 else jeu.improve(action[0])
				_verifier(ok, "Achat avant la vague %d" % (i + 1))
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
	jardin.session.profile.record_visit("niveau_2")
	jardin.session.profile.city = preload("res://tests/balance.gd").ville_equipee()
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
	_verifier(jeu.gold == 150 and jeu.towers.count(null) == 16 and jeu.wrecks.size() == 1 and niveau.carte.acteurs.get_child_count() == 1, "Départ avec la Comète cassée et 150 pièces d’or")
	_verifier(jeu.level.id != premier.id and jeu.level.towers == premier.towers, "Record distinct et tours identiques")
	_verifier(jeu.waves.size() == 8 and jeu.waves.back().boss == null and jeu.level.discovery.id == "filou", "Huit vagues pour découvrir Filou")
	_parcours(niveau.carte, jeu.board, longueur)
	var sans_achat := Simulation.new(jeu.level, jeu.board, Luma.campaign())
	_vagues(sans_achat, [])
	_verifier(sans_achat.state == "lost", "Défaite sans renforts")
	_vagues(jeu, PLAN)
	_verifier(niveau.session.modal == "won" and jeu.life == 12 and niveau.session.best == 3, "Victoire parfaite")
	_verifier(jeu.gold == 150 + 1816 + 8 * 2 - jeu.tower_spending and jeu.defeated == 444, "Récompenses du sillon")
	var solde := jeu.gold
	niveau.actualiser(0.0)
	niveau.session.menu("atlas")
	niveau.actualiser(0.0)
	niveau.hud.atlas.select_number(premier.number)
	_clic(niveau.hud.layout.menu_buttons("atlas").visit.get_center())
	await process_frame
	await process_frame
	_verifier(current_scene != null and current_scene.level == premier and current_scene.session.best == 0, "Retour au jardin avec un record indépendant")
	_verifier(current_scene.session.game.gold == solde, "L’or revient au jardin")
	print("Le sillon d’opale • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
