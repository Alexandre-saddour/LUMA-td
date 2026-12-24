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
	_verifier(not ville.buy_model("comete", solde) and not ville.upgrade_model("givre", "cap", solde), "Technologie et modèle requis")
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

func _combat(carte: BoardLayout) -> void:
	for id in CityState.PLAYABLE_TOWERS:
		var ville := EQUILIBRE.ville_equipee()
		ville.factory[id] = {}
		var jeu := Simulation.new(EQUILIBRE.LEVEL, carte, Luma.campaign(), GoldWallet.new(10000), ville)
		_verifier(jeu.build(1, id), "Pose de " + id)
		var tour := jeu.towers[1]
		var base := tour.rank
		var combat := Combat.new(carte.route, MatchEvents.new())
		var cible := MobState.new(1, Species.new(), 1, 0, tour.position + Vector2(base.radius * 1.15, 0))
		combat.resolve(0, 1, [cible], [tour])
		_verifier(tour.last_shot == -INF, "Cible hors de portée • " + id)
		var avant := jeu.gold
		for stat in ["range", "speed"]:
			for i in 3:
				_verifier(ville.upgrade_model(id, stat, jeu.wallet), "Palier %d • %s" % [i + 1, stat])
			_verifier(not ville.upgrade_model(id, stat, jeu.wallet), "Quatrième palier refusé")
		_verifier(jeu.gold == avant - 1940, "Six paliers payés une seule fois")
		_verifier(is_equal_approx(tour.radius, base.radius * 1.18) and is_equal_approx(jeu.tower_radius(id, 0), tour.radius), "Portée et aperçu • " + id)
		combat.resolve(0, 2, [cible], [tour])
		_verifier(tour.last_shot == 2 and is_equal_approx(tour.cooldown, base.period / 1.3), "Portée et cadence réelles • " + id)
		_verifier(jeu.build(2, id) and jeu.towers[2].period == tour.period and jeu.towers[2].radius == tour.radius, "Tours futures")
		_verifier(jeu.improve(1) and jeu.improve(1) and not jeu.improve(1), "Plafond initial de 3")
		for plafond in [4, 5]:
			var prix := tour.definition.ranks[plafond - 1].cost
			avant = jeu.gold
			_verifier(ville.upgrade_model(id, "cap", jeu.wallet) and tour.level == plafond - 2, "Le plafond ne change pas le rang")
			var options := tour.specialization_choices
			var choix := options[0] if options else ""
			_verifier(jeu.improve(1, choix) and not jeu.improve(1) and tour.level == plafond - 1, "Niveau %d de %s" % [plafond, id])
			_verifier(jeu.gold == avant - CityState.UPGRADE_COST.cap[plafond - 4] - prix and jeu.towers[2].max_level == plafond, "Prix et plafond partagés par modèle")
		_verifier(not ville.upgrade_model(id, "cap", jeu.wallet) and not tour.next_rank, "Aucun niveau 6")
		_verifier(jeu.refund(1) == 10000 - jeu.gold - base.cost - 3075, "Les paliers d’usine sont exclus du prix de revente")
		_verifier(ville.module_slots(id) == 0, "Aucun emplacement de module au départ • " + id)
		var avant_modules := jeu.gold
		for emplacement in [1, 2]:
			_verifier(ville.upgrade_model(id, "modules", jeu.wallet) and ville.module_slots(id) == emplacement, "Emplacement %d de %s" % [emplacement, id])
		_verifier(not ville.upgrade_model(id, "modules", jeu.wallet) and ville.module_slots(id) == 2, "Deux emplacements au maximum • " + id)
		_verifier(jeu.gold == avant_modules - CityState.UPGRADE_COST.modules[0] - CityState.UPGRADE_COST.modules[1], "Coût des emplacements de modules • " + id)
		_verifier(jeu.refund(1) == 10000 - jeu.gold - base.cost - 3075 - CityState.UPGRADE_COST.modules[0] - CityState.UPGRADE_COST.modules[1], "Les emplacements de modules sont exclus de la revente")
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

