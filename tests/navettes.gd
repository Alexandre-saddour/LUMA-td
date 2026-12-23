extends SceneTree
## Vérifie les escales de la ville à temps simulé, sans profil ni affichage.

const CARTE := preload("res://ville/archipel/carte.gd")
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
	var vols := carte._navettes
	vols._hasard.seed = 104
	var ville := CityState.new()
	var skins := SkinCollection.new()
	ville.restore(PackedStringArray(["port-4"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.is_empty() and not vols.is_processing(), "Gare sans phare")
	ville.restore(PackedStringArray(["port-1", "port-4"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.size() == 2 and vols.is_processing(), "Mise en service à la découverte de la baie")
	var grande := vols.flotte[0]
	var petite := vols.flotte[1]
	var debut: Rect2 = grande.dessin.cadre
	var autre: Rect2 = petite.dessin.cadre
	vols._process(2.0)
	_verifier(grande.dessin.cadre == debut and petite.dessin.cadre == autre, "Vaisseaux immobiles au port")
	_verifier(carte.cible(carte.ecran(debut.get_center())) == "lieu_port-4", "Gare accessible à quai")
	vols._process(4.0)
	var vol: Rect2 = grande.dessin.cadre
	_verifier(grande.destination == "ecume" and vol != debut and petite.dessin.cadre == autre, "Départs décalés vers une île découverte")
	_verifier(carte.cible(carte.ecran(vol.get_center())) != "lieu_port-4", "Pas de sélection en vol")
	carte.hide()
	_verifier(not vols.is_processing(), "Aucune animation derrière le jeu")
	carte.show()
	ville.unlock_all()
	carte.configurer(ville, skins)
	carte.cadrer_ile("ecume")
	_verifier(vols.is_processing() and vols.flotte[0].dessin.cadre == vol, "Même vol après retour, découverte et zoom")
	vols._process(grande.duree - grande.temps)
	var arrivee: Rect2 = grande.dessin.cadre
	vols._process(8.0)
	_verifier(grande.escale == "ecume" and grande.hauteur == 0 and grande.dessin.cadre == arrivee,
			"Arrêt complet à la baie")
	_verifier(carte.cible(carte.ecran(arrivee.get_center())) == "lieu_port-4", "Sélection à la nouvelle position")
	# Cadrage panoramique avec la même marge que le HUD.
	root.size = Vector2i(3840, 1080)
	var marge := HudLayout.margins(root.get_visible_rect().size)
	_verifier(marge.x > 0, "Cadrage élargi")
	root.canvas_transform = Transform2D(0.0, marge)
	carte.zone_interface(Rect2(carte.ZONE.position - marge, carte.ZONE.size + 2.0 * marge))
	carte.ensemble()
	var vus := {}
	var sorties := {}
	var retours := {}
	for i in 9000:
		var avant: Vector2 = grande.dessin.cadre.get_center()
		vols._process(0.1)
		_verifier(avant.distance_to(grande.dessin.cadre.get_center()) < 8, "Trajet continu")
		_verifier(not grande.dessin.cadre.intersects(petite.dessin.cadre), "Voies et quais distincts")
		for n in vols.flotte:
			if not n.destination.is_empty():
				continue
			if n.escale == "large":
				var rect := vols.get_global_transform_with_canvas() * (n.dessin.cadre as Rect2)
				_verifier(not rect.intersects(root.get_visible_rect()), "Escale au-delà du bord")
				sorties[n.modele] = true
			else:
				vus[n.escale] = true
				if n.precedente == "large":
					retours[n.modele] = true
	_verifier(vus.size() == 5 and sorties.size() == 2 and retours.size() == 2, "Cinq îles, sorties et retours")
	ville.restore(PackedStringArray())
	carte.configurer(ville, skins)
	_verifier(vols.flotte.is_empty() and not vols.is_processing(), "Les vols suivent la réinitialisation de la ville")
	carte.free()
	print("Navettes • escales, vols et retours • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
