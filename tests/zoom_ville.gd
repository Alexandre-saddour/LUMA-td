extends SceneTree
## Le déplacement reste indépendant des tâches de lecture, même sans GPU.
const CARTE := preload("res://ville/archipel/carte.gd")
const TEXTURES := preload("res://ville/archipel/textures.gd")
var erreurs := 0

func _initialize() -> void:
	_parcourir.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _parcourir() -> void:
	root.size = Vector2i(1920, 1080)
	var carte := CARTE.new()
	root.add_child(carte)
	var ville := CityState.new(Luma.campaign())
	ville.restore(PackedStringArray(["port-3", "port-9"]))
	carte.configurer(ville, SkinCollection.new())
	var pinceau := carte.pinceau
	var index := pinceau._pack.index
	for cle: String in carte.plan.assets:
		_verifier(index.has(cle), "Vue d’ensemble • " + cle)
		if cle != "decor/ciel" and not cle.contains("/sol"):
			_verifier(index.has(cle + "#hd"), "Gros plan • " + cle)
	for ile in carte.plan.iles:
		for cle in [ile.sol, ile.abandon]:
			for k: int in TEXTURES.NIVEAUX:
				var prefixe := "%s@%d:" % [cle, k]
				_verifier(index.keys().any(func(id): return id.begins_with(prefixe)), "Tuiles • " + prefixe)
	var point := Vector2(843, 520)
	var ancre := carte.monde(point)
	var depart := carte.scale.x
	carte.molette(1.2, point)
	carte._process(0.04)
	_verifier(carte.scale.x > depart and carte.scale.x < depart * 1.2, "Zoom progressif")
	var etape := carte.transform
	carte.molette(1.44, point)
	_verifier(carte.transform.is_equal_approx(etape), "Aucun saut entre deux crans")
	for i in 12:
		carte._process(1.0 / 60)
		_verifier(carte.monde(point).distance_to(ancre) < 0.01, "Ancre sous le pointeur")
	_verifier(is_equal_approx(carte.scale.x, depart * 1.44), "Cadrage final exact")
	carte.molette(1.1, point)
	carte._process(0.03)
	etape = carte.transform
	carte.interrompre_roue()
	carte._process(1.0)
	_verifier(carte.transform.is_equal_approx(etape), "Glissement sans saut")
	var vue := Rect2(590, 370, 460, 315)
	pinceau.prevoir(carte._commandes, vue, 5.0)
	_verifier(pinceau.en_cours() and pinceau._cache.is_empty(), "Aucune lecture HD bloquante")
	pinceau.prevoir(carte._commandes, vue, 3.0)
	var cibles := pinceau._demandes.keys()
	_verifier(cibles.any(func(id): return "@4:" in id), "Tuiles du cadrage final demandées")
	var limite := Time.get_ticks_msec() + 5000
	while pinceau.en_cours() and Time.get_ticks_msec() < limite:
		OS.delay_msec(1)
		pinceau.avancer(1.0 / 60)
	_verifier(not pinceau.en_cours() and pinceau._cache.size() == cibles.size(), "Chargement et fondu terminés")
	for id in cibles:
		_verifier(pinceau._cache.has(id), "Texture demandée • " + id)
	pinceau.prevoir(carte._commandes, vue, 3.0)
	_verifier(not pinceau.en_cours(), "Réutilisation immédiate du cache")
	pinceau.prevoir(carte._commandes, vue, 5.0)
	pinceau.suspendre()
	carte.free()
	_verifier(not pinceau.en_cours() and pinceau._cache.is_empty(), "Sortie pendant le chargement")
	print("Zoom ville • ancrage, tuiles, cache, interruption • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
