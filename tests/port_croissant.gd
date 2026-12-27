extends SceneTree
## Carte 5. Traverser les seuils de la couronne avec une simulation en mémoire.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _jouer() -> void:
	var jeu := preload("res://scenes/niveau_05.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var port := carte.get_node("Decor/Port")
	var ciel := ile.material as ShaderMaterial
	var gauche := port.get_node("Gauche") as Sprite2D
	var droite := port.get_node("Droite") as Sprite2D
	var cor := port.get_node("Trompette") as Sprite2D
	var perles := port.get_node("Perles_2") as Sprite2D
	var depart := perles.transform
	for cote in ["CielOuest", "CielEst"]:
		var extension := ile.get_node(cote) as Sprite2D
		_verifier(extension.show_behind_parent and extension.use_parent_material,
				"Le prolongement du ciel suit l’aurore derrière le relief")
	_verifier(port.deversoirs.size() == 2, "Les deux vasques alimentent le lac")
	var jeu_en_cours: Simulation = jeu.session.game
	_verifier(port.visible and gauche.self_modulate != Color.WHITE and droite.self_modulate != Color.WHITE,
			"Une seule pierre allumée au départ")
	for n in jeu_en_cours.waves.size() - 1:
		jeu_en_cours.waves[n].finish_schedule()
		jeu_en_cours.wave = n + 1
		jeu.actualiser(0.1)
		_verifier((gauche.self_modulate == Color.WHITE) == (n + 2 >= 5), "Pierre du deuxième portail")
		_verifier((droite.self_modulate == Color.WHITE) == (n + 2 >= 10), "Pierre du troisième portail")
	_verifier(not perles.transform.is_equal_approx(depart) and perles.position == depart.origin,
			"Les pendants oscillent autour de leur attache")
	jeu.session.launch()
	var vague := jeu_en_cours.current_wave
	vague.resume_after(vague.boss_index)
	jeu.actualiser(2.0)
	_verifier(is_zero_approx(ciel.get_shader_parameter("regne")), "La garde seule ne déclenche pas l'aurore royale")
	_verifier(cor.rotation > 0.35, "Le héraut attend le roi, trompette baissée")
	for n in 300:
		jeu.session.advance(1.0 / 60.0)
		jeu.actualiser(1.0 / 60.0)
	_verifier(is_equal_approx(ciel.get_shader_parameter("regne"), 1.0), "Le Roi Pom a franchi le portail")
	_verifier(cor.rotation < -0.22, "Le héraut salue le roi")
	var sauvegarde := Snapshot.capture(jeu.session)
	var position_cor := cor.transform
	var position_perles := perles.transform
	jeu.session.menu("pause")
	jeu.actualiser(0.8)
	_verifier(cor.transform.is_equal_approx(position_cor), "La trompette respecte la pause")
	_verifier(perles.transform.is_equal_approx(position_perles), "Les perles respectent la pause")
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu_en_cours.gold)
	var restaure := Snapshot.resume(copie, jeu.level, jeu_en_cours.board, sauvegarde)
	_verifier(restaure, "Reprise de la vague du Roi Pom")
	if restaure:
		carte.bind(copie.game, copie.collection)
		_verifier(is_equal_approx(ciel.get_shader_parameter("regne"), 1.0), "Le roi déjà présent rallume le ciel à la reprise")
		for mob in copie.game.mobs:
			if mob.species.boss:
				copie.game.retire(mob)
		jeu.carte.actualiser(copie.game, -1, -1, "", 1.5)
		_verifier(is_zero_approx(ciel.get_shader_parameter("regne")), "Retour au bleu même si la garde est encore là")
		_verifier(cor.rotation > 0.35, "La fanfare cesse au départ du roi")
	jeu.recommencer()
	_verifier(is_zero_approx(ciel.get_shader_parameter("regne")) and gauche.self_modulate != Color.WHITE,
			"Nouvelle partie avec la couronne initiale")
	_verifier(perles.transform.is_equal_approx(depart), "Le balancement redémarre avec la partie")
	var appui := carte.socle_par_id("Socle_43")
	var origine := appui.position
	appui.position.x += 20.0
	await process_frame
	_verifier(not port.visible and ile.texture.resource_path == ExtendedSky.NACRE and not ile.material, "Aucun vestige de l'ancien port")
	appui.position = origine
	await process_frame
	_verifier(port.visible and ile.material == ciel, "Le port et son ciel reviennent au rétablissement du socle")
	var chemin := carte.get_node("Chemin")
	_verifier(chemin.cours.size() == 2 and port.cascades.size() == 3, "Deux canaux et trois chutes")
	for lit in chemin.cours:
		var ponts := preload("res://scripts/presentation/map/terrain/pont.gd").trouver(
				chemin.courbes(), lit, chemin.largeur / absf(chemin.scale.x), chemin.projection_y)
		_verifier(ponts.size() == 1 and ponts[0].anomalie.is_empty(), "Un passage praticable par canal")
		var courbe: Curve2D = lit.courbe
		var point := courbe.get_point_position(1)
		courbe.set_point_position(1, point + Vector2(28, 0))
		await process_frame
		_verifier(not port.visible, "Le décor suit la modification du lit")
		courbe.set_point_position(1, point)
		await process_frame
		_verifier(port.visible, "Réactivation du dessin au rétablissement du lit")
	jeu.free()
	print("Port-Croissant • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
