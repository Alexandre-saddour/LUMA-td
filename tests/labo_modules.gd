extends SceneTree
## Ouvre la vraie scène et parcourt les couples proposés par le catalogue.
const LABO := preload("res://atelier_luma/labo_modules.tscn")
const Essai := preload("res://atelier_luma/essai_module.gd")
var labo
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(cle: String, tactile := false) -> void:
	var zones: Dictionary = labo.commandes.zones
	_verifier(cle in zones, "Bouton absent • " + cle)
	if cle not in zones:
		return
	for presse in [true, false]:
		var evenement
		if tactile:
			evenement = InputEventScreenTouch.new()
		else:
			evenement = InputEventMouseButton.new()
			evenement.button_index = MOUSE_BUTTON_LEFT
		evenement.position = labo.to_global(zones[cle].get_center())
		evenement.pressed = presse
		root.push_input(evenement, true)

func _touche(code: int) -> void:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	evenement.pressed = true
	root.push_input(evenement, true)

func _controles() -> void:
	_verifier(labo.essai.id == "M008" and labo.essai.equipe, "Ouverture sur Batterie de secours")
	for id in Research.MODULES:
		var zones: Dictionary = labo.commandes.zones
		_verifier(id in zones and labo.commandes.action(zones[id].get_center()) == id, "Grille • " + id)
	_clic("tour_givre", true)
	_verifier(labo.essai.modele == "givre", "Changement de modèle au doigt")
	_clic("instant")
	_verifier(labo.pause and labo.essai.jauge() == 1 and labo.essai.en_portee() == 2, "Arrêt en pleine activation")
	var image: int = labo.essai.image
	var degats: int = labo.essai.degats
	_touche(KEY_E)
	_verifier(labo.essai.image > image and labo.pause, "Deuxième déclenchement")
	labo.examiner(image)
	_clic("avec")
	_verifier(labo.essai.equipe, "Sélection explicite de la version équipée")
	_clic("sans")
	_verifier(labo.pause and not labo.essai.equipe and labo.essai.image == image and labo.essai.degats < degats, "Témoin synchronisé")
	_touche(KEY_M)
	_verifier(labo.essai.image == image and labo.essai.degats == degats, "Retour à l’original")
	_touche(KEY_LEFT)
	_verifier(labo.essai.image == image - 1, "Image précédente")
	_touche(KEY_RIGHT)
	_verifier(labo.essai.image == image and labo.essai.degats == degats, "Image suivante")
	_clic("piste", true)
	_verifier(labo.essai.image * 2 == labo.essai.duree, "Lecture tactile à mi-parcours")
	labo.examiner(labo.essai.duree)
	_verifier(labo.essai.jauge() == 0 and labo.essai.en_portee() == 1, "Sortie de portée")
	_touche(KEY_R)
	_clic("vitesse_0")
	labo._process(4 * Essai.PAS)
	_verifier(labo.essai.image == 1 and not labo.pause, "Relecture au quart de la vitesse")
	_touche(KEY_SPACE)
	labo._process(.1)
	_verifier(labo.essai.image == 1 and labo.pause, "Pause")
	_clic("liste")
	await process_frame
	_verifier(labo.sommaire, "Ouverture du sommaire")
	for id in Research.MODULES:
		var nom := "nom_" + str(id)
		var zones: Dictionary = labo.commandes.zones
		_verifier(nom in zones and labo.commandes.action(zones[nom].get_center()) == id, "Sommaire • " + id)
	_clic("nom_M103")
	_verifier(not labo.sommaire and labo.essai.id == "M103", "Accès par le nom")
	_touche(KEY_9)
	_verifier(labo.essai.modele == Research.MODULES.M103.towers[8], "Neuvième modèle")
	labo.choisir(labo.modules.size() - 1)
	labo.examiner(labo.essai.duree)
	_touche(KEY_A)
	labo._process(.10)
	_verifier(labo.defilement and labo.essai.id == "M001" and not labo.pause, "Défilement du dernier au premier module")
	_touche(KEY_A)
	_touche(KEY_UP)
	_verifier(not labo.defilement and labo.essai.id == labo.modules[-1], "Retour au dernier module")

