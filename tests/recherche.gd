extends SceneTree
## Parcours complet du Centre technologique avec une sauvegarde isolée.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var fichier := "user://recherche_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(key: int) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.pressed = true
	root.push_input(e, true)
	current_scene.actualiser(0.0)

func _activer(id: String, tactile := false) -> void:
	var boutons: Dictionary = current_scene.hud.layout.menu_buttons("tech")
	_verifier(id in boutons, "Bouton attendu • " + id)
	if not id in boutons:
		return
	var point: Vector2 = boutons[id].get_center()
	_verifier(current_scene.hud.hit(point) == id, "Zone de clic • " + id)
	for presse in [true, false]:
		var evt = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			evt.button_index = MOUSE_BUTTON_LEFT
		evt.position = point
		evt.pressed = presse
		root.push_input(evt, true)
		current_scene.actualiser(0.0)

func _relire() -> GameSession:
	var lu := Luma.new_session()
	stockage.read(lu, "niveau_1")
	return lu

func _liens_requis(id: String, boutons: Dictionary) -> void:
	var centre: ResearchTree = current_scene.hud.research_tree
	_verifier(("req" in centre.sheet.sections) == not Research.TECH[id].req.is_empty(), "Section des prérequis • " + id)
	for recherche in Research.TECH:
		var attendu: bool = recherche in Research.TECH[id].req
		_verifier(("tech_link_" + recherche in boutons) == attendu, "Liens de la fiche • %s → %s" % [id, recherche])

func _panneau(niveau, boutons: Dictionary) -> void:
	var centre: ResearchTree = niveau.hud.research_tree
	var solde: int = niveau.session.game.gold
	_verifier(boutons.back == Rect2(36, 36, 66, 66) and niveau.hud.hit(Vector2(1851, 69)).is_empty(), "Fermeture unique par la flèche à gauche")
	_verifier("tech_zoom" not in boutons, "Pas de commande d’agrandissement au Centre")
	for point in [centre.sheet.hero.get_center(), Vector2(1840, 310)]:
		_verifier(niveau.hud.hit(point).is_empty(), "Illustration de recherche non interactive")
	var marge := ResearchCanvas.STAGE_MARGIN
	_verifier(ResearchCanvas.TABS.ARM.position.x == marge and centre.ui.ribbon("ARM_02").position.x >= marge, "Marges de la scène de recherche")
	var ribbons: Array[Rect2] = []
	for id in Research.TECH:
		var ribbon := centre.ui.ribbon(id)
		_verifier(ribbon.end.x + 12 <= centre.sheet.sheet_rect.position.x, "Marge avant la fiche • " + id)
		for other in ribbons:
			_verifier(not other.grow(10).intersects(ribbon), "Espacement des recherches • " + id)
		ribbons.append(ribbon)
		var key: String = "tech_select_" + id
		_verifier(key in boutons and niveau.hud.hit(ResearchCanvas.NODES[id]) == key, "Médaillon accessible • " + id)
		_verifier(niveau.hud.hit(centre.ui.ribbon(id).get_center()) == key, "Libellé accessible • " + id)
	_verifier("tech_expand" not in boutons and not centre.ui.expanded, "Bouton d’agrandissement absent du Centre technique")
	_activer("tech_select_CHI_04")
	_activer("tech_select_ARM_01")
	_touche(KEY_2)
	_verifier(centre.ui.tech == "CHI_04", "Le raccourci de Chimie reprend la dernière sélection")
	_touche(KEY_RIGHT)
	_verifier(centre.ui.tech == "CHI_05", "Déplacement vers le voisin de droite")
	_activer("back")
	_verifier(niveau.session.modal == "city", "La flèche ferme le Centre après une sélection")
	niveau.session.menu("tech")
	niveau.actualiser(0.0)
	_activer("tech_select_CHI_04")
	_touche(KEY_O)
	_verifier(centre._dialog.is_empty() and "tech_select_ARM_08" in boutons, "La touche O laisse l’arbre ouvert")
	_activer("tech_select_ARM_08", true)
	_verifier(centre.ui.tech == "ARM_08" and "tech_required" in boutons, "Accès direct depuis l’arbre")
	_activer("tech_required")
	_verifier(centre.ui.tech == "ARM_03" and "tech_study" not in boutons, "Voir le prérequis sans l’acheter")
	_touche(KEY_T)
	_verifier("tech_catalog" not in boutons and centre._dialog.is_empty(), "Bouton et fenêtre catalogue supprimés")
	_activer("tech_tower_artillerie", true)
	_verifier(centre.ui.tower == "artillerie" and centre.sheet.first_link == "ARM_02" and centre.sheet.path("artillerie").size() == 3, "Trois prérequis directs, mécanique acquise")
	_verifier("tech_study" not in boutons and "tech_next" in boutons and "tech_link_CHI_01" in boutons, "Suivi sans achat, avec prérequis croisés")
	_activer("tech_return")
	_verifier(centre.ui.tech == "ARM_03" and centre.ui.tower.is_empty() and centre._dialog.is_empty(), "Retour à la recherche d’origine")
	_activer("tech_select_CHI_04")
	_activer("tech_tower_givre")
	_activer("tech_next")
	_verifier(centre.ui.tech == "CHI_02" and centre.ui.tower.is_empty(), "La prochaine étape ouvre sa recherche")
	_activer("tech_tower_givre")
	_activer("tech_untrack")
	_verifier(centre.ui.tech == "CHI_02" and centre.ui.tower.is_empty() and "tech_study" not in boutons, "Retour à la fiche d’origine")
	_touche(KEY_1)
	_verifier(centre.ui.tech == "ARM_03" and niveau.session.game.gold == solde and niveau.session.city.research.learned == PackedStringArray(["ARM_01"]), "Navigation sans aucun débit")

