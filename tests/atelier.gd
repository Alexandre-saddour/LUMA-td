extends SceneTree
## Contrôle les fichiers bruts livrés avec l’atelier, sans passer par l’importeur Godot.

const SCENE := preload("res://atelier_luma/atelier.tscn")
var atelier
var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(valide: bool, message: String) -> void:
	if not valide:
		erreurs += 1
		push_error(message)

func _touche(code: int, presse := true) -> void:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	evenement.pressed = presse
	root.push_input(evenement, true)

func _tester() -> void:
	atelier = SCENE.instantiate()
	root.add_child(atelier)
	await process_frame
	_verifier(atelier.jardin.acteurs.get_child_count() == 0, "Aucune tour de départ dans le jardin.")
	var menu: PopupMenu = atelier.exemples.get_popup()
	var fichiers := DirAccess.get_files_at(atelier.DOSSIER)
	for i in atelier.EXEMPLES.size():
		var exemple: Dictionary = atelier.EXEMPLES[i]
		var index := menu.get_item_index(i)
		_verifier(index >= 0 and not menu.is_item_separator(index), "Entrée du menu %s." % exemple.nom)
		menu.id_pressed.emit(i)
		_verifier(atelier.source != null and atelier.nom.begins_with(exemple.fichier), exemple.fichier)
		_verifier(atelier.mode == exemple.mode, "Famille de %s." % exemple.nom)
		var fichier := fichiers.find(exemple.fichier)
		if fichier >= 0:
			fichiers.remove_at(fichier)
		await process_frame
	for fichier in fichiers:
		_verifier(fichier.get_extension() != "png", "Exemple absent du menu (%s)." % fichier)

	for i in 4:
		_touche(KEY_1 + i)
		_verifier(atelier.mode == i and atelier.taille.value == [108, 33, 68, 78][i], "Taille de la famille %d." % i)
	_verifier(atelier.charger(ProjectSettings.globalize_path("res://assets/comete_tete_so.webp")), "Lecture d’un WebP.")
	_touche(KEY_2)
	atelier.taille.value = 136
	atelier.decalage.value = 12
	var essai: String = atelier.info.text
	_touche(KEY_SPACE)
	_verifier(atelier.info.text.contains("Luciole") and atelier.mesure.text.contains("33 px"), "Pose de référence.")
	_touche(KEY_SPACE, false)
	_verifier(atelier.info.text == essai and atelier.hauteur.text.contains("+12 px"), "Rétablissement de l’essai.")
	var avant: Texture2D = atelier.source
	_verifier(not atelier.charger("invalide.txt") and atelier.source == avant, "Conservation en cas d’erreur.")
	atelier._retirer()
	_verifier(atelier.source == null and atelier.decalage.value == 0, "Retrait de l’image.")
	atelier.queue_free()
	await process_frame
	print("Atelier • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