func _soins() -> void:
	labo.choisir(labo.modules.find("M022"), "luciole")
	_touche(KEY_E)
	var acteur = labo.carte._creatures[labo.essai.cible.id]
	_verifier(acteur._soin != null and acteur._soin.reduit and acteur._soin.montant == 20,
			"Premier arrêt sur le gain réel après Blessure profonde")
	_touche(KEY_M)
	acteur = labo.carte._creatures[labo.essai.cible.id]
	_verifier(acteur._soin != null and not acteur._soin.reduit and acteur._soin.montant == 80,
			"Soin entier au même instant sans le module")
	_touche(KEY_M)
	_touche(KEY_E)
	acteur = labo.carte._creatures[labo.essai.cible.id]
	_verifier(labo.essai.soins == 140 and acteur._soin != null and not acteur._soin.reduit
			and acteur._soin.montant == 80, "Deuxième arrêt sur le soin normal après expiration")
	labo.examiner(labo.essai.duree)
	_verifier(acteur._soin == null, "Dissipation du dernier soin")
	labo.examiner(65)
	acteur = labo.carte._creatures[labo.essai.cible.id]
	var m: MobState = labo.essai.cible
	var t: float = labo.essai.jeu.time
	_verifier(acteur._soin == null and labo.essai.jauge() > 0, "Blessure seule après retour en arrière")
	m.inhibited_until = t + .5
	m.heal(80, t)
	_verifier(acteur._soin == null, "Pas de soin à l’écran en cas d’inhibition")
	m.inhibited_until = 0
	m.hp = m.max_hp - 5
	m.heal(80, t)
	m.heal(80, t)
	_verifier(acteur._soin.montant == 5 and not acteur._soin.reduit,
			"Seuls les PV manquants sont rendus et aucun gain supplémentaire à pleine vie")
	var voisin: MobState = labo.essai._ennemi(240)
	m.hp -= 500
	m.regen = 80
	m.next_regen = t + .09
	labo.examiner(77)
	_verifier(acteur._soin.montant == 40 and acteur._soin.reduit, "Deux gains de régénération réunis")
	voisin.hp -= 100
	voisin.heal(80, labo.essai.jeu.time)
	labo.examiner(78)
	var autre = labo.carte._creatures[voisin.id]
	_verifier(autre._soin._compact and acteur._soin._compact and autre._soin._ligne != acteur._soin._ligne,
			"Affichage compact sur deux lignes pour les soins groupés")

func _brasier() -> void:
	labo.choisir(labo.modules.find("M076"))
	await process_frame
	var e: Essai = labo.essai
	_verifier(e.modele == "comete" and e.tour.level == 2 and e.tour.specialization == TowerRank.BLAZE,
			"Ouverture de Réaction acide sur Comète niveau 3 avec Brasier")
	var tir := e.tour.damage
	var feu := roundi(tir * TowerRank.BLAZE_PERCENT * .01)
	var acide := roundi(tir * .46)
	_touche(KEY_E)
	_verifier(e.jeu.acid_zones.size() == 1 and e.jeu.ground_zones.size() == 1 and e.degats == tir,
			"Brasier et flaque coexistent avant la première pulsation")
	_touche(KEY_E)
	_verifier(e.jeu.acid_zones.is_empty() and e.jeu.ground_zones.size() == 1 and labo.ecarts[e.image] == acide
			and e.degats == tir + feu + acide, "Brasier déclenche la flaque avant le second impact")
	_touche(KEY_E)
	_verifier(e.jeu.acid_zones.is_empty() and e.jeu.ground_zones.size() == 1 and e.jauge() == 0,
			"Le dernier brasier reste visible après l’explosion")
	labo.examiner(e.duree)
	var total := 2 * (tir + feu * TowerRank.BLAZE_TICKS)
	_verifier(e.tirs == 2 and e.degats == total + 2 * acide and e.jeu.ground_zones.is_empty(),
			"Deux tirs, deux brasiers complets et une seule réaction par flaque")
	_touche(KEY_M)
	_verifier(labo.essai.tour.specialization == TowerRank.BLAZE and labo.essai.degats == total,
			"Le témoin sans Réaction acide garde les dégâts de Brasier")
	_clic("classique")
	labo.examiner(labo.instant)
	_verifier(not labo.essai.equipe and labo.essai.tour.level == 2 and labo.essai.jeu.ground_zones.is_empty(),
			"Accès à la Comète classique en mode Sans")
	_touche(KEY_M)
	_verifier(labo.essai.jeu.acid_zones.size() == 1 and labo.essai.jeu.ground_zones.is_empty(),
			"Comète classique avec la flaque seule")
	_clic("brasier", true)
	_verifier(labo.essai.tour.specialization == TowerRank.BLAZE and labo.essai.equipe, "Retour tactile à Brasier")

