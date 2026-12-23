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

func _relectures(carte: CARTE, skins: SkinCollection) -> void:
	# Il est possible de découvrir les cinq îles en ne débloquant que la bleue.
	var ville := CityState.new(Luma.campaign())
	var autres := ["port-11", "alizes-4", "petales-5", "veille-6"]
	for masque in 16:
		var attendues := ["port-4"]
		for i in autres.size():
			if masque & (1 << i):
				attendues.append(autres[i])
		ville.restore(PackedStringArray(["port-1", "ecume-6", "alizes-6", "petales-6"] + attendues))
		carte.configurer(ville, skins)
		var flotte := carte._navettes.flotte
		var ids := flotte.map(func(n): return n.batiment)
		_verifier(ids.size() == attendues.size() and attendues.all(func(id): return id in ids),
				"Navettes des seuls lieux restaurés • " + str(attendues))
		_verifier(carte._navettes.get_child_count() == ids.size(), "Aucune ancienne navette à l’écran")

func _croisement(vols: CARTE.NAVETTES) -> void:
	# Le tour du Cap est emprunté par deux navettes dans les deux sens.
	var rose := vols.flotte[2]
	var doree := vols.flotte[4]
	rose.escale = "phare"
	rose.preparer(vols.TOUR_DU_CAP)
	doree.escale = "veille"
	doree.preparer(vols.TOUR_DU_CAP)
	doree.avancer(0.0)
	_verifier(not vols._passage_libre(rose), "Croisement en vol anticipé dès le quai")
	doree.escale = "large"
	doree.preparer(doree.service.lignes[0])
	doree.avancer(0.0)
	_verifier(vols._reserve("veille", rose) and not vols._passage_libre(rose), "Le quai est réservé pendant le vol")
	doree.avancer(doree.duree)
	_verifier(vols._reserve("veille", rose), "Le quai reste occupé après l’arrivée")
	doree.preparer(doree.service.lignes[0])
	doree.avancer(doree.duree)
	_verifier(not vols._reserve("veille", rose) and vols._passage_libre(rose), "Retour possible après le départ de la dorée")

func _coque_libre(carte: CARTE, cle: String, coque: Rect2) -> bool:
	# Tester les pixels communs des deux silhouettes, y compris les habitants
	# et le mobilier qui ouvrent la fiche du bâtiment correspondant.
	for d in carte._commandes:
		if d.id.is_empty() or d.has("largeur_mobile") or not coque.intersects(d.cadre):
			continue
		var zone := coque.intersection(d.cadre)
		for y in range(ceili(zone.position.y), ceili(zone.end.y)):
			for x in range(ceili(zone.position.x), ceili(zone.end.x)):
				var p := Vector2(x, y)
				if carte._opaque(cle, (p - coque.position) / coque.size) and carte._opaque(d.cle, (p - d.cadre.position) / d.cadre.size):
					return false
	return true

func _pontons(carte: CARTE) -> void:
	var vols := carte._navettes
	_verifier(vols.escales.size() == 8, "Huit escales dans la ville restaurée")
	var zone := carte.zone_visible
	zone.size.y -= 26 # Haut de la barre d’action en bas de l’écran.
	var atlas := Rect2(Vector2.ZERO, vols.PONTONS.ATLAS.get_size() / vols.PONTONS.DENSITE)
	for quai in vols.escales:
		carte.cadrer_ile(vols.escales[quai])
		var dessin: Dictionary = vols.PONTONS.QUAIS[quai]
		var ponton := vols.PONTONS.cadre(quai)
		_verifier(atlas.encloses(dessin.region) and ponton.has_point(dessin.centre), "Région et point de pose • " + quai)
		_verifier(zone.encloses(carte.transform * ponton), "Ponton visible en cadrant son île • " + quai)
		_verifier(not carte.cible(carte.ecran(dessin.centre)).begins_with("lieu_"), "Emplacement libre • " + quai)
	for n in vols.flotte:
		for quai in n.quais:
			if quai == "large":
				continue
			var lieu: Dictionary = vols.PONTONS.QUAIS[quai]
			var p: Vector2 = n.quais[quai]
			var largeur: float = n.dessin.largeur_mobile * n.echelle(quai)
			_verifier(largeur < lieu.largeur and (p + Vector2.DOWN * largeur * 0.26).is_equal_approx(lieu.centre),
					"Coque centrée au-dessus du ponton • " + quai)
			var taille: Vector2 = n.dessin.cadre.size * (largeur / n.dessin.cadre.size.x)
			_verifier(_coque_libre(carte, n.dessin.cle, Rect2(p - taille * 0.5, taille)),
					"La navette laisse les lieux accessibles • " + n.batiment + " à " + quai)
			_verifier(vols.escales[quai] in vols._iles, "Escale sur une île accessible • " + quai)

