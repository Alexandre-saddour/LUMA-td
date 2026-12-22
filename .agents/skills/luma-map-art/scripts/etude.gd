extends "res://tests/cartographie.gd"
## Vues comparables de la scène réelle. Tout se passe dans l'instance temporaire
## de Cartographie, sans chargement du profil ni écriture de scène ou de ressource.
const Emprise := preload("res://atelier_luma/commun/emprise.gd")
const Terrasse := preload("res://scripts/presentation/map/terrain/terrasse.gd")
const CADRAGES := {"ouest": 425.0, "centre": 960.0, "est": 1495.0}


func _initialize() -> void:
	var selection := false
	for arg in OS.get_cmdline_user_args():
		if arg.is_valid_int():
			selection = true
		elif arg.begins_with("mode="):
			_erreur("L’étude produit déjà les vues de préparation et de combat.")
		elif arg.begins_with("rapport=") and FileAccess.file_exists(arg.trim_prefix("rapport=")):
			_erreur("Le rapport existe déjà. Choisir un autre nom pour préserver la mesure.")
	if not selection:
		_erreur("Indiquer au moins un numéro de carte après --")
	if erreurs:
		quit(1)
		return
	options.captures = "res://build/luma-map-art/%s" % Time.get_datetime_string_from_system().replace(":", "-")
	super._initialize()


func _capturer(vue: SubViewport, jeu: Node, numero: int) -> void:
	var dossier: String = options.captures
	var camera: TerrainCamera = jeu.hud.camera
	var decor: Node2D = jeu.carte.get_node("Decor")
	print("Étude %02d • %s • %s" % [numero, jeu.carte.scene_file_path, dossier])
	var bilan := Emprise.mesurer(jeu.carte)
	if Emprise.enregistrer(dossier, numero, bilan) != OK:
		_erreur("Rapport d’emprise inaccessible")
	# La préparation et le combat suivent le protocole de tests/cartographie.gd.
	for mode in ["carte", "combat"]:
		options.mode = mode
		options.captures = dossier.path_join("preparation" if mode == "carte" else mode)
		if DirAccess.make_dir_recursive_absolute(options.captures) != OK:
			_erreur("Impossible de créer " + options.captures)
			options.captures = dossier
			return
		await super._capturer(vue, jeu, numero)
		if mode == "carte":
			jeu.get_node("Interface").hide()
			await _photo(vue, dossier, numero, "plateau")
			for cle in CADRAGES:
				var pivot := decor.transform * Vector2(CADRAGES[cle], 510)
				camera.agrandir(TerrainCamera.MAXIMUM, TerrainCamera.ECRAN * .5, pivot)
				await _photo(vue, dossier, numero, cle)
			camera.ensemble()
			jeu.get_node("Interface").show()
	options.captures = dossier
	options.erase("mode")
	# Dernière vue avant destruction de cette instance. Une rivière dynamique
	# reste présente, même quand les marquages et le tablier sont masqués.
	jeu.get_node("Interface").hide()
	_isoler(jeu.carte)
	await _photo(vue, dossier, numero, "relief")


func _isoler(carte: MapView) -> void:
	for nom in ["Socles", "Portee", "Acces", "Acteurs", "Effets"]:
		carte.get_node(nom).hide()
	for piece in carte.get_node("Decor").get_children():
		if piece is CanvasItem and piece.name != &"Ile" and not piece is Terrasse:
			piece.hide()
	var chemin := carte.get_node("Chemin")
	if chemin.piste_encaissee:
		# La texture de piste est dessinée par Collines sous le sol ajouré.
		var collines := carte.get_node("Decor/Ile/Collines")
		collines.configurer(chemin.profil, chemin.graine, chemin.relief_precalcule)
	if chemin.piste:
		chemin.piste.hide()
	chemin.skin = null
	chemin.queue_redraw()


func _photo(vue: SubViewport, dossier: String, numero: int, nom: String) -> void:
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var fichier := dossier.path_join("%02d-%s.png" % [numero, nom])
	var image := vue.get_texture().get_image()
	if not image or image.save_png(fichier) != OK:
		_erreur("Impossible d’enregistrer " + fichier)
