extends SceneTree
## Vérifie les listes horizontales sur une carte XL avec la caméra déjà agrandie.

var jeu
var atlas: MapAtlas
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int, maj := false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.shift_pressed = maj
	e.pressed = true
	root.push_input(e, true)

func _souris(p: Vector2, bouton: int, presse := true) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = bouton
	e.pressed = presse
	root.push_input(e, true)

func _clic(p: Vector2) -> void:
	_souris(p, MOUSE_BUTTON_LEFT)
	_souris(p, MOUSE_BUTTON_LEFT, false)

func _doigt(p: Vector2, presse: bool, annule := false) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.pressed = presse
	e.canceled = annule
	root.push_input(e, true)

func _glisser(p: Vector2, tactile := false) -> void:
	var e = InputEventScreenDrag.new() if tactile else InputEventMouseMotion.new()
	e.position = p
	root.push_input(e, true)

func _pave(delta: Vector2, position := Vector2(960, 257)) -> void:
	var e := InputEventPanGesture.new()
	e.position = position
	e.delta = delta
	root.push_input(e, true)

func _attendre_arret() -> void:
	for i in 180:
		if not atlas.is_processing():
			break
		await process_frame
	_verifier(not atlas.scrolling(), "Arrêt du défilement")

func _ordre_tours(premiere: int) -> void:
	for i in 120:
		if not jeu.hud.towers.is_processing():
			break
		await process_frame
	_verifier(not jeu.hud.towers.is_processing() and jeu.hud.layout.cards.size() == 3, "Fin du mouvement des tours")
	var fin: int = jeu.level.towers.size() - HudLayout.VISIBLE_TOWERS
	_verifier(jeu.hud.layout.tower_offset == premiere, "Position de la rangée de tours")
	_verifier(jeu.hud.hit(HudLayout.TOWER_ARROWS.tower_prev.get_center()) == ("tower_prev" if premiere > 0 else ""), "Limite gauche des tours")
	_verifier(jeu.hud.hit(HudLayout.TOWER_ARROWS.tower_next.get_center()) == ("tower_next" if premiere < fin else ""), "Limite droite des tours")
	for i in 3:
		var centre := HudLayout.TOWER_ROW.get_center() + Vector2((i - 1) * HudLayout.TOWER_STRIDE, 0)
		_verifier(jeu.hud.hit(centre) == "buy%d" % (premiere + i), "Carte de tour alignée et cliquable")

func _trois_tours() -> void:
	var s: GameSession = jeu.session
	var gauche := HudLayout.TOWER_ROW.get_center() - Vector2(HudLayout.TOWER_STRIDE, 0)
	var solde := s.game.gold
	_verifier(not jeu.hud.layout.scrollable, "Les trois tours tiennent dans le bandeau")
	s.select_slot(0)
	_doigt(gauche, true)
	_glisser(gauche + Vector2(90, 0), true)
	_doigt(gauche + Vector2(90, 0), false)
	_souris(gauche, MOUSE_BUTTON_WHEEL_DOWN)
	_pave(Vector2(-5, 0), gauche)
	_touche(KEY_TAB)
	await _ordre_tours(0)
	_verifier(s.chosen == 0 and not s.game.towers[0] and s.game.gold == solde, "Un balayage à l’arrêt ne construit rien")
	_touche(KEY_ESCAPE)
	_clic(gauche)
	_verifier(s.buy == "luciole", "Sélection de la première tour")
	_touche(KEY_ESCAPE)

