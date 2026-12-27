extends SceneTree
## Carte 11. Vérifier la pause et le retour au sol de base sur une instance isolée.
var erreurs := 0


func _initialize() -> void:
	_verifier_carte.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _verifier_carte() -> void:
	var jeu := preload("res://scenes/niveau_11.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var oasis := carte.get_node("Decor/Oasis") as Node2D
	var details := carte.get_node("Decor/Details") as Sprite2D
	var dos := oasis.get_node("Dos") as Sprite2D
	var palmier := oasis.get_node("Palmier") as Sprite2D
	var ciel := ile.texture
	_verifier(ciel.resource_path.ends_with("dunes/horizon.png") and oasis.visible and not details.visible,
			"Les dunes jumelles et leur horizon remplacent le fond du désert")
	_verifier(chemin.illustration_active and ile.get_node("Collines").visible, "Relief et piste à jour")
	var repos := dos.transform
	var depart := palmier.transform
	jeu.actualiser(1.0)
	_verifier(not repos.is_equal_approx(dos.transform) and not depart.is_equal_approx(palmier.transform),
			"Respiration et vent pendant la préparation")
	_verifier(depart.origin == palmier.position and repos.origin == dos.position, "Pieds et tapis fixes")
	jeu.session.launch()
	jeu.session.advance(0.35)
	jeu.actualiser(0.35)
	var souffle := dos.transform
	var vent := palmier.transform
	jeu.session.menu("pause")
	jeu.actualiser(0.7)
	_verifier(souffle.is_equal_approx(dos.transform) and vent.is_equal_approx(palmier.transform),
			"Arrêt du décor en pause")
	jeu.session.menu("")
	jeu.actualiser(0.6)
	_verifier(not vent.is_equal_approx(palmier.transform), "Reprise du vent en combat")

	var socle := carte.socle_par_id("Socle_15")
	var origine := socle.position
	socle.position.x += 12.0
	await process_frame
	_verifier(not oasis.visible and not ile.get_node("Collines").visible and details.visible and ile.texture != ciel,
			"Retour au désert de base après déplacement d'un socle")
	_verifier(not ile.get_node("CielEst").visible and not ile.get_node("CielOuest").visible,
			"Retrait des deux prolongements du ciel")
	socle.position = origine
	await process_frame
	_verifier(oasis.visible and not details.visible and ile.texture == ciel and ile.get_node("CielEst").visible,
			"Retour de l’oasis au rétablissement du socle")
	jeu.free()
	print("Les dunes jumelles • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