func _trafic(carte: CARTE, secondes: int) -> void:
	var vols := carte._navettes
	var vus := {}
	var sorties := {}
	var retours := {}
	var actifs := {}
	for i in secondes * 10:
		var avant := vols.flotte.map(func(n): return n.dessin.cadre)
		vols._process(0.1)
		var en_vol := 0
		var reserves := {}
		for j in vols.flotte.size():
			var n := vols.flotte[j]
			var cadre: Rect2 = n.dessin.cadre
			if cadre.get_center().distance_to(avant[j].get_center()) >= 8:
				# La visiteuse peut revenir d’un autre horizon après son absence.
				var repere := vols.get_global_transform_with_canvas()
				var vue := root.get_visible_rect()
				_verifier(n.escale == "large" and not vue.intersects(repere * avant[j]) and not vue.intersects(repere * cadre),
						"Trajet continu à l’écran")
			for k in j:
				_verifier(not cadre.grow(10).intersects(vols.flotte[k].dessin.cadre), "Séparation des coques")
			var place := n.escale if n.destination.is_empty() else n.destination
			if place != "large":
				_verifier(place in vols.escales and not reserves.has(place), "Un seul appareil par ponton accessible")
				reserves[place] = true
			if not n.destination.is_empty():
				actifs[n.batiment] = true
				en_vol += 1
				if n.batiment == "veille-6" and n.precedente.is_empty():
					_verifier(n.destination == "veille", "La première visite passe par le Cap")
			elif n.escale == "large":
				var rect := vols.get_global_transform_with_canvas() * cadre
				_verifier(not rect.intersects(root.get_visible_rect()), "Escale au-delà du bord")
				sorties[n.batiment] = true
			else:
				_verifier(n.dessin.id == n.batiment, "Chaque navette à quai renvoie à son bâtiment")
				vus[vols.escales[n.escale]] = true
				if n.precedente == "large":
					retours[n.batiment] = true
			if n.batiment == "veille-6":
				_verifier(n.visites <= 2, "La visiteuse repart après une ou deux escales")
		_verifier(en_vol <= 3, "Pas de décollage collectif")
	_verifier(vus.size() == vols._iles.size() and actifs.size() == vols.flotte.size(), "Îles desservies et navettes actives")
	if vols.flotte.size() == 5:
		_verifier(retours.has("veille-6"), "Retour de la visiteuse")
		_verifier(sorties.size() == 5 and retours.size() == 5, "Chaque navette peut sortir et revenir")