func _tours() -> void:
	var s: GameSession = jeu.session
	var zoom: float = jeu.hud.camera.zoom
	var or_avant := s.game.gold
	var centre := HudLayout.TOWER_ROW.get_center()
	var gauche := centre - Vector2(HudLayout.TOWER_STRIDE, 0)
	await _ordre_tours(0)
	# Glisser Luciole sur la rangée avec un socle choisi ne doit rien construire.
	s.select_slot(0)
	_clic(HudLayout.TOWER_ARROWS.tower_prev.get_center())
	_touche(KEY_TAB, true)
	_souris(gauche, MOUSE_BUTTON_WHEEL_LEFT)
	await _ordre_tours(0)
	_souris(gauche, MOUSE_BUTTON_LEFT)
	_glisser(gauche - Vector2(140, 0))
	_verifier(jeu.hud.layout.cards.keys() == [0, 1, 2, 3] and jeu.hud.hit(HudLayout.TOWER_ROW.position + Vector2(-7, 26)) == "", "Quatre cartes différentes pendant le glissement")
	_souris(gauche - Vector2(210, 0), MOUSE_BUTTON_LEFT, false)
	await _ordre_tours(1)
	_verifier(s.chosen == 0 and not s.game.towers[0], "Glissement sans achat sur le socle choisi")
	# La carte Comète est verrouillée. Elle reste utilisable pour déplacer la rangée.
	_doigt(centre, true)
	_glisser(centre - Vector2(88, 2), true)
	_doigt(centre - Vector2(88, 2), false)
	await _ordre_tours(2)
	_clic(HudLayout.TOWER_ARROWS.tower_next.get_center())
	await _ordre_tours(3)
	_clic(HudLayout.TOWER_ARROWS.tower_next.get_center())
	_touche(KEY_TAB)
	_doigt(centre, true)
	_glisser(centre - Vector2(750, 1), true)
	_doigt(centre - Vector2(750, 1), false)
	await _ordre_tours(3)
	_clic(HudLayout.TOWER_ARROWS.tower_prev.get_center())
	await _ordre_tours(2)
	_souris(centre, MOUSE_BUTTON_WHEEL_LEFT)
	await _ordre_tours(1)
	_pave(Vector2(5, 0), centre)
	await _ordre_tours(2)
	for i in 8:
		_souris(centre, MOUSE_BUTTON_WHEEL_RIGHT)
	await _ordre_tours(3)
	_pave(Vector2(-60, 0), centre)
	await _ordre_tours(0)
	_souris(centre, MOUSE_BUTTON_LEFT)
	_glisser(centre + Vector2(800, 0))
	_souris(centre + Vector2(800, 0), MOUSE_BUTTON_LEFT, false)
	await _ordre_tours(0)
	_verifier(s.game.gold == or_avant and s.chosen == 0 and s.buy.is_empty(), "Navigation sans achat ni annulation")
	_verifier(jeu.hud.camera.zoom == zoom, "La molette sur les tours laisse le zoom intact")
	_touche(KEY_ESCAPE)
	_touche(KEY_6)
	await _ordre_tours(3)
	_verifier(s.buy == "essai_2", "Le raccourci de la dernière tour atteint le bord droit")
	_touche(KEY_1)
	await _ordre_tours(0)
	_verifier(s.buy == "luciole", "Retour direct en première position")
	_touche(KEY_ESCAPE)

func _position_usine(premiere: int) -> void:
	var liste: FactoryList = jeu.hud.factory
	for i in 120:
		if not liste.is_processing():
			break
		await process_frame
	var zones: Dictionary = jeu.hud.layout.menu_buttons("factory")
	_verifier(not liste.is_processing() and liste.offset == premiere, "Position de la liste de l’usine")
	_verifier(liste.last_offset == 8 and zones.has("factory_prev") == (premiere > 0) and zones.has("factory_next") == (premiere < 8), "Bornes de l’usine")
	for i in CityState.FACTORY_TOWERS.size():
		var id: String = CityState.FACTORY_TOWERS[i]
		var visible := i >= premiere and i < premiere + HudLayout.FACTORY_VISIBLE
		var action := "improve_%s_range" % id if jeu.session.city.can_build_tower(id) else "model_" + id
		_verifier(zones.has(action) == visible, "Achats sur les fiches visibles • " + id)
		if visible and zones.has(action):
			_verifier(jeu.hud.hit(zones[action].get_center()) == action, "Bouton aligné • " + id)

