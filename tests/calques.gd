extends SceneTree
## Cohérence du pack, des pivots et des deux terrains superposés de chaque île.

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
	root.add_child(carte)
	var ville := CityState.new(Luma.campaign())
	var collection := SkinCollection.new()
	var or_dispo := GoldWallet.new(23085)
	var pack := CARTE.DONNEES
	_exiger(pack.svg.size() == 216 and pack.plan.assets.size() == 216, "216 dessins")
	for cle in pack.plan.assets:
		var img := carte.pinceau.rasteriseur(cle, 128)
		_exiger(absi(img.get_width() - 128) < 2 and img.get_used_rect().has_area(), "SVG lisible • " + cle)
	var accessoires := 0
	for ile in pack.plan.iles:
		carte.configurer(ville, collection)
		var commandes := carte._commandes
		_exiger(commandes.any(func(d): return d.cle == ile.abandon) and not commandes.any(func(d): return d.cle == ile.sol), "Terrain initial • " + ile.name)
		for objet in ile.accessoires:
			accessoires += 1
			_exiger(commandes.any(func(d): return d.cle == objet.ruine and d.id == objet.id), "Accessoire en ruine • " + objet.id)
		var sites: Array = ile.sites.duplicate()
		if ile.id == "port":
			var centre := sites.find_custom(func(site): return site.id == CityState.STRATEGIC.technologie)
			sites.push_front(sites.pop_at(centre))
		for site in sites:
			var id: String = site.id
			var avant: Dictionary = commandes.filter(func(d): return d.cle == site.ruine)[0]
			_exiger(not commandes.any(func(d): return d.id == id and d.cle.begins_with("decor/pilote-")), "Lieu désert • " + id)
			_exiger(ville.build(id, or_dispo), "Réparation • " + id)
			if id == CityState.STRATEGIC.technologie:
				for tech in ["ARM_01", "ARM_07"]:
					_exiger(ville.research.learn(tech, GoldWallet.new(Research.TECH[tech].gold)), tech)
			carte.configurer(ville, collection)
			var apres: Dictionary = commandes.filter(func(d): return d.cle == site.construit)[0]
			_exiger(avant.cadre == apres.cadre and avant.z == apres.z, "Pivot inchangé • " + id)
			var proportion: float = float(ville.happiness.islands[ile.id].count) / ile.sites.size()
			var terrain: Dictionary = commandes.filter(func(d): return d.cle == ile.sol)[0]
			_exiger(is_equal_approx(terrain.opacity, proportion), "Retour des couleurs • " + id)
			_exiger(commandes.any(func(d): return d.cle == ile.abandon) == (proportion < 1), "Fin de restauration • " + id)
		for objet in ile.accessoires:
			_exiger(commandes.any(func(d): return d.cle == objet.construit and d.id == objet.id), "Accessoire restauré • " + objet.id)
	_exiger(accessoires == 44 and or_dispo.balance == 0, "44 accessoires")
	for id in ["port-1", "port-13", "ecume-6", "petales-6", "veille-5"]:
		carte.cadrer_lieu(id)
		_exiger(carte.zoom > 1 and carte.zoom <= 5, "Zoom borné • " + id)
		var point := carte.foyer(id)
		_exiger(carte.monde(carte.ecran(point)).distance_to(point) < 0.1, "Conversion des coordonnées • " + id)
		_exiger(carte.ZONE.has_point(carte.ecran(point)), "Lieu dans le cadre • " + id)
	carte.free()
	print("Archipel • 216 dessins • deux terrains par île • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