func _revelation(centre: ResearchTree, boutons: Dictionary) -> void:
	var ui := centre.ui
	_verifier(ui.reveal.visible and ui.shown_nodes().size() == Research.INITIAL_TECH.size(),
			"Départ de l’animation avec l’arbre compact")
	_verifier(_relire().city.modules_revealed, "Découverte enregistrée dès l’achat")
	centre._process(0.30)
	var optique := ui.tech_position("ARM_04")
	_verifier(optique.x < ResearchCanvas.INITIAL_NODES.ARM_04.x and optique.x > ResearchCanvas.NODES.ARM_04.x
			and centre.hit(optique) == "tech_select_ARM_04", "Zone de clic mobile pendant le déploiement")
	centre._process(0.30)
	_verifier(centre._neighbor(Vector2.UP) != "ARM_06", "Le clavier ignore une recherche encore invisible")
	_cascade(centre, boutons, ["ARM_06", "ARM_08", "ENE_05", "ENE_04", "ENE_03"])

func _chimie(centre: ResearchTree, boutons: Dictionary) -> void:
	var ui := centre.ui
	_verifier(ui.reveal.visible and ui.shown_nodes().size() == 16 and not _relire().city.chemistry_pending,
			"Premier retour au Centre enregistré avant les apparitions")
	_verifier(ui.tech_position("CHI_04") == ResearchCanvas.INITIAL_NODES.CHI_04, "Chimie compacte à la réouverture")
	centre._process(0.88)
	var cryo := ui.tech_position("CHI_04")
	_verifier(cryo.y > ResearchCanvas.INITIAL_NODES.CHI_04.y and cryo.y < ResearchCanvas.NODES.CHI_04.y
			and centre.hit(cryo) == "tech_select_CHI_04", "Cryogénie reste cliquable en se déplaçant")
	_verifier(ui.tech_position("ARM_07") == ResearchCanvas.NODES.ARM_07 and ui.tech_position("ENE_02") == ResearchCanvas.NODES.ENE_02,
			"Seule la branche Chimie se déploie")
	centre._process(0.30)
	_cascade(centre, boutons, ["CHI_03", "CHI_07", "CHI_08", "CHI_06", "CHI_05"])

