extends SceneTree
## Achats à l’usine, effet des paliers sur le combat et conservation entre les cartes.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const EQUILIBRE := preload("res://tests/balance.gd")
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _achats() -> void:
	var ville := CityState.new(Luma.campaign())
	var solde := GoldWallet.new(1584)
	_verifier(ville.can_build_tower("luciole") and not ville.upgrade_model("luciole", "range", solde), "Luciole seule au départ")
	_verifier(ville.build("technologie", solde) and ville.research.learn("CHI_04", solde), "Cryogénie au Centre")
	_verifier(ville.needs_research("givre") and ville.research.learn("CHI_02", solde), "Dispersion des fluides complète Givre")
	_verifier(not ville.buy_model("givre", solde) and not ville.can_build_tower("givre"), "Usine requise")
	_verifier(not ville.build("usine", solde) and not ville.build("port-10", solde) and solde.balance == 1194, "Usine bloquée sans débit")
	_verifier(ville.research.learn("ARM_01", solde), "Étude pour reconstruire l’Usine")
	_verifier(ville.build("usine", solde) and solde.balance == 814, "Construction de l’usine")
	_verifier(not ville.buy_model("inconnu", solde) and not ville.buy_model("luciole", solde), "Modèle invalide ou déjà disponible")
	_verifier(not ville.buy_model("comete", solde) and not ville.upgrade_model("givre", "specialization", solde), "Technologie et modèle requis")
	_verifier(ville.buy_model("givre", solde) and not ville.buy_model("givre", solde) and solde.balance == 454, "Un seul achat de Givre")
	_verifier(not ville.upgrade_model("givre", "inconnu", solde) and ville.upgrade_model("givre", "range", solde), "Palier valide")
	_verifier(not ville.upgrade_model("givre", "range", solde) and solde.balance == 319, "Pas de découvert")
	solde.credit(1)
	_verifier(ville.upgrade_model("givre", "range", solde) and solde.balance == 0, "Achat avec le solde exact")
	var donnees := {"givre": {"range": 7, "speed": -3, "cap": "5", "modules": 4}, "comete": {}, "inconnu": {}}
	ville.restore(PackedStringArray(["usine", "technologie"]), PackedStringArray(["givre"]), donnees)
	_verifier(ville.factory == {"givre": {"range": 3, "modules": 2}} and ville.module_slots("givre") == 2 and ville.module_slots("luciole") == 0, "Filtrage des valeurs incorrectes et des modèles sans technologie")
	ville.restore(PackedStringArray(["usine", "technologie"]), PackedStringArray(["givre"]))
	_verifier(ville.factory.is_empty() and not ville.can_build_tower("givre"), "Sauvegarde antérieure à l’usine")
	ville.restore(PackedStringArray(["usine", "technologie"]), null, {"luciole": {"cap": 1}, "givre": {"cap": 2}})
	_verifier(ville.factory == {"luciole": {"specialization": 1}, "givre": {"specialization": 1}},
			"Les anciens paliers débloquent les branches sans conserver le plafond")
	ville.restore(PackedStringArray(["usine", "technologie"]), null, {"luciole": {"modules": 1}})
	ville.research.restore_collection({}, null, PackedStringArray(["M100"]))
	solde.credit(360)
	_verifier(ville.research.owns("M100") and not ville.upgrade_model("luciole", "modules", solde)
			and ville.module_slots("luciole") == 1 and solde.balance == 360, "Ancien emplacement conservé, deuxième bloqué sans Atelier")

func _ville_avec_module() -> CityState:
	var ville := EQUILIBRE.ville_equipee()
	var fonds := GoldWallet.new(1000)
	_verifier(ville.research.learn("ARM_07", fonds) and ville.build("atelier", fonds)
			and ville.research.learn("M100", fonds), "Premier module fabriqué sans emplacement")
	return ville