func _usine() -> void:
	var s: GameSession = jeu.session
	var hud: GameHud = jeu.hud
	var centre := HudLayout.FACTORY_ROW.get_center()
	var zoom := hud.camera.zoom
	var solde := s.game.gold
	s.city.restore(PackedStringArray(["technologie", "usine"]), null, null, PackedStringArray(Research.TECH.keys()))
	s.menu("city")
	s.menu("factory")
	jeu.actualiser(0.0)
	await _position_usine(0)
	# Commencer sur un achat, glisser, puis revenir sur le même bouton.
	var achat: Vector2 = hud.layout.menu_buttons("factory").model_givre.get_center()
	_doigt(achat, true)
	_glisser(achat - Vector2(260, 0), true)
	_verifier(hud.factory.offset > 0 and not hud.layout.menu_buttons("factory").has("improve_luciole_range"), "Fiche coupée sans achat possible")
	_doigt(achat, false)
	await _position_usine(0)
	var palier: Vector2 = hud.layout.menu_buttons("factory").improve_luciole_range.get_center()
	_souris(palier, MOUSE_BUTTON_LEFT)
	_glisser(palier - Vector2(205, 0))
	_souris(palier - Vector2(205, 0), MOUSE_BUTTON_LEFT, false)
	await _position_usine(1)
	_clic(HudLayout.FACTORY_NEXT.get_center())
	_touche(KEY_RIGHT)
	_souris(centre, MOUSE_BUTTON_WHEEL_DOWN)
	await _position_usine(4)
	var barre := HudLayout.FACTORY_SCROLLBAR
	_clic(Vector2(barre.end.x - 4, barre.get_center().y))
	await _position_usine(8)
	_clic(HudLayout.FACTORY_NEXT.get_center())
	_touche(KEY_RIGHT)
	_souris(centre, MOUSE_BUTTON_WHEEL_DOWN)
	await _position_usine(8)
	_clic(HudLayout.FACTORY_PREV.get_center())
	await _position_usine(7)
	_pave(Vector2(-48, 0), centre)
	await _position_usine(0)
	_souris(centre, MOUSE_BUTTON_WHEEL_RIGHT)
	await _position_usine(1)
	_pave(Vector2(-5, 0), centre)
	await _position_usine(0)
	_clic(HudLayout.FACTORY_NEXT.get_center())
	await _position_usine(1)
	var curseur := hud.factory.thumb().get_center()
	_doigt(curseur, true)
	_glisser(curseur - Vector2(165, 0), true)
	_doigt(curseur - Vector2(165, 0), false)
	await _position_usine(0)
	_doigt(achat, true)
	_glisser(achat - Vector2(440, 0), true)
	_doigt(achat, false, true)
	await _position_usine(0)
	_touche(KEY_RIGHT)
	await _position_usine(1)
	_verifier(s.game.gold == solde and s.city.factory.is_empty(), "Défilement sans achat ni amélioration")
	_clic(hud.layout.menu_buttons("factory").model_comete.get_center())
	jeu.actualiser(0.0)
	await _position_usine(1)
	_clic(hud.layout.menu_buttons("factory").improve_comete_range.get_center())
	_verifier(s.game.gold == solde - 20 and s.city.factory == {"comete": {"range": 1}}, "Modèle et palier achetés sans changement de position")
	_touche(KEY_LEFT)
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)
	jeu.actualiser(0.0)
	_verifier(not hud.factory.is_processing() and not hud.factory.visible, "Arrêt du défilement en quittant l’usine")
	_verifier(s.modal == "" and hud.camera.zoom == zoom and hud.layout.tower_offset == 0, "Caméra et bandeau inchangés")

