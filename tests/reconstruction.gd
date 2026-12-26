extends SceneTree
## Contrôle les calques des 44 lieux, les variantes et la durée de vie du chantier.
const JARDIN := preload("res://scenes/niveau_01.tscn")
const DECOUPE := preload("res://ville/archipel/pieces_reconstruction.gd")
const R := CityView.CARTE.RECONSTRUCTION
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _courbe(usine: FactoryList) -> void:
	# À mi-chemin de l'accélération, à l'impact puis à mi-chemin du retour.
	for point in [Vector2(0, 0), Vector2(0.35, 0.14), Vector2(0.70, 1.12), Vector2(0.85, 1.03), Vector2(1, 1)]:
		var pose := CityView.CARTE.RECONSTRUCTION.AssemblyMotion.sample(point.x)
		_verifier(is_equal_approx(pose, point.y) and is_equal_approx(pose, usine._assembly_ease(point.x)),
			"Même accélération et même rebond en ville et à l'usine • %.2f" % point.x)

func _repartition() -> void:
	var styles := R.SPECTACLES
	_verifier(styles.size() == 44, "Une mise en scène définie pour chaque lieu")
	for style in [R.PHARE, R.PLAN, R.ETOILE, R.LIVRAISON, R.MECANOS, R.BATISSEURS]:
		_verifier(style in styles.values(), "Style utilisé • " + style.resource_path)
		var son: AudioStreamWAV = R.SONS[style]
		_verifier(son.resource_path.get_file().get_basename() == style.resource_path.get_file().get_basename()
			and son.stereo and son.format == AudioStreamWAV.FORMAT_16_BITS
			and son.get_length() > R.RETOUR and son.get_length() <= R.FIN, "Son du chantier • " + style.resource_path)
	_verifier(styles[CityState.LIGHTHOUSE] == R.PHARE and styles.values().count(R.PHARE) == 1, "Le phare a son propre signal")
	_verifier(styles["port-2"] == R.BATISSEURS and styles["port-4"] == R.LIVRAISON, "Boulangerie et gare")
	_verifier(styles["port-10"] == R.MECANOS and styles["port-19"] == R.ETOILE, "Usine et jardin botanique")
	_verifier(styles["veille-1"] == R.PLAN and styles["port-14"] == R.PLAN, "Observatoire et laboratoire")

func _dessins() -> void:
	var dessins := 0
	var total := 0
	for ile in DECOUPE.PACK.plan.iles:
		for site in ile.sites:
			for cle in site.get("skins", {"classique": site.construit}).values():
				var chantier := R.new(site, cle, false)
				_verifier(chantier.spectacle.get_script() == R.SPECTACLES.get(site.id), "Même spectacle pour chaque apparence • " + cle)
				# Même préparation que dans le travail en arrière-plan, avant le transfert sur le GPU.
				chantier._preparer()
				var pieces := chantier.pieces
				if chantier.spectacle is R.MECANOS:
					var bras := chantier.spectacle as R.MECANOS
					_verifier(bras.saisies.size() == 3 and bras.lampes.size() == 3, "Prises et soudures • " + cle)
					for i in bras.saisies.size():
						_verifier(bras.saisies[i].cadre.has_point(bras.points[i]), "Pince sur sa pièce • " + cle)
				if chantier.spectacle is R.BATISSEURS:
					var equipe := chantier.spectacle as R.BATISSEURS
					_verifier(equipe.crochets.size() == 2 and equipe.crochets[0].x < equipe.crochets[1].x, "Deux prises sur le toit • " + cle)
					for point in equipe.crochets:
						_verifier(equipe.toit.has_point(point), "Câble au contact • " + cle)
					var pose := equipe._levage(R.RETOUR)
					_verifier(pose.origin.is_equal_approx(equipe.toit.get_center()) and pose.get_scale().is_equal_approx(Vector2.ONE), "Toit posé • " + cle)
				_verifier(pieces.size() >= 4, "Découpe complète • " + cle)
				var reference := Image.new()
				reference.load_svg_from_string(DECOUPE.PACK.svg[cle], float(DECOUPE.COTE) / DECOUPE.PACK.plan.assets[cle].width)
				var rendu := Image.create_empty(reference.get_width(), reference.get_height(), false, reference.get_format())
				for piece in pieces:
					var coin := Vector2i((piece.cadre.position * (reference.get_width() / 200.0)).round())
					rendu.blend_rect(piece.image, Rect2i(Vector2i.ZERO, piece.image.get_size()), coin)
					_verifier(piece.debut + CityView.CARTE.RECONSTRUCTION.DUREE_POSE < CityView.CARTE.RECONSTRUCTION.RETOUR,
						"Toutes les pièces en place avant le recul • " + cle)
				# Les bords anticrénelés sont composés en deux passes.
				var ecart := rendu.compute_image_metrics(reference, false)
				_verifier(ecart.mean < 0.15, "Assemblage fidèle • %s (%.3f)" % [cle, ecart.mean])
				dessins += 1
				total += pieces.size()
	_verifier(dessins == 56, "44 dessins et 12 variantes")
	print("Reconstruction • %d dessins • %d pièces" % [dessins, total])

func _attendre(carte: CityView.CARTE) -> void:
	var limite := Time.get_ticks_msec() + 5000
	while carte.chantier and not carte.chantier.pret and Time.get_ticks_msec() < limite:
		carte._process(0.0)
		OS.delay_msec(1)
	_verifier(carte.chantier != null and carte.chantier.pret and not carte.chantier.pieces.is_empty(), "Chargement en arrière-plan")

