extends SceneTree
## Contrôle hors jeu du pack facultatif contre le rendu original de chaque SVG.
const CARTE := preload("res://ville/archipel/carte.gd")
const P := preload("res://ville/archipel/preparations.gd")
const D := preload("res://ville/archipel/pieces_reconstruction.gd")
const M := preload("res://ville/archipel/vie/mecanismes.gd")
const H := preload("res://ville/archipel/vie/habitants.gd")
const T := preload("res://ville/archipel/textures.gd")
var erreurs := 0
var entrees := 0
var pieces := 0

func _initialize() -> void:
	_verifier.call_deferred()

func _exiger(condition: bool, texte: String) -> void:
	if not condition:
		erreurs += 1
		if erreurs <= 10:
			push_error(texte)

func _identique(a: Image, b: Image) -> bool:
	return a != null and a.get_size() == b.get_size() and a.get_format() == b.get_format() \
			and a.has_mipmaps() == b.has_mipmaps() and a.get_data() == b.get_data()

func _masques(carte: CARTE) -> void:
	for cle: String in carte.plan.assets:
		var options := P.clic(cle)
		var attendu := BitMap.new()
		attendu.create_from_image_alpha(carte.pinceau.rasteriseur(cle, options[1]), 0.14)
		var donnees := P.lire(cle, options)
		_exiger(donnees.size() == 1 and donnees[0] == attendu.get("data"), "Bits préparés • " + cle)
		carte._opaque(cle, Vector2(.5, .5))
		var lu: BitMap = carte._masques[cle]
		_exiger(lu.get_size() == attendu.get_size() and lu.get("data") == attendu.get("data"), "Masque de clic • " + cle)
		if cle.begins_with("decor/navette-"):
			_exiger(carte._opaque(cle, Vector2(.5, .30)), "Verrière de navette • " + cle)
		entrees += 1

func _decoupe(id: String, cle: String, fins: Array, cote: int) -> void:
	var source := D.rasteriser(id, cle, fins, cote)
	var options := D.options(id, cle, fins, cote)
	var donnees := P.lire(cle, options)
	var charge := D.preparer(id, cle, fins, cote)
	_exiger(source.size() == donnees.size() and source.size() == charge.size(), "Découpe disponible • " + cle)
	for i in mini(source.size(), charge.size()):
		var p := charge[i]
		var attendu := source[i]
		_exiger(p.indice == attendu.indice and p.cadre == attendu.cadre and p.debut == attendu.debut
				and p.mouvement == attendu.mouvement and _identique(p.image, attendu.image), "Pièce • %s / %d" % [cle, i])
		if not fins.is_empty():
			var masque := BitMap.new()
			masque.create_from_image_alpha(attendu.image, .14)
			_exiger(p.masque != null and p.masque.get("data") == masque.get("data"), "Masque animé • %s / %d" % [cle, i])
		pieces += 1
	entrees += 1

func _details() -> void:
	var base := T.new()
	var fichier := FileAccess.open(P.FICHIER, FileAccess.READ)
	var tuiles := 0
	var demi := 0
	for origine: String in base.index:
		var reduit := origine.ends_with("#hd")
		var id := origine.trim_suffix("#hd") + "#mi" if reduit else origine
		var entree: PackedInt32Array = base.index[origine]
		if not T.precalculer(id, entree):
			continue
		var attendu := T.lire(base._fichier, entree, reduit)
		_exiger(_identique(T.detail(fichier, id, entree), attendu), "Mêmes couleurs et mipmaps • " + id)
		if reduit:
			demi += 1
		else:
			tuiles += 1
		entrees += 1
	_exiger(tuiles > 0 and demi > 0, "Les deux familles de détails sont présentes")
	print("Détails • %d tuiles • %d niveaux intermédiaires" % [tuiles, demi])

func _repli() -> void:
	_exiger(P.indexer(null).is_empty(), "Pack absent")
	var site: Dictionary = P.PACK.plan.iles[0].sites[1]
	var cle: String = site.construit
	var options := D.options(site.id, cle, [], D.COTE)
	_exiger(P.lire(cle, D.options(site.id, cle, [], D.COTE + 1)).is_empty(), "Taille périmée")
	# Simuler une ancienne signature dans l'index privé de ce processus de test.
	var id := "chantier/" + cle
	var index: Dictionary = P._index
	var original: Array = index[id]
	index[id] = ["périmé", original[1]]
	_exiger(P.lire(cle, options).is_empty(), "Dessin périmé")
	var genere := D.preparer(site.id, cle)
	index[id] = original
	var reference := D.preparer(site.id, cle)
	_exiger(not genere.is_empty() and genere.size() == reference.size(), "Repli SVG sur changement de source")
	for i in mini(genere.size(), reference.size()):
		_exiger(_identique(genere[i].image, reference[i].image), "Couleurs du repli • " + str(i))

func _verifier() -> void:
	var index := P.indexer(FileAccess.open(P.FICHIER, FileAccess.READ))
	if index.is_empty():
		push_error("Régénérer le pack avec ville/archipel/preparer_pieces.gd")
		quit(1)
		return
	var carte := CARTE.new()
	carte.hide()
	root.add_child(carte)
	_masques(carte)
	for ile in carte.plan.iles:
		for site in ile.sites:
			for cle in site.get("skins", {"classique": site.construit}).values():
				_decoupe(site.id, cle, [], D.COTE)
				if M.anime(site.id, cle):
					var moteur := M.Mecanisme.new({"id": site.id, "cle": cle})
					_decoupe(site.id, cle, moteur.groupes(), M.COTE)
	var source := H.rasteriser()
	var atlas := P.lire(H.PILOTE, H.COUCHES)
	_exiger(source.size() == 6 and atlas.size() == 6, "Six pièces des promeneurs")
	for i in mini(source.size(), atlas.size()):
		_exiger(_identique(P.image(atlas[i]), source[i]), "Pièce du promeneur • " + str(i))
	entrees += 1
	_details()
	_repli()
	_exiger(entrees == index.size(), "Toutes les entrées vérifiées")
	carte.free()
	print("Ressources de la ville • %d entrées • %d pièces • %d erreur(s)" % [entrees, pieces, erreurs])
	quit(1 if erreurs else 0)
