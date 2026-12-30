extends "res://tests/cartographie.gd"
## Vues comparables de la scène réelle. Tout se passe dans l'instance temporaire
## de Cartographie, sans chargement du profil ni écriture de scène ou de ressource.
const Emprise := preload("res://atelier_luma/commun/emprise.gd")
const Terrasse := preload("res://scripts/presentation/map/terrain/terrasse.gd")
const CADRAGES := {"ouest": 425.0, "centre": 960.0, "est": 1495.0}
var _format_natif := Vector2i.ZERO


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and args[0].begins_with("res://"):
		_niveau.call_deferred(args)
		return
	var selection := false
	for arg in args:
		if arg.is_valid_int():
			selection = true
		elif arg.begins_with("mode="):
			_erreur("L’étude produit déjà les vues de préparation et de combat.")
		elif arg.begins_with("rapport=") and FileAccess.file_exists(arg.trim_prefix("rapport=")):
			_erreur("Le rapport existe déjà. Choisir un autre nom pour préserver la mesure.")
	if not selection:
		_erreur("Indiquer un niveau et un dossier, ou un numéro de campagne, après --")
	if erreurs:
		quit(1)
		return
	options.captures = "res://build/luma-map-art/%s" % Time.get_datetime_string_from_system().replace(":", "-")
	super._initialize()


## Permet d'étudier une nouvelle scène avant son inscription dans l'atlas.
func _niveau(args: PackedStringArray) -> void:
	if args.size() not in [2, 4] or DisplayServer.get_name() == "headless":
		_erreur("Avec affichage, utiliser -- res://scenes/niveau.tscn dossier [largeur hauteur]")
	elif args.size() == 4:
		if not args[2].is_valid_int() or not args[3].is_valid_int() or mini(int(args[2]), int(args[3])) < 2:
			_erreur("Dimensions natives invalides")
		else:
			_format_natif = Vector2i(int(args[2]), int(args[3]))
	if erreurs:
		quit(1)
		return
	var dossier := ProjectSettings.globalize_path(args[1])
	if dossier.is_empty() or DirAccess.dir_exists_absolute(dossier) or DirAccess.make_dir_recursive_absolute(dossier) != OK:
		_erreur("Choisir un nouveau dossier pour les captures")
		quit(1)
		return
	var scene := load(args[0]) as PackedScene
	var jeu = scene.instantiate() if scene else null
	if not jeu or not jeu.get("carte") is MapView or not jeu.get("level") is LevelDefinition:
		if jeu:
			jeu.free()
		_erreur("Fournir la scène du niveau jouable avec sa carte")
		quit(1)
		return
	options.captures = dossier
	var vue := SubViewport.new()
	vue.size = Vector2i(TerrainCamera.ECRAN)
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	jeu.preferences = false
	jeu.session.skip_story = true
	jeu.session.sound = false
	jeu.session.run_in_background = true
	vue.add_child(jeu)
	if not jeu.session.game:
		_erreur("La partie ne démarre pas")
	else:
		var rapport := FileAccess.open(dossier.path_join("mesures.json"), FileAccess.WRITE)
		if rapport:
			rapport.store_string(JSON.stringify(_mesurer(jeu.carte, jeu.level), "\t", true, true))
			rapport.close()
		else:
			_erreur("Rapport de cartographie inaccessible")
		await _capturer(vue, jeu, jeu.level.number)
	vue.free()
	quit(int(erreurs > 0))


func _capturer(vue: SubViewport, jeu: Node, numero: int) -> void:
	var dossier: String = options.captures
	var camera: TerrainCamera = jeu.hud.camera
	var decor: Node2D = jeu.carte.get_node("Decor")
	print("Étude %02d • %s • %s" % [numero, jeu.carte.scene_file_path, dossier])
	var bilan := Emprise.mesurer(jeu.carte)
	if Emprise.enregistrer(dossier, numero, bilan) != OK:
		_erreur("Rapport d’emprise inaccessible")
	for mode in ["carte", "combat"]:
		options.mode = mode
		options.captures = dossier.path_join("preparation" if mode == "carte" else mode)
		if DirAccess.make_dir_recursive_absolute(options.captures) != OK:
			_erreur("Impossible de créer " + options.captures)
			options.captures = dossier
			return
		if mode == "combat":
			await _combat(vue, jeu, numero)
		else:
			await super._capturer(vue, jeu, numero)
			jeu.get_node("Interface").hide()
			await _photo(vue, dossier, numero, "plateau")
			if _format_natif != Vector2i.ZERO:
				# Même cadre logique, un échantillon par pixel de l'illustration.
				vue.size_2d_override = Vector2i(TerrainCamera.ECRAN)
				vue.size_2d_override_stretch = true
				vue.size = _format_natif
				await _photo(vue, dossier, numero, "natif")
				vue.size = Vector2i(TerrainCamera.ECRAN)
				vue.size_2d_override = Vector2i.ZERO
				vue.size_2d_override_stretch = false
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


func _combat(vue: SubViewport, jeu: Node, numero: int) -> void:
	var partie: Simulation = jeu.session.game
	if not partie.build(0, "luciole"):
		_erreur("Pose de Luciole impossible • %d" % numero)
		return
	jeu.session.launch()
	# Faire avancer aussi la construction, les effets et l'eau pendant la vague.
	# Une tour près du portail peut avoir éliminé tout le premier groupe à 9 s.
	# Dans ce cas, attendre la prochaine créature, au plus trois secondes.
	for i in 720:
		jeu.session.advance(1.0 / 60.0)
		jeu.actualiser(1.0 / 60.0)
		if i >= 539 and (partie.state != "wave" or not partie.mobs.is_empty()):
			break
	if partie.state != "wave" or partie.mobs.is_empty():
		_erreur("Vague sans créatures • %d" % numero)
	await _photo(vue, options.captures, numero, "")


func _isoler(carte: MapView) -> void:
	for nom in ["Socles", "Portee", "Acces", "Acteurs", "Effets"]:
		carte.get_node(nom).hide()
	for piece in carte.get_node("Decor").get_children():
		if piece is CanvasItem and piece.name != &"Ile" and not piece is Terrasse:
			piece.hide()
	var chemin := carte.get_node("Chemin")
	if chemin.has_node("Ponts"):
		chemin.get_node("Ponts").hide()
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
	var suffixe := "-" + nom if not nom.is_empty() else ""
	var fichier := dossier.path_join("%02d%s.png" % [numero, suffixe])
	var image := vue.get_texture().get_image()
	if not image or image.save_png(fichier) != OK:
		_erreur("Impossible d’enregistrer " + fichier)
