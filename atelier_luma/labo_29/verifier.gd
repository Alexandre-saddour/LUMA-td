extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-29/", preload("labo.tscn"), 60)


func _controler_plan(plan: Node2D) -> void:
	_verifier(plan.a_jour(), "Géométrie périmée, refaire le précalcul")
	_verifier(labo.taille_carte == Vector2(plan.CADRE.size), "Taille du panorama")
	_verifier(not labo.cible.region_enabled and labo.cible.texture.get_size() == labo.taille_carte, "Cadrage de la référence")
	_verifier(labo.dessin.size.is_equal_approx(labo.taille_carte * labo._ajustement()), "Ajustement initial")
	_verifier(plan.carte.to_global(Vector2.ZERO).is_equal_approx(
			plan.to_global(-Vector2(plan.CADRE.position))), "Origine de la carte dans le panorama")
	_verifier(plan.pics.size() == plan.ancrages.mobiles.size(), "Nombre de pics déclarés")
	_verifier(labo.cible.texture == labo.AVANT, "Comparaison initiale avec le tracé initial")
	_touche(KEY_V)
	_verifier(labo.cible.texture == labo.CAMPAGNE and labo.cible.region_enabled and labo.separateur.visible, "Vue campagne")
	_touche(KEY_R)
	_verifier(labo.cible.texture == labo.AVANT and not labo.masque.visible, "Réinitialisation de la référence")
	_verifier(plan.couches.Piste.courbes().size() == 4, "Voies")
	_verifier(not plan.couches.Piste.illustration_active and plan.couches.Piste.piste != null, "Piste issue des nouvelles courbes attendue")
	_verifier(plan.couches.Acces.get_child_count() == 5, "Accès incomplets")
	_verifier(plan.ancrages.ponts.size() == 4, "Viaducs manquants")
	for id in plan.pics:
		var s: BuildSlot = plan.carte.socle_par_id(id)
		var pic: Sprite2D = plan.pics[id]
		var point := pic.to_global(Vector2(96, 42))
		_verifier(point.distance_to(s.global_position) < .02, "Ancrage • " + id)
		# Sur une instance jetable, déplacer puis rétablir le même socle.
		var depart := s.position
		s.position += Vector2(32, -20)
		s.force_update_transform()
		_verifier(pic.to_global(Vector2(96, 42)).distance_to(s.global_position) < .02,
				"Le pic doit suivre le socle • " + id)
		s.position = depart
		s.force_update_transform()
	_verifier(plan.a_jour(), "Géométrie après restauration des socles")


func _captures(vue: SubViewport) -> void:
	var plan := preload("sceau.tscn").instantiate()
	vue.size = plan.CADRE.size
	# Les références de l'aperçu HTML ont le même cadrage que le rendu natif.
	var modele := Sprite2D.new()
	modele.centered = false
	modele.region_rect = Rect2(plan.CADRE)
	vue.add_child(modele)
	modele.texture = preload("fracture.png")
	await _photo("Avant", vue)
	modele.region_enabled = true
	modele.texture = preload("reference.png")
	await _photo("Campagne", vue)
	modele.free()
	vue.add_child(plan)
	await _photo("Reconstruction", vue)
	plan.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	for nom in ["Details", "Piste", "Acces"]:
		plan.couches[nom].hide()
	await _photo("Terrain", vue)
	for couche in plan.couches.values():
		couche.show()
	for prise in [["Portee", Vector2(586, 571)], ["Bassin", Vector2(958, 680)],
			["Porte", Vector2(287, 453)], ["Ouest", Vector2(222, 675)],
			["Est", Vector2(1694, 653)], ["Sommet", Vector2(962, 387)]]:
		plan.scale = Vector2.ONE * 3.2
		plan.position = Vector2(vue.size) * .5 - (prise[1] - Vector2(plan.CADRE.position)) * plan.scale
		await _photo(prise[0], vue)
