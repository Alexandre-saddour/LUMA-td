extends SceneTree
## Même rendu dans le labo et en partie, du premier tir à la disparition des traces.
const LABO := preload("res://atelier_luma/labo_attaques.tscn")
var labo
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(p: Vector2, tactile := false) -> void:
	for presse in [true, false]:
		var evenement
		if tactile:
			evenement = InputEventScreenTouch.new()
		else:
			evenement = InputEventMouseButton.new()
			evenement.button_index = MOUSE_BUTTON_LEFT
		evenement.position = labo.to_global(p)
		evenement.pressed = presse
		root.push_input(evenement, true)

func _touche(code: int) -> void:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	evenement.pressed = true
	root.push_input(evenement, true)

func _avancer(pas: int) -> void:
	for i in pas:
		labo._pas()
		labo._afficher()

func _controles() -> void:
	_verifier(labo.automatique and labo.tour.last_shot == labo.jeu.time, "Premier tir sans déblocage")
	_verifier(labo.rang == 2 and labo.specialise, "Ouverture sur le rang 3 spécialisé")
	_clic(Vector2(1740, 40))
	_verifier(labo.rang == 2 and not labo.specialise and labo.automatique and not labo.pause, "Retrait de la spécialisation en lecture")
	_clic(Vector2(848, 980))
	_verifier(not labo.automatique, "Passage en tir manuel")
	_clic(labo.commandes.zones.tour_5.get_center(), true)
	_verifier(labo.tour.definition.id == "railgun", "Sélection tactile du Railgun")
	_clic(Vector2(1830, 94))
	_clic(Vector2(1520, 92))
	_verifier(labo.rang == 2 and labo.specialise and labo.famille_id() == "A", "Spécialisation et deuxième apparence")
	_clic(Vector2(1447, 796))
	_verifier(labo.jeu.mobs.size() == 3, "Cibles à l’aller et au retour")
	_clic(Vector2(1240, 262))
	_verifier(labo.tour.shot_aim.y < 0 and labo.tour.shot_aim.x > 0, "Cible placée au clic")
	_touche(KEY_P)
	var temps: float = labo.jeu.time
	_touche(KEY_M)
	_verifier(labo.pause and labo.rang == 2 and not labo.specialise and is_equal_approx(labo.jeu.time, temps), "Comparaison en pause")
	_touche(KEY_M)
	_verifier(labo.rang == 2 and labo.specialise and not labo.automatique, "Retour au rang 3 spécialisé en manuel")
	labo._process(0.1)
	_verifier(labo.jeu.time == temps and labo.pause, "Pause")
	_touche(KEY_RIGHT)
	_verifier(is_equal_approx(labo.jeu.time, temps + GameSession.STEP), "Avance d'une image")
	_touche(KEY_LEFT)
	_verifier(is_equal_approx(labo.jeu.time, temps), "Retour d'une image")
	_clic(Vector2(788, 904))
	_verifier(labo.pause and absf(labo.progression() - 0.25) < 0.01, "Curseur au quart du tir")
	_touche(KEY_SPACE)
	_verifier(not labo.pause and labo.jeu.time == labo.tour.last_shot, "Déclenchement manuel")
	_touche(KEY_J)
	_clic(Vector2(1470, 985))
	_verifier(labo.jardin and labo.vitesse == 0, "Terrain clair et ralenti")
	_touche(KEY_9)
	_verifier(labo.tour.definition.id == "inhibitrice" and labo.jeu.mobs.size() == 4, "Neuvième modèle")
	_verifier(labo.modeles.size() == 9, "Neuf modèles au labo")
	_verifier(preload("res://content/styles/orbital.tres").towers.railgun.code == "D05", "Le thème partagé reste intact")

