extends SceneTree
## Diagnostic hors jeu dans le cadre 1920 × 1080, caméra en vue d’ensemble.
## Les bandes correspondent à l'annotation de la 29. Elles servent de repères
## pour comparer des compositions, sans imposer une forme aux autres cartes.
const CADRE := BoardLayout.TERRAIN
const COTE := 100.
const BAS := 760.


# Inventaire facultatif en ligne de commande. Les études graphiques appellent
# directement mesurer() puis enregistrer() sur l'instance réellement affichée.
func _initialize() -> void:
	var campagne := (load("res://scenes/campagne.tscn") as PackedScene).instantiate()
	var destinations: Dictionary = campagne.destinations
	campagne.free()
	var choix := OS.get_cmdline_user_args()
	var numeros := destinations.keys() if choix.is_empty() else Array(choix)
	for valeur in numeros:
		if not str(valeur).is_valid_int() or not destinations.has(int(valeur)):
			printerr("Carte inconnue • ", valeur)
			quit(1)
			return
		var niveau := (load(destinations[int(valeur)]) as PackedScene).instantiate()
		var bilan := mesurer(niveau.carte)
		bilan["carte"] = int(valeur)
		print(JSON.stringify(bilan))
		niveau.free()
	quit()


static func mesurer(carte: MapView) -> Dictionary:
	var plateau := carte.layout()
	var ecran := carte.transform
	var echelle := ecran.x.length()
	var demi_piste: float = carte.get_node("Chemin").largeur * echelle * .5
	var zoom: Rect2 = HudLayout.ZOOM.zoom_in.merge(HudLayout.ZOOM.zoom_out).grow(6.)
	var libre := CADRE.grow(-demi_piste)
	var commandes := zoom.grow(demi_piste)
	var bords := Rect2(ecran * plateau.route.sample(0).origin, Vector2.ZERO)
	var bandes := {"ouest": 0., "est": 0., "bas_ouest": 0., "bas_centre": 0., "bas_est": 0.}
	var alertes: Array[String] = []
	for voie in plateau.routes:
		var debut := ecran * voie.sample(0).origin
		var fin := ecran * voie.sample(voie.length).origin
		var precedent := debut
		bords = bords.expand(debut)
		var gene := not libre.has_point(debut) or commandes.has_point(debut)
		# Au plus un pixel de trajet par pas, y compris avec un tracé très dense.
		var pas := maxi(1, ceili(voie.length * echelle))
		for i in range(1, pas + 1):
			var p := ecran * voie.sample(voie.length * i / pas).origin
			bords = bords.expand(p)
			gene = gene or not libre.has_point(p) or commandes.has_point(p)
			var longueur := p.distance_to(precedent)
			precedent = p
			# Écarter les abords immédiats des accès. Un portail décalé tout
			# seul en bordure ne doit pas compter comme un lacet jouable.
			if p.distance_to(debut) < 55. or p.distance_to(fin) < 45.:
				continue
			if not libre.has_point(p) or commandes.has_point(p):
				continue
			if p.x < CADRE.position.x + COTE:
				bandes.ouest += longueur
			elif p.x > CADRE.end.x - COTE:
				bandes.est += longueur
			if p.y >= BAS:
				var tiers := clampi(floori(3. * (p.x - CADRE.position.x) / CADRE.size.x), 0, 2)
				bandes[["bas_ouest", "bas_centre", "bas_est"][tiers]] += longueur
		if gene:
			alertes.append(plateau.route_ids[voie.portal])
	# Cible tactile minimale du socle vide dans MapView.slot_at().
	var rayon := maxf(42., 77. * echelle)
	for i in plateau.slots.size():
		var socle := ecran * plateau.slots[i]
		if not CADRE.grow(-rayon).has_point(socle) or zoom.grow(rayon).has_point(socle):
			alertes.append(plateau.slot_ids[i])
	for cle in bandes:
		bandes[cle] = roundi(bandes[cle])
	return {
		"marges_axe_px": {"gauche": roundi(bords.position.x - CADRE.position.x),
				"droite": roundi(CADRE.end.x - bords.end.x), "bas": roundi(CADRE.end.y - bords.end.y)},
		"trajets_dans_les_bandes_px": bandes,
		"a_verifier_pres_interface": alertes
	}


static func enregistrer(dossier: String, numero: int, bilan: Dictionary) -> Error:
	var nom := dossier.path_join("%02d-emprise.json" % numero)
	var fichier := FileAccess.open(nom, FileAccess.WRITE)
	if not fichier:
		return FileAccess.get_open_error()
	fichier.store_string(JSON.stringify(bilan, "\t") + "\n")
	print("Emprise %02d • " % numero, bilan.marges_axe_px, " • ", bilan.trajets_dans_les_bandes_px)
	return fichier.get_error()