func _cascade(centre: ResearchTree, boutons: Dictionary, ordre: Array) -> void:
	var ui := centre.ui
	var initial := ui.nodes().size() - ordre.size()
	var apparues := 0
	var notes: Array[int] = []
	var cometes: Array[float] = []
	var noter := func(index: int): notes.append(index)
	var passage := func(): cometes.append(ui.reveal.elapsed)
	ui.reveal.medal_arrived.connect(noter)
	ui.reveal.comet_launched.connect(passage)
	for i in 30:
		var visibles := ui.shown_nodes()
		var total := visibles.size() - initial
		_verifier(total == apparues or total == apparues + 1, "Une seule nouvelle recherche à la fois")
		_verifier(notes == range(total), "Une note à l’apparition de chaque médaillon")
		apparues = total
		for j in ordre.size():
			var id: String = ordre[j]
			var action := "tech_select_" + id
			_verifier((id in visibles) == (j < total) and (action in boutons) == (j < total)
					and (centre.hit(ui.tech_position(id)) == action) == (j < total), "Apparition et clic synchronisés • " + id)
		if i == 3:
			_activer("tech_select_" + ordre[0], true)
			_verifier(ui.tech == ordre[0] and ui.reveal.visible, "Sélection tactile pendant la cascade")
		centre._process(0.10)
	ui.reveal.medal_arrived.disconnect(noter)
	ui.reveal.comet_launched.disconnect(passage)
	_verifier(cometes.size() == 1 and absf(cometes[0] - (1.98 if ui.reveal.chemistry else 1.18)) < 0.1, "Un son au départ de la comète")
	_verifier(apparues == 5 and not ui.reveal.visible and not centre.is_processing(), "Les cinq médaillons sont en place et l’animation s’arrête")

func _regles() -> void:
	var ville := CityState.new(Luma.campaign())
	var arbre := ville.research
	var donnees := PackedStringArray(["ENE_02", "CHI_03", "CHI_03", "inconnue"])
	ville.restore(PackedStringArray(), null, null, donnees)
	_verifier(arbre.learned.is_empty(), "Centre absent")
	ville.restore(PackedStringArray(["technologie"]), null, null, donnees)
	_verifier(arbre.learned == PackedStringArray(["CHI_03"]), "Données incohérentes et doublons filtrés")
	donnees.append("ENE_01")
	arbre.restore(donnees)
	_verifier("ENE_02" in arbre.learned and not arbre.can_learn("inconnue"), "Prérequis restaurés dans le bon ordre")
	ville.restore(PackedStringArray(["technologie"]))
	_verifier(arbre.progress("ARM") == {"count": 0, "total": 8} and arbre.completed() == ["luciole"], "Luciole disponible avant toute recherche")
	_verifier(Research.TOWERS.comete.req == ["ARM_03", "CHI_01"] and Research.TOWERS.givre.req == ["CHI_02", "CHI_04"], "Modèles du jeu associés à la maquette")

