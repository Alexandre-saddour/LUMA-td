extends SceneTree
## Les gestes ne doivent jamais modifier la partie ni gêner l’accès aux lieux.
const CARTE := preload("res://ville/archipel/carte.gd")
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(condition: bool, texte: String) -> void:
	if not condition:
		erreurs += 1
		if erreurs < 10:
			push_error(texte)


func _charger(carte: CARTE) -> void:
	var limite := Time.get_ticks_msec() + 8000
	while not carte.ambiance.mecanismes.pret() and Time.get_ticks_msec() < limite:
		carte._process(0.)
		OS.delay_msec(1)
	_verifier(carte.ambiance.mecanismes.pret(), "Fin de la préparation des pièces mobiles")


func _jouer() -> void:
	var carte := CARTE.new()
	root.add_child(carte)
	var ville := CityState.new(Luma.campaign())
	var skins := SkinCollection.new()
	var vie := carte.ambiance
	carte.configurer(ville, skins)
	_verifier(vie._pilotes.is_empty() and vie.mecanismes.pret(), "Aucun habitant ni mécanisme dans les ruines")
	ville.restore(PackedStringArray(["port-1"]))
	carte.configurer(ville, skins)
	carte.animer_reparation("port-1")
	var premier: Dictionary = vie._pilotes[0]
	_verifier(vie._pilotes.size() == 1 and premier.ombre.position == premier.pilote.ombre, "Arrivée du gardien au phare")
	carte.terminer_reparation()
	carte._process(3.)
	_verifier(premier.ombre.position.distance_to(premier.pilote.ombre) > 10., "Promenade dès la première réparation")
	var position: Vector2 = premier.ombre.position
	ville.restore(PackedStringArray(ville.sites.keys()))
	carte.configurer(ville, skins)
	_verifier(vie._pilotes.size() == 57, "57 habitants")
	_verifier(
		vie._pilotes.any(func(d): return d.id == "port-1" and d.ombre.position == position),
		"Promenade conservée à la relecture"
	)
	_charger(carte)
	for id in vie.mecanismes.FINS:
		_verifier(vie.mecanismes.disponible(carte.cle_batiment(id)), "Découpe active • " + id)
	var marcheurs := {}
	var manque := {}
	for i in 90:
		carte._process(.17)
		for d in vie._pilotes:
			if d.pilote.marche > .8:
				marcheurs[str(d.id, d.habitant)] = true
			var point: Vector2 = d.cadre.get_center()
			if carte.cible(carte.ecran(point)) != "lieu_" + d.id:
				manque[d.id] = true
			_verifier(
				d.pilote.ombre.distance_to(d.ombre.position) <= d.pilote.trajet.length() + .01, "Trajet borné • " + d.id
			)
	_verifier(marcheurs.size() == vie.habitants.BALADES.size(), "Un marcheur pour chaque trajet")
	_verifier(manque.is_empty(), "Sélection en déplacement • " + str(manque))
	var moulin: Dictionary = vie._batiments.filter(func(d): return d.id == "alizes-1")[0]
	var mecanisme = vie.mecanismes._actifs[moulin.cle]
	var pales = mecanisme.couches[1]
	var pose := vie.mecanismes._pose(moulin.id, pales.indice, pales.cadre, vie.temps - mecanisme.debut)
	var pointe: Vector2 = moulin.cadre.position + (pose * Vector2(48, 29)) * moulin.cadre.size.x / 200.
	_verifier(carte.cible(carte.ecran(pointe)) == "lieu_alizes-1", "Sélection de la pale en rotation")
	var navette := carte._navettes.flotte[0]
	navette.preparer(navette.service.lignes[0])
	navette.avancer(.5)
	carte._process(.1)
	_verifier(vie._pilotes.any(func(d): return d.pilote.reponse >= vie.temps), "Salut au décollage")
	vie.saluer("port-1")
	carte._process(.5)
	_verifier(vie._pilotes.any(func(d): return d.id == "port-1" and d.pilote.salut > .95), "Salut à la sélection")
	var temps := vie.temps
	carte.hide()
	carte._process(2.)
	_verifier(
		vie.temps == temps and not carte.is_processing() and vie.mecanismes._actifs.is_empty(),
		"Horloge et textures à la fermeture"
	)
	carte.show()
	carte._process(.1)
	_verifier(vie.temps > temps and carte.is_processing(), "Reprise à l’ouverture")
	skins.unlock_all()
	for choix in ["lagon", "canopee", "eclipse"]:
		skins.toggle("atelier_" + choix)
		skins.toggle("marche_" + choix)
		skins.toggle("phare_" + choix)
		carte.configurer(ville, skins)
		_charger(carte)
		var cle := carte.cle_batiment("port-8")
		_verifier(cle.ends_with(choix) and vie.mecanismes.disponible(cle), "Apparence animée • " + choix)
		var cle_marche := carte.cle_batiment("port-6")
		_verifier(cle_marche.ends_with(choix) and vie.mecanismes.disponible(cle_marche) == (choix != "eclipse"), "Fanion de la maison du marché • " + choix)
		var cle_phare := carte.cle_batiment("port-1")
		_verifier(cle_phare.ends_with(choix), "Apparence du phare • " + choix)
	ville.restore(PackedStringArray())
	carte.configurer(ville, skins)
	_verifier(vie.mecanismes._actifs.is_empty() and vie._pilotes.is_empty(), "Retour à une ville vide")
	ville.restore(PackedStringArray(["port-2"]))
	carte.configurer(ville, skins)
	carte._process(.1)
	carte.hide()
	carte.free()
	print("Vie de la ville • habitants, mécanismes, navettes, sélection et reprise • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
