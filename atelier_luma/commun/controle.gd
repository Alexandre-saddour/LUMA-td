extends SceneTree
## Vérifications hors campagne. Les prises de vue utilisent le rendu Godot.
var sortie: String
var erreurs := 0
var labo: Control


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		push_error(texte)
		erreurs += 1


func _photo(nom: String, vue: Viewport) -> void:
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	var image := vue.get_texture().get_image()
	_verifier(image != null and not image.is_empty(), "Rendu vide")
	_verifier(image.save_png(sortie + nom + ".png") == OK, "Échec de la capture " + nom)


func _touche(code: Key, pression := true) -> void:
	var touche := InputEventKey.new()
	touche.keycode = code
	touche.pressed = pression
	labo._input(touche)


func _clic(p: Vector2, bouton: MouseButton, pression: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.button_index = bouton
	e.pressed = pression
	labo._input(e)


func _controler(dossier: String, scene: PackedScene, nombre: int,
		socle: Texture2D = preload("res://assets/atlas/citadelle/socle.svg")) -> void:
	sortie = dossier
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sortie))
	if DisplayServer.get_name() == "headless":
		push_error("La vérification du rendu du labo nécessite un affichage.")
		quit(1)
		return
	labo = scene.instantiate()
	root.add_child(labo)
	await process_frame
	var plan: Node2D = labo.plan
	_verifier(not labo.masque.visible and plan.visible, "Vue initiale incorrecte")
	var total := 0
	for s in plan.couches.Socles.get_children():
		if s is BuildSlot:
			total += 1
			_verifier(s.texture == socle, "Texture de socle")
	_verifier(total == nombre, "Nombre de socles")
	_verifier(plan.couches.Terrasses.get_child_count() == 3, "Relief incomplet")
	_controler_plan(plan)
	await _photo("Labo",root)
	_touche(KEY_2)
	await _photo("Comparaison",root)
	_verifier(labo.masque.visible and plan.visible, "Comparaison absente")
	var p := Vector2(labo._coupe(), labo.cadre.size.y * .5)
	_clic(p,MOUSE_BUTTON_LEFT,true)
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = p * Vector2(1.38,1.)
	labo._input(mouvement)
	_clic(mouvement.position,MOUSE_BUTTON_LEFT,false)
	_verifier(labo.partage > .6, "Séparateur immobile")
	for i in 6:
		_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
	_verifier(labo.echelle > 2. and plan.position == labo.cible.position and plan.scale == labo.cible.scale, "Zoom désynchronisé")
	await _photo("Zoom",root)
	_touche(KEY_SPACE)
	_verifier(not plan.visible and labo.masque.size.x == labo.cadre.size.x, "Référence incomplète")
	_touche(KEY_SPACE, false)
	_verifier(plan.visible and labo.separateur.visible, "Retour de la référence")
	_touche(KEY_R)
	_touche(KEY_T)
	_verifier(plan.couches.Terrasses.visible and not plan.couches.Socles.visible and not plan.couches.Piste.visible, "Isolation du relief")
	_touche(KEY_T)
	for nom in labo.interrupteurs:
		_verifier(plan.couches[nom].visible, "Calque resté caché")
		labo.interrupteurs[nom].pressed.emit()
		_verifier(not plan.couches[nom].visible, "Interrupteur inactif")
	_touche(KEY_R)
	_touche(KEY_TAB)
	_verifier(not labo.outils.visible, "Masquage de l’interface")
	_touche(KEY_TAB)
	# La visionneuse a quitté l'arbre. La scène de travail est autonome.
	var format_capture := Vector2i(labo.cible.texture.get_size())
	root.remove_child(labo)
	labo.free()
	var vue := SubViewport.new()
	vue.size = format_capture
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	await _captures(vue)
	print("%s • %d socles • %d erreur(s)" % [sortie,total,erreurs])
	quit(1 if erreurs else 0)


func _controler_plan(_plan: Node2D) -> void:
	pass


func _captures(_vue: SubViewport) -> void:
	pass
