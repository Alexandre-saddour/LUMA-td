extends SceneTree
## Reconstruit une ressource éditable à côté de la ressource livrée.
## Le dossier source contient archipel.json et svg/.

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Indique le chemin absolu du pack décompressé après --.")
		quit(1)
		return
	var racine := args[0].replace("\\", "/")
	var plan = JSON.parse_string(FileAccess.get_file_as_string(racine.path_join("archipel.json")))
	if not (plan is Dictionary) or not plan.has("assets"):
		push_error("Le fichier archipel.json est illisible.")
		quit(1)
		return
	var resultat = preload("res://ville/archipel/donnees.gd").new()
	resultat.plan = plan
	resultat.svg = {}
	for cle in plan.assets:
		var fichier := racine.path_join("svg").path_join(str(cle) + ".svg")
		var forme := FileAccess.get_file_as_string(fichier).strip_edges()
		var img := Image.new()
		var w := float(plan.assets[cle].width)
		if w <= 0 or not forme.begins_with("<svg") or img.load_svg_from_string(forme, 96.0 / w) != OK or absi(img.get_width() - 96) > 1:
			push_error("Vérifie le dessin et la taille de " + fichier)
			quit(2)
			return
		resultat.svg[cle] = forme
	var cible := "res://ville/archipel/archipel-nouveau.tres"
	if FileAccess.file_exists(cible):
		push_error("Réserve un autre nom pour la version précédente de " + cible)
		quit(3)
		return
	var code := ResourceSaver.save(resultat, cible)
	if code == OK:
		print(resultat.svg.size(), " dessins dans ", cible)
	else:
		push_error(error_string(code))
	quit(code)