func _relecture() -> void:
	labo.automatique = false
	labo.mode = 1
	labo.choisir(6)
	for i in 4:
		labo.tirer()
		var id: int = labo.jeu.projectiles[-1].target.id
		var apres_impact: float = labo.jeu.projectiles[-1].duration + .1
		labo.examiner(0.16)
		_verifier(labo.jeu.projectiles.size() == 1 and labo.jeu.projectiles[0].target.id == id, "Même cible aléatoire sur la piste")
		labo.examiner(apres_impact / labo.duree)
		var point: Vector2 = labo.carte.effets.cometes.impacts[0].sol
		var temps: float = labo.jeu.time
		_touche(KEY_M)
		_verifier(labo.pause and labo.carte.effets.cometes.impacts[0].sol == point and
				is_equal_approx(temps, labo.jeu.time), "Même cible et même instant avec et sans spécialisation")
		_touche(KEY_M)
		labo.examiner(0.04)
		labo.examiner(apres_impact / labo.duree)
		_verifier(labo.carte.effets.cometes.impacts[0].sol == point, "Même point d'impact après rembobinage")
	labo.mode = 2
	labo.automatique = true
	labo.choisir(4)
	_avancer(floori((labo.tour.period - 0.09) / GameSession.STEP))
	var plan = labo.carte.effets.attaques.plan
	_verifier(not plan.fond._points.is_empty() and plan.accents._points.is_empty(), "Visée du Sniper sans iris avant le second tir")
	_avancer(10)
	_verifier(labo.tour.last_shot >= labo.tour.period, "Cadence automatique du Sniper")
	_touche(KEY_P)
	_touche(KEY_M)
	_verifier(labo.pause and labo.automatique and is_finite(labo.tour.cooldown), "Comparaison en tir automatique")

func _motifs_specialises() -> void:
	labo.automatique = false
	labo.mode = 1
	labo.famille = 0
	var fx = labo.carte.effets
	var plan = fx.attaques.plan
	for i in CityState.PLAYABLE_TOWERS.size():
		for etape in 4:
			var rang := mini(etape, 2)
			labo.rang = rang
			labo.specialise = etape == 3
			labo.choisir(i)
			var id: String = labo.tour.definition.id
			var contexte := "%s, rang %d" % [id, rang + 1]
			var instant := 0.15
			if labo.tour.definition.attack is SplashAttack:
				var vol = fx.cometes.vols.values()[0]
				_verifier(vol.ultime == labo.specialise, "Rang au départ du projectile • " + contexte)
				instant += vol.duree
			elif id == "givre":
				instant = 0.35
			labo.examiner(instant / labo.duree)
			var empreinte := PackedVector2Array()
			for lot in [plan.accents, plan.sol_v, fx.givre._aurores, fx.givre.vent.avant]:
				empreinte.append_array(lot._points)
			var tir_ordinaire: bool = labo.tour.specialization in [TowerRank.DOUBLE_SHOT,
					TowerRank.IMPALE, TowerRank.SKY_EYE, TowerRank.MAGNET]
			_verifier(empreinte.is_empty() == (not labo.specialise or tir_ordinaire), "Motifs du premier tir • " + contexte)
			if labo.specialise:
				var grains: PackedVector2Array = plan.grains._points.duplicate()
				var force: float = fx.actifs[0].force if tir_ordinaire else 0.0
				labo.comparer()
				if tir_ordinaire:
					_verifier(force == fx.actifs[0].force, "Même taille des effets qu’au rang 3 • " + contexte)
				labo.comparer()
				var retour := PackedVector2Array()
				for lot in [plan.accents, plan.sol_v, fx.givre._aurores, fx.givre.vent.avant]:
					retour.append_array(lot._points)
				_verifier(empreinte == retour and grains == plan.grains._points, "Retour à l'image exacte • " + contexte)
				_avancer(125)
				_verifier(plan.accents._points.is_empty() and plan.sol_v._points.is_empty()
						and fx.givre._aurores._points.is_empty(), "Extinction du rang 3 spécialisé • " + contexte)
				_verifier(fx.givre.vent.sol._points.is_empty() == (id != "givre"), "Seule la tempête persiste • " + contexte)

