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
	var lu := GameSession.new()
	stockage.read(lu, "niveau_1")
	return lu

func _regles() -> void:
	var ville := CityState.new()
	var arbre := ville.research
	var donnees := PackedStringArray(["ENE_02", "CHI_03", "CHI_03", "inconnue"])
	ville.restore(PackedStringArray(), 0, null, null, donnees)
	_verifier(arbre.learned.is_empty(), "Centre absent")
	ville.restore(PackedStringArray(["technologie"]), 0, null, null, donnees)
	_verifier(arbre.learned == PackedStringArray(["CHI_03"]), "Données incohérentes et doublons filtrés")
	donnees.append("ENE_01")
	arbre.restore(donnees)
	_verifier("ENE_02" in arbre.learned and not arbre.can_learn("inconnue"), "Prérequis restaurés dans le bon ordre")
	ville.restore(PackedStringArray(["technologie"]))
	_verifier(arbre.progress("ARM") == "0 / 4" and arbre.completed() == ["luciole"], "Luciole disponible avant toute recherche")
	_verifier(Research.TOWERS.comete.req == ["ARM_03", "CHI_01"] and Research.TOWERS.givre.req == ["CHI_02", "CHI_04"], "Modèles du jeu associés à la maquette")

func _jouer() -> void:
	_regles()
	var niveau := JARDIN.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	s.wallet = GoldWallet.new(31)
	s.sound = false
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	await process_frame
	s.menu("city")
	s.menu("tech")
	_verifier(s.modal == "city" and not s.research("CHI_02"), "Bâtiment requis")
	for id in ["genetique", "technologie", "usine"]:
		_verifier(s.build_in_city(id), "Construction • " + id)
	s.menu("tech")
	niveau.actualiser(0)
	var arbre := s.city.research
	var boutons: Dictionary = niveau.hud.layout.menu_buttons("tech")
	_verifier(niveau.hud.research_tree.visible and "tech_study" in boutons, "Première fiche disponible")
	_verifier(not s.research("inconnue") and not s.research("ARM_02") and s.game.gold == 1, "Aucun débit pour une recherche inconnue ou verrouillée")
	_activer("tech_study")
	_verifier(arbre.learned == PackedStringArray(["ARM_01"]) and s.game.gold == 0, "La mécanique d’armement coûte la dernière pièce")
	_verifier(_relire().wallet.balance == 0 and _relire().city.research.learned == arbre.learned, "Débit et recherche enregistrés ensemble")
	_activer("tech_select_ARM_02")
	_verifier("tech_study" not in boutons and niveau.hud.hit(ResearchTree.STUDY.get_center()).is_empty(), "Bouton inactif à zéro or")
	_verifier(not s.research("ARM_02") and s.game.gold == 0 and "ARM_02" not in arbre.learned, "Pas de recherche à crédit")
	s.wallet.credit(469)
	niveau.actualiser(0)
	_verifier("tech_study" in boutons, "Retour de la commande après crédit")
	_activer("tech_tab_ENE", true)
	_verifier("tech_study" not in boutons and not s.research("ENE_02"), "Recherche dépendante bloquée")
	_activer("tech_link_ENE_01")
	_activer("tech_study")
	_verifier(not s.research("ENE_01") and s.game.gold == 468, "Un seul débit par recherche")
	_activer("tech_link_ENE_02", true)
	_activer("tech_study")
	_verifier(arbre.completed() == ["luciole", "iem"], "Tour IEM étudiée après les deux recherches")
	_activer("tech_catalog")
	_verifier(boutons.size() == 11 and "tech_study" not in boutons, "Dix fiches et une fermeture sans clic à travers la fenêtre")
	var acide: TowerSkin = niveau.hud.research_tree._tower_skin("acide")
	_verifier(acide != null and acide.is_valid() and acide.icon == acide.base(0) \
		and acide.icon is AtlasTexture and acide.icon.atlas == preload("res://assets/acide.png"), "Illustration de base du Lance-acide")
	_verifier(s.game.level.tower("acide") == null, "Lance-acide absent du combat")
	for id in Research.TOWERS:
		_activer("tech_tower_" + id)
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
			var avant := s.game.gold
			_activer("tech_study", true)
			_verifier(s.game.gold == avant - 1, "Prix unitaire • " + id)
	_verifier(arbre.learned.size() == 11 and arbre.completed().size() == 10, "Catalogue complet")
	_verifier(_relire().city.research.completed() == arbre.completed(), "Enregistrement immédiat du catalogue")
	_verifier(s.game.gold == 459 and _relire().wallet.balance == 459 and s.city.factory.is_empty(), "Onze recherches, onze pièces et aucun modèle acheté automatiquement")
	_activer("back")
	s.back()
	for id in Research.TOWERS:
		if id != "luciole":
			_verifier(not s.game.build(0, id), "Aucun déblocage en combat • " + id)
	s.menu("city")
	s.menu("lab")
	niveau.actualiser(0)
	_verifier(not niveau.hud.research_tree.visible and niveau.hud.layout.menu_buttons("lab").keys() == ["back"], "Laboratoire vide")
	s.reset_research()
	_verifier(arbre.completed().size() == 10, "Impossible de réinitialiser les études depuis le laboratoire")
	s.back()
	s.menu("factory")
	niveau.actualiser(0)
	_verifier(niveau.hud.layout.factory_cards.keys() == CityState.FACTORY_TOWERS and niveau.hud.layout.factory_cards.size() == 10, "Dix modèles à l’usine")
	_verifier(s.buy_model("givre") and s.buy_model("iem") and s.buy_model("acide"), "Trois achats après les études")
	_verifier(not s.buy_model("iem") and not s.city.can_build_tower("iem") and not s.game.build(0, "acide"), "Ni double débit ni nouvelle tour jouable")
	s.back()
	s.menu("tech")
	niveau.actualiser(0)
	_activer("tech_summary")
	_activer("tech_reset")
	_touche(KEY_ESCAPE)
	_verifier(arbre.completed().size() == 10, "Annuler la réinitialisation")
	_activer("tech_reset")
	_activer("tech_confirm")
	var relu := _relire()
	_verifier(relu.city.research.learned.is_empty() and s.city.can_build_tower("givre") and s.game.gold == 429, "Réinitialisation sans remboursement")
	_verifier(relu.city.owns_model("iem") and relu.city.owns_model("acide") and not relu.city.can_build_tower("acide"), "Les achats hors combat restent acquis")
	_verifier(relu.city.can_build_tower("givre") and relu.city.needs_research("comete"), "Givre payé reste acquis, Comète est de nouveau verrouillée")
	_activer("tech_study")
	_verifier(s.game.gold == 428, "Une nouvelle acquisition coûte une pièce après réinitialisation")
	_touche(KEY_C)
	_touche(KEY_C)
	niveau.recommencer()
	s.menu("city")
	s.menu("tech")
	_verifier(s.research("CHI_02"), "Étude pendant la tentative")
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
	_verifier(s.game.life == 0 and s.game.gold == 428 and arbre.learned == PackedStringArray(["ARM_01"]), "Retour aux recherches du point de départ")
	_verifier(_relire().city.research.learned == arbre.learned and _relire().wallet.balance == 428, "Restauration enregistrée sans deuxième débit")
	_verifier(_relire().city.owns_model("acide") and s.city.owns_model("iem"), "Modèles du point de départ conservés")
	niveau.queue_free()
	await process_frame
	_verifier(stockage.reset_progress() == OK and _relire().city.research.learned.is_empty(), "Nouvelle partie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Arbre du Centre • 3 domaines • 11 recherches • 10 tours • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
