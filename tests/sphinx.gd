extends SceneTree
## Carte 12. Le deuxième portail réveille la statue, y compris après un chargement.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _jouer() -> void:
	var jeu := preload("res://scenes/niveau_12.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var details := carte.get_node("Decor/Details") as Sprite2D
	var decor := carte.get_node("Decor/Sanctuaire")
	var palmier := decor.get_node("Palmier") as Sprite2D
	var lotus := decor.get_node("Lotus") as Sprite2D
	var yeux := decor.get_node("Eveil") as Sprite2D
	var sommeil := decor.get_node("Sommeil") as Sprite2D
	var partie: Simulation = jeu.session.game
	var ciel := ile.texture
	_verifier(ciel.resource_path.ends_with("sphinx/horizon.png") and decor.visible and not details.visible,
			"Le sanctuaire remplace le désert de base")
	_verifier(chemin.illustration_active and ile.get_node("Collines").visible, "Relief et piste à jour")
	_verifier(decor.cascades.size() == 2, "Les deux déversoirs sont présents")
	var origine := palmier.transform
	var surface := lotus.position
	for n in 3:
		_verifier(sommeil.visible and not yeux.visible, "Sommeil avant la vague %d" % (n + 1))
		partie.waves[n].finish_schedule()
		partie.wave = n + 1
		jeu.actualiser(0.1)
	_verifier(yeux.visible and not sommeil.visible and partie.open_portals == 2, "Réveil à la deuxième entrée")
	_verifier(palmier.position == origine.origin and not palmier.transform.is_equal_approx(origine)
			and lotus.position != surface, "Palmes et lotus en mouvement, pied du palmier fixe")
	jeu.session.launch()
	jeu.session.advance(0.5)
	jeu.actualiser(0.5)
	var sauvegarde := Snapshot.capture(jeu.session)
	var vent := palmier.transform
	var fleur := lotus.position
	jeu.session.menu("pause")
	jeu.actualiser(1.0)
	_verifier(vent.is_equal_approx(palmier.transform) and fleur == lotus.position, "Décor figé en pause")
	jeu.session.menu("")
	jeu.actualiser(0.5)
	_verifier(not vent.is_equal_approx(palmier.transform), "Le vent reprend en combat")
	jeu.recommencer()
	_verifier(sommeil.visible and not yeux.visible, "La statue se rendort au redémarrage")
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(partie.gold)
	var restaure := Snapshot.resume(copie, jeu.level, partie.board, sauvegarde)
	_verifier(restaure, "Reprise de la vague 4")
	if restaure:
		carte.bind(copie.game, copie.collection)
		_verifier(yeux.visible and not sommeil.visible, "Le réveil est restauré dès la liaison")
	var socle := carte.socle_par_id("Socle_19")
	var position := socle.position
	socle.position.x += 18.0
	await process_frame
	_verifier(not decor.visible and details.visible and ile.texture != ciel and not ile.get_node("Collines").visible,
			"Le dessin périmé disparaît avec ses accessoires")
	_verifier(not ile.get_node("CielEst").visible and not ile.get_node("CielOuest").visible,
			"Le panorama est retiré des deux côtés")
	socle.position = position
	await process_frame
	_verifier(decor.visible and not details.visible and ile.texture == ciel, "Rétablissement du sanctuaire")
	jeu.free()
	print("Oasis du sphinx • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