func _specialisations() -> void:
	labo.rang = labo.RANG_MAX
	labo.specialise = true
	labo.mode = 0
	labo.automatique = false
	_touche(KEY_1)
	var fx = labo.carte.effets
	var plan = fx.attaques.plan
	labo.examiner(0.12 / labo.duree)
	await process_frame
	_verifier(labo.tour.specialization == TowerRank.DOUBLE_SHOT and labo.mode == 1, "Tir double présenté sur un groupe")
	_verifier(labo.degats == 36 and plan.jets._points.size() == 8 and fx.actifs[0].seconde != fx.actifs[0].valeur
			and plan.jets._uv[0].x == 0 and plan.jets._uv[4].x == 0, "Deux tirs ordinaires vers deux cibles")
	var instant: float = labo.jeu.time
	_clic(labo.commandes.zones.specialisation_1.get_center(), true)
	await process_frame
	_verifier(labo.tour.specialization == TowerRank.TEAMWORK and labo.pause and is_equal_approx(labo.jeu.time, instant),
			"Comparaison tactile de Travail d’équipe sur la même image")
	_verifier(labo.degats == 54 and fx.actifs[0].rouge and plan.jets._points.size() == 4
			and plan.jets._uv[0].x < 0 and plan.lumieres._uv[0].x < 0 and plan.accents._points.is_empty(),
			"Travail d’équipe colore le faisceau et la lumière en rouge sur cible ralentie")
	var eclats: PackedVector2Array = plan.grains._points.duplicate()
	_clic(labo.commandes.zones.ralentir.get_center())
	_verifier(labo.degats == 36 and not fx.actifs[0].rouge and plan.jets._uv[0].x == 0
			and plan.grains._points == eclats, "Mêmes éclats, couleur ordinaire sans malus")
	_touche(KEY_R)
	_touche(KEY_M)
	_verifier(not labo.tour.specialization and labo.degats == 0, "Rang 3 sans spécialisation")
	_touche(KEY_M)
	_verifier(labo.degats == 54 and fx.actifs[0].rouge and is_equal_approx(labo.jeu.time, instant), "Retour au même tir renforcé")
	_touche(KEY_S)
	_clic(labo.commandes.zones.cible_0.get_center())
	_avancer(4)
	_verifier(labo.degats == 36 and not labo.tour.second_target and plan.jets._points.size() == 4, "Une seule frappe en solo")
	_touche(KEY_2)
	await process_frame
	_verifier(labo.tour.specialization == TowerRank.BLIZZARD and labo.jeu.mobs.size() == 4 and labo.degats == 15,
			"Tempête présentée sur tout le groupe")
	for mob: MobState in labo.jeu.mobs:
		_verifier(is_equal_approx(mob.slow, .43), "Chaque mannequin est dans le vent")
	labo.examiner(.31)
	instant = labo.jeu.time
	_clic(labo.commandes.zones.specialisation_1.get_center(), true)
	_verifier(labo.pause and is_equal_approx(labo.jeu.time, instant) and labo.tour.specialization == TowerRank.ICE_PRISON,
			"Comparaison du bloc au même instant")
	var cible: MobState = labo.jeu.mobs[0]
	_verifier(cible.species.id == "lampion" and cible.distance < labo.jeu.mobs[1].distance
			and labo.tour.target == cible, "La prison privilégie Lampion malgré l’avance des Pom")
	_verifier(fx.givre.vent.sol._points.is_empty() and fx.givre.souffles.size() == 1
			and labo.carte._creatures[cible.id]._bloc.visible and labo.jeu.mobs.size() == 4,
			"Un souffle de zone et un bloc de glace sur Lampion")
	for mob: MobState in labo.jeu.mobs:
		_verifier(mob.is_frozen(instant) == (mob == cible) and is_equal_approx(mob.slow, .43)
				and mob.last_hit == labo.tour.last_shot, "Toute la zone est touchée et ralentie, seul Lampion est gelé")
	labo.examiner(1.0 / labo.duree)
	_verifier(not cible.is_frozen(labo.jeu.time) and is_equal_approx(cible.slow, .43), "Le ralentissement persiste au dégel")
	labo.examiner(.30 / labo.duree)
	_verifier(labo.jeu.mobs[0].is_frozen(labo.jeu.time), "Bloc reconstitué au rembobinage")
	_clic(labo.commandes.zones.cible_2.get_center())
	cible = labo.jeu.mobs[0]
	var point := cible.position
	_avancer(32)
	_verifier(cible.position == point, "La cible mobile est immobilisée")
	var degel: float = cible.marks.ice_until
	var prochaine_prison: float = labo.tour.ability_ready_at
	_touche(KEY_SPACE)
	_verifier(labo.tour.last_shot == labo.jeu.time and cible.marks.ice_until == degel
			and labo.tour.ability_ready_at == prochaine_prison and fx.actifs.is_empty(),
			"Le tir manuel lance une onde sans réinitialiser la prison")
	point = cible.position
	_avancer(59)
	_verifier(cible.position != point, "La cible mobile repart après le dégel")
	labo.examiner(1.0)
	_verifier(not labo.jeu.mobs[0].is_frozen(labo.jeu.time) and is_equal_approx(labo.progression(), 1.0),
			"En manuel, le gel attend à la fin de la barre")
	_touche(KEY_SPACE)
	_verifier(labo.jeu.mobs[0].is_frozen(labo.jeu.time), "Le tir manuel utilise la prison rechargée")
	_touche(KEY_A)
	_clic(labo.commandes.zones.cible_1.get_center())
	cible = labo.jeu.mobs[0]
	var premier_tir: float = labo.tour.last_shot
	_avancer(70)
	_verifier(labo.tour.last_shot > premier_tir and not cible.is_frozen(labo.jeu.time)
			and fx.givre.souffles.size() == 1 and fx.actifs.is_empty(), "Deuxième onde sans nouveau bloc")
	_avancer(109)
	var dernier_tir: float = labo.tour.last_shot
	_verifier(dernier_tir > premier_tir + 2.0 and not cible.is_frozen(labo.jeu.time),
			"Troisième onde pendant la recharge du gel")
	_avancer(1)
	_verifier(cible.is_frozen(labo.jeu.time) and labo.tour.last_shot == dernier_tir
			and fx.actifs.size() == 1 and fx.actifs[0].nom == "gel",
			"Le gel stratégique revient à trois secondes, avant la quatrième onde")
	_touche(KEY_A)
	_touche(KEY_S)
	_touche(KEY_3)
	await process_frame
	_verifier(labo.tour.specialization == TowerRank.BLAZE and labo.commandes.zones.has("specialisation_0"), "Brasier de Comète")
	_clic(labo.commandes.zones.cible_0.get_center())
	labo.examiner(.6)
	_verifier(labo.degats == 150 and not plan.feu._points.is_empty(), "Impact et deux brûlures au sol")
	_touche(KEY_S)
	_verifier(labo.tour.specialization == TowerRank.FIRE_RING and labo.jeu.mobs.size() == 4
			and labo.jeu.projectiles.is_empty() and labo.degats == 103, "Le groupe a brûlé pendant 1,5 s")
	labo.examiner(1.0 / labo.duree)
	_verifier(labo.degats == 69 and not plan.feu._points.is_empty(), "Une seconde dans le cercle après rembobinage")
	_touche(KEY_SPACE)
	_verifier(not labo.pause and labo.degats == 0 and not plan.feu._points.is_empty(), "Rejouer dès l’instant zéro")
	_avancer(240)
	_verifier(labo.degats == 275 and fx.actifs.is_empty(), "Quatre secondes de feu sans impulsion")
	_avancer(1)
	_verifier(labo.degats > 0 and labo.degats < 4 and not plan.feu._points.is_empty(), "Nouvelle mesure sans couper le feu")
	_touche(KEY_S)
	_touche(KEY_5)
	_verifier(is_inf(labo.tour.radius) and labo.tour.aim.length() > labo.tour.normal_radius
			and labo.carte.scale.is_finite(), "Cible au-delà de la portée de base")
	_touche(KEY_S)
	_touche(KEY_SPACE)
	_verifier(labo.tour.kills == 2 and labo.degats == 145 and labo.tour.damage == 149, "Progression réelle du Sniper")
	labo.examiner(.2)
	labo.examiner(.1)
	_verifier(labo.tour.kills == 2, "Le rembobinage conserve les éliminations précédentes")
	_touche(KEY_R)
	_verifier(labo.tour.kills == 1 and labo.degats == 141, "Reprise du premier tir")
	_verifier(plan.jets._uv[0].x < 0 and plan.lumieres._uv[0].x < 0 and plan.accents._points.is_empty(),
			"Tableau de chasse colore le tir fatal dès la première élimination")
	# Le labo ajuste les PV pour que chaque tir tue. Laisser un PV au remplaçant.
	var remplaçant: MobState = labo.jeu.mobs[0]
	remplaçant.max_hp = labo.tour.damage + 1
	remplaçant.hp = remplaçant.max_hp
	labo.tour.cooldown = 0
	labo.jeu.step(GameSession.STEP)
	labo._afficher()
	_verifier(remplaçant.hp == 1 and labo.tour.kills == 1 and plan.jets._points.size() == 8 and plan.jets._uv[0].x < 0
			and plan.jets._uv[4].x == 0, "Le tir suivant reste bleu malgré la présence du tir fatal")
	_touche(KEY_S)
	_touche(KEY_9)
	labo.examiner(.28)
	_verifier(labo.jeu.towers[1].damage == 176 and labo.inverses == 0
			and is_finite(labo.jeu.towers[1].last_shot), "Renfort du Sniper voisin")
	_touche(KEY_R)
	_verifier(labo.jeu.towers[1].damage == 141 and is_finite(labo.jeu.towers[1].last_shot),
			"Tir sans transfert en l’absence de pouvoir à bloquer")
	_touche(KEY_S)
	_verifier(labo.inverses == 0 and not labo.jeu.towers[1], "Aucune inversion sans soin")
	_touche(KEY_R)
	_verifier(labo.inverses > 360, "Soin et régénération convertis")
	_touche(KEY_S)
	_touche(KEY_4)
	await process_frame
	_verifier(labo.tour.specialization == TowerRank.IMPALE and labo.jeu.mobs[0].marks.shells == 1
			and plan.jets._uv[0].x == 0, "Premier obus, tir ordinaire")
	_touche(KEY_SPACE)
	labo.examiner(.22)
	labo.examiner(.12)
	_verifier(labo.jeu.mobs[0].marks.shells == 2 and plan.jets._uv[0].x == 0 and plan.accents._points.is_empty(),
			"Deuxième obus, tir ordinaire après relecture")
	_touche(KEY_SPACE)
	labo.examiner(.15 / labo.duree)
	_verifier(not labo.jeu.mobs[0].marks.has("shells") and labo.degats == 668 and plan.jets._uv[0].x > 0
			and not plan.accents._points.is_empty(), "Troisième obus, tir du rang 3 spécialisé et détonation")
	_touche(KEY_S)
	_verifier(plan.jets._uv[0].x > 0 and not plan.accents._points.is_empty(), "Regroupement garde le tir du rang 3 spécialisé")
	labo.examiner(.70 / labo.duree)
	_verifier(labo.jeu.mobs.size() == 4 and labo.jeu.mobs[0].is_blocking(labo.jeu.time)
			and labo.jeu.mobs[1].distance < labo.jeu.mobs[0].distance, "Regroupement sur la piste")
	var arret: Vector2 = labo.jeu.mobs[0].position
	labo.examiner(.80 / labo.duree)
	_verifier(not labo.jeu.mobs[0].is_blocking(labo.jeu.time) and labo.jeu.mobs[0].position != arret,
			"La cible repart au bout de 0,75 s sur la piste")
	_touche(KEY_A)
	_avancer(90)
	var second_arret: Vector2 = labo.jeu.mobs[0].position
	_avancer(20)
	_verifier(labo.jeu.mobs[0].is_blocking(labo.jeu.time) and labo.jeu.mobs[0].position == second_arret,
			"Le tir automatique ne replace pas le groupe en plein arrêt")
	_touche(KEY_A)
	_touche(KEY_S)
	_touche(KEY_7)
	labo.examiner(.95 / labo.duree)
	_verifier(labo.degats == 90 and labo.soin_recu == 25, "Tir à travers le bouclier et soin réduit")
	_touche(KEY_S)
	labo.examiner(.51)
	var tapis: Dictionary = labo.jeu.active_abilities[0]
	_verifier(tapis.points.size() == 8 and tapis.index == 5, "Tapis en cours sur la piste")
	labo.examiner(.01)
	_verifier(labo.jeu.active_abilities[0].index == 0, "Rembobinage avant le premier impact")
	_touche(KEY_S)
	_touche(KEY_8)
	var ecart: float = labo.jeu.mobs[0].distance - labo.jeu.mobs[-1].distance
	labo.examiner((1.4 - GameSession.STEP) / labo.duree)
	_verifier(labo.jeu.active_abilities.size() == 1 and ecart > 200
			and labo.jeu.mobs[0].distance - labo.jeu.mobs[-1].distance < 1, "Regroupement juste avant l’explosion")
	labo.examiner(1.4 / labo.duree)
	_verifier(not labo.jeu.active_abilities and not fx.actifs.is_empty(), "Explosion après une seconde d’attraction")
	labo.examiner(.19)
	_verifier(not plan.sol._points.is_empty() and plan.sol_v._points.is_empty() and plan.accents._points.is_empty(),
			"Bombe magnétique conserve l’onde de base sans l’orage du rang 3 spécialisé")
	_touche(KEY_S)
	_verifier(not plan.sol_v._points.is_empty() and not plan.accents._points.is_empty(), "Court-circuit garde son orage")
	_verifier(labo.jeu.mobs[0].is_stunned(labo.jeu.time) and not labo.jeu.mobs[1].is_stunned(labo.jeu.time),
			"Seule Perline est étourdie")
	_touche(KEY_R)
	_verifier(not labo.jeu.mobs[0].is_stunned(labo.jeu.time), "Court-circuit sans bouclier")
	_touche(KEY_R)
	_touche(KEY_S)
	_touche(KEY_6)
	await process_frame
	_verifier(labo.tour.specialization == TowerRank.WALL_BOUNCE and labo.commandes.zones.has("specialisation_0")
			and labo.touches == 3 and labo.jeu.mobs[1].position.length() > labo.tour.radius,
			"Rebond mural et impacts au-delà du cercle de visée")
	labo.examiner(.22 / labo.duree)
	_verifier(plan.jets._points.size() == 8 and fx.actifs[0].trace.size() == 3, "Deux segments au contact du mur")
	_clic(labo.commandes.zones.specialisation_1.get_center(), true)
	_verifier(labo.tour.specialization == TowerRank.GUIDED_SHOT and labo.touches == 6 and labo.jeu.mobs.size() == 7
			and labo.jeu.mobs[-1].last_hit == -INF, "Tir guidé sur six mannequins, le septième reste hors du cercle")
	var trajet: PackedVector2Array = fx.actifs[0].trace
	var ruban: PackedVector2Array = plan.grains._points.duplicate()
	labo.examiner(.05 / labo.duree)
	labo.examiner(.22 / labo.duree)
	_verifier(trajet.size() > 40 and fx.actifs[0].trace == trajet and plan.grains._points == ruban,
			"Retour à l’image exacte sur les courbes du Railgun")
	_clic(Vector2(1190, 315))
	_verifier(labo.tour.rail.points[1].y < -150 and labo.tour.rail.points[1] == labo.jeu.mobs[0].position,
			"Déplacement de la tête du groupe le long de la courbe au clic")
	_touche(KEY_C)
	_touche(KEY_A)
	_avancer(ceili(labo.tour.period / GameSession.STEP) + 4)
	var mobile: PackedVector2Array = labo.tour.rail.points
	var heure: float = labo.tour.last_shot
	labo.examiner(.11)
	_verifier(labo.mode == 2 and heure > labo.tour.period and mobile == labo.tour.rail.points,
			"Relecture du deuxième tir mobile depuis la bonne position sur la voie")
	_touche(KEY_M)
	await process_frame
	_verifier(not labo.tour.rail and not labo.commandes.zones.has("specialisation_0"), "Tir droit au rang 3")
	_touche(KEY_M)
	_touche(KEY_S)

