extends SceneTree
## Prépare hors ligne un unique calque transparent. Une recette par carte,
## avec possibilité de tester le sol du biome seul sans toucher aux scènes.
const Reliefs := preload("reliefs.gd")
const Precalcul := preload("res://scripts/presentation/map/terrain/relief_precalcule.gd")
const ATELIER := "res://atelier_luma/terrains/"


func _initialize() -> void:
	_preparer.call_deferred()


func _preparer() -> void:
	var args := OS.get_cmdline_user_args()
	var essai := "essai" in args
	args.erase("essai")
	var nom := args[0] if not args.is_empty() else "remparts"
	var scene := "res://scenes/%s.tscn" % nom
	if args.size() > 1 or not nom.is_valid_identifier() or not ResourceLoader.exists(scene):
		push_error("Carte inconnue • " + nom)
		quit(1)
		return
	if DisplayServer.get_name() == "headless":
		push_error("Le précalcul du terrain utilise un affichage Godot.")
		quit(1)
		return
	root.mode = Window.MODE_MINIMIZED
	var carte := load(scene).instantiate() as Node2D
	var ile := carte.get_node_or_null("Decor/Ile") as Sprite2D
	if not ile or not ile.texture:
		push_error("Aucune île illustrée dans " + scene)
		carte.free()
		quit(1)
		return
	var dossier := ile.texture.resource_path.get_base_dir()
	var recette := ATELIER + nom + ".gd"
	if not ResourceLoader.exists(recette) and essai:
		recette = ATELIER + "biomes/" + dossier.get_file() + ".gd"
	var modele := load(recette) as GDScript if ResourceLoader.exists(recette) else null
	if not modele or not modele.can_instantiate():
		push_error("Recette manquante ou invalide • " + recette)
		carte.free()
		quit(1)
		return
	var relief: Reliefs = modele.new()
	relief.installer(carte)
	relief.composer()
	print("%s • %d crêtes, %d conflits." % [nom, relief.nombre_cretes(), relief.erreurs.size()])
	for souci in relief.erreurs:
		print(souci)
	if not essai and not relief.erreurs.is_empty():
		push_error("Composition à corriger. Le précalcul précédent est préservé.")
		carte.free()
		relief.free()
		quit(1)
		return

	var cadre := relief.cadre
	var im := await _rendre(relief)
	if not im:
		push_error("Échec du rendu du décor. Vérifier le shader et le cadre de l’île.")
		carte.free()
		relief.free()
		quit(1)
		return
	var avant := relief.erreurs.size()
	relief.verifier_ouvertures(im)
	if relief.erreurs.size() > avant:
		print(relief.erreurs[-1])
		if not essai:
			carte.free()
			relief.free()
			quit(1)
			return
	relief.free()
	var cible := "res://build/%s-essai.png" % nom if essai else dossier.path_join(nom + ".png")
	var resultat := im.save_png(cible)
	print("Calque ", cible, " • ", im.get_size(), " • ", error_string(resultat))
	if resultat == OK and not essai:
		var ressource := Precalcul.new()
		ressource.cadre = cadre
		ressource.remplace_details = true
		ressource.piste_encaissee = true
		ressource.signature = Precalcul.mesurer(carte.get_node("Chemin"))
		# La ressource pointe vers le PNG, y compris au premier calcul avant son import.
		ressource.image = CompressedTexture2D.new()
		ressource.image.take_over_path(cible)
		resultat = ResourceSaver.save(ressource, "res://content/terrains/%s.tres" % nom)
	if resultat != OK:
		push_error("Échec de l’enregistrement du relief • " + error_string(resultat))
	carte.free()
	quit(0 if resultat == OK else 1)


func _rendre(relief: Reliefs) -> Image:
	var vue := SubViewport.new()
	vue.size = Vector2i(relief.cadre.size * Reliefs.DEFINITION)
	vue.disable_3d = true
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	relief.position = -relief.cadre.position * Reliefs.DEFINITION
	relief.scale = Vector2.ONE * Reliefs.DEFINITION
	vue.add_child(relief)
	root.add_child(vue)
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var im := vue.get_texture().get_image()
	vue.remove_child(relief)
	vue.free()
	if Reliefs.Sol.get_shader_uniform_list().is_empty() or not im or not im.get_used_rect().has_area():
		return null
	if im.get_format() != Image.FORMAT_RGBA8:
		im.convert(Image.FORMAT_RGBA8)
	# Le viewport prémultiplie les couleurs. L'alpha du PNG doit rester droit.
	var octets := im.get_data()
	for i in range(3, octets.size(), 4):
		var alpha := octets[i]
		if alpha > 0 and alpha < 255:
			for j in range(i - 3, i):
				octets[j] = mini(255, roundi(octets[j] * 255.0 / alpha))
	im.set_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8, octets)
	return im
