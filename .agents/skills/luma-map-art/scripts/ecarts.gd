extends SceneTree
## Compare deux vues opaques déjà alignées, sans les redimensionner.
## Le PNG amplifie les écarts pour les repérer. La moyenne utilise les valeurs brutes.


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3 or args[2].get_extension().to_lower() != "png":
		_erreur("Utiliser -- original.png rendu.png ecarts.png")
		return
	if FileAccess.file_exists(args[2]):
		_erreur("Le fichier de sortie existe déjà. Choisir un autre nom.")
		return
	var source := Image.load_from_file(args[0])
	var rendu := Image.load_from_file(args[1])
	if source == null or rendu == null or source.is_empty() or rendu.is_empty():
		_erreur("Une des deux images est illisible.")
		return
	if source.get_size() != rendu.get_size():
		_erreur("Dimensions différentes. Refaire la capture au format du modèle.")
		return
	for vue: Image in [source, rendu]:
		if vue.detect_alpha() != Image.ALPHA_NONE:
			_erreur("Comparer des vues composées sur un fond opaque commun.")
			return
		vue.convert(Image.FORMAT_RGB8)
	var a := source.get_data()
	var b := rendu.get_data()
	var somme := 0
	var differents := 0
	var maximum := 0
	for p in range(0, a.size(), 3):
		var pic := 0
		for i in range(p, p + 3):
			var delta := absi(int(a[i]) - int(b[i]))
			somme += delta
			pic = maxi(pic, delta)
			a[i] = mini(255, roundi(delta * 2.7))
		if pic > 0:
			differents += 1
			maximum = maxi(maximum, pic)
	var ecarts := Image.create_from_data(source.get_width(), source.get_height(), false, Image.FORMAT_RGB8, a)
	if ecarts.save_png(args[2]) != OK:
		_erreur("Impossible d’enregistrer " + args[2])
		return
	print("%d pixels différents sur %d • maximum %d / 255 • moyenne %.6f par canal RVB • %s" % [
		differents, source.get_width() * source.get_height(), maximum, float(somme) / a.size(), args[2]])
	quit()


func _erreur(message: String) -> void:
	printerr(message)
	quit(1)