func _poste_isole() -> void:
	for modele in Research.MODULES.M100.towers:
		labo.choisir(labo.modules.find("M100"), modele)
		_touche(KEY_E)
		await process_frame
		var e: Essai = labo.essai
		var fx = labo.carte.effets
		_verifier(e.tirs == 2 and e.tour.counters.shots == 1 and e.partenaire in e.tour.fitted,
				"Deux tirs du même cycle avec le second module • " + modele)
		if modele == "comete":
			var vols: Array = fx.cometes.vols.values()
			_verifier(vols.size() == 2 and e.degats == 0 and vols[0].points[-1].distance_to(vols[1].points[-1]) > 50,
					"Poste isolé affiche deux comètes sur des trajectoires distinctes")
		elif modele == "givre":
			_verifier(fx.givre.souffles.size() == 2, "Poste isolé affiche deux ondes")
		else:
			var rayons: Array = fx.actifs.filter(func(effet): return effet.nom == "rayon")
			_verifier(rayons.size() == 2 and rayons[0].valeur != rayons[1].valeur
					and rayons[0].debut < rayons[1].debut, "Deux animations vers des cibles distinctes • " + modele)
		_touche(KEY_M)
		_verifier(labo.essai.tirs == 1 and e.partenaire in labo.essai.tour.fitted, "Témoin avec partenaire • " + modele)
		_touche(KEY_M)
		_touche(KEY_E)
		e = labo.essai
		var marque: String = {"M001": "burn", "M022": "wound", "M079": "beacon"}[e.partenaire]
		_verifier(e.cible.marks.has(marque) and e.voisine.marks.has(marque), "Les deux cibles portent la marque • " + modele)
		_clic("combinaison", true)
		_verifier(labo.essai.image == e.image and labo.pause and not labo.essai.voisine.marks.has(marque)
				and labo.essai.tirs == e.tirs, "Retrait du second module au même instant • " + modele)
		_clic("combinaison")
		_verifier(labo.essai.degats == e.degats and labo.essai.voisine.marks.has(marque), "Retour de la synergie • " + modele)
		_touche(KEY_E)
		_verifier(labo.essai.jauge() == 0 and labo.essai.jeu.towers[1] != null, "Perte de l'isolement • " + modele)
		_touche(KEY_E)
		_verifier(labo.essai.jauge() == 1 and not labo.essai.jeu.towers[1], "Retour de l'isolement • " + modele)

