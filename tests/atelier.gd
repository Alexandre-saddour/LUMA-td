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
	var plafond := Engine.max_fps
	var economie := OS.low_processor_usage_mode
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
	_touche(KEY_SPACE)
	root.focus_exited.emit()
	_verifier(not atelier.comparaison and atelier.info.text == essai, "La perte de focus termine la comparaison.")
	for bouton in atelier.outils.get_children():
		if bouton is Button and bouton.text == "Niveaux de gris":
			bouton.pressed.emit()
	_verifier(atelier.valeurs.visible, "Filtre de niveaux de gris.")
	var avant: Texture2D = atelier.source
	_verifier(not atelier.charger("invalide.txt") and atelier.source == avant, "Conservation en cas d’erreur.")
	atelier._modification = 0
	atelier._prochain_controle = 0
	atelier._process(0.0)
	_verifier(atelier.source != avant and atelier.info.text == essai, "Relire une image modifiée sans changer son cadrage.")
	atelier._retirer()
	_verifier(atelier.source == null and atelier.decalage.value == 0 and not atelier._fichier, "Retrait de l’image.")
	atelier.queue_free()
	await process_frame
	_verifier(Engine.max_fps == plafond and OS.low_processor_usage_mode == economie, "Réglages du moteur restitués.")
	print("Atelier • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