func _rangee(premiere: int) -> void:
	await _attendre_arret()
	var zones: Dictionary = jeu.hud.layout.menu_buttons("atlas")
	for i in 3:
		var id := "map_%d" % (premiere - 1 + i)
		var centre := Vector2(374 + 586 * i, 299)
		_verifier(jeu.hud.hit(centre) == id and zones[id].get_center().is_equal_approx(centre), "Carte alignée • " + id)
	for i in atlas.pages.size():
		var affichee := i >= premiere - 1 and i < premiere + 2
		_verifier(zones.has("map_%d" % i) == affichee, "Seules les cartes visibles sont cliquables")
		if atlas.pages[i]:
			_verifier(atlas.pages[i].card.visible == affichee, "Aperçu correspondant à la zone cliquable")
	_verifier(zones.has("atlas_prev") == (premiere > 1), "Limite gauche")
	_verifier(zones.has("atlas_next") == (premiere < 28), "Limite droite")
	_verifier(zones.has("map_%d" % atlas.map_index), "La fiche appartient à une carte visible")

func _ouvrir(etendu: bool) -> void:
	jeu = load("res://scenes/niveau_04.tscn").instantiate()
	if etendu:
		# Six modèles dans une copie locale du niveau, sans modifier la campagne.
		jeu.level = jeu.level.duplicate()
		jeu.level.towers = jeu.level.towers.duplicate()
		jeu.carte.skin = jeu.carte.skin.duplicate()
		jeu.carte.skin.towers = jeu.carte.skin.towers.duplicate()
		for i in 3:
			var tour := jeu.level.towers[0].duplicate() as TowerDefinition
			tour.id = "essai_%d" % i
			jeu.level.towers.append(tour)
			jeu.carte.skin.towers[tour.id] = jeu.carte.skin.towers.luciole
	jeu.preferences = false
	jeu.session.sound = false
	root.add_child(jeu)
	current_scene = jeu
	await process_frame
	atlas = jeu.hud.atlas
	_touche(KEY_PLUS)