func _combat(carte: BoardLayout) -> void:
	for id in CityState.PLAYABLE_TOWERS:
		var ville := _ville_avec_module()
		ville.factory[id] = {}
		var jeu := Simulation.new(EQUILIBRE.LEVEL, carte, Luma.campaign(), GoldWallet.new(10000), ville)
		_verifier(jeu.build(1, id), "Pose de " + id)
		var tour := jeu.towers[1]
		var base := tour.rank
		var combat := Combat.new(carte.route, MatchEvents.new())
		var artillerie: bool = id == "artillerie"
		var distance := 10000.0 if artillerie else base.radius * 1.15
		var cible := MobState.new(1, Species.new(), 1, 0, tour.position + Vector2(distance, 0))
		combat.resolve(0, 1, [cible], [tour])
		if artillerie:
			_verifier(is_inf(tour.radius) and is_inf(jeu.tower_radius(id, 0)) and tour.last_shot == 1
					and combat.projectiles.size() == 1 and combat.projectiles[0].radius == base.blast
					and is_finite(combat.projectiles[0].reach), "Artillerie atteint 10 000 unités dès la pose")
			tour.cooldown = 0
		else:
			_verifier(tour.last_shot == -INF, "Cible hors de portée • " + id)
		var avant := jeu.gold
		for stat in ["range", "speed"]:
			for i in 3:
				_verifier(ville.upgrade_model(id, stat, jeu.wallet), "Palier %d • %s" % [i + 1, stat])
			_verifier(not ville.upgrade_model(id, stat, jeu.wallet), "Quatrième palier refusé")
		_verifier(jeu.gold == avant - 1940, "Six paliers payés une seule fois")
		combat.resolve(0, 2, [cible], [tour])
		if artillerie:
			_verifier(is_inf(tour.radius) and is_inf(jeu.tower_radius(id, 0)) and combat.projectiles.size() == 2
					and is_equal_approx(combat.projectiles[1].radius, base.blast * 1.18)
					and combat.projectiles[0].radius == base.blast, "L’Usine élargit les prochains obus de 18 %")
		else:
			_verifier(is_equal_approx(tour.radius, base.radius * 1.18) and is_equal_approx(jeu.tower_radius(id, 0), tour.radius), "Portée et aperçu • " + id)
		_verifier(tour.last_shot == 2 and is_equal_approx(tour.cooldown, base.period / 1.3), "Portée et cadence réelles • " + id)
		_verifier(jeu.build(2, id) and jeu.towers[2].period == tour.period and jeu.towers[2].radius == tour.radius, "Tours futures")
		_verifier(jeu.improve(1) and jeu.improve(1) and not jeu.improve(1), "Plafond initial de 3")
		var rang_initial := tour.rank
		var degats := tour.damage
		var rayon := tour.normal_radius
		var explosion := tour.blast_radius
		var periode := tour.period
		var branches := rang_initial.specializations
		avant = jeu.gold
		_verifier(tour.definition.ranks.size() == 3 and branches.size() == 2 and tour.specialization_locked
				and not tour.specialization_choices and not jeu.improve(1, branches[0]), "Spécialisation bloquée • " + id)
		_verifier(not ville.upgrade_model(id, "cap", jeu.wallet) and jeu.gold == avant, "Ancien plafond retiré")
		_verifier(ville.upgrade_model(id, "specialization", jeu.wallet) and not ville.upgrade_model(id, "specialization", jeu.wallet)
				and jeu.gold == avant - 385 and tour.can_specialize and not jeu.towers[2].specialization_choices,
				"Déblocage unique pour le modèle, à partir du niveau 3 • " + id)
		_verifier(tour.damage == degats and jeu.towers[2].damage == base.damage and not tour.next_rank
				and tour.max_level == 3 and jeu.towers[2].max_level == 3, "Aucun bonus de dégâts ni de niveau • " + id)
		var prix := rang_initial.specialization_cost
		_verifier(prix > 0 and tour.upgrade_cost == prix and not jeu.improve(1) and jeu.improve(1, branches[0])
				and jeu.gold == avant - 385 - prix and not tour.can_specialize, "Paiement distinct par tour • " + id)
		_verifier(tour.rank == rang_initial and tour.level == 2 and tour.damage == degats
				and tour.period == periode and tour.normal_radius == rayon and tour.blast_radius == explosion,
				"La spécialisation conserve les caractéristiques du niveau 3 • " + id)
		if artillerie:
			for i in 3:
				var rang := tour.definition.ranks[i]
				_verifier(rang.damage == [36, 58, 90][i] and rang.period == 2.0
						and is_inf(rang.radius), "Artillerie • rang %d" % (i + 1))
			_verifier(tour.paid == 960 and tour.rank.damage == 90 and tour.rank.period == 2.0 and tour.rank.blast == 100
					and is_inf(tour.radius) and tour.damage == 90 and is_equal_approx(tour.period, 2.0 / 1.30)
					and is_equal_approx(tour.blast_radius, 118.0), "Artillerie de rang 3 avant et après amélioration")
			tour.specialization = TowerRank.CARPET
			cible.place(carte.route, 200)
			combat.resolve(0, 3, [cible], [tour])
			_verifier(combat.abilities.casts.size() == 1 and is_equal_approx(combat.abilities.casts[0].radius, 118.0),
					"Le Tapis de bombes profite du rayon d’explosion de l’Usine")
		_verifier(not jeu.improve(1) and not tour.next_rank, "Aucun niveau 4")
		_verifier(jeu.refund(1) == 10000 - jeu.gold - base.cost - 2325, "Les paliers d’usine sont exclus du prix de revente")
		_verifier(ville.module_slots(id) == 0, "Aucun emplacement de module au départ • " + id)
		var avant_modules := jeu.gold
		for emplacement in [1, 2]:
			_verifier(ville.upgrade_model(id, "modules", jeu.wallet) and ville.module_slots(id) == emplacement, "Emplacement %d de %s" % [emplacement, id])
		_verifier(not ville.upgrade_model(id, "modules", jeu.wallet) and ville.module_slots(id) == 2, "Deux emplacements au maximum • " + id)
		_verifier(jeu.gold == avant_modules - CityState.UPGRADE_COST.modules[0] - CityState.UPGRADE_COST.modules[1], "Coût des emplacements de modules • " + id)
		_verifier(jeu.refund(1) == 10000 - jeu.gold - base.cost - 2325 - CityState.UPGRADE_COST.modules[0] - CityState.UPGRADE_COST.modules[1], "Les emplacements de modules sont exclus de la revente")
		var autre_ville := EQUILIBRE.ville_equipee()
		autre_ville.factory[id] = {}
		var autre := Simulation.new(EQUILIBRE.LEVEL, carte, Luma.campaign(), GoldWallet.new(200), autre_ville)
		_verifier(autre.build(1, id) and autre.towers[1].radius == base.radius and autre.towers[1].max_level == 3, "Autre profil intact")

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(action: String, tactile := false) -> void:
	var zone: Rect2 = current_scene.hud.layout.menu_buttons(current_scene.session.modal)[action]
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = presse
		event.position = zone.get_center()
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _assemblage() -> void:
	var arbre: ResearchTree = current_scene.hud.research_tree
	_clic("tech_model_givre")
	_verifier(arbre.factory.assembly_active() and arbre.factory._assembly_style.code == "D08", "Assemblage au changement de modèle")
	_verifier(arbre.factory._assembly_ease(0.0) == 0.0 and arbre.factory._assembly_ease(0.70) > 1.0
			and arbre.factory._assembly_ease(1.0) == 1.0, "Rebond puis emboîtement exact")
	_verifier(arbre.factory._factory_arm_motion() == 0.0, "Bras au repos au départ")
	var demi_cycle := arbre.factory._assembly_duration / 6.0
	for i in range(1, 6):
		arbre._process(demi_cycle)
		var attendu := 1.0 if i % 2 else 0.0
		_verifier(is_equal_approx(arbre.factory._factory_arm_motion(), attendu), "Aller-retour régulier des bras")
	var mouvement := arbre.factory._factory_arm_motion()
	arbre.factory._assembly_order.reverse()
	_verifier(is_equal_approx(mouvement, 1.0) and arbre.factory._factory_arm_motion() == mouvement,
		"Mouvement indépendant de l’ordre des pièces")
	arbre.factory._assembly_order.reverse()
	var temps := arbre.factory._assembly_elapsed
	var ordre := arbre.factory._assembly_order.duplicate()
	for i in range(1, ordre.size()):
		var arrivee := arbre.factory._assembly_piece_start(i - 1) + FactoryList.ASSEMBLY_PIECE_TIME
		_verifier(arrivee < arbre.factory._assembly_piece_start(i), "Une pièce à la fois")
	current_scene.actualiser(0)
	_verifier(arbre.factory._assembly_elapsed == temps and arbre.factory._assembly_order == ordre and arbre.is_processing(), "Actualisation sans relancer l’assemblage")
	_clic("tech_model_luciole")
	_clic("tech_model_givre")
	_verifier(arbre.factory.assembly_active() and arbre.factory._assembly_elapsed == 0.0 and arbre.factory._assembly_style.code == "D08", "Changement de modèle pendant l’assemblage")
	arbre._process(0.3)
	_clic("tech_model_sniper")
	_verifier(is_equal_approx(arbre.factory._assembly_elapsed, 0.3) and arbre.factory._assembly_style.code == "D08",
			"Consultation sans interrompre l’assemblage de Givre")
	_clic("tech_model_givre")
	_verifier(is_equal_approx(arbre.factory._assembly_elapsed, 0.3) and arbre.is_processing(), "Sélection répétée sans interruption")
	arbre._process(1.0)
	_verifier(not arbre.factory.assembly_active() and arbre.factory._assembly_parts.is_empty() and not arbre.is_processing(), "Retour au portrait après assemblage")
	_verifier(arbre.factory._factory_arm_motion() == 0.0, "Bras revenus au repos")

	_clic("tech_model_artillerie", true)
	_verifier(arbre.factory.model == "artillerie" and arbre.factory.displayed_model == "givre"
			and arbre.factory._assembly_style.code == "D08" and not arbre.factory.assembly_active(),
			"Une tour verrouillée laisse Givre sur le socle au toucher")
	_clic("tech_model_luciole")

