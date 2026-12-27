extends SceneTree
## Carte 13. Le faucon suit les ouvertures de voies, sans modifier la partie.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _jouer() -> void:
	var jeu := preload("res://scenes/niveau_13.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var details := carte.get_node("Decor/Details") as Sprite2D
	var canyon := carte.get_node("Decor/Canyon")
	var serres := canyon.get_node("Serres") as Sprite2D
	var tete := canyon.get_node("Tete") as Sprite2D
	var huppe := canyon.get_node("Huppe") as Sprite2D
	var regard := canyon.get_node("Yeux") as Sprite2D
	var roc := canyon.get_node("Roc441") as Sprite2D
	var joyau := canyon.get_node("Joyau") as Sprite2D
	var partie: Simulation = jeu.session.game
	var ciel := ile.texture
	_verifier(ciel.resource_path.ends_with("aiguilles/horizon.png") and canyon.visible and not details.visible,
			"Le canyon remplace le désert de base")
	_verifier(chemin.illustration_active and ile.get_node("Collines").visible, "Relief et piste à jour")
	var pied := serres.transform
	var repos := huppe.transform
	_verifier(is_zero_approx(joyau.modulate.a), "Emblème éteint au début de la partie")
	var altitude := roc.position.y
	for n in 6:
		_verifier(partie.open_portals == 2 and huppe.rotation < 0.09, "Vent léger à la vague %d" % (n + 1))
		partie.waves[n].finish_schedule()
		partie.wave = n + 1
		jeu.actualiser(0.1)
	for i in 45:
		jeu.actualiser(1.0 / 30)
	_verifier(partie.open_portals == 3 and huppe.rotation > 0.09 and joyau.modulate.a > 0.7, "La huppe se lève au troisième portail")
	_verifier(serres.transform == pied and roc.position.y != altitude, "Serres fixes et pierres en suspension")
	_verifier(tete.position == regard.position and is_equal_approx(tete.rotation, regard.rotation),
			"Le regard accompagne la tête")
	jeu.session.launch()
	jeu.session.advance(0.5)
	jeu.actualiser(0.5)
	var sauvegarde := Snapshot.capture(jeu.session)
	var vent := huppe.transform
	var pierre := roc.position
	jeu.session.menu("pause")
	jeu.actualiser(1.0)
	_verifier(vent.is_equal_approx(huppe.transform) and pierre == roc.position, "Le vent s'arrête en pause")
	jeu.session.menu("")
	jeu.actualiser(0.5)
	_verifier(not vent.is_equal_approx(huppe.transform), "Le vent reprend en combat")
	jeu.recommencer()
	_verifier(repos.is_equal_approx(huppe.transform), "Retour au repos au redémarrage")
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(partie.gold)
	var restaure := Snapshot.resume(copie, jeu.level, partie.board, sauvegarde)
	_verifier(restaure, "Reprise de la vague 7")
	if restaure:
		carte.bind(copie.game, copie.collection)
		_verifier(huppe.rotation > 0.09 and joyau.modulate.a > 0.7, "Le vent de la troisième voie est restauré immédiatement")
	var socle := carte.socle_par_id("Socle_19")
	var position := socle.position
	socle.position.x += 18.0
	await process_frame
	_verifier(not canyon.visible and details.visible and ile.texture != ciel and not ile.get_node("Collines").visible,
			"Le relief périmé disparaît avec les accessoires")
	_verifier(not ile.get_node("CielEst").visible and not ile.get_node("CielOuest").visible,
			"Les extensions du panorama sont retirées")
	socle.position = position
	await process_frame
	_verifier(canyon.visible and not details.visible and ile.texture == ciel, "Rétablissement du canyon")
	jeu.free()
	print("Aiguilles d’or • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