func _jouer() -> void:
	_repartition()
	_dessins()
	var jeu := JARDIN.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.profile.wallet = GoldWallet.new(0)
	s.profile.prologue = "complete"
	s.sound = false
	root.add_child(jeu)
	jeu.set_process(false)
	_courbe(jeu.hud.research_tree.factory)
	var ville: CityView = jeu.hud.city
	var carte := ville.carte
	var lecteur: AudioStreamPlayer = jeu.audio._construction
	var departs: Array[AudioStreamWAV] = []
	carte.debut_chantier.connect(func(son: AudioStreamWAV, _temps: float): departs.append(son))
	s.menu("city")
	jeu.actualiser(0.0)
	ville.activer("lieu_port-2")
	ville.activer("valider")
	_verifier(not carte.chantier and s.city.built.is_empty(), "Pas de chantier si la réparation est refusée")
	s.wallet.credit(4000)
	var solde := s.wallet.balance
	ville.activer("lieu_port-10")
	ville.activer("valider")
	_verifier(not carte.chantier and s.wallet.balance == solde, "Aucun effet sur l'Usine verrouillée")
	ville.activer("lieu_port-2")
	var depart := carte.transform
	ville.activer("fiche")
	ville.activer("valider")
	_verifier(carte.chantier != null and carte.chantier.id == "port-2" and ville.panneau == "", "Validation depuis la fiche")
	_verifier(s.wallet.balance == solde - s.city.sites["port-2"].coutOr and not s.build_in_city("port-2"), "Achat immédiat et unique")
	carte.rapprocher()
	# Simuler une préparation plus longue que l'approche de la caméra.
	carte._process(0.35)
	_attendre(carte)
	var variation := carte.chantier.spectacle.variation
	var premier_plan := carte.chantier.premier_plan
	_verifier(departs.is_empty(), "Aucun son pour les refus ou pendant la préparation")
	carte._process(0.72)
	_verifier(departs == [R.SONS[R.BATISSEURS]] and not lecteur.playing, "Bâtisseurs en mode silencieux")
	_verifier(variation == carte.chantier.spectacle.variation and premier_plan.is_visible_in_tree(), "Trajectoire stable et calques visibles")
	_verifier(carte.zoom > 1 and carte.chantier.temps > 0 and carte.chantier.pieces.size() == 19, "La boulangerie se monte au premier plan")
	for i in 120:
		carte._process(1.0 / 60)
	_verifier(not carte.chantier and carte.transform.is_equal_approx(depart), "Retour au cadrage initial")
	_verifier(not premier_plan.is_visible_in_tree(), "Les effets temporaires sont masqués dès la fin")
	await process_frame
	await process_frame
	_verifier(not is_instance_valid(premier_plan), "Libération des calques de l'achat")
	ville.bind(s, ville.skin)
	_verifier(not carte.chantier, "Relecture de la ville sans rejouer les travaux")

	s.toggle_sound()
	s.skip_story = true
	departs.clear()
	ville.activer("lieu_port-3")
	ville.activer("valider")
	carte._process(0.01)
	ville.activer("lieu_port-5")
	ville.activer("valider")
	_attendre(carte)
	_verifier(carte.chantier.id == "port-5" and carte.chantier.pieces.size() == 9, "La dernière réparation prend la main")
	carte._process(0.20)
	_verifier(departs.is_empty() and not lecteur.playing, "Ni chantier annulé, ni son avant la première image")
	carte._process(0.04)
	_verifier(lecteur.playing and lecteur.stream == R.SONS[R.ETOILE], "Réparation volontaire audible avec Skip story")
	s.toggle_sound()
	_verifier(not lecteur.playing, "Coupure immédiate du chantier")
	s.toggle_sound()
	carte.rapprocher()
	carte.placer(carte.foyer("port-2"), 2.0)
	var manuel := carte.transform
	for i in 145:
		carte._process(1.0 / 60)
	_verifier(departs == [R.SONS[R.ETOILE]] and not lecteur.playing, "Un seul départ par animation")
	_verifier(carte.transform.is_equal_approx(manuel), "Respect du déplacement manuel")

	s.collection.unlock_all()
	s.collection.toggle("technologie_lagon")
	ville.activer("lieu_port-13")
	ville.activer("valider")
	_attendre(carte)
	_verifier(carte.chantier.cle == carte.sites["port-13"].skins.lagon, "Apparence équipée pendant le chantier")
	carte._process(0.25)
	_verifier(lecteur.playing and lecteur.stream == R.SONS[R.PLAN], "Même son pour le Centre Lagon")
	ville.activer("valider")
	_verifier(not lecteur.playing, "Le son s'arrête à l'ouverture du service")
	_verifier(not carte.chantier and s.modal == "tech", "Service utilisable pendant l'animation")
	# Laisser le serveur audio libérer les lectures avant de détruire le niveau.
	s.toggle_sound()
	await create_timer(0.25).timeout
	s.back()
	ville.activer("lieu_port-4")
	ville.activer("valider")
	carte._process(0.01)
	_verifier(carte.chantier != null and s.city.islands.size() == 1, "Sortie pendant la préparation de la gare")
	jeu.free()
	await process_frame
	print("Déroulement des réparations • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