func _catalogue(stockage: Preferences) -> void:
	var nouveaux := ["canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"]
	var niveau := JARDIN.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	var budget := 3355 - 95 - 1
	for id in nouveaux:
		budget += CityState.MODEL_COST[id]
	s.profile.wallet = GoldWallet.new(budget + 565 + 235)
	s.sound = false
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	await process_frame
	s.menu("city")
	s.build_in_city("technologie")
	s.menu("tech")
	_verifier(s.research("ARM_01"), "Déblocage de l’Usine")
	s.back()
	s.build_in_city("usine")
	s.menu("factory")
	niveau.actualiser(0)
	var arbre: ResearchTree = niveau.hud.research_tree
	_verifier(not arbre.factory.assembly_active() and arbre.factory._assembly_style.code == "D01"
			and arbre.factory._assembly_parts.is_empty() and not arbre.is_processing(), "Luciole affichée immédiatement à l’ouverture")
	_verifier("tech_stat_modules" not in arbre._areas and arbre.factory.available_stats() == ["range", "speed", "specialization"], "Trois améliorations avant la découverte")
	_verifier(niveau.hud.layout.factory_cards.size() == 8 and "tech_model_inhibitrice" not in arbre._areas, "Huit modèles avant le Laboratoire")
	_clic("tech_prev")
	_verifier(arbre.factory.model == "iem", "La navigation ignore la Tour inhibitrice")
	_clic("tech_next_item")
	_clic("tech_model_givre")
	_verifier("tech_required" in arbre._areas and "tech_link_CHI_02" in arbre._areas, "Givre accessible sans Laboratoire")
	_clic("tech_model_luciole")
	_clic("back")
	_verifier(not s.build_in_city("genetique") and not s.city.site_visible("port-14"), "L’Usine seule ne révèle pas le Laboratoire")
	s.profile.record_stars("niveau_3", 1)
	s.menu("tech")
	_verifier(s.research("ARM_07"), "Assemblage modulaire")
	s.back()
	_verifier(s.build_in_city("genetique"), "Réparation du Laboratoire")
	s.menu("factory")
	niveau.actualiser(0.0)
	_verifier("tech_model_inhibitrice" in arbre._areas, "Tour inhibitrice visible après réparation du Laboratoire")
	_clic("tech_stat_modules")
	_verifier("improve_luciole_modules" not in arbre._areas and not s.upgrade_model("luciole", "modules")
			and s.game.gold == budget - Research.TECH.ARM_07.gold, "Aucun achat d’emplacement sans Atelier")
	_clic("tech_stat_range")
	_verifier("improve_luciole_range" in arbre._areas, "Les autres améliorations restent disponibles")
	_verifier("tech_expand" not in arbre._areas and not arbre.ui.expanded, "Bouton d’agrandissement absent de l’Usine")
	_clic("tech_model_givre")
	_verifier(not arbre.ui.expanded and arbre.factory.model == "givre" and arbre.factory.displayed_model == "luciole"
			and not arbre.factory.assembly_active() and arbre.factory._assembly_style.code == "D01",
			"Consulter Givre conserve Luciole sur le socle")
	_verifier(arbre.sheet.description.is_empty() and "tech_stat_range" not in arbre._areas
			and "improve_luciole_range" not in arbre._areas and "model_givre" not in arbre._areas
			and "tech_link_CHI_02" in arbre._areas and "tech_link_CHI_04" in arbre._areas,
			"Seuls les prérequis sont accessibles sur la fiche verrouillée")
	_verifier("tech_catalog" not in arbre._areas, "Bouton catalogue absent de l’Usine")
	_clic("tech_model_sniper")
	_verifier(arbre.factory.model == "sniper" and arbre.factory.displayed_model == "luciole"
			and "tech_link_ARM_04" in arbre._areas and not arbre.factory.assembly_active(),
			"La sélection à l’Usine respecte le verrouillage")
	_clic("tech_model_givre")
	for id in nouveaux:
		_verifier(s.city.needs_research(id) and not s.buy_model(id), "Étude requise • " + id)
	_verifier(s.game.gold == budget - Research.TECH.ARM_07.gold and s.city.factory.is_empty(), "Aucun débit avant les recherches")
	_verifier("tech_required" in niveau.hud.layout.menu_buttons("factory"), "Prérequis de Givre accessible")
	_clic("tech_required")
	_verifier(s.modal == "tech" and niveau.hud.research_tree.ui.selected_id == "CHI_02", "Lien direct vers la recherche manquante")
	_verifier(arbre.factory._assembly_style == null and not arbre.factory.assembly_active(), "Assemblage libéré en quittant l’usine")
	_clic("tech_page_factory")
	_verifier(s.modal == "factory" and niveau.hud.research_tree.factory.model == "givre", "Retour à l’usine par l’onglet")
	_verifier(not arbre.factory.assembly_active() and arbre.factory._assembly_style.code == "D01", "Luciole reste affichée au retour dans l’usine")
	s.back()
	s.menu("tech")
	niveau.actualiser(0)
	for id in Research.TECH:
		if id in ["ARM_01", "ARM_07"]:
			continue
		_verifier(s.research(id), "Étude • " + id)
	s.back()
	s.menu("factory")
	niveau.actualiser(0)
	var layout: HudLayout = niveau.hud.layout
	_verifier(layout.factory_cards.size() == Research.CATALOG.size() and layout.factory_cards.has_all(Research.CATALOG), "Tout le catalogue visible à l’usine")
	_clic("tech_model_artillerie")
	_clic("tech_next_item")
	_verifier(niveau.hud.research_tree.factory.model == "iem", "Navigation directe de l’Artillerie à la Tour IEM")
	_verifier(Research.CATALOG.filter(s.city.owns_model) == ["luciole"], "Les recherches seules ne révèlent pas les portraits")
	for id in nouveaux:
		var precedente := arbre.factory.displayed_model
		_clic("tech_model_" + id)
		_verifier(arbre.factory.displayed_model == precedente and arbre.sheet.description.is_empty(),
				"Modèle encore masqué avant achat • " + id)
		var commande: String = "model_" + id
		if id == "inhibitrice":
			_verifier(commande not in layout.menu_buttons("factory") and s.game.gold == 224 and not s.city.owns_model(id), "Il manque une pièce")
			s.wallet.credit(1)
			niveau.actualiser(0)
		_verifier(commande in layout.menu_buttons("factory"), "Fiche achetable • " + id)
		if commande not in layout.menu_buttons("factory"):
			continue
		var avant := s.game.gold
		_clic(commande)
		_verifier(s.city.owns_model(id) and not s.buy_model(id), "Achat unique • " + id)
		_verifier(arbre.factory.displayed_model == id and arbre.factory.assembly_active()
				and s.city.owns_model(id) and not arbre.sheet.description.is_empty(),
				"Portrait, assemblage et description dès l’achat • " + id)
		var actions := layout.menu_buttons("factory")
		_verifier(commande not in actions and "tech_stat_range" in actions and ("improve_%s_range" % id in actions) == (s.game.gold >= s.city.upgrade_price(id, "range")), "Modèle améliorable • " + id)
		_verifier(s.city.can_build_tower(id) and s.game.level.tower(id) != null, "Modèle disponible • " + id)
		var lu := Luma.new_session()
		stockage.read(lu, "niveau_2")
		_verifier(lu.city.factory == s.city.factory and lu.wallet.balance == avant - CityState.MODEL_COST[id] and s.game.gold == avant - CityState.MODEL_COST[id], "Achat enregistré • " + id)
	_clic("back")
	_touche(KEY_ESCAPE)
	_verifier(s.game.gold == 0 and s.city.factory.size() == nouveaux.size() and layout.tower_count == 9
			and layout.cards.size() == 9 and not layout.scrollable, "Six achats et neuf tours visibles ensemble")
	niveau.queue_free()
	await process_frame
	_verifier(stockage.reset_progress() == OK, "Réinitialisation des modèles")
	var vide := Luma.new_session()
	stockage.read(vide, "niveau_1")
	_verifier(vide.city.factory.is_empty(), "Nouvelle partie sans modèle acheté")

