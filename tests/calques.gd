extends SceneTree
## Contrôle les douze scènes statiques et leurs points d’animation.
const THEMES := ["lagon", "canopee", "eclipse"]
const TYPES := ["banque", "technologie", "usine", "genetique"]
var erreurs := 0
var pieces := 0

func _initialize() -> void:
	_verifier.call_deferred()

func _exiger(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _verifier() -> void:
	for theme in THEMES:
		var chemin_socle: String = "res://ville/skins/socles/" + theme
		var socle := (load(chemin_socle + ".tscn") as PackedScene).instantiate()
		_exiger(socle.get_node("Decor").texture.get_size() == CityView.FORMAT, "Socle • " + theme)
		_exiger(socle.get_node("Reflets").get_child_count() == 5 and not socle.get_node("AnimationPlayer").is_playing(), "Reflets au repos")
		for type in TYPES:
			_exiger(socle.has_node("Terrains/" + type), "Point d’appui • " + type)
		socle.free()
		for type in TYPES:
			var chemin := "res://ville/skins/%s/%s" % [theme,type]
			var scene := load(chemin + ".tscn") as PackedScene
			var skin := scene.instantiate()
			root.add_child(skin)
			await process_frame
			var original: Texture2D = load(chemin + ".png")
			_exiger(skin.get_node("Structure").texture.get_size() == original.get_size(), chemin)
			_exiger(skin.get_node("Reperes").get_child_count() == 4, chemin + " marqueurs")
			_exiger(not skin.get_node("AnimationPlayer").is_playing(), chemin + " état statique")
			var elements: Array
			match type:
				"banque": elements = ["Volant"]
				"usine": elements = {
					"lagon": ["Roue", "Palan"],
					"canopee": ["Pales", "Vapeur"],
					"eclipse": ["Engrenage", "VapeurGauche", "VapeurDroite", "ColisGauche", "ColisDroit"]
				}[theme]
				"technologie": elements = ["Puce", "Lentille" if theme == "eclipse" else "Parabole"]
				"genetique": elements = ["GoutteADN", "Fioles"] if theme == "canopee" else ["CuveADN"]
			if type == "usine" and theme == "canopee":
				var fond: Sprite2D = skin.get_node("FondPales")
				var pales: Sprite2D = skin.get_node("Pales")
				_exiger(fond.position == pales.position + pales.offset, chemin + " fond du moulin")
				_exiger(fond.texture.get_size() == pales.texture.get_size(), chemin + " taille du fond")
			if type == "usine" and theme == "eclipse":
				_exiger(skin.get_node("FondEngrenage").position == skin.get_node("Engrenage").position, chemin + " centre du pignon")
				for id in ["FondColisGauche", "FondColisDroit", "FondMontant", "FondTapis"]:
					var support: Sprite2D = skin.get_node(id)
					_exiger(support.region_enabled and support.texture == skin.get_node("Structure").texture, chemin + " " + id)
					_exiger(Rect2(Vector2.ZERO, original.get_size()).encloses(support.region_rect), chemin + " fond du convoyeur")
				for cote in ["Gauche", "Droite"]:
					_exiger(skin.get_node("Reperes/Cheminee" + cote).position == skin.get_node("Vapeur" + cote).position, chemin + " cheminée " + cote)
			for nom in elements:
				var mobile: Sprite2D = skin.get_node(nom)
				pieces += 1
				_exiger(mobile.texture != null and not mobile.centered, chemin + " " + nom)
				_exiger(mobile.get_rect().has_point(Vector2.ZERO), chemin + " pivot " + nom)
				_exiger((mobile.position + mobile.offset).is_equal_approx((mobile.position + mobile.offset).round()), chemin + " pixels")
				if nom in ["Lentille", "Puce", "CuveADN", "GoutteADN", "Fioles"]:
					var effet: ShaderMaterial = mobile.material
					_exiger(effet.resource_local_to_scene and effet.get_shader_parameter("intensite") == 0.0, chemin + " effet inactif")
				elif nom in ["ColisGauche", "ColisDroit"]:
					var depart := mobile.position
					mobile.position.x += 40
					_exiger(mobile.position.y == depart.y and mobile.position.x < skin.get_node("Reperes/SortieConvoyeur").position.x, chemin + " trajet " + nom)
					mobile.position = depart
				else:
					var centre := mobile.global_position
					mobile.rotation = 0.04
					_exiger(mobile.global_position.is_equal_approx(centre), chemin + " axe fixe")
					mobile.rotation = 0.0
			skin.free()
	_exiger(pieces == 22, "Nombre de pièces")
	print("12 bâtiments et 3 socles • %d calques mobiles ou lumineux • %d erreur(s)" % [pieces,erreurs])
	quit(0 if erreurs == 0 else 1)
