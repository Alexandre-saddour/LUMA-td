extends SceneTree
## Les six pièces des promeneurs et la visibilité des points de route après recadrage.
const CARTE := preload("res://ville/archipel/carte.gd")
var erreurs := 0

func _initialize() -> void:
	_verifier.call_deferred()

func _exiger(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _verifier() -> void:
	var carte := CARTE.new()
	carte.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(carte)
	var ville := CityState.new(Luma.campaign())
	var collection := SkinCollection.new()
	carte.configurer(ville, collection)
	_exiger(carte._pointilles.is_empty() and carte._port_vide, "Port désert sans liaison")
	if DisplayServer.get_name() != "headless":
		for i in 180:
			carte._process(1.0 / 60)
			await RenderingServer.frame_post_draw
			if carte._ruines.visible:
				break
		_exiger(carte._ruines.visible and not carte.pinceau.en_cours(), "Calque des ruines après les fondus")
	ville.unlock_all()
	carte.configurer(ville, collection)
	_exiger(carte._pointilles.size() == 159 and not carte._ruines.visible, "Cinq îles reliées")
	if DisplayServer.get_name() != "headless":
		for ile in carte.iles:
			carte.cadrer_ile(ile.id)
			carte.queue_redraw()
			await RenderingServer.frame_post_draw
			var taille := carte.get_viewport_rect().size
			var vue := Rect2(carte.monde(-HudLayout.margins(taille)), taille / carte.scale)
			var n := 0
			for point in carte._pointilles:
				if vue.has_point(point):
					var pose := carte._routes._points.get_instance_transform_2d(n)
					_exiger(pose.origin == point, "Centre du point visible • " + ile.id)
					n += 1
			_exiger(n == carte._routes._points.visible_instance_count, "Points visibles • " + ile.id)
		var atlas: Texture2DArray = carte.material.get_shader_parameter("habitants")
		_exiger(atlas != null and atlas.get_layers() == 6 and atlas.has_mipmaps(), "Six calques indépendants")
		if atlas:
			for i in atlas.get_layers():
				var image := atlas.get_layer_data(i)
				_exiger(image.get_size() == Vector2i(150, 180) and image.get_used_rect().has_area(), "Pièce • " + str(i))
	ville.restore(PackedStringArray())
	carte.configurer(ville, collection)
	_exiger(carte._pointilles.is_empty() and carte._port_vide, "Retour au port sans liaison résiduelle")
	carte.free()
	print("Dessins de la ville • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