func _tir(i: int, famille: int, rang: int, specialise := false) -> void:
	labo.rang = rang
	labo.specialise = specialise
	labo.famille = famille
	labo.mode = famille % 3
	labo.choisir(i)
	var tour: TowerState = labo.tour
	var id := tour.definition.id
	var contexte := "%s %s, rang %d" % [id, labo.famille_id(), rang + 1]
	var fx = labo.carte.effets
	var plan = fx.attaques.plan
	var style: TowerSkin = labo.carte.skin.towers[id]
	_verifier((tour.specialization == TowerRank.FIRE_RING or tour.shot_aim != Vector2.ZERO)
			and style.resource_name == SkinCollection.FAMILIES[labo.famille_id()], "Pose • " + contexte)
	var depart := tour.position + style.shot_origin(tour.level, tour.shot_aim)
	_avancer(4)
	if tour.specialization == TowerRank.FIRE_RING:
		_verifier(fx.cometes.vols.is_empty() and fx.actifs.is_empty() and labo.degats > 0
				and not plan.feu._points.is_empty(), "Cercle permanent sans projectile • " + contexte)
		_avancer(90)
		_verifier(labo.degats == 108 and not plan.feu._points.is_empty(), "Le feu reste actif • " + contexte)
		labo.jeu._shop.sell(0, true)
		labo._afficher()
		_verifier(plan.feu._points.is_empty(), "Disparition immédiate à la revente • " + contexte)
	elif tour.definition.attack is SplashAttack:
		_verifier(fx.cometes.vols.size() == 1, "Un seul projectile • " + contexte)
		var vol = fx.cometes.vols.values()[0]
		_verifier(vol.depart.is_equal_approx(depart) and is_equal_approx(vol.rayon, tour.blast_radius), "Origine et rayon • " + contexte)
		var trace: PackedVector2Array = vol.points.duplicate()
		labo.jeu._shop.sell(0, true)
		_avancer(ceil(vol.duree / GameSession.STEP))
		_verifier(fx.cometes.impacts.size() == 1 and fx.cometes.vols.is_empty(), "Impact après revente • " + contexte)
		_verifier(vol.points.slice(0, trace.size()) == trace and vol.points[-1].is_equal_approx(vol.cible), "Historique conservé • " + contexte)
		_verifier(not plan.flammes._points.is_empty(), "Surface de l'impact • " + contexte)
		if tour.specialization == TowerRank.BLAZE:
			_avancer(108)
			_verifier(not plan.feu._points.is_empty() and fx.cometes.impacts.is_empty(), "Brasier après la déflagration")
	elif tour.definition.attack is DirectAttack:
		_verifier(fx.actifs[0].nom == "rayon" and fx.actifs[0].p.is_equal_approx(depart), "Départ du canon • " + contexte)
		var rayons := 2 if tour.specialization == TowerRank.DOUBLE_SHOT and labo.mode == 1 else 1
		_verifier(plan.jets._points.size() == rayons * 4 and not plan.grains._points.is_empty(), "Faisceaux et étincelles • " + contexte)
	elif tour.specialization == TowerRank.BLIZZARD:
		_verifier(fx.givre.vent.sol._points.size() == 4 and not fx.givre.vent.avant._points.is_empty()
				and fx.givre.souffles.is_empty(), "Rafales et neige continues • " + contexte)
	elif tour.specialization == TowerRank.ICE_PRISON:
		_verifier(fx.actifs.size() == 1 and fx.actifs[0].nom == "gel" and fx.actifs[0].p.is_equal_approx(depart)
				and labo.carte._creatures[tour.target.id]._bloc.visible and fx.givre.souffles.size() == 1,
				"Cristal du canon jusqu’au bloc et souffle de Givre • " + contexte)
	elif id == "givre":
		_avancer(14)
		_verifier(not fx.givre._cristaux._points.is_empty() and not fx.givre._flocons._points.is_empty(), "Prismes et neige • " + contexte)
	else:
		_verifier(fx.actifs[0].cibles.size() == labo.jeu.mobs.size(), "Cibles de l'onde • " + contexte)
		_verifier(plan.sol._points.size() == 4 and plan.sol.get_parent() == labo.carte.portee, "Onde sous les acteurs • " + contexte)
	for lot in [plan.sol, plan.feu, plan.jets, plan.fond, plan.flammes, plan.lumieres, plan.grains, plan.sol_v, plan.accents,
			fx.givre._aurores, fx.givre.vent.avant, fx.givre.vent.fond]:
		for point: Vector2 in lot._points:
			_verifier(point.is_finite(), "Coordonnée finie • " + contexte)
	_avancer(61)
	if tour.specialization in [TowerRank.TRANSFER, TowerRank.INVERSION]:
		_avancer(120)
	if tour.specialization in TowerRank.AUTO_COOLDOWNS:
		_avancer(150)
		_verifier(labo.jeu.active_abilities.is_empty(), "Fin de la capacité • " + contexte)
	if tour.specialization == TowerRank.ICE_PRISON:
		_verifier(not labo.carte._creatures[tour.target.id]._bloc.visible, "Disparition des éclats • " + contexte)
	_verifier(fx.actifs.is_empty() and fx.givre.souffles.is_empty() and fx.cometes.impacts.is_empty()
			and plan.sol._points.is_empty() and plan.feu._points.is_empty() and plan.grains._points.is_empty(), "Extinction • " + contexte)

func _jouer() -> void:
	labo = LABO.instantiate()
	root.add_child(labo)
	labo.set_process(false)
	await process_frame
	await process_frame
	_controles()
	_relecture()
	_motifs_specialises()
	await _specialisations()
	labo.automatique = false
	for famille in SkinCollection.FAMILIES.size():
		for i in CityState.PLAYABLE_TOWERS.size():
			for rang in 3:
				_tir(i, famille, rang)
			_tir(i, famille, 2, true)
			if labo.tour.specialization:
				_touche(KEY_S)
				_tir(i, famille, 2, true)
				_touche(KEY_S)
			await process_frame
	labo.queue_free()
	await process_frame
	print("Labo des attaques • 9 modèles, 7 familles, 3 rangs, 18 spécialisations et commandes • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
