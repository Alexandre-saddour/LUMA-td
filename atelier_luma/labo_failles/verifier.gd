extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-failles/", preload("labo.tscn"), 15)


func _controler_plan(plan: Node2D) -> void:
	var positions := {}
	for s in plan.couches.Socles.get_children():
		if s is BuildSlot:
			positions[s] = s.position
	_touche(KEY_V)
	_verifier(plan.variante and not plan.couches.Piste.get_node("original").visible, "Double tracé")
	var changements := 0
	for s: BuildSlot in positions:
		if positions[s] != s.position:
			changements += 1
		var ombre: Sprite2D = plan.couches.Socles.get_child(s.get_index() - 1)
		_verifier(ombre.position + Vector2(54, 18) == s.position, "Ombre de " + s.name)
	_verifier(changements == 8, "Nombre de déplacements")
	_touche(KEY_T)
	_touche(KEY_V)
	_verifier(not plan.couches.Piste.visible, "Retour de piste en vue terrain")
	_touche(KEY_T)
	_touche(KEY_3)
	labo.bouton_variante.pressed.emit()
	_verifier(plan.variante and plan.visible, "Bouton de variante")
	_touche(KEY_R)
	_verifier(not plan.variante and not labo.bouton_variante.button_pressed, "Réinitialisation")
	for s: BuildSlot in positions:
		_verifier(s.position == positions[s], "Retour de " + s.name)


func _captures(vue: SubViewport) -> void:
	vue.texture_mipmap_bias = -.48
	var carte := preload("failles.tscn").instantiate()
	vue.add_child(carte)
	var morceaux := Image.create_empty(744, 3 * 402, false, Image.FORMAT_RGBA8)
	var zone := Rect2i(464, 349, 744, 402)
	for cle in ["Reconstruction", "Variante"]:
		carte.choisir(cle == "Variante")
		carte.couches.Socles.show()
		await _photo(cle,vue)
		var image := vue.get_texture().get_image()
		image.convert(Image.FORMAT_RGBA8)
		morceaux.blit_rect(image, zone, Vector2i(0, 402 if cle == "Reconstruction" else 804))
		carte.couches.Socles.hide()
		await _photo("Sans-socles" if cle == "Reconstruction" else "Variante-sans-socles",vue)
	for cle in ["Details","Acces","Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain",vue)
	var surface := vue.get_texture().get_image()
	var terrain := surface.get_data()
	surface.convert(Image.FORMAT_RGBA8)
	morceaux.blit_rect(surface, zone, Vector2i.ZERO)
	_verifier(morceaux.save_png(sortie + "Passage.png") == OK, "Détail du passage")
	carte.choisir(false)
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	_verifier(vue.get_texture().get_image().get_data() == terrain, "Le tracé a modifié le terrain")

	# Même cadrage que le détail de référence du virage de la serre.
	vue.size = Vector2i(1280, 800)
	carte.scale = Vector2(5, 5)
	carte.position = Vector2(vue.size) * .5 - Vector2(1235, 451) * carte.scale
	await _photo("Virage-terrain", vue)
	for cle in ["Details", "Acces", "Piste", "Socles"]:
		carte.couches[cle].show()
	await _photo("Virage", vue)
