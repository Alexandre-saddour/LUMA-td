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
	_activer("tech_expand")
	_verifier(centre.ui.expanded and "tech_study" not in boutons and "tech_catalog" not in boutons, "Vue agrandie sans fiche latérale")
	_activer("tech_select_ARM_01")
	_activer("tech_expand")
	_verifier(not centre.ui.expanded and centre.ui.tech == "ARM_01" and "tech_catalog" in boutons, "Retour à la fiche depuis la vue agrandie")
	_touche(KEY_2)
	_verifier(centre.ui.tech == "CHI_04", "Raccourci de chimie")
	_touche(KEY_RIGHT)
	_verifier(centre.ui.tech == "CHI_05", "Déplacement vers le voisin de droite")
	_activer("back")
	_verifier(niveau.session.modal == "city", "La flèche ferme le Centre après une sélection")
	niveau.session.menu("tech")
	niveau.actualiser(0.0)
	_activer("tech_expand")
	_activer("back", true)
	_verifier(niveau.session.modal == "city", "La flèche ferme aussi la vue agrandie")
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
	_activer("tech_tower_artillerie", true)
	_verifier(centre.ui.tower == "artillerie" and centre.sheet.first_link == "ARM_02" and centre.sheet.path("artillerie").size() == 3, "Trois prérequis directs, mécanique acquise")
	_verifier("tech_study" not in boutons and "tech_next" in boutons and "tech_link_CHI_01" in boutons, "Suivi sans achat, avec prérequis croisés")
	_activer("tech_return")
	_verifier(boutons.size() == Research.CATALOG.size() + 1 and "tech_close" in boutons, "Retour au catalogue d’origine")
	_activer("tech_tower_givre")
	_activer("tech_next")
	_verifier(centre.ui.tech == "CHI_02" and centre.ui.tower.is_empty(), "La prochaine étape ouvre sa recherche")
	_activer("tech_tower_givre")
	_activer("tech_untrack")
	_verifier(centre.ui.tech == "CHI_02" and centre.ui.tower.is_empty() and "tech_study" not in boutons, "Retour à la fiche d’origine")
	_touche(KEY_1)
	_verifier(centre.ui.tech == "ARM_03" and niveau.session.game.gold == solde and niveau.session.city.research.learned == PackedStringArray(["ARM_01"]), "Navigation sans aucun débit")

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
	for id in ["genetique", "technologie"]:
		_verifier(s.build_in_city(id), "Construction • " + id)
	s.menu("tech")
	niveau.actualiser(0)
	var arbre := s.city.research
	var boutons: Dictionary = niveau.hud.layout.menu_buttons("tech")
	_verifier(arbre.learned.is_empty() and _relire().city.research.learned.is_empty(), "Aucune étude offerte au Centre")
	_verifier(arbre.associated("ARM_01").is_empty() and "tech_study" in boutons, "Mécanique sans tour associée")
	_activer("tech_study")
	_verifier(arbre.completed() == ["luciole"] and s.game.gold == 285, "Mécanique seule ne débloque aucune tour")
	s.back()
	_verifier(s.build_in_city("usine"), "Reconstruction après étude")
	s.menu("tech")
	niveau.actualiser(0)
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
	_activer("tech_catalog")
	_verifier(boutons.size() == 10 and "tech_study" not in boutons and "tech_tower_acide" not in boutons, "Neuf fiches et une fermeture sans clic à travers la fenêtre")
	var acide: TowerSkin = niveau.hud.research_tree.tower_skin("acide")
	_verifier(acide != null and acide.is_valid() and acide.origins.size() == 8 and acide.code == "D07" \
		and acide.icon is AtlasTexture and acide.icon.atlas == preload("res://assets/boutique/bleu_nuit/tours.webp"), "Illustration de base du Lance-acide")
	_verifier(s.game.level.tower("acide") != null and not s.game.build(0, "acide"), "Lance-acide verrouillé")
	for id in Research.CATALOG:
		_activer("tech_tower_" + id)
		_verifier(("req" in niveau.hud.research_tree.sheet.sections) == not Research.TOWERS[id].req.is_empty(), "Section des prérequis de la tour • " + id)
		for req in Research.TOWERS[id].req:
			_verifier("tech_link_" + req in boutons, "Lien de la fiche de " + id)
		_touche(KEY_ESCAPE)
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
			if id in ["CHI_02", "CHI_03"]:
				_verifier("tech_tower_acide" not in boutons, "Aucun lien vers le Lance-acide • " + id)
			_liens_requis(id, boutons)
			var avant := s.game.gold
			_activer("tech_study", true)
			_verifier("acide" not in niveau.hud.research_tree._new_models, "Aucune annonce du Lance-acide • " + id)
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
	_verifier(s.buy_model("givre") and s.buy_model("iem") and not s.buy_model("acide"), "Deux achats et un modèle masqué après les études")
	_verifier(not s.buy_model("iem") and s.city.can_build_tower("iem") and not s.game.build(0, "acide") and s.game.build(0, "iem") and s.game.sell(0), "Double achat refusé et modèle utilisable")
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
	_verifier(relu.city.owns_model("iem") and not relu.city.owns_model("acide") and not relu.city.can_build_tower("acide"), "Seuls les modèles achetés sont conservés")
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