func _jouer() -> void:
	_achats()
	var fichier := "user://usine_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(fichier)
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	var s: GameSession = jardin.session
	var cout_modules: int = CityState.UPGRADE_COST.modules[0] + CityState.UPGRADE_COST.modules[1]
	s.profile.wallet = GoldWallet.new(6000 + cout_modules)
	s.sound = false
	s.profile.city = _ville_avec_module()
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	_combat(s.game.board)
	_verifier(s.game.build(1, "luciole") and s.game.build(2, "givre"), "Défense initiale")
	s.select_slot(1)
	s.improve()
	s.improve()
	_verifier(not s.upgrade_model("luciole", "specialization"), "Achat impossible depuis la carte")
	_touche(KEY_C)
	for i in 10:
		_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(s.modal == "factory", "Usine accessible au clavier")
	for i in jardin.hud.layout.menu_buttons("factory").size() + 1:
		if jardin.hud.hover == "improve_luciole_range":
			break
		_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(s.modal == "factory" and s.city.upgrade_level("luciole", "range") == 1, "Portée de Luciole au clavier")
	_clic("tech_stat_speed")
	_clic("improve_luciole_speed")
	_clic("tech_stat_specialization")
	_clic("improve_luciole_specialization")
	_verifier(not jardin.hud.layout.menu_buttons("factory").has("improve_luciole_specialization"), "Bouton retiré au maximum")
	_clic("tech_stat_modules")
	_verifier(s.city.module_slots("luciole") == 0 and s.city.module_slots("givre") == 0, "Emplacements verrouillés avant achat")
	_clic("improve_luciole_modules")
	_verifier(s.city.module_slots("luciole") == 1 and s.city.module_slots("givre") == 0, "Premier emplacement de Luciole seul")
	_clic("improve_luciole_modules")
	_verifier(s.city.module_slots("luciole") == 2 and not jardin.hud.layout.menu_buttons("factory").has("improve_luciole_modules"), "Deuxième emplacement de Luciole au maximum")
	_verifier(s.game.towers[2].max_level == 3 and s.game.towers[2].period == s.game.towers[2].rank.period and s.city.module_slots("givre") == 0, "Givre reste indépendant")
	var lu := Luma.new_session()
	stockage.read(lu, "niveau_1")
	_verifier(lu.city.factory == s.city.factory and lu.wallet.balance == 4950, "Sauvegarde après chaque achat")
	_assemblage()
	_clic("back")
	_touche(KEY_ESCAPE)
	_touche(KEY_A)
	_verifier(s.modal == "specialization" and s.selected.level == 2 and s.game.gold == 4950, "Ouverture sans débit au niveau 3")
	_touche(KEY_ESCAPE)
	_verifier(s.modal.is_empty() and not s.selected.specialization and s.game.gold == 4950, "Annulation sans achat")
	_touche(KEY_A)
	_touche(KEY_RIGHT)
	_touche(KEY_ENTER)
	_verifier(s.modal.is_empty() and s.selected.specialization == TowerRank.TEAMWORK and s.game.gold == 4680, "Travail d’équipe au clavier")
	_verifier(s.selected.level == 2 and jardin.carte.acteurs.get_child(0).rang.get_child_count() == 3, "Trois étoiles en jeu")
	_touche(KEY_A)
	_clic("specialize_a")
	_verifier(s.selected.specialization == TowerRank.TEAMWORK and s.game.gold == 4680, "Tir double verrouillé")
	_clic("close")
	_verifier(s.game.build(3, "luciole"), "Seconde Luciole")
	s.select_slot(3)
	for i in 3:
		_touche(KEY_A)
	_clic("specialize_a", true)
	_verifier(s.modal.is_empty() and s.selected.specialization == TowerRank.DOUBLE_SHOT, "Tir double au toucher")
	var reprise := Luma.new_session()
	stockage.read(reprise, "niveau_1")
	_verifier(stockage.resume(reprise, s.game.level, s.game.board, stockage.active_run())
			and reprise.game.towers[1].specialization == TowerRank.TEAMWORK
			and reprise.game.towers[3].specialization == TowerRank.DOUBLE_SHOT
			and reprise.game.gold == 4100, "Achat et deux choix enregistrés immédiatement")
	_touche(KEY_SPACE)
	_touche(KEY_P)
	_touche(KEY_C)
	s.menu("factory")
	_verifier(s.modal == "pause" and not s.upgrade_model("luciole", "range"), "Usine fermée en cours de vague, même en pause")
	lu.start(preload("res://content/levels/bois.tres"), s.game.board)
	_verifier(lu.game.build(1, "luciole") and lu.game.towers[1].max_level == 3 and lu.city.specializations_unlocked("luciole"), "Spécialisations rechargées sur une autre carte")
	_verifier(is_equal_approx(lu.game.towers[1].radius, lu.game.towers[1].rank.radius * 1.06), "Portée conservée")
	_verifier(stockage.reset_progress() == OK, "Réinitialisation")
	stockage.read(lu, "niveau_1")
	_verifier(lu.city.factory.is_empty() and not lu.city.can_build_tower("givre"), "Effacement durable de l’usine")
	jardin.queue_free()
	await process_frame
	await _catalogue(stockage)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Usine • 9 modèles, 81 paliers, trois rangs • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
