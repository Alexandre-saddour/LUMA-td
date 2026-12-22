extends SceneTree
## Identifie les références de chaque carte sans entrer dans l'arbre de jeu.


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Indiquer un ou plusieurs numéros de carte ou « tous » après --.")
		quit(1)
		return
	var campagne = load("res://scenes/campagne.tscn").instantiate()
	var destinations: Dictionary = campagne.destinations
	campagne.free()
	var selection := destinations.keys() if args == PackedStringArray(["tous"]) else Array(args)
	var erreur := false
	for valeur in selection:
		if not str(valeur).is_valid_int() or not destinations.has(int(valeur)):
			printerr("Carte inconnue dans la campagne • ", valeur)
			erreur = true
			continue
		var numero := int(valeur)
		var scene := load(destinations[numero]) as PackedScene
		if not scene:
			printerr("Niveau illisible • ", numero)
			erreur = true
			continue
		var jeu = scene.instantiate()
		if not _decrire(numero, jeu.level, jeu.carte):
			erreur = true
		jeu.free()
	quit(1 if erreur else 0)


func _decrire(numero: int, niveau: LevelDefinition, carte: Node) -> bool:
	var chemin := carte.get_node_or_null("Chemin") if carte else null
	var profil: Resource = chemin.get("profil") if chemin else null
	if not niveau or not profil or not profil.resource_path.ends_with(".tres") \
			or profil.resource_path.get_base_dir() != "res://content/terrains":
		printerr("Biome à vérifier dans la scène • ", numero)
		return false
	var cle := profil.resource_path.get_file().get_basename()
	var ile := carte.get_node_or_null("Decor/Ile") as Sprite2D
	var fond := ile.texture.resource_path if ile and ile.texture else ""
	var dossier: String = get_script().resource_path.get_base_dir().get_base_dir()
	var fiche := dossier.path_join("references/biome-%s.md" % cle)
	# Les noms des bestiaires diffèrent parfois des noms artistiques (banquise / glace).
	var concorde := not fond.begins_with("res://assets/atlas/") or fond.begins_with("res://assets/atlas/%s/" % cle)
	print(JSON.stringify({
		"numero": numero, "carte": carte.scene_file_path, "biome": niveau.biome,
		"cle": cle, "profil": profil.resource_path,
		"fond": fond,
		"fiche": fiche if concorde and FileAccess.file_exists(fiche) else null,
	}))
	if not concorde:
		printerr("Le fond de l’île et le profil du terrain diffèrent • ", numero)
	return concorde