func _jouer() -> void:
	_regles()
	var niveau := JARDIN.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	s.profile.wallet = GoldWallet.new(800)
	s.sound = false
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	await process_frame
	s.menu("city")
	s.menu("tech")
	_verifier(s.modal == "city" and not s.research("CHI_02"), "Bâtiment requis")
	_verifier(s.build_in_city("technologie"), "Construction du Centre")
	s.menu("tech")
	niveau.actualiser(0)
	var arbre := s.city.research
	var boutons: Dictionary = niveau.hud.layout.menu_buttons("tech")
	_verifier(arbre.learned.is_empty() and _relire().city.research.learned.is_empty(), "Aucune étude offerte au Centre")
	_verifier(arbre.associated("ARM_01").is_empty() and "tech_study" in boutons, "Mécanique sans tour associée")
	_activer("tech_study")
	_verifier(arbre.completed() == ["luciole"] and s.game.gold == 520, "Mécanique seule ne débloque aucune tour")
	var centre: ResearchTree = niveau.hud.research_tree
	_verifier(centre.ui.pages() == ["tech"] and centre.sheet.related_ids.is_empty(), "Seul l’onglet Technique apparaît avant la réparation de l’Usine")
	_verifier("tech_page_factory" not in boutons and niveau.hud.hit(Vector2(1747, 178)).is_empty(), "Aucun accès à l’Usine avant sa réparation")
	for id in Research.TECH:
		var cliquable: bool = id in Research.INITIAL_TECH and id != Research.WORKSHOP_UNLOCK
		_verifier(("tech_select_" + id in boutons) == cliquable, "Visibilité initiale • " + id)
		if not s.city.tech_visible(id) or s.city.tech_locked(id):
			_verifier(not s.research(id) and s.game.gold == 520, "Aucun achat anticipé • " + id)
	_verifier(s.city.tech_locked(Research.WORKSHOP_UNLOCK) and centre.ui.status(Research.WORKSHOP_UNLOCK) == "verrouille"
			and niveau.hud.hit(centre.ui.tech_position(Research.WORKSHOP_UNLOCK)).is_empty(),
			"Assemblage modulaire verrouillé avec cadenas avant la fin de la carte 3")
	_activer("tech_select_ARM_04")
	_touche(KEY_DOWN)
	_verifier(centre.ui.tech != Research.WORKSHOP_UNLOCK, "Navigation clavier ignore Assemblage modulaire verrouillé")
	_activer("tech_select_ARM_01")
	var visibles := Research.CATALOG.filter(s.city.model_visible)
	for id in visibles:
		for req in centre.sheet.path(id):
			_verifier(req in Research.INITIAL_TECH, "Tour accessible avant les modules • " + id)
	_verifier(arbre.progress("ARM", centre.ui.nodes().keys()) == {"count": 1, "total": 6}, "Compteur initial")
	_verifier(not _relire().city.modules_revealed and _relire().city.tech_locked(Research.WORKSHOP_UNLOCK) and "tech_tab_CHI" in boutons, "Arbre compact et verrou conservés après relecture")
	_verifier("tech_catalog" not in boutons and "inhibitrice" not in visibles and visibles.size() == 8, "Catalogue supprimé et tour inhibitrice masquée avant le Laboratoire")
	_activer("tech_select_CHI_04")
	_activer("tech_tower_givre")
	_verifier("tech_link_CHI_02" in boutons and "tech_next" in boutons, "La fiche tour donne accès à la Chimie des tours")
	_verifier(arbre.progress("CHI", centre.ui.nodes().keys()) == {"count": 0, "total": 3}, "Trois recherches de Chimie au départ")
	_activer("tech_return")
	s.back()
	_verifier(not s.build_in_city("genetique") and s.game.gold == 520, "Mécanique seule ne débloque pas le Laboratoire")
	_verifier(s.build_in_city("usine"), "Reconstruction après étude")
	s.menu("tech")
	niveau.actualiser(0.0)
	_verifier(centre.ui.pages() == ["tech", "factory"] and niveau.hud.hit(Vector2(1747, 178)) == "tech_page_factory", "Onglet Usine actif dès la réparation")
	s.back()
	_verifier(not s.build_in_city("atelier"), "Atelier réservé à la découverte")
	s.profile.record_stars("niveau_2", 3)
	_verifier(not s.city.modules_revealed and s.city.tech_locked(Research.WORKSHOP_UNLOCK), "Pas de déblocage d’Assemblage modulaire à la deuxième victoire")
	s.profile.record_stars("niveau_3", 1)
	_verifier(not s.city.modules_revealed and not s.city.tech_locked(Research.WORKSHOP_UNLOCK), "La victoire sur la carte 3 débloque Assemblage modulaire sans révéler les modules")
	_verifier(not s.build_in_city("genetique") and s.game.gold == 235, "L’Usine ne remplace pas Assemblage modulaire")
	s.wallet.credit(Research.TECH.ARM_07.gold)
	s.menu("tech")
	niveau.actualiser(0)
	_verifier("tech_select_ARM_07" in boutons and centre.ui.status(Research.WORKSHOP_UNLOCK) == "disponible", "Assemblage modulaire cliquable après la carte 3")
	_activer("tech_select_ARM_07")
	_activer("tech_study")
	_verifier(s.city.modules_revealed and s.game.gold == 235 and s.city.site_visible("port-14"),
			"Assemblage modulaire révèle le Laboratoire")
	_revelation(centre, boutons)
	s.back()
	niveau.actualiser(0)
	_verifier(s.build_in_city("genetique") and s.game.gold == 0, "Réparation du Laboratoire après Assemblage")
	s.menu("lab")
	niveau.actualiser(0)
	_verifier(_relire().city.chemistry_pending and not centre.ui.reveal.visible, "Découverte conservée en sauvegarde pendant la visite du Laboratoire")
	s.back()
	niveau.actualiser(0)
	s.menu("tech")
	niveau.actualiser(0)
	_chimie(centre, boutons)
	s.back()
	niveau.actualiser(0)
	s.menu("tech")
	niveau.actualiser(0)
	_verifier(not centre.ui.reveal.visible and centre.ui.shown_nodes().size() == 21 and "tech_tab_CHI" in boutons
			and "tech_select_CHI_03" in boutons and "tech_select_CHI_05" in boutons, "Chimie complète sans nouvelle animation au retour suivant")
	_verifier(centre.ui.pages() == ["tech", "lab", "factory"] and "tech_page_lab" in boutons, "Génétique visible dès la réparation du Laboratoire")
	_verifier(arbre.progress("CHI", centre.ui.nodes().keys()) == {"count": 0, "total": 8}, "Huit recherches de Chimie après réparation")
	_verifier(centre.ui.pages() == ["tech", "lab", "factory"] and "tech_page_workshop" not in boutons, "Atelier masqué tant qu’il est en ruine")
	s.reset_research()
	s.wallet.credit(Research.TECH.ARM_01.gold)
	_verifier(s.research("ARM_01"), "Retour à la mécanique après réinitialisation")
	niveau.actualiser(0.0)
	_verifier(centre.ui.nodes().size() == 21 and centre.ui.status("ARM_01") == "acquis", "Arbre agrandi et recherches conservées")
	_verifier(_relire().city.modules_revealed, "Découverte enregistrée")
	_panneau(niveau, boutons)
	_verifier(not s.research("inconnue") and not s.research(Research.TARGETING) and not s.research("ARM_02") and s.game.gold == 0, "Aucun débit pour une recherche inconnue ou verrouillée")
	_verifier(arbre.learned == PackedStringArray(["ARM_01"]) and s.game.gold == 0, "Mécanique acquise")
	_verifier(_relire().wallet.balance == 0 and _relire().city.research.learned == arbre.learned, "Débit et recherche enregistrés ensemble")
	_activer("tech_select_ARM_02")
	_verifier("tech_study" not in boutons and niveau.hud.hit(niveau.hud.research_tree.sheet.button_rect.get_center()).is_empty(), "Bouton inactif à zéro or")
	_verifier(not s.research("ARM_02") and not s.research(Research.TARGETING) and not s.city.targeting_unlocked and s.game.gold == 0 and "ARM_02" not in arbre.learned, "Pas de recherche à crédit")
	s.wallet.credit(6000)
	niveau.actualiser(0)
	_verifier("tech_study" in boutons, "Retour de la commande après crédit")
	_activer("tech_tab_ENE", true)
	_verifier("tech_study" in boutons and "tech_link_ENE_02" not in boutons, "Le stockage ne présente pas les recherches suivantes")
	_activer("tech_select_ENE_02")
	_verifier("tech_study" not in boutons and not s.research("ENE_02"), "Recherche dépendante bloquée")
	_activer("tech_link_ENE_01")
	_activer("tech_study")
	_verifier(not s.research("ENE_01") and s.game.gold == 5870, "Un seul débit par recherche")
	_activer("tech_select_ENE_02", true)
	_activer("tech_study")
	_verifier(arbre.completed() == ["luciole", "iem"], "Tour IEM étudiée après les deux recherches")
	_verifier("tech_catalog" not in boutons, "Aucun bouton catalogue après la réparation du Laboratoire")
	for id in Research.CATALOG:
		var reqs: Array = Research.TOWERS[id].req
		if reqs.is_empty():
			continue
		_activer("tech_select_" + reqs[0])
		_activer("tech_tower_" + id)
		_verifier("req" in niveau.hud.research_tree.sheet.sections, "Section des prérequis de la tour • " + id)
		for req in reqs:
			_verifier("tech_link_" + req in boutons, "Lien de la fiche de " + id)
		_touche(KEY_ESCAPE)
	_activer("tech_select_ARM_03")
	_activer("tech_tower_comete")
	_activer("tech_link_ARM_03")
	_activer("tech_study")
	_verifier("comete" not in arbre.completed(), "Un prérequis sur deux")
	_activer("tech_tower_comete")
	_activer("tech_link_CHI_01")
	_activer("tech_study")
	_verifier("comete" in arbre.completed() and "artillerie" not in arbre.completed(), "Prérequis croisés")
	for id in Research.TECH:
		if id not in arbre.learned:
			_activer("tech_tab_" + id.get_slice("_", 0))
			_activer("tech_select_" + id)
			_liens_requis(id, boutons)
			var avant := s.game.gold
			_activer("tech_study", true)
			_verifier(not centre.ui.reveal.visible, "Aucune nouvelle apparition après réinitialisation • " + id)
			_verifier(s.game.gold == avant - Research.TECH[id].gold, "Prix unitaire • " + id)
	_verifier(arbre.learned.size() == 21 and arbre.completed() == Research.CATALOG and arbre.completed().size() == 9, "Catalogue complet")
	_verifier(_relire().city.research.completed() == arbre.completed(), "Enregistrement immédiat du catalogue")
	_verifier(s.game.gold == 2740 and _relire().wallet.balance == 2740 and s.city.factory.is_empty(), "Vingt et une recherches, prix cumulés et aucun modèle acheté automatiquement")
	for id in Research.TECH:
		_activer("tech_select_" + id)
		_liens_requis(id, boutons)
	_activer("back")
	s.back()
	for id in Research.TOWERS:
		if id != "luciole":
			_verifier(not s.game.build(0, id), "Aucun déblocage en combat • " + id)
	s.menu("city")
	s.menu("lab")
	niveau.actualiser(0)
	_verifier(niveau.hud.research_tree.visible and "tech_study" not in niveau.hud.layout.menu_buttons("lab"), "Laboratoire vide")
	s.reset_research()
	_verifier(arbre.completed() == Research.CATALOG, "Impossible de réinitialiser les études depuis le laboratoire")
	s.back()
	s.menu("factory")
	niveau.actualiser(0)
	_verifier(niveau.hud.layout.factory_cards.keys() == CityState.FACTORY_TOWERS and niveau.hud.layout.factory_cards.size() == 9, "Neuf modèles à l’usine")
	_verifier(s.buy_model("givre") and s.buy_model("iem"), "Deux achats après les études")
	_verifier(not s.buy_model("iem") and s.city.can_build_tower("iem") and s.game.build(0, "iem") and s.game.sell(0), "Double achat refusé et modèle utilisable")
	s.back()
	s.menu("tech")
	niveau.actualiser(0)
	_activer("tech_reset")
	_touche(KEY_ESCAPE)
	_verifier(arbre.completed() == Research.CATALOG, "Annuler la réinitialisation")
	_activer("tech_reset")
	_activer("tech_confirm")
	var relu := _relire()
	_verifier(relu.city.research.learned.is_empty() and s.city.can_build_tower("givre") and s.game.gold == 2175, "Réinitialisation sans remboursement")
	_verifier(relu.city.owns_model("iem") and not relu.city.owns_model("comete"), "Seuls les modèles achetés sont conservés")
	_verifier(relu.city.can_build_tower("givre") and relu.city.needs_research("comete"), "Givre payé reste acquis, Comète est de nouveau verrouillée")
	_verifier(s.game.gold == 2175 and "tech_study" in boutons, "Mécanique disponible après réinitialisation")
	_touche(KEY_C)
	_touche(KEY_C)
	niveau.recommencer()
	s.menu("city")
	s.menu("tech")
	_verifier(s.research("CHI_02") and s.research("ARM_01") and s.research(Research.TARGETING) and s.city.targeting_unlocked, "Études pendant la tentative")
	s.back()
	s.back()
	s.speed = 5
	s.launch()
	s.menu("city")
	s.menu("tech")
	_verifier(s.modal.is_empty() and not s.research("CHI_04"), "Aucune recherche pendant la vague")
	for tick in 800:
		s.advance(0.1)
		if s.game.state == "lost":
			break
		if s.game.state == "ready":
			s.launch()
	_verifier(s.game.life == 0 and not s.city.targeting_unlocked and s.game.gold == 2175 and arbre.learned.is_empty(), "Retour aux recherches du point de départ")
	_verifier(_relire().city.research.learned == arbre.learned and _relire().wallet.balance == 2175, "Restauration enregistrée sans deuxième débit")
	_verifier(_relire().city.owns_model("givre") and s.city.owns_model("iem"), "Modèles du point de départ conservés")
	niveau.queue_free()
	await process_frame
	_verifier(stockage.reset_progress() == OK and _relire().city.research.learned.is_empty(), "Nouvelle partie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Arbre du Centre • 3 domaines • 21 recherches • 9 tours • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
