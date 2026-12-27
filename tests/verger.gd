extends SceneTree
## Carte 1. Déplacer la rivière dans une copie, sans toucher à la campagne.
const Cours := preload("res://scripts/presentation/map/terrain/cours.gd")
const Controle := preload("res://scripts/presentation/map/terrain/controle.gd")
var erreurs := 0

func _initialize() -> void:
	_verger.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _verger() -> void:
	var jeu := preload("res://scenes/niveau_01.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	var carte: MapView = jeu.carte
	var chemin := carte.get_node("Chemin")
	var lit: Cours = chemin.cours[0].duplicate(true)
	chemin.cours = [lit] as Array[Cours]
	root.add_child(jeu)
	jeu.set_process(false)
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var sol := ile.get_node("Collines") as CanvasItem
	var verger := carte.get_node("Decor/Verger") as CanvasItem
	var flamme := verger.get_node("Flamme") as Sprite2D
	var barque := verger.get_node("Barque") as Sprite2D
	var lanterne := verger.get_node("Lanterne") as Node2D
	var amarrage := barque.transform
	var horloge: float = verger._temps
	_verifier(not verger.has_node("Salut") and not verger.has_node("Vigie"), "Corniche ouest dégagée")
	_verifier(lanterne.draw.is_connected(verger._eclairer) and lanterne.get_index() > verger.get_node("Phare").get_index(),
			"Les faisceaux passent devant le vitrage du phare")
	_verifier(verger.cascades.size() == 4, "Quatre ressauts vers la plage")
	_verifier(sol.visible and verger.visible and ile.texture.resource_path == ExtendedSky.JARDIN,
			"Le verger, le ciel et les falaises apparaissent ensemble")
	_verifier(chemin.illustration_active and Controle.verifier(chemin, carte.layout()).is_empty(),
			"La piste et le terrain correspondent à la scène")
	var angle := flamme.rotation
	var jardinier := verger.get_node("Jardinier")
	var buste := jardinier.get_node("Buste") as Node2D
	var casque := buste.get_node("Casque") as Node2D
	var coquille := jardinier.get_node("Coquille") as Node2D
	var appui := buste.global_position
	var coquillage := coquille.global_position
	var repos := buste.transform * casque.transform
	jeu.actualiser(0.5)
	_verifier(not is_equal_approx(angle, flamme.rotation), "Le fanion du phare flotte en préparation")
	_verifier(jardinier.pointe_conque().y < -8 and not (buste.transform * casque.transform).is_equal_approx(repos),
			"Le jardinier soulève la conque et redresse la tête")
	jeu.actualiser(0.45)
	_verifier(not barque.transform.is_equal_approx(amarrage) and is_equal_approx(verger._temps, horloge + 0.95),
			"La barque et la lentille bougent pendant la préparation")
	amarrage = barque.transform
	horloge = verger._temps
	var pointe: Vector2 = jardinier.pointe_conque()
	_verifier(pointe.y > 0 and pointe.x > coquille.position.x and not is_zero_approx(coquille.rotation),
			"La main plonge dans l’eau à côté de la coquille")
	_verifier(buste.global_position.is_equal_approx(appui) and coquille.global_position.is_equal_approx(coquillage),
			"Les appuis et le coquillage restent fixes")
	angle = flamme.rotation
	# Le menu recadre le plateau pendant la pause. Observer la pose sur la plage.
	var pose := buste.transform * casque.transform
	jeu.session.menu("pause")
	jeu.actualiser(0.75)
	_verifier(is_equal_approx(angle, flamme.rotation), "La pause fige le fanion")
	_verifier(pointe.is_equal_approx(jardinier.pointe_conque()) and pose.is_equal_approx(buste.transform * casque.transform),
			"La pause fige le jardinier en plein geste")
	_verifier(barque.transform.is_equal_approx(amarrage) and is_equal_approx(horloge, verger._temps),
			"La pause arrête la barque et la lentille")
	jeu.session.back()
	jeu.actualiser(jardinier.CYCLE - 0.95)
	_verifier(is_equal_approx(verger._temps, horloge + jardinier.CYCLE - 0.95), "Reprise du balayage sans saut")
	_verifier(repos.is_equal_approx(buste.transform * casque.transform) and is_zero_approx(coquille.rotation),
			"Le jardinier et la coquille retrouvent la pose de départ")

	var fin := lit.courbe.point_count - 1
	var origine := lit.courbe.get_point_position(fin)
	lit.courbe.set_point_position(fin, origine + Vector2(12, 0))
	await process_frame
	_verifier(not sol.visible and not verger.visible and ile.texture.resource_path == ExtendedSky.NACRE,
			"Le déplacement du lit retire aussi l’ancien pont et le rivage")
	_verifier(chemin.illustration_active and not Controle.verifier(chemin, carte.layout()).is_empty(),
			"La piste reste valable et le contrôle signale le dessin périmé")
	lit.courbe.set_point_position(fin, origine)
	await process_frame
	_verifier(sol.visible and verger.visible and ile.texture.resource_path == ExtendedSky.JARDIN,
			"Le rétablissement du lit restaure tous les calques")

	chemin.relief_precalcule = null
	await process_frame
	_verifier(not verger.visible and chemin.ponts.size() == 1 and Controle.verifier(chemin, carte.layout()).is_empty(),
			"Une traversée sans conflit en relief dynamique")
	if chemin.ponts.size() == 1:
		var avant: Vector2 = chemin.ponts[0].pose.origin
		for i in [fin - 1, fin]:
			lit.courbe.set_point_position(i, lit.courbe.get_point_position(i) + Vector2(12, 0))
		await process_frame
		_verifier(chemin.ponts.size() == 1 and is_equal_approx(chemin.ponts[0].pose.origin.x, avant.x + 12),
				"Le pont suit le déplacement des deux dernières ancres")
	jeu.free()
	print("Jardin d’éveil • décor, pause, traversée • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
