extends SceneTree
## Contrôle la caméra, le HUD fixe et les entrées sur les 30 terrains.
## Après import, exécuter godot --headless --script res://tests/zoom.gd

const VUE := preload("res://scripts/presentation/map/terrain_camera.gd")
var jeu
var erreurs := 0


func _initialize() -> void:
	_verifier.call_deferred()


func _exiger(condition: bool, texte: String) -> void:
	if not condition:
		erreurs += 1
		push_error("Carte %d • %s" % [jeu.level.number, texte])


func _touche(code: int) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	root.push_input(e, true)


func _bouton(p: Vector2, bouton: int, presse: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = bouton
	e.pressed = presse
	root.push_input(e, true)


func _souris(debut: Vector2, fin: Vector2, bouton := MOUSE_BUTTON_LEFT) -> void:
	_bouton(debut, bouton, true)
	var e := InputEventMouseMotion.new()
	e.position = fin
	e.relative = fin - debut
	root.push_input(e, true)
	_bouton(fin, bouton, false)


func _doigt(i: int, p: Vector2, presse: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.pressed = presse
	e.position = p
	root.push_input(e, true)


func _glisser(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	root.push_input(e, true)


func _tactile(debut: Vector2, fin: Vector2) -> void:
	_doigt(0, debut, true)
	_glisser(0, fin)
	_doigt(0, fin, false)


func _verifier_serre() -> void:
	var serre: Sprite2D = jeu.carte.get_node("Acces/Sortie/Serre_01")
	var centre := serre.get_rect().get_center()
	var p := serre.to_global(centre)
	_bouton(p, MOUSE_BUTTON_WHEEL_UP, true)
	_tactile(p, p + Vector2(35, 25))
	_exiger(jeu.hud.camera.zoom > 1 and jeu.session.modal.is_empty(), "Glisser depuis la serre sans ouvrir la ville")
	p = serre.to_global(centre)
	_tactile(p, p)
	_exiger(jeu.session.modal == "city", "Toucher la serre après zoom et déplacement")
	_touche(KEY_ESCAPE)
	_exiger(jeu.session.modal.is_empty() and serre.to_global(centre).is_equal_approx(p), "Retour au même cadrage")
	jeu.session.launch()
	_souris(p, p)
	_exiger(jeu.session.game.state == "wave" and jeu.session.modal.is_empty() and jeu.controls._target(p) != "city", "Serre verrouillée en vague")


func _verifier_recul(cadre: Transform2D, repere: Vector2) -> void:
	var terrain: MapView = jeu.carte
	var camera: TerrainCamera = jeu.hud.camera
	var centre := camera.terrain_area().get_center()
	var ancre := terrain.to_local(centre)
	_bouton(repere, MOUSE_BUTTON_WHEEL_DOWN, true)
	_exiger(is_equal_approx(camera.zoom, 0.70), "Premier cran de recul à 70 %")
	_bouton(repere, MOUSE_BUTTON_WHEEL_DOWN, true)
	_exiger(camera.zoom == 0.50 and terrain.scale.is_equal_approx(cadre.get_scale() * (0.50 / VUE.INITIAL)), "Deuxième cran de recul à 50 %")
	_exiger(terrain.to_global(ancre).is_equal_approx(centre), "Île centrée malgré une molette décalée")
	var recul := terrain.transform
	_touche(KEY_MINUS)
	_exiger(terrain.transform.is_equal_approx(recul), "Limite du recul")
	for i in jeu.session.game.board.slots.size():
		var point := terrain.to_global(jeu.session.game.board.slots[i])
		_exiger(jeu.controls._target(point) == "pad%d" % i, "Socle %d accessible en recul" % (i + 1))
	for i in 2:
		_bouton(repere, MOUSE_BUTTON_WHEEL_UP, true)
	_exiger(camera.zoom == VUE.INITIAL and terrain.transform.is_equal_approx(cadre), "Retour au cadrage initial en deux crans")
	for i in 2:
		_touche(KEY_KP_SUBTRACT)
	_exiger(terrain.transform.is_equal_approx(recul), "Même recul au clavier")
	for i in 2:
		_touche(KEY_PLUS)
	_exiger(camera.zoom == VUE.INITIAL and terrain.transform.is_equal_approx(cadre), "Retour au cadrage initial avec +")
	_doigt(0, centre - Vector2(100, 0), true)
	_doigt(1, centre + Vector2(100, 0), true)
	_glisser(1, centre + Vector2(96, 0))
	_exiger(is_equal_approx(camera.zoom, VUE.INITIAL * 0.98) and jeu.session.chosen == -1, "Recul progressif à deux doigts")
	_glisser(1, centre)
	_doigt(1, centre, false)
	_doigt(0, centre - Vector2(100, 0), false)
	_exiger(terrain.transform.is_equal_approx(recul) and jeu.session.chosen == -1, "Même limite de recul à deux doigts")
	_touche(KEY_0)
	_exiger(terrain.transform.is_equal_approx(cadre), "La touche 0 rétablit la vue de départ après un recul")


func _verifier_carte() -> void:
	var terrain = jeu.carte
	var socles: Array = jeu.session.game.board.slots.duplicate()
	var longueur: float = jeu.session.game.board.route.length
	var libre: int = jeu.session.game.towers.find(null)
	var centre := VUE.ECRAN * 0.5
	var repere: Vector2 = terrain.to_global(socles[libre])
	var cadre: Transform2D = terrain.transform
	var decor: Node2D = terrain.get_node("Decor")
	var ecran := Rect2(Vector2.ZERO, VUE.ECRAN)
	var visible := ecran.intersection(decor.global_transform * ecran)
	var coin_haut: Vector2 = terrain.to_local(visible.position)
	var coin_bas: Vector2 = terrain.to_local(visible.end)
	var rapport := VUE.TERRAIN.size / VUE.CADRE_ILE.size
	_exiger(jeu.hud.camera.zoom == 0.95 and decor.global_scale.is_equal_approx(Vector2.ONE * minf(rapport.x, rapport.y) * 0.95), "Île à 95 % sans déformation au départ")
	for i in socles.size():
		var p: Vector2 = terrain.to_global(socles[i])
		_exiger(VUE.TERRAIN.grow(-42).has_point(p), "Marge tactile du socle %d" % (i + 1))
		_exiger(jeu.controls._target(p) == "pad%d" % i, "Socle %d accessible en vue d’ensemble" % (i + 1))
	_bouton(repere, MOUSE_BUTTON_WHEEL_UP, true)
	_exiger(jeu.hud.camera.zoom > 1 and terrain.to_global(socles[libre]).distance_to(repere) < 0.1, "Ancre de molette")
	_bouton(repere, MOUSE_BUTTON_WHEEL_DOWN, true)
	_exiger(jeu.hud.camera.zoom == VUE.INITIAL and terrain.transform.is_equal_approx(cadre), "Dézoom à la molette")
	_verifier_recul(cadre, repere)
	for y in [713.0, 785.0, 857.0]:
		_exiger(jeu.hud.hit(Vector2(1845.0, y)) not in ["zoom_in", "overview", "zoom_out"], "Boutons de zoom absents sur la carte de combat")
	for action in ["zoom_in", "overview", "zoom_out"]:
		_exiger(action not in jeu.hud.combat_actions(), "Commande de zoom absente du HUD • " + action)
	_tactile(Vector2(1845.0, 713.0), Vector2(1845.0, 713.0))
	_exiger(jeu.hud.camera.zoom == VUE.INITIAL, "Ancien bouton + inactif")
	jeu.hud.hover = ""
	_touche(KEY_PLUS)
	_touche(KEY_KP_ADD)
	_exiger(jeu.hud.camera.zoom == VUE.INITIAL + 2 * VUE.PAS, "Touches de zoom")
	var avant: Vector2 = terrain.position
	_souris(centre, centre + Vector2(70, 32))
	_exiger(terrain.position.is_equal_approx(avant + Vector2(70, 32)), "Glisser la carte à la souris")
	_souris(centre, centre - Vector2(70, 32), MOUSE_BUTTON_MIDDLE)
	_exiger(terrain.position.is_equal_approx(avant), "Glisser au bouton du milieu")
	_tactile(centre, centre + Vector2(-85, 61))
	_exiger(terrain.position.is_equal_approx(avant + Vector2(-85, 61)), "Glisser au doigt")
	_souris(Vector2(160, 165), Vector2(1760, 830))
	_exiger(terrain.to_global(coin_haut).distance_to(visible.position) < 0.01, "Limite haute et gauche")
	_souris(Vector2(1760, 830), Vector2(160, 165))
	_exiger(terrain.to_global(coin_bas).is_equal_approx(visible.end), "Limite basse et droite")
	_touche(KEY_0)
	_exiger(jeu.hud.camera.zoom == VUE.INITIAL and terrain.transform.is_equal_approx(cadre), "Retour à la vue d’ensemble au clavier")
	_doigt(0, centre - Vector2(100, 0), true)
	_doigt(1, centre + Vector2(100, 0), true)
	_glisser(1, centre + Vector2(300, 0))
	_doigt(1, centre + Vector2(300, 0), false)
	_doigt(0, centre - Vector2(100, 0), false)
	_exiger(jeu.hud.camera.zoom == 2 * VUE.INITIAL and jeu.session.chosen == -1, "Zoom à deux doigts sans activation d’un socle")
	_touche(KEY_0)
	_touche(KEY_1)
	_bouton(repere, MOUSE_BUTTON_WHEEL_UP, true)
	_tactile(repere, repere + Vector2(-53, -30))
	_exiger(jeu.session.buy == "luciole" and jeu.session.game.towers[libre] == null, "Déplacement sans achat accidentel")
	_touche(KEY_ESCAPE)
	_touche(KEY_0)
	_bouton(repere, MOUSE_BUTTON_WHEEL_UP, true)
	_tactile(jeu.hud.layout.cards[0].get_center(), repere)
	_exiger(jeu.session.game.towers[libre] != null, "Glisser une carte de tour sur le terrain agrandi")
	jeu.session.advance(0.5)
	jeu.actualiser(0.5)
	var tour: Node2D = terrain._tours[libre]
	_exiger(tour.scale.is_equal_approx(Vector2.ONE * terrain.taille_tours), "Taille de la tour après son animation de pose")
	_souris(repere, repere)
	_exiger(jeu.session.chosen == libre, "Sélection à la souris après construction")
	for i in 12:
		_touche(KEY_KP_ADD)
	_exiger(jeu.hud.camera.zoom == VUE.MAXIMUM, "Zoom maximal")
	var tete := tour.to_global(Vector2.UP * 100)
	_exiger(terrain.slot_at(tete, jeu.session.game) == libre, "Sélection sur la tête de la tour agrandie")
	_touche(KEY_ESCAPE)
	for i in socles.size():
		_touche(KEY_RIGHT)
		var point: Vector2 = terrain.to_global(socles[jeu.controls.hover_slot])
		_exiger(jeu.controls._target(point) == "pad%d" % jeu.controls.hover_slot, "Suivi du socle au clavier")
	_tactile(Vector2(1840, 57), Vector2(1840, 57))
	_touche(KEY_MINUS)
	_bouton(centre, MOUSE_BUTTON_WHEEL_DOWN, true)
	_exiger(jeu.session.modal == "pause" and jeu.hud.camera.zoom == VUE.MAXIMUM, "Pause accessible et zoom bloqué")
	_touche(KEY_ESCAPE)
	_touche(KEY_HOME)
	_exiger(terrain.transform.is_equal_approx(cadre) and jeu.hud.camera.zoom == VUE.INITIAL, "Retour à l’ensemble au clavier")
	_exiger(socles == jeu.session.game.board.slots and longueur == jeu.session.game.board.route.length, "Géométrie de simulation inchangée")
	jeu.actualiser(0.0)


func _verifier() -> void:
	for i in range(1, 31):
		jeu = load("res://scenes/niveau_%02d.tscn" % i).instantiate()
		jeu.preferences = false
		jeu.session.sound = false
		# Les introductions de carte réservent les entrées au dialogue.
		jeu.session.skip_story = true
		root.add_child(jeu)
		jeu.set_process(false)
		await process_frame
		_exiger(not jeu.session.dialogue_active and not jeu.hud.dialogue_visible, "Carte disponible pour les entrées")
		_verifier_carte()
		_verifier_serre()
		print("Carte %d • %d socles" % [i, jeu.session.game.board.slots.size()])
		jeu.queue_free()
		await process_frame
	print("Fin du test du zoom • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