func _associations() -> void:
	labo.choisir(labo.modules.find("M100"), "canon")
	_touche(KEY_C)
	await process_frame
	var zones: Dictionary = labo.commandes.zones
	_verifier(labo.association and "associer_M100" not in zones and "associer_M001" not in zones
			and "associer_M006" in zones, "Seulement les autres modules compatibles avec le Canon lourd")
	_clic("associer_M006", true)
	_touche(KEY_E)
	_touche(KEY_E)
	await process_frame
	var e: Essai = labo.essai
	_verifier(not labo.sommaire and e.tirs == 4 and e.tour.counters.shots == 1, "Poste isolé et Tir par salves")
	_clic("combinaison")
	_verifier(labo.pause and labo.essai.image == e.image and labo.essai.tirs == 2, "Deux tirs sans le partenaire")
	_clic("combinaison")
	_touche(KEY_M)
	_verifier(labo.essai.tirs == 2 and labo.essai.tour.fitted == PackedStringArray(["M006"])
			and labo.ecarts[e.image] == e.degats - labo.essai.degats, "Témoin avec la salve seule")
	_clic("partenaires")
	await process_frame
	_clic("fermer")
	_verifier(labo.pause and not labo.association and labo.essai.image == e.image, "Fermeture sans changement")
	labo.choisir(labo.modules.find("M025"), "railgun")
	labo.associer("M001")
	_touche(KEY_E)
	var rayons: Array = labo.carte.effets.actifs.filter(func(fx): return fx.nom == "rayon")
	_verifier(rayons.size() == 2 and rayons[0].valeur == rayons[1].p and labo.essai.jeu.mobs[2].marks.has("burn"),
			"Le rayon repart exactement de l'impact et enflamme aussi la troisième cible")
	labo.choisir(labo.modules.find("M081"), "comete")
	_touche(KEY_E)
	_verifier(labo.carte.effets.cometes.vols.size() == 3, "Trois comètes visibles au premier arrêt")
	_touche(KEY_E)
	_verifier(labo.essai.jeu.ground_zones.size() >= 3, "Trois nouveaux brasiers à l'impact")
	labo.choisir(labo.modules.find("M033"), "luciole")
	labo.associer("M001")
	_touche(KEY_E)
	_touche(KEY_E)
	_verifier(labo.essai.jeu.defeated == 3 and labo.essai.tirs == 1, "Trois éliminations à partir d'une seule brûlure")

