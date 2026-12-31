extends "res://tests/perseides.gd"
## Essais de Nacre et du Désert solaire via le menu, les commandes et les sauvegardes.
## Avec le chemin du pack en argument, contrôler aussi le dessin et tous les relevés.

const PACKS := {2: "1G", 3: "1H", 4: "1I", 11: "DS01", 12: "DS02"}
const ENTREES := {
	2: [Vector2(139, 405)],
	3: [Vector2(1255, 501), Vector2(417, 501)],
	4: [Vector2(748, 267), Vector2(922, 267)],
	11: [Vector2(108, 400), Vector2(1559, 410)],
	12: [Vector2(145, 284), Vector2(144, 577)],
}
const SERRES := {
	2: Vector2(695, 513), 3: Vector2(836, 715), 4: Vector2(835, 700),
	11: Vector2(834, 242), 12: Vector2(1493, 636),
}
const OUVERTURE_B := {3: 5, 4: 1, 11: 1, 12: 4}

func _format(n: int) -> Vector2i:
	if n == 11:
		return Vector2i(1670, 941)
	return Vector2i(1671 if n == 2 else 1672, 941)

func _references(dossier: String) -> void:
	var desert := DirAccess.dir_exists_absolute(dossier.path_join("LUMA_DS01"))
	var numeros := [11, 12] if desert else [2, 3, 4]
	for n in numeros:
		var pack := dossier.path_join("LUMA_" + PACKS[n])
		var scene := load("res://scenes/niveau_%02d_bis.tscn" % n) as PackedScene
		var reference := "01-reference/LUMA-%s.png" % PACKS[n] if desert else "06-variantes/carte-modifiable.png"
		await _comparer(pack.path_join(reference), scene, _format(n))
		var modele: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pack.path_join("05-donnees/calques.json")))
		var jeu := scene.instantiate()
		var carte: MapView = jeu.carte
		var plateau := carte.layout()
		var k := TerrainCamera.ECRAN / Vector2(_format(n))
		var ecart := 0.0
		for axe in modele.paths:
			var i := plateau.route_ids.find("Portail_" + axe.id)
			_verifier(i >= 0, "Identifiant du portail " + axe.id)
			var courbe: Curve2D = carte.get_node("Chemin").courbes()[i]
			for p in axe.path_px:
				var point := Vector2(p[0], p[1])
				ecart = maxf(ecart, point.distance_to(courbe.get_closest_point(point * k) / k))
		_verifier(ecart < 0.16, "Fidélité des courbes de la carte %d bis" % n)
		for p in modele.pads:
			var position := carte.to_global(plateau.slots[int(p.id) - 1]) / k
			_verifier(position.distance_to(Vector2(p.x, p.y)) < .01, "Emplacement " + p.id)
		print("Carte %d bis • écart maximal aux relevés %.4f px" % [n, ecart])
		jeu.free()


func _ouvrir_carte(n: int) -> void:
	var menu := current_scene
	menu.get_node("Menu/CarteBis").pressed.emit()
	_verifier(menu.cartes_bis.visible and menu.cartes_bis.get_child_count() == 8, "Sept cartes et un aperçu")
	var choix := menu.cartes_bis.get_node("Carte_%02d_bis" % n) as Button
	var nom := choix.text
	choix.pressed.emit()
	await scene_changed
	current_scene.set_process(false)
	var s: GameSession = current_scene.session
	_verifier(s.game.level.id == "niveau_%d_bis" % n and nom.ends_with(s.game.level.title), "Destination %d bis" % n)
	_verifier(not s.services_unlocked and s.next_level == 0, "Essai sans victoire sur la carte 1")