func _jouer() -> void:
	await _ouvrir(true)
	await _tours()
	await _usine()
	jeu.queue_free()
	await process_frame
	await _ouvrir(false)
	var zoom: float = jeu.hud.camera.zoom
	await _trois_tours()
	jeu.session.launch()
	jeu.session.advance(0.5)
	var temps: float = jeu.session.game.time
	var or_avant: int = jeu.session.game.gold
	_touche(KEY_B)
	await _rangee(3)
	_touche(KEY_1)
	await _rangee(1)
	var barre := MapAtlas.SCROLLBAR.get_center()
	_verifier(jeu.hud.hit(barre) == "atlas_scroll", "Barre de défilement accessible")
	_souris(Vector2(180, barre.y), MOUSE_BUTTON_LEFT)
	_glisser(Vector2(252, barre.y))
	_verifier(6 in atlas.neighbours(), "La carte suivante est anticipée avant le relâchement du curseur")
	_souris(Vector2(252, barre.y), MOUSE_BUTTON_LEFT, false)
	await _attendre_arret()
	var zones: Dictionary = jeu.hud.layout.menu_buttons("atlas")
	_verifier(is_equal_approx(zones.map_2.get_center().x, 960 - 586 * 0.25), "Glissement libre du curseur sur une carte et quart")
	_verifier(zones.has("map_1") and zones.has("map_4"), "Deux cartes partiellement visibles aux extrémités")
	_clic(Vector2(1780, 257))
	await _rangee(3)
	_verifier(atlas.map_index == 4, "Un clic révèle entièrement la carte de droite")
	_doigt(Vector2(1820, barre.y), true)
	_doigt(Vector2(1820, barre.y), false)
	await _rangee(28)
	_doigt(Vector2(1690, barre.y), true)
	_glisser(Vector2(110, barre.y), true)
	_doigt(Vector2(110, barre.y), false)
	await _rangee(1)
	_clic(Vector2(1546, 257))
	_touche(KEY_PAGEDOWN)
	var centre := Vector2(960, 257)
	var fin := centre - Vector2(235, 0)
	_souris(centre, MOUSE_BUTTON_LEFT)
	_glisser(fin)
	_verifier(jeu.hud.hit(Vector2(510, 257)) == "map_1", "La rangée suit la souris avant le relâchement")
	_verifier(jeu.hud.hit(Vector2(48, 257)) == "", "Partie masquée de la première carte hors d’atteinte")
	_souris(fin, MOUSE_BUTTON_LEFT, false)
	await _attendre_arret()
	_verifier(is_equal_approx(zones.map_1.get_center().x, 960 - 235), "Pas de recalage automatique au relâchement")
	_souris(centre, MOUSE_BUTTON_LEFT)
	_glisser(centre - Vector2(351, 0))
	_souris(centre - Vector2(351, 0), MOUSE_BUTTON_LEFT, false)
	await _rangee(2)
	_verifier(atlas.map_index == 2 and atlas.wave_index == 0, "Glissement sans clic ni perte de la fiche de Carapace")
	_doigt(centre, true)
	_glisser(Vector2(300, 257), true)
	_doigt(Vector2(300, 257), false, true)
	await _rangee(2)
	_doigt(centre, true)
	_glisser(Vector2(374, 257), true)
	_doigt(Vector2(374, 257), false)
	await _rangee(3)
	_verifier(atlas.map_index == 2 and atlas.wave_index == 0, "La fiche reste ouverte au toucher")
	_souris(centre, MOUSE_BUTTON_WHEEL_DOWN)
	_verifier(atlas.is_processing(), "Déplacement animé à la molette")
	await _rangee(4)
	_verifier(atlas.map_index == 3 and atlas.wave_index == -1, "Sélection voisine quand la carte sort du cadre")
	_souris(centre, MOUSE_BUTTON_WHEEL_RIGHT)
	await _rangee(5)
	_souris(centre, MOUSE_BUTTON_WHEEL_LEFT)
	_souris(centre, MOUSE_BUTTON_WHEEL_UP)
	await _rangee(3)
	_pave(Vector2(1.5, 0.1))
	_pave(Vector2(1, 0))
	await _attendre_arret()
	_verifier(is_equal_approx(zones.map_3.get_center().x, 960 - 293), "Le pavé tactile peut s’arrêter à mi-chemin")
	_pave(Vector2(2.5, 0))
	await _rangee(4)
	_pave(Vector2(0, -5))
	await _rangee(3)
	_clic(Vector2(1872, 306))
	await _rangee(4)
	_clic(Vector2(48, 306))
	await _rangee(3)
	for i in atlas.pages.size():
		_souris(centre, MOUSE_BUTTON_WHEEL_DOWN)
	await _rangee(28)
	_doigt(Vector2(1546, 257), true)
	_doigt(Vector2(1546, 257), false)
	_verifier(atlas.map_index == 29, "La dernière porte est sélectionnable après défilement")
	_souris(centre, MOUSE_BUTTON_WHEEL_UP)
	_touche(KEY_ESCAPE)
	_touche(KEY_B)
	await _rangee(27)
	_clic(centre)
	_clic(Vector2(490, 939))
	_verifier(jeu.session.modal == "switch" and jeu.hud.layout.pending_level == 28, "Jouer utilise la carte pointée")
	_touche(KEY_ESCAPE)
	await _rangee(27)
	_verifier(jeu.session.game.time == temps and jeu.session.game.gold == or_avant, "Vague suspendue et solde intact")
	_verifier(jeu.hud.camera.zoom == zoom and zoom > 1.0, "Aucun effet sur le zoom de la partie")
	_touche(KEY_ESCAPE)
	_souris(centre, MOUSE_BUTTON_WHEEL_DOWN)
	_verifier(jeu.hud.camera.zoom < zoom and not atlas.scrolling(), "La molette commande à nouveau le terrain")
	jeu.queue_free()
	await process_frame
	print("Défilement du bandeau, de l’usine et de l’atlas • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