func _cycle(id: String, modele: String) -> void:
	var nom := id + " • " + modele
	labo.choisir(labo.modules.find(id), modele)
	var e: Essai = labo.essai
	_verifier(e.tour.definition.id == modele and id in e.tour.fitted, "Montage • " + nom)
	_verifier(labo.instant > 7 and labo.instant < e.duree, "Instant clé • " + nom)
	labo.examiner(labo.instant)
	_verifier(e.jeu.state == "wave" and not e.observation().is_empty(), "Situation • " + nom)
	if id == Research.LIVING:
		_verifier(e.tour.living_skins == 5, "Cinq skins représentés • " + nom)
		for acteur in labo.carte._tours:
			_verifier(acteur != null and not acteur._montage and acteur.base.visible,
				"Tour entièrement assemblée à l’instant clé • " + nom)
	if id == "M073":
		_verifier(e.statut().begins_with("Frein") and is_equal_approx(e.cible.speed_now, e.cible.species.speed * .3115)
				and not e.cible.marks.has("relay") and not is_finite(e.jeu.towers[1].last_shot),
				"Premier arrêt sur le freinage réel sans tir de la tour alliée • " + nom)
		_verifier(labo.impacts.size() == 2 and labo.plages.size() == 1 and labo.plages[0].y - labo.impacts[1] in [72, 73],
				"Voyant maintenu pendant les 1,2 s de freinage • " + nom)
	if id == "M005" and e.tour.definition.attack is SplashAttack:
		var vols: Array = labo.carte.effets.cometes.vols.values()
		_verifier(e.tirs == 2 and e.degats == 0 and vols.size() == 2
				and vols[0].points[-1].distance_to(vols[1].points[-1]) > 32,
				"Deux noyaux bien séparés en vol avant le premier impact")
	if id == "M004":
		_verifier(labo.impacts.is_empty() and labo.plages.is_empty(), "Passif • " + nom)
	elif id == "M103":
		var acteur: Node2D = labo.carte._tours[0]
		_verifier(e.jauge() == 1 and acteur.get_node("Harmonie").visible, "Cinq étoiles • " + nom)
	else:
		var visible := false
		for badge in labo.carte.effets.modules._lit.values():
			if badge.id == id and badge.fill > 0:
				visible = true
		for effet in labo.carte.effets.modules.bursts:
			if effet.id == id:
				visible = true
		_verifier(visible, "Effet absent à l’instant clé • " + nom)
	var degats := e.degats
	var prix := e.prix
	labo.comparer()
	_verifier(labo.essai.image == e.image and id not in labo.essai.tour.fitted, "Comparaison • " + nom)
	if id == "M073":
		_verifier(labo.essai.cible.speed_now == e.cible.species.speed and labo.essai.cible.distance > e.cible.distance,
				"Le témoin sans frein a déjà parcouru plus de distance • " + nom)
	var ecart: int = prix - labo.essai.prix if id == "M102" else degats - labo.essai.degats
	_verifier(labo.ecarts[e.image] == ecart, "Écart affiché • " + nom)
	if id == "M004":
		_verifier(degats == roundi(labo.essai.degats * 1.20) and degats > 0, "Bonus passif mesuré • " + nom)
	if id == "M102":
		_verifier(labo.instants.size() == 3, "Deux rangs et une spécialisation • " + nom)
		for i in labo.instants.size():
			labo.examiner(labo.instants[i])
			var normal: int = labo.essai.prix
			_verifier(labo.essai.niveau_prix == [2, 3, 0][i] and normal > 0
					and labo.ecarts[labo.essai.image] == ceili(.7 * normal) - normal, "Coût de l’achat %d • %s" % [i + 1, nom])
	labo.comparer()
	labo.examiner(e.duree)
	var bilan: int = labo.essai.degats
	if id == "M073":
		_verifier(not labo.essai.jauge() and labo.essai.cible.speed_now == e.cible.species.speed,
				"Extinction du frein et retour à pleine vitesse • " + nom)
	if id in ["M001", "M003", "M007", "M008", "M011", "M022", "M055", "M076", "M085", "M093", "M102"]:
		_verifier(labo.essai.jauge() == 0, "Fin du bonus • " + nom)
	labo.examiner(labo.instant)
	_verifier(labo.essai.degats == degats and labo.essai.prix == prix, "Retour à l’instant clé • " + nom)
	labo.examiner(e.duree)
	_verifier(labo.essai.degats == bilan and labo.essai.jeu.state == "wave", "Relecture reproductible • " + nom)
	if id in ["M005", "M006"] and not e.tour.definition.attack is SplashAttack:
		_verifier(labo.essai.tirs % 2 == 0 and not labo.essai.tour.counters.has("burst"), "Salve complète • " + nom)
		labo.examiner(labo.impacts[0] + 1)
		var premier: int = labo.essai.degats
		_verifier(labo.essai.tirs == 1 and premier > 0, "Premier départ • " + nom)
		labo.examiner(labo.impacts[1] + 1)
		_verifier(labo.essai.tirs == 2 and labo.essai.degats > premier, "Second impact • " + nom)
		var effets = labo.carte.effets
		if modele == "givre":
			_verifier(effets.givre.souffles.size() == 2, "Deux souffles distincts")
		else:
			var effet := "impulsion" if e.tour.affects_all_in_range else "rayon"
			var rayons: Array = effets.actifs.filter(func(fx): return fx.nom == effet)
			_verifier(rayons.size() == 2 and rayons[1].debut > rayons[0].debut, "Deux animations espacées • " + nom)

func _jouer() -> void:
	labo = LABO.instantiate()
	root.add_child(labo)
	labo.set_process(false)
	await process_frame
	await process_frame
	await _controles()
	_soins()
	await _brasier()
	await _poste_isole()
	await _associations()
	var total := 0
	for id in Research.MODULES:
		for modele in Research.MODULES[id].towers:
			_cycle(id, modele)
			total += 1
			await process_frame
	print("Labo • %d modules • %d couples • %d erreur(s)" % [Research.MODULES.size(), total, erreurs])
	quit(int(erreurs > 0))