func _plateau(jeu: Node, n: int) -> void:
	var carte: MapView = jeu.carte
	var partie: Simulation = jeu.session.game
	var mesure := _mesurer(carte, jeu.level)
	_verifier(mesure.voies.size() == ENTREES[n].size() and mesure.socles.size() == (12 if n in [2, 11] else 16),
		"Nombre de voies et de socles")
	var chemin := carte.get_node("Chemin")
	_verifier(chemin.illustration_active, "Signature du parcours")
	var k := TerrainCamera.ECRAN / Vector2(_format(n))
	for i in partie.board.routes.size():
		var voie := partie.board.routes[i]
		var entree: Vector2 = ENTREES[n][i] * k
		_verifier(carte.to_global(voie.sample(0).origin).distance_to(entree) < .01, "Départ du portail")
		_verifier(carte.to_global(voie.sample(INF).origin).distance_to(SERRES[n] * k) < .01, "Arrivée à la serre")
		_verifier(voie.opens_at == (OUVERTURE_B[n] if i == 1 else 1), "Vague d’ouverture")
	for i in partie.board.slots.size():
		_verifier(carte.slot_at(carte.to_global(partie.board.slots[i]), partie) == i, "Clic sur le socle %d" % (i + 1))
	var camera: TerrainCamera = jeu.hud.camera
	var centre := TerrainCamera.ECRAN / 2
	camera.agrandir(2.0, centre, partie.board.slots[6])
	_verifier(carte.slot_at(centre, partie) == 6, "Sélection après zoom")
	camera.ensemble()
	if n in [3, 4]:
		var ponts := chemin.get_node("Ponts") as Node2D
		_verifier(ponts.visible and ponts.get_child_count() == 3 and chemin.z_index + ponts.z_index == 0,
			"Trois tabliers entre les deux flux")
		_verifier(partie.board.route_ids[carte.voie_inferieure] == "Portail_A", "La voie A passe en dessous")


func _achats(n: int) -> Array:
	match n:
		2:
			return [[1, "luciole"], [6, "luciole"], [2, "luciole"], [3, "comete"], [7, "luciole"],
				[5, "sniper"], [0, "luciole"], [1], [2], [3], [6], [5], [1], [6]]
		3:
			return [[7, "luciole"], [14, "luciole"], [6, "luciole"], [13, "comete"], [5, "luciole"],
				[4, "sniper"], [10, "givre"], [11, "luciole"], [7], [6], [14], [13], [5], [4], [10],
				[11], [7], [6], [14], [13], [4], [5], [10], [11]]
		11:
			return [[2, "luciole"], [9, "luciole"], [2], [9], [2], [9], [3, "comete"], [8, "comete"],
				[3], [8], [3], [8], [4, "luciole"], [7, "luciole"], [4], [7], [4], [7],
				[1, "luciole"], [10, "luciole"]]
		12:
			return [[2, "luciole"], [6, "luciole"], [6], [2], [5, "luciole"], [7, "luciole"],
				[6], [5], [7], [2], [7], [5], [9, "comete"], [9], [9], [13, "luciole"],
				[15, "luciole"], [13], [15], [13], [15], [4, "luciole"], [4], [4]]
	var ordres := []
	for i in [13, 14, 1, 4, 2, 3, 12, 15, 7, 6, 8, 9, 0, 5, 10, 11]:
		ordres.append([i, "luciole"])
	for i in [13, 14, 1, 4, 2, 3, 12, 15, 7, 6, 8, 9, 13, 14, 1, 4, 2, 3, 12, 15]:
		ordres.append([i])
	return ordres


func _acheter(g: Simulation, ordres: Array) -> void:
	while not ordres.is_empty():
		var a: Array = ordres.front()
		var ok := g.build(a[0], a[1]) if a.size() == 2 else g.improve(a[0])
		if not ok:
			break
		ordres.pop_front()


