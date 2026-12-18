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
	var ville := CityState.new()
	var solde := GoldWallet.new(34)
	_verifier(ville.can_build_tower("luciole") and not ville.upgrade_model("luciole", "range", solde), "Luciole seule au départ")
	_verifier(ville.build("technologie", solde) and ville.research.learn("CHI_04", solde), "Cryogénie au Centre")
	_verifier(ville.needs_research("givre") and ville.research.learn("CHI_02", solde), "Dispersion des fluides complète Givre")
	_verifier(not ville.buy_model("givre", solde) and not ville.can_build_tower("givre"), "Usine requise")
	_verifier(not ville.build("usine", solde) and not ville.build("port-10", solde) and solde.balance == 31, "Usine bloquée sans débit")
	_verifier(ville.research.learn("ARM_01", solde), "Étude pour reconstruire l’Usine")
	_verifier(ville.build("usine", solde) and solde.balance == 29, "Construction de l’usine")
	_verifier(not ville.buy_model("inconnu", solde) and not ville.buy_model("luciole", solde), "Modèle invalide ou déjà disponible")
	_verifier(not ville.buy_model("comete", solde) and not ville.upgrade_model("givre", "cap", solde), "Technologie et modèle requis")
	_verifier(ville.buy_model("givre", solde) and not ville.buy_model("givre", solde) and solde.balance == 19, "Un seul achat de Givre")
	_verifier(not ville.upgrade_model("givre", "inconnu", solde) and ville.upgrade_model("givre", "range", solde), "Palier valide")
	_verifier(not ville.upgrade_model("givre", "range", solde) and solde.balance == 9, "Pas de découvert")
	solde.credit(1)
	_verifier(ville.upgrade_model("givre", "range", solde) and solde.balance == 0, "Achat avec le solde exact")
	var donnees := {"givre": {"range": 7, "speed": -3, "cap": "5"}, "comete": {}, "inconnu": {}}
	ville.restore(PackedStringArray(["usine", "technologie"]), PackedStringArray(["givre"]), donnees)
	_verifier(ville.factory == {"givre": {"range": 3}}, "Filtrage des valeurs incorrectes et des modèles sans technologie")
	ville.restore(PackedStringArray(["usine", "technologie"]), PackedStringArray(["givre"]))
	_verifier(ville.factory.is_empty() and not ville.can_build_tower("givre"), "Sauvegarde antérieure à l’usine")

func _combat(carte: BoardLayout) -> void:
	for id in ["luciole", "givre", "comete"]:
		var ville := EQUILIBRE.ville_equipee()
		var jeu := Simulation.new(EQUILIBRE.LEVEL, carte, GoldWallet.new(3000), ville)
		_verifier(jeu.build(1, id), "Pose de " + id)
		var tour := jeu.towers[1]
		var base := tour.rank
		var combat := Combat.new(carte.route, MatchEvents.new())
		var cible := MobState.new(1, Species.new(), 1, 0, tour.position + Vector2(base.radius * 1.25, 0))
		combat.resolve(0, 1, [cible], [tour])
		_verifier(tour.last_shot == -INF, "Cible hors de portée • " + id)
		var avant := jeu.gold
		for stat in ["range", "speed"]:
			for i in 3:
				_verifier(ville.upgrade_model(id, stat, jeu.wallet), "Palier %d • %s" % [i + 1, stat])
			_verifier(not ville.upgrade_model(id, stat, jeu.wallet), "Quatrième palier refusé")
		_verifier(jeu.gold == avant - 60, "Six paliers payés une seule fois")
		_verifier(is_equal_approx(tour.radius, base.radius * 1.3) and is_equal_approx(jeu.tower_radius(id, 0), tour.radius), "Portée et aperçu • " + id)
		combat.resolve(0, 2, [cible], [tour])
		_verifier(tour.last_shot == 2 and is_equal_approx(tour.cooldown, base.period / 1.3), "Portée et cadence réelles • " + id)
		_verifier(jeu.build(2, id) and jeu.towers[2].period == tour.period and jeu.towers[2].radius == tour.radius, "Tours futures")
		_verifier(jeu.improve(1) and jeu.improve(1) and not jeu.improve(1), "Plafond initial de 3")
		for plafond in [4, 5]:
			var prix := tour.definition.ranks[plafond - 1].cost
			avant = jeu.gold
			_verifier(ville.upgrade_model(id, "cap", jeu.wallet) and tour.level == plafond - 2, "Le plafond ne change pas le rang")
			_verifier(jeu.improve(1) and not jeu.improve(1) and tour.level == plafond - 1, "Niveau %d de %s" % [plafond, id])
			_verifier(jeu.gold == avant - 10 - prix and jeu.towers[2].max_level == plafond, "Prix et plafond partagés par modèle")
		_verifier(not ville.upgrade_model(id, "cap", jeu.wallet) and not tour.next_rank, "Aucun niveau 6")
		_verifier(jeu.refund(1) == 3000 - jeu.gold - base.cost - 80, "Les paliers d’usine sont exclus du prix de revente")
		var autre := Simulation.new(EQUILIBRE.LEVEL, carte, null, EQUILIBRE.ville_equipee())
		_verifier(autre.build(1, id) and autre.towers[1].radius == base.radius and autre.towers[1].max_level == 3, "Autre profil intact")

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(action: String) -> void:
	var zone: Rect2 = current_scene.hud.layout.menu_buttons("factory")[action]
	for presse in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = presse
		event.position = zone.get_center()
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _catalogue(stockage: Preferences) -> void:
	var nouveaux := ["canon", "sniper", "railgun", "artillerie", "acide", "iem", "inhibitrice"]
	var niveau := JARDIN.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	var budget := nouveaux.size() * CityState.MODEL_COST - 1 + (Research.TECH.size() - 1) * Research.COST
	s.wallet = GoldWallet.new(budget + 3)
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
	for id in nouveaux:
		_verifier(s.city.needs_research(id) and not s.buy_model(id), "Étude requise • " + id)
	_verifier(s.game.gold == budget and s.city.factory.is_empty(), "Aucun débit avant les recherches")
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
	_verifier(layout.factory_cards.size() == Research.TOWERS.size() and layout.factory_cards.has_all(Research.TOWERS.keys()), "Tout le catalogue à l’usine")
	_verifier(niveau.hud.factory._tower_skin("acide") == niveau.hud.research_tree._tower_skin("acide"), "Même apparence du Lance-acide dans les deux bâtiments")
	_touche(KEY_RIGHT)
	for id in nouveaux:
		_touche(KEY_RIGHT)
		_touche(KEY_TAB)
		var commande: String = "model_" + id
		_verifier(commande in layout.menu_buttons("factory"), "Fiche achetable • " + id)
		if commande not in layout.menu_buttons("factory"):
			continue
		if id == "inhibitrice":
			_clic(commande)
			_verifier(s.game.gold == 9 and not s.city.owns_model(id), "Achat refusé à neuf pièces")
			s.wallet.credit(1)
			niveau.actualiser(0)
		var avant := s.game.gold
		_clic(commande)
		_verifier(s.city.owns_model(id) and not s.buy_model(id) and not s.upgrade_model(id, "range"), "Achat unique • " + id)
		_verifier(commande not in layout.menu_buttons("factory") and "improve_%s_range" % id not in layout.menu_buttons("factory"), "Fiche acquise sans palier • " + id)
		_verifier(not s.city.can_build_tower(id) and not s.game.build(0, id) and not s.game.level.tower(id), "Aucune pose en jeu • " + id)
		var lu := GameSession.new()
		stockage.read(lu, "niveau_2")
		_verifier(lu.city.factory == s.city.factory and lu.wallet.balance == avant - 10 and s.game.gold == avant - 10, "Achat enregistré • " + id)
	_clic("back")
	_touche(KEY_ESCAPE)
	_verifier(s.game.gold == 0 and s.city.factory.size() == 7 and layout.tower_count == 3 and not layout.scrollable, "Sept achats et trois tours dans le bandeau")
	niveau.queue_free()
	await process_frame
	_verifier(stockage.reset_progress() == OK, "Réinitialisation des modèles")
	var vide := GameSession.new()
	stockage.read(vide, "niveau_1")
	_verifier(vide.city.factory.is_empty(), "Nouvelle partie sans modèle acheté")

