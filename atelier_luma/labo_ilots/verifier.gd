extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-ilots/", preload("labo.tscn"), 15)


func _controler_plan(plan: Node2D) -> void:
	var positions := {}
	for s in plan.couches.Socles.get_children():
		if s is BuildSlot:
			positions[s] = s.position
	_verifier(plan.satellites.size() == 8, "Nombre d’îlots")
	for bascule in [false, true, false]:
		if bascule != plan.variante:
			_touche(KEY_V)
		_verifier(plan.variante == bascule, "Changement de tracé")
		_verifier(plan.couches.Piste.get_node("original").visible != bascule, "Ancienne voie")
		_verifier(plan.couches.Piste.get_node("variante").visible == bascule, "Nouvelle voie")
		for i in positions.size():
			var s: BuildSlot = plan.couches.Socles.get_child(2 * i + 1)
			var ombre: Sprite2D = plan.couches.Socles.get_child(2 * i)
			var taille := s.scale.x / .66
			_verifier((s.position != positions[s]) == (bascule and plan.satellites.has(i)), s.name)
			_verifier(s.position.is_equal_approx(ombre.position + Vector2(54, 18) * taille), "Ombre de " + s.name)
			if plan.satellites.has(i):
				_verifier(plan.satellites[i].position == s.position, "Assise de " + s.name)
				_verifier(is_equal_approx(plan.satellites[i].scale.x, taille), "Taille de " + s.name)
	_touche(KEY_T)
	_touche(KEY_V)
	_verifier(not plan.couches.Piste.visible, "Retour de piste en vue terrain")
	_touche(KEY_T)
	_touche(KEY_3)
	labo.bouton_variante.pressed.emit()
	_verifier(not plan.variante and plan.visible, "Bouton de variante")
	_touche(KEY_R)


func _captures(vue: SubViewport) -> void:
	vue.texture_mipmap_bias = -.48
	var carte := preload("ilots.tscn").instantiate()
	vue.add_child(carte)
	var terrain_fixe := PackedByteArray()
	for deplace in [false, true]:
		carte.choisir(deplace)
		for cle in ["Acces", "Details", "Piste", "Socles"]:
			carte.couches[cle].show()
		await _photo("Variante" if deplace else "Reconstruction", vue)
		carte.couches.Socles.hide()
		await _photo("Variante-sans-socles" if deplace else "Sans-socles", vue)
		for cle in ["Acces", "Details", "Piste"]:
			carte.couches[cle].hide()
		await _photo("Variante-terrain" if deplace else "Terrain", vue)
		for pic in carte.satellites.values():
			pic.hide()
		await process_frame
		await process_frame
		RenderingServer.force_draw(false)
		var pixels := vue.get_texture().get_image().get_data()
		if deplace:
			_verifier(pixels == terrain_fixe, "Les grandes îles ont changé")
		else:
			terrain_fixe = pixels
		for pic in carte.satellites.values():
			pic.show()
	for cle in ["Acces", "Details", "Piste", "Socles"]:
		carte.couches[cle].show()
	vue.size = Vector2i(1050, 780)
	carte.scale = Vector2(3, 3)
	for nom in ["Arche", "Arche-variante", "Chaine"]:
		carte.choisir(nom == "Arche-variante")
		var point := Vector2(506, 618) if nom == "Chaine" else Vector2(547, 382)
		carte.position = Vector2(vue.size) * .5 - point * carte.scale
		await _photo(nom, vue)