func _jouer_vagues(jeu: Node, n: int, ordres: Array) -> void:
	var s: GameSession = jeu.session
	var g := s.game
	var passages := {}
	while g.ongoing:
		if g.state == "ready":
			_acheter(g, ordres)
			s.launch()
			if g.state != "wave":
				_erreur("Lancement impossible sur la carte %d bis" % n)
				break
		for i in 2000:
			s.advance(.1)
			if g.state != "wave":
				break
			if n in [11, 12] and i % 5 == 0:
				_acheter(g, ordres)
			if n == 4 and g.wave == 12 and not ordres.is_empty() and g.gold >= 140:
				if g.improve(ordres[0][0]):
					ordres.pop_front()
			if passages.size() < g.open_portals:
				jeu.actualiser(.1)
				for m in g.mobs:
					var identifiant := g.board.route_ids[m.route.portal]
					var dessin: Node2D = jeu.carte._creatures[m.id]
					_verifier(dessin.z_index == (-1 if n in [3, 4] and identifiant == "Portail_A" else 0), "Profondeur " + identifiant)
					passages[identifiant] = true
		if g.state == "wave":
			_erreur("Vague bloquée sur la carte %d bis" % n)
			break
	_verifier(passages.size() == ENTREES[n].size(), "Créatures sur chaque voie")
	_verifier(g.full_victory and g.state == "won" and g.wave == (12 if n in [3, 4] else 8), "Défense complète %d bis" % n)
	print("Carte %d bis • %d vagues • %d éliminations • %d vies" % [n, g.wave, g.defeated, g.life])


func _executer() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		await _references(args[0])
		quit(int(erreurs > 0))
		return
	root.size = Vector2i(1920, 1080)
	var fichier := "user://test_bis_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(fichier)
	var menu := preload("res://scenes/accueil.tscn").instantiate()
	menu.stockage = stockage
	root.add_child(menu)
	current_scene = menu
	menu.session.skip_story = true
	menu.session.sound = false
	stockage.save_settings(menu.session)
	var temoin := FileAccess.get_file_as_bytes(fichier)
	var temps := {}
	# Quitter tous les essais en combat avant d’en reprendre un seul.
	for n in PACKS:
		await _ouvrir_carte(n)
		var s: GameSession = current_scene.session
		_plateau(current_scene, n)
		_verifier(s.game.gold == 150 and s.skip_story and s.game.wave == 0, "Départ autonome")
		for ordre in _achats(n).slice(0, 2):
			s.select_card(0)
			s.select_slot(ordre[0])
			_verifier(s.game.towers[ordre[0]] != null, "Construction par les commandes du joueur")
		s.launch()
		s.advance(float(n))
		current_scene.actualiser(.1)
		temps[n] = s.game.time
		s.menu("pause")
		if n == 12:
			var ile := current_scene.carte.get_node("Decor/Ile") as Node2D
			var rotor := ile.get_node("Rotors/Rotor_03") as Sprite2D
			var angle := rotor.rotation
			_verifier(angle > 0 and rotor.is_visible_in_tree() and not ile.get_node("Pales").visible,
				"Rotation des éoliennes en combat")
			current_scene.actualiser(.1)
			_verifier(rotor.rotation == angle, "Éoliennes figées en pause")
		current_scene.controls.main_menu_requested.emit()
		await scene_changed
	for n in PACKS:
		await _ouvrir_carte(n)
		var s: GameSession = current_scene.session
		var ordres := _achats(n)
		_verifier(s.modal == "pause" and is_equal_approx(s.game.time, temps[n]), "Reprise à la même seconde")
		_verifier(s.game.towers[ordres[0][0]] and s.game.towers[ordres[1][0]], "Deux tours restaurées")
		s.back()
		_jouer_vagues(current_scene, n, ordres.slice(2))
		current_scene.recommencer()
		s.skip_story = false
		s.menu("pause")
		s.menu("new_game")
		current_scene._nouvelle_partie()
		await scene_changed
		current_scene.set_process(false)
		s = current_scene.session
		_verifier(s.game.level.number == n and not s.skip_story and s.game.gold == 150
			and s.game.wave == 0 and not s.services_unlocked, "Nouvelle partie sur le même essai")
		s.menu("pause")
		current_scene.controls.main_menu_requested.emit()
		await scene_changed
	current_scene.free()
	_verifier(FileAccess.get_file_as_bytes(fichier) == temoin, "Profil de campagne intact")
	_verifier(not stockage.profil_essai().has_progress(), "Profil des Perséides intact")
	for n in PACKS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(stockage.profil_essai(n)._path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Cartes bis • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