func _parcourir() -> void:
	root.size = Vector2i(1920, 1080)
	var carte := CARTE.new()
	root.add_child(carte)
	var vols := carte._navettes
	vols._hasard.seed = 104
	var ville := CityState.new(Luma.campaign())
	var skins := SkinCollection.new()
	ville.restore(PackedStringArray(["port-1", "alizes-4", "petales-5", "veille-6"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.is_empty(), "Ni le phare seul ni les lieux inaccessibles ne donnent de navette")
	ville.restore(PackedStringArray(["port-11"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.size() == 1 and vols.flotte[0].batiment == "port-11", "Le chantier naval peut être réparé en premier")
	ville.restore(PackedStringArray(["port-4"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.size() == 1 and not vols.is_processing(), "Navette de la gare à quai avant l’ouverture de la baie")
	var grande := vols.flotte[0]
	ville.restore(PackedStringArray(["port-1", "port-4"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.size() == 1 and vols.flotte[0] == grande and vols.is_processing(), "La baie ouvre une route sans ajouter de navette")
	ville.restore(PackedStringArray(["port-1", "port-4", "port-11"]))
	carte.configurer(ville, skins)
	_verifier(vols.flotte.size() == 2, "Les deux navettes de Port-Croissant")
	var petite := vols.flotte[1]
	var debut: Rect2 = grande.dessin.cadre
	var autre: Rect2 = petite.dessin.cadre
	vols._process(2.0)
	_verifier(grande.dessin.cadre == debut and petite.dessin.cadre == autre, "Vaisseaux immobiles au port")
	_verifier(carte.cible(carte.ecran(debut.get_center())) == "lieu_port-4", "Gare accessible à quai")
	_verifier(carte.cible(carte.ecran(autre.get_center())) == "lieu_port-11", "Chantier naval accessible à quai")
	_verifier(carte.cible(carte.ecran(debut.position + debut.size * Vector2(0.5, 0.21))) == "lieu_port-4", "Verrière sélectionnable")
	for i in 40:
		vols._process(0.1)
	var vol: Rect2 = grande.dessin.cadre
	_verifier(grande.destination == "cascade" and vol != debut and petite.dessin.cadre == autre, "Départs décalés vers la baie")
	_verifier(carte.cible(carte.ecran(vol.get_center())) != "lieu_port-4", "Pas de sélection en vol")
	carte.hide()
	_verifier(not vols.is_processing(), "Aucune animation derrière le jeu")
	carte.show()
	ville.unlock_all()
	carte.configurer(ville, skins)
	_verifier(vols.flotte.size() == 5 and vols.flotte[4].escale == "large", "La visiteuse de la sphère céleste commence hors champ")
	_pontons(carte)
	_verifier(vols._reserve("veille", grande), "Le Cap prépare la première visite")
	carte.cadrer_ile("ecume")
	_verifier(vols.is_processing() and vols.flotte[0].dessin.cadre == vol, "Même vol après retour, découverte et zoom")
	vols._process(grande.duree - grande.temps)
	var arrivee: Rect2 = grande.dessin.cadre
	vols._process(8.0)
	_verifier(grande.escale == "cascade" and grande.hauteur == 0 and grande.dessin.cadre == arrivee,
			"Arrêt complet à la baie")
	_verifier(carte.cible(carte.ecran(arrivee.get_center())) == "lieu_port-4", "Sélection à la nouvelle position")
	_croisement(vols)
	_relectures(carte, skins)
	carte.ensemble()
	var repares := PackedStringArray(["port-1"])
	for etape in [["port-4"], ["port-11"], ["ecume-6", "alizes-4"], ["alizes-6", "petales-5"]]:
		repares.append_array(PackedStringArray(etape))
		ville.restore(repares)
		carte.configurer(ville, skins)
		_trafic(carte, 300)
	# Cadrage panoramique avec la même marge que le HUD.
	root.size = Vector2i(3840, 1080)
	var marge := HudLayout.margins(root.get_visible_rect().size)
	_verifier(marge.x > 0, "Cadrage élargi")
	root.canvas_transform = Transform2D(0.0, marge)
	carte.zone_interface(Rect2(carte.ZONE.position - marge, carte.ZONE.size + 2.0 * marge))
	carte.ensemble()
	ville.unlock_all()
	carte.configurer(ville, skins)
	_trafic(carte, 1800)
	ville.restore(PackedStringArray())
	carte.configurer(ville, skins)
	_verifier(vols.flotte.is_empty() and not vols.is_processing(), "Les vols suivent la réinitialisation de la ville")
	carte.free()
	print("Navettes • réparations, sauvegardes, escales, vols et retours • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