func _jouer() -> void:
	_achats()
	var fichier := "user://usine_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(fichier)
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	var s: GameSession = jardin.session
	s.wallet = GoldWallet.new(2000)
	s.sound = false
	s.city = EQUILIBRE.ville_equipee()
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
	for code in [KEY_ENTER, KEY_TAB, KEY_ENTER]:
		_touche(code)
	_verifier(s.modal == "factory" and s.city.upgrade_level("luciole", "range") == 1, "Portée de Luciole au clavier")
	_clic("improve_luciole_speed")
	_clic("improve_luciole_cap")
	_clic("improve_luciole_cap")
	_verifier(not jardin.hud.layout.menu_buttons("factory").has("improve_luciole_cap"), "Bouton retiré au maximum")
	_verifier(s.game.towers[2].max_level == 3 and s.game.towers[2].period == s.game.towers[2].rank.period, "Givre reste indépendant")
	var lu := GameSession.new()
	stockage.read(lu, "niveau_1")
	_verifier(lu.city.factory == s.city.factory and lu.wallet.balance == 1540, "Sauvegarde après chaque achat")
	_clic("back")
	_touche(KEY_ESCAPE)
	_touche(KEY_A)
	_touche(KEY_A)
	_verifier(s.selected.level == 4 and jardin.carte.acteurs.get_child(0).rang.get_child_count() == 5, "Cinq étoiles en jeu")
	_touche(KEY_SPACE)
	_touche(KEY_P)
	_touche(KEY_C)
	s.menu("factory")
	_verifier(s.modal == "pause" and not s.upgrade_model("luciole", "range"), "Usine fermée en cours de vague, même en pause")
	lu.start(preload("res://content/levels/bois.tres"), s.game.board)
	_verifier(lu.game.build(1, "luciole") and lu.game.towers[1].max_level == 5, "Plafond rechargé sur une autre carte")
	_verifier(is_equal_approx(lu.game.towers[1].radius, lu.game.towers[1].rank.radius * 1.1), "Portée conservée")
	_verifier(stockage.reset_progress() == OK, "Réinitialisation")
	stockage.read(lu, "niveau_1")
	_verifier(lu.city.factory.is_empty() and not lu.city.can_build_tower("givre"), "Effacement durable de l’usine")
	jardin.queue_free()
	await process_frame
	await _catalogue(stockage)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Usine • 10 modèles, 3 tours jouables, 24 paliers, cinq rangs • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
