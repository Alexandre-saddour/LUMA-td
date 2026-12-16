extends SceneTree
## Contrôle les illustrations, les mouvements, les lanternes et le gel du décor en pause.
var erreurs := 0
var images := {}

func _initialize() -> void:
	_verifier_cartes.call_deferred()

func _verifier(condition: bool, texte: String) -> void:
	if not condition:
		erreurs += 1
		push_error(texte)

func _etat(acteurs: Array) -> Array:
	var resultat := []
	for objet in acteurs:
		objet._process(0.0)
		var feux := objet.get_node_or_null("Lumieres") as Node2D
		resultat.append([objet.transform, feux.modulate.a if feux else 0.0])
	return resultat

func _verifier_cartes() -> void:
	for numero in [5, 6, 8, 9]:
		var jeu = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
		jeu.preferences = false
		root.add_child(jeu)
		var animes := []
		var illustrations := {}
		for objet in jeu.carte.find_children("*", "Node2D", true, false):
			if objet.has_method("animer"):
				animes.append(objet)
				_verifier(objet.effets == jeu.carte.effets, "Horloge absente sur " + objet.name)
			if objet is Sprite2D and objet.texture and objet.texture.resource_path.begins_with("res://assets/escales/"):
				images[objet.texture.resource_path] = true
				illustrations[objet.texture.resource_path] = true
				_verifier(objet.get_parent().texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "Filtrage absent sur " + objet.texture.resource_path)
		_verifier(illustrations.size() == 22, "La carte %02d doit utiliser 22 illustrations d’escale." % numero)
		var debut := _etat(animes)
		jeu.session.advance(0.73)
		var suite := _etat(animes)
		var mobiles := 0
		var lumineux := 0
		for i in animes.size():
			if debut[i][0] != suite[i][0]:
				mobiles += 1
			if debut[i][1] != suite[i][1]:
				lumineux += 1
		_verifier(mobiles >= 3 and lumineux >= 4, "Décor inactif sur la carte %d" % numero)
		jeu.session.menu("pause")
		jeu.session.advance(0.80)
		_verifier(suite == _etat(animes), "Le décor bouge pendant la pause.")
		jeu.session.menu("")
		jeu.session.advance(0.37)
		_verifier(suite != _etat(animes), "Le décor reste en pause.")
		print("Carte %02d • %d décors mobiles • %d groupes de lumières" % [numero, mobiles, lumineux])
		jeu.free()
	_verifier(images.size() == 88, "Une illustration manque ou est partagée entre deux escales.")
	print("%d illustrations • %d erreur(s)" % [images.size(), erreurs])
	quit(0 if erreurs == 0 else 1)