func _catalogue(stockage: Preferences) -> void:
	var nouveaux := ["canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"]
	var niveau := JARDIN.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	var budget := 3355 - 95 - 1
	for id in nouveaux:
		budget += CityState.MODEL_COST[id]
	s.profile.wallet = GoldWallet.new(budget + 565)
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
	niveau.actualiser(0)
	_verifier(arbre.factory._assembly_elapsed == temps and arbre.factory._assembly_order == ordre and arbre.is_processing(), "Actualisation sans relancer l’assemblage")
	for id in nouveaux:
		_verifier(s.city.needs_research(id) and not s.buy_model(id), "Étude requise • " + id)
	_verifier(s.game.gold == budget and s.city.factory.is_empty(), "Aucun débit avant les recherches")
	_clic("tech_model_luciole")
	_clic("tech_model_givre")
	_verifier(arbre.factory.assembly_active() and arbre.factory._assembly_elapsed == 0.0 and arbre.factory._assembly_style.code == "D08", "Changement de modèle pendant l’assemblage")
	arbre._process(0.3)
	_clic("tech_model_givre")
	_verifier(is_equal_approx(arbre.factory._assembly_elapsed, 0.3) and arbre.is_processing(), "Sélection répétée sans interruption")
	arbre._process(1.0)
	_verifier(not arbre.factory.assembly_active() and arbre.factory._assembly_parts.is_empty() and not arbre.is_processing(), "Retour au portrait après assemblage")
	_verifier(arbre.factory._factory_arm_motion() == 0.0, "Bras revenus au repos")
	_verifier("tech_required" in niveau.hud.layout.menu_buttons("factory"), "Prérequis de Givre accessible")
	_clic("tech_required")
	_verifier(s.modal == "tech" and niveau.hud.research_tree.ui.selected_id == "CHI_02", "Lien direct vers la recherche manquante")
	_verifier(arbre.factory._assembly_style == null and not arbre.factory.assembly_active(), "Assemblage libéré en quittant l’usine")
	_clic("tech_page_factory")
	_verifier(s.modal == "factory" and niveau.hud.research_tree.factory.model == "givre", "Retour à l’usine par l’onglet")
	_verifier(not arbre.factory.assembly_active() and arbre.factory._assembly_style.code == "D08", "Modèle affiché immédiatement au retour dans l’usine")
	s.back()
	s.menu("tech")
	niveau.actualiser(0)
	for id in Research.TECH:
		if id == "ARM_01":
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
	for id in nouveaux:
		_clic("tech_model_" + id)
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
		var actions := layout.menu_buttons("factory")
		_verifier(commande not in actions and "tech_stat_range" in actions and ("improve_%s_range" % id in actions) == (s.game.gold >= s.city.upgrade_price(id, "range")), "Modèle améliorable • " + id)
		_verifier(s.city.can_build_tower(id) and s.game.level.tower(id) != null, "Modèle disponible • " + id)
		var lu := Luma.new_session()
		stockage.read(lu, "niveau_2")
		_verifier(lu.city.factory == s.city.factory and lu.wallet.balance == avant - CityState.MODEL_COST[id] and s.game.gold == avant - CityState.MODEL_COST[id], "Achat enregistré • " + id)
	_clic("back")
	_touche(KEY_ESCAPE)
	_verifier(s.game.gold == 0 and s.city.factory.size() == nouveaux.size() and layout.tower_count == 9 and layout.scrollable, "Six achats et neuf tours dans le bandeau")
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
	s.profile.city = EQUILIBRE.ville_equipee()
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	_combat(s.game.board)
	_verifier(s.game.build(1, "luciole") and s.game.build(2, "givre"), "Défense initiale")
	s.select_slot(1)
	s.improve()
	s.improve()
	_verifier(not s.upgrade_model("luciole", "cap"), "Achat impossible depuis la carte")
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
	_clic("tech_stat_cap")
	_clic("improve_luciole_cap")
	_clic("improve_luciole_cap")
	_verifier(not jardin.hud.layout.menu_buttons("factory").has("improve_luciole_cap"), "Bouton retiré au maximum")
	_clic("tech_stat_modules")
	_verifier(s.city.module_slots("luciole") == 0 and s.city.module_slots("givre") == 0, "Emplacements verrouillés avant achat")
	_clic("improve_luciole_modules")
	_verifier(s.city.module_slots("luciole") == 1 and s.city.module_slots("givre") == 0, "Premier emplacement de Luciole seul")
	_clic("improve_luciole_modules")
	_verifier(s.city.module_slots("luciole") == 2 and not jardin.hud.layout.menu_buttons("factory").has("improve_luciole_modules"), "Deuxième emplacement de Luciole au maximum")
	_verifier(s.game.towers[2].max_level == 3 and s.game.towers[2].period == s.game.towers[2].rank.period and s.city.module_slots("givre") == 0, "Givre reste indépendant")
	var lu := Luma.new_session()
	stockage.read(lu, "niveau_1")
	_verifier(lu.city.factory == s.city.factory and lu.wallet.balance == 4200, "Sauvegarde après chaque achat")
	_clic("back")
	_touche(KEY_ESCAPE)
	_touche(KEY_A)
	_touche(KEY_A)
	_verifier(s.modal == "specialization" and s.selected.level == 3 and s.game.gold == 4000, "Ouverture sans débit au niveau 4")
	_touche(KEY_ESCAPE)
	_verifier(s.modal.is_empty() and not s.selected.specialization and s.game.gold == 4000, "Annulation sans achat")
	_touche(KEY_A)
	_touche(KEY_RIGHT)
	_touche(KEY_ENTER)
	_verifier(s.modal.is_empty() and s.selected.specialization == TowerRank.TEAMWORK and s.game.gold == 3730, "Travail d’équipe au clavier")
	_verifier(s.selected.level == 4 and jardin.carte.acteurs.get_child(0).rang.get_child_count() == 5, "Cinq étoiles en jeu")
	_touche(KEY_A)
	_clic("specialize_a")
	_verifier(s.selected.specialization == TowerRank.TEAMWORK and s.game.gold == 3730, "Tir double verrouillé")
	_clic("close")
	_verifier(s.game.build(3, "luciole"), "Seconde Luciole")
	s.select_slot(3)
	for i in 4:
		_touche(KEY_A)
	_clic("specialize_a", true)
	_verifier(s.modal.is_empty() and s.selected.specialization == TowerRank.DOUBLE_SHOT, "Tir double au toucher")
	var reprise := Luma.new_session()
	stockage.read(reprise, "niveau_1")
	_verifier(stockage.resume(reprise, s.game.level, s.game.board, stockage.active_run())
			and reprise.game.towers[1].specialization == TowerRank.TEAMWORK
			and reprise.game.towers[3].specialization == TowerRank.DOUBLE_SHOT
			and reprise.game.gold == 2950, "Achat et deux choix enregistrés immédiatement")
	_touche(KEY_SPACE)
	_touche(KEY_P)
	_touche(KEY_C)
	s.menu("factory")
	_verifier(s.modal == "pause" and not s.upgrade_model("luciole", "range"), "Usine fermée en cours de vague, même en pause")
	lu.start(preload("res://content/levels/bois.tres"), s.game.board)
	_verifier(lu.game.build(1, "luciole") and lu.game.towers[1].max_level == 5, "Plafond rechargé sur une autre carte")
	_verifier(is_equal_approx(lu.game.towers[1].radius, lu.game.towers[1].rank.radius * 1.06), "Portée conservée")
	_verifier(stockage.reset_progress() == OK, "Réinitialisation")
	stockage.read(lu, "niveau_1")
	_verifier(lu.city.factory.is_empty() and not lu.city.can_build_tower("givre"), "Effacement durable de l’usine")
	jardin.queue_free()
	await process_frame
	await _catalogue(stockage)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Usine • 9 modèles, 90 paliers, cinq rangs • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
