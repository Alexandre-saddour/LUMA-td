extends SceneTree
## Quatre victoires sur le même profil. Les achats entre les cartes sont faits dans le HUD.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const CRATERES := preload("res://scenes/niveau_03.tscn")
# Temps de combat en secondes du parcours précédent avec ce même plan.
const DUREES_JARDIN := [10.85, 18.65, 20.33, 18.70, 19.70, 22.77]
const PLAN_JARDIN := [
	[[2, "luciole"]], [[4, "luciole"]], [[2]], [[2]], [[4], [4]],
	[[11, "luciole"], [11]],
]
const PLAN_OPALE := [
	[[9, "luciole"], [9], [9], [14, "luciole"]], [[14]], [[14]],
	[[10, "luciole"], [10]], [[10]], [], [], [],
]
const PLAN_CRATERES := [
	[[6, "luciole"], [7, "luciole"], [6], [7]], [[6], [7]], [], [],
	[[24, "luciole"], [24], [24]], [], [], [], [[8, "comete"], [8], [8]],
	[[9, "comete"], [9], [9]], [[18, "givre"]], [],
]
var erreurs := 0
var fichier := "user://campagne_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _toucher(x: int, y: int) -> void:
	for presse in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = Vector2(x, y)
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _solde(attendu: int) -> void:
	var profil := Luma.new_session()
	stockage.read(profil, "niveau_1")
	_verifier(current_scene.session.game.gold == attendu and profil.wallet.balance == attendu,
			"Solde du jeu et de la sauvegarde attendu • %d" % attendu)

func _apparence(pilote: String, serre: String) -> void:
	var collection: SkinCollection = current_scene.session.collection
	var theme: GameSkin = current_scene.carte.skin
	var maison: Sprite2D = current_scene.carte.get_node("Acces/Sortie/Serre_01")
	_verifier(collection.current("pilote") == pilote and theme.outfits.has(pilote), "Portrait • " + pilote)
	_verifier(collection.current("serre") == serre and maison.texture == theme.outfits[serre], "Serre • " + serre)
	_verifier(maison.texture.get_size() == theme.outfits.serre.get_size(), "Dimensions de la serre inchangées")

func _passer_transmission() -> void:
	for _i in 10:
		if not current_scene or not current_scene._prologue.dialogue_visible:
			return
		_touche(KEY_ESCAPE)

func _debloquer_tours() -> void:
	var s: GameSession = current_scene.session
	var avant := s.game.gold
	_touche(KEY_C)
	# Le phare, reconstruit gratuitement après la première victoire, est déjà actif.
	_verifier("port-1" in s.city.built, "Le phare finance la suite de la campagne")
	var centre: Vector2 = current_scene.hud.city._raccourci(0).get_center()
	_toucher(roundi(centre.x), roundi(centre.y))
	_toucher(1437, 988)
	_toucher(roundi(centre.x), roundi(centre.y))
	_passer_transmission()
	for action in ["tech_study", "tech_select_ARM_03", "tech_study", "tech_tab_CHI", "tech_select_CHI_01", "tech_study",
			"tech_select_CHI_02", "tech_study", "tech_select_CHI_04", "tech_study"]:
		var rect: Rect2 = current_scene.hud.layout.menu_buttons("tech")[action]
		_toucher(roundi(rect.get_center().x), roundi(rect.get_center().y))
	_verifier(s.modal == "tech" and s.city.research.completed() == ["luciole", "comete", "givre"], "Deux études terminées au Centre")
	_touche(KEY_ESCAPE)
	_passer_transmission()
	var usine: Vector2 = current_scene.hud.city._raccourci(1).get_center()
	_toucher(roundi(usine.x), roundi(usine.y))
	_toucher(1437, 988)
	_toucher(roundi(usine.x), roundi(usine.y))
	_passer_transmission()
	for id in ["comete", "givre"]:
		var choix: Rect2 = current_scene.hud.layout.menu_buttons("factory")["tech_model_" + id]
		_toucher(roundi(choix.get_center().x), roundi(choix.get_center().y))
		var bouton: Rect2 = current_scene.hud.layout.menu_buttons("factory")["model_" + id]
		_toucher(roundi(bouton.get_center().x), roundi(bouton.get_center().y))
	_verifier(s.modal == "factory" and s.city.factory.size() == 2, "Achat des deux modèles à l’usine")
	_touche(KEY_ESCAPE)
	_passer_transmission()
	_touche(KEY_ESCAPE)
	_solde(avant - 1895)

func _intro() -> void:
	var s: GameSession = current_scene.session
	_verifier(s.modal == "intro" and s.profile.prologue == "intro", "Transmission initiale")
	var cadre: Transform2D = current_scene.carte.transform
	var hud: GameHud = current_scene.hud
	var socles: Array[Node] = current_scene.carte.get_node("Socles").get_children()
	for i in 200:
		current_scene.actualiser(0.1)
		if current_scene._prologue.arriving:
			break
	_verifier(current_scene._prologue.arriving and current_scene.carte.scale.x < cadre.x.x, "Le Jardin se rapproche depuis l’espace")
	_verifier(hud.towers.get_parent().position.y > hud.layout.tower_row_area().position.y and socles[0].self_modulate.a == 0.0, "Les commandes et les socles attendent leur entrée")
	var ciel: ExtendedSky = current_scene._extended_sky
	var fond: Vector4 = ciel._background.material.get_shader_parameter("field")
	var planete: Transform2D = ciel._planet.global_transform
	_verifier(ciel._arrival and ciel._terrain.material != ciel._terrain_material, "Île détourée sur le ciel indépendant")
	_touche(KEY_SPACE)
	_toucher(roundi(HudLayout.START.get_center().x), roundi(HudLayout.START.get_center().y))
	s.advance(1.0)
	_verifier(s.modal == "intro" and s.game.state == "ready" and s.game.wave == 0 and s.game.time == 0.0, "Le combat attend la fin de l’arrivée")
	for i in 10:
		current_scene.actualiser(0.1)
	_verifier(current_scene.carte.scale.x < cadre.x.x and ciel._background.material.get_shader_parameter("field") == fond and ciel._planet.global_transform.is_equal_approx(planete), "Le ciel et la planète restent fixes pendant le déplacement")
	for i in 12:
		current_scene.actualiser(0.1)
	_verifier(current_scene.carte.transform.is_equal_approx(cadre) and socles.all(func(slot): return slot.self_modulate.a == 1.0), "Cadrage final et socles déployés")
	_verifier(hud.towers.get_parent().position.y > hud.layout.tower_row_area().position.y and s.modal == "intro", "Le HUD arrive après le terrain")
	for i in 12:
		current_scene.actualiser(0.1)
	_verifier(s.modal.is_empty() and s.profile.prologue == "defend" and not s.services_unlocked, "Arrivée au Jardin")
	_verifier(hud.towers.get_parent().position.is_equal_approx(hud.layout.tower_row_area().position) and hud.hit(HudLayout.START.get_center()) == "start", "Commandes à leur emplacement final")
	_verifier(not ciel._arrival and ciel._terrain.material == ciel._terrain_material, "Illustration de jeu restaurée au cadrage final")
	_verifier(current_scene.hud.hit(HudLayout.HEADER.city.get_center()).is_empty() and "city" not in current_scene.hud.combat_actions(), "Commande masquée • city")
	_verifier(not HudLayout.HEADER.has("skins") and "skins" not in current_scene.hud.combat_actions(), "Bouton skins absent en combat")
	s.menu("city")
	s.menu("skins")
	_touche(KEY_C)
	_touche(KEY_S)
	_verifier(s.modal.is_empty(), "Aucun accès avant la victoire")
	var reprise := Luma.new_session()
	stockage.read(reprise, s.game.level.id)
	_verifier(stockage.resume(reprise, s.game.level, s.game.board, stockage.active_run()), "Reprise après la transmission")
	_verifier(reprise.profile.prologue == "defend" and reprise.modal.is_empty(), "Introduction jouée une seule fois")
	reprise.game.state = "lost"
	reprise.game.events.finished.emit(false)
	_verifier(reprise.modal == "lost" and not reprise.can_visit_city and not reprise.services_unlocked, "Défaite avant le déblocage")
	reprise.advance(10.0)
	_verifier(reprise.modal == "lost", "Aucune relance automatique avant le choix du joueur")
	reprise.start(reprise.game.level, reprise.game.board)
	_verifier(reprise.modal.is_empty() and reprise.profile.prologue == "defend", "Nouvel essai directement au Jardin")
	s.menu("atlas")
	current_scene.hud.atlas.select_number(2)
	_verifier("visit" not in current_scene.hud.layout.menu_buttons("atlas"), "Les cartes suivantes attendent la première victoire")
	_touche(KEY_ENTER)
	_verifier(s.modal == "atlas", "Pas de changement de carte avant la reconstruction")
	_touche(KEY_ESCAPE)

func _phare() -> void:
	var s: GameSession = current_scene.session
	_verifier(s.modal == "rebuild" and s.city.built.is_empty(), "Port-Croissant en ruine")
	_verifier(current_scene.hud.city.visible and current_scene.hud.city.carte.cle_batiment(CityState.LIGHTHOUSE).ends_with("ruine"), "Arrivée sur le phare détruit")
	_verifier(not current_scene.hud.city.carte._commandes.any(func(d): return d.cle.begins_with("decor/pilote-")), "Port évacué")
	var reprise := Luma.new_session()
	stockage.read(reprise, s.game.level.id)
	_verifier(stockage.resume(reprise, s.game.level, s.game.board, stockage.active_run()), "Victoire sauvegardée avant la réparation")
	_verifier(reprise.modal == "rebuild" and reprise.city.built.is_empty(), "Transmission retrouvée après réouverture")
	for i in 200:
		current_scene.actualiser(0.1)
		if current_scene._prologue._repair_ready():
			break
	var avant := s.game.gold
	var sons: Array[String] = []
	var relever := func(son: String): sons.append(son)
	s.feedback.connect(relever)
	_toucher(960, 942)
	s.feedback.disconnect(relever)
	_verifier("build" not in sons, "Le phare se rallume sans confirmation d'achat de tour")
	_verifier(s.city.built == PackedStringArray([CityState.LIGHTHOUSE]) and s.services_unlocked and s.game.gold == avant, "Phare reconstruit gratuitement")
	var chantier = current_scene.hud.city.carte.chantier
	_verifier(chantier != null and chantier.id == CityState.LIGHTHOUSE, "Montage du phare après la validation du prologue")
	_verifier(not s.rebuild_lighthouse(), "Achat unique")
	var restaure := Luma.new_session()
	stockage.read(restaure, s.game.level.id)
	_verifier(stockage.resume(restaure, s.game.level, s.game.board, stockage.active_run()), "Reprise après reconstruction")
	_verifier(restaure.modal == "won" and restaure.services_unlocked and restaure.city.built == s.city.built and restaure.wallet.balance == avant, "Phare et déblocage durables")
	for i in 25:
		current_scene.actualiser(0.1)
	var carte_ville = current_scene.hud.city.carte
	_verifier(not carte_ville.chantier, "La reconstruction est terminée au retour en ville")
	_passer_transmission()
	_verifier(s.modal == "city" and current_scene.hud.city.visible and not current_scene._prologue.visible and s.city.income_per_wave == 1, "Le joueur reste en ville devant le phare reconstruit")
	_verifier(is_equal_approx(carte_ville.zoom, 1.55) and Rect2(300, 180, 1320, 720).has_point(carte_ville.ecran(carte_ville.foyer(CityState.LIGHTHOUSE))), "Caméra maintenue sur le phare")
	_touche(KEY_ESCAPE)
	await process_frame
	await process_frame
	current_scene.set_process(false)
	_verifier(current_scene.level.number == 2 and current_scene.session.modal == "" and current_scene.session.services_unlocked, "Quitter la ville après le phare ouvre la carte suivante")

func _victoire(plan: Array, solde: int) -> void:
	var s: GameSession = current_scene.session
	for actions in plan:
		if s.game.level.number == 3 and s.game.wave == 8:
			_debloquer_tours()
		for action in actions:
			var ok := s.game.improve(action[0]) if action.size() == 1 else s.game.build(action[0], action[1])
			_verifier(ok, "Action %s avant la vague %d avec %d or" % [action, s.game.wave + 1, s.game.gold])
		var debut := s.game.time
		s.launch()
		for i in 3200:
			s.advance(0.1)
			if s.game.state != "wave":
				break
		if s.game.level.number == 1:
			_verifier(s.game.time - debut >= 3 * DUREES_JARDIN[s.game.wave - 1], "Durée de la vague %d du Jardin" % s.game.wave)
		current_scene.actualiser(0.0)
	_verifier(s.game.state == "won" and s.game.life == 12, "Victoire • " + s.game.level.title)
	if s.profile.prologue == "rebuild":
		await _phare()
		s = current_scene.session
		_passer_transmission()
	else:
		_passer_transmission()
		_verifier(s.modal == "won", "Bilan de victoire")
	_verifier(not s.city.modules_revealed, "Les victoires seules ne révèlent pas les modules")
	_solde(solde)
	print("%s • %d or" % [s.game.level.title, s.game.gold])

func _suivant(numero: int, solde: int, clavier := false) -> void:
	if clavier:
		_touche(KEY_ENTER)
	else:
		var centre: Vector2 = current_scene.hud.layout.menu_buttons("won")["continue"].get_center()
		_toucher(roundi(centre.x), roundi(centre.y))
	await process_frame
	await process_frame
	current_scene.set_process(false)
	_verifier(current_scene.level.number == numero and current_scene.session.game.towers.count(null) == current_scene.session.game.board.slots.size(),
			"Nouvelle carte sans tours")
	_verifier(current_scene.session.city.research.completed() == ["luciole"], "Ouverture avec Luciole seulement")
	_verifier(current_scene.session.city.factory.is_empty(), "Aucun modèle accordé en changeant de carte")
	_solde(solde)

func _boutique(action: String) -> void:
	var layout: HudLayout = current_scene.hud.layout
	var rect: Rect2 = layout.menu_buttons(current_scene.session.modal)[action]
	_toucher(roundi(rect.get_center().x), roundi(rect.get_center().y))

func _jouer() -> void:
	var debut := JARDIN.instantiate()
	debut._storage = stockage
	debut.session.sound = false
	root.add_child(debut)
	current_scene = debut
	debut.set_process(false)
	await process_frame
	_verifier(debut.session.game.towers.count(null) == 15, "Première carte sans tours")
	_verifier(debut.session.game.gold == 0, "Premier profil de la Citadelle à zéro or")
	_intro()
	await _victoire(PLAN_JARDIN, 1101)
	_verifier(current_scene.level.number == 2 and current_scene.session.game.towers.count(null) == current_scene.session.game.board.slots.size(),
			"Nouvelle carte sans tours")
	_verifier(current_scene.session.city.research.completed() == ["luciole"], "Ouverture avec Luciole seulement")
	_verifier(current_scene.session.city.factory.is_empty(), "Aucun modèle accordé en changeant de carte")
	_touche(KEY_B)
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	_verifier(not current_scene.session.shows_skin_shortcut and not current_scene.hud.city.skins_button.has_area(), "Boutique non proposée dans le volet gauche avant la carte 3")
	_touche(KEY_S)
	_verifier(current_scene.session.modal == "city" and current_scene.hud.city.selection.is_empty(), "Raccourci S inactif avant réparation ou carte 3")
	current_scene.hud.city.activer("lieu_" + CityState.SKIN_SHOP)
	_verifier(current_scene.session.modal == "city" and current_scene.hud.city.selection == CityState.SKIN_SHOP, "Maison du marché réparable directement sur l’île")
	_touche(KEY_ENTER)
	_verifier(current_scene.session.can_open_skin_shop and current_scene.hud.city.skins_button.has_area(), "Bouton Skins visible une fois la boutique réparée")
	_touche(KEY_S)
	_touche(KEY_TAB)
	_touche(KEY_2)
	_touche(KEY_ESCAPE)
	_solde(921)
	_apparence("pilote", "serre")
	_touche(KEY_2)
	_touche(KEY_ENTER)
	_solde(681)
	_boutique("tab_2")
	_boutique("pick_serre_canopee")
	_boutique("skin_serre_canopee")
	_boutique("confirm_skin")
	_solde(521)
	_apparence("pilote_lunaire", "serre_canopee")
	_touche(KEY_S)
	_passer_transmission()
	_touche(KEY_C)
	_touche(KEY_B)
	for i in current_scene.hud.atlas.pages.size():
		current_scene.hud.atlas.select_map(i)
		var page: MapAtlas.Page = current_scene.hud.atlas.current
		_verifier(page.slot_count > 0 and page.starters.is_empty(), "Aperçu sans tour • " + page.book.level.title)
		_verifier(page.greenhouse == page.theme.outfits.serre_canopee, "Mise à jour des aperçus")
		if page.view:
			_verifier(page.simulation.towers.count(null) == page.simulation.board.slots.size(), "Aperçu vivant sans tour")
			var maison: Sprite2D = page.view.get_node("Acces/Sortie/Serre_01")
			_verifier(maison.texture == page.greenhouse, "Serre de la vue vivante")
	_touche(KEY_ESCAPE)
	_apparence("pilote_lunaire", "serre_canopee")
	await _victoire(PLAN_OPALE, 1447)
	var rejouer: Vector2 = current_scene.hud.layout.menu_buttons("won").restart.get_center()
	_toucher(roundi(rejouer.x), roundi(rejouer.y))
	_touche(KEY_C)
	_touche(KEY_S)
	# La boutique se rouvre sur le dernier onglet consulté.
	_boutique("tab_1")
	_touche(KEY_3)
	_touche(KEY_ENTER)
	_touche(KEY_RIGHT)
	_touche(KEY_2)
	_touche(KEY_ENTER)
	_apparence("pilote_amanite", "serre_lagon")
	_touche(KEY_1)
	_touche(KEY_LEFT)
	_touche(KEY_1)
	_apparence("pilote", "serre")
	_touche(KEY_3)
	_touche(KEY_RIGHT)
	_touche(KEY_2)
	_solde(1047)
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	await _victoire(PLAN_OPALE, 1973)
	await _suivant(3, 1973, true)
	_apparence("pilote_amanite", "serre_lagon")
	# Les quatre apparences ont coûté 800. Rejouer le sillon permet
	# de financer les deux modèles dès la troisième carte.
	await _victoire(PLAN_CRATERES, 1476)
	_verifier(current_scene.session.city.skin_shop_promoted, "Boutique proposée après la victoire sur la carte 3")
	_verifier(not current_scene.hud.layout.menu_buttons("won").has("new_game"), "Nouvelle partie absente de la victoire")
	_verifier(stockage.records().size() == 3, "Les trois records sont conservés")
	var retour := CRATERES.instantiate()
	retour._storage = stockage
	change_scene_to_node(retour)
	await process_frame
	await process_frame
	_apparence("pilote_amanite", "serre_lagon")
	_solde(1476)
	_verifier(retour.session.city.research.completed() == ["luciole", "comete", "givre"], "Technologies rechargées")
	_verifier(not retour.session.city.modules_revealed, "Arbre sans modules après réouverture")
	_verifier(retour.session.collection.owned.size() == 4 and retour.session.collection.equipped.size() == 2, "Quatre achats, deux skins actifs")
	retour.set_process(false)
	_verifier(retour.session.game.state == "won" and retour.session.modal == "won", "Victoire restaurée à la réouverture")
	retour.recommencer()
	_touche(KEY_C)
	_verifier(retour.session.dialogue == StoryCatalog.ASSEMBLY_UNLOCKED, "Plans d’assemblage modulaire annoncés au retour en ville après la carte 3")
	_passer_transmission()
	_verifier(retour.session.modal == "tech" and retour.session.highlight_tech == Research.WORKSHOP_UNLOCK,
			"Redirection vers le Centre technique avec Assemblage modulaire en surbrillance")
	_touche(KEY_ESCAPE)
	_touche(KEY_S)
	_touche(KEY_DOWN)
	_touche(KEY_1)
	_touche(KEY_ENTER)
	_verifier(retour.session.collection.current("luciole") == "luciole_A", "Skin équipé avant la remise à zéro")
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	_verifier(retour.session.game.build(2, "comete"), "Défense avant réinitialisation")
	_touche(KEY_V)
	_touche(KEY_SPACE)
	retour.session.advance(0.7)
	var restant: int = retour.session.game.gold
	var horloge: float = retour.session.game.time
	_touche(KEY_P)
	var menu: Vector2 = HudLayout.MENUS.pause.main_menu.get_center()
	_toucher(roundi(menu.x), roundi(menu.y))
	if current_scene:
		push_error("Le retour au menu principal n’a pas démarré")
		quit(1)
		return
	await scene_changed
	_verifier(not current_scene.continuer.disabled, "Retour au menu avec une partie à continuer")
	current_scene.nouvelle.pressed.emit()
	_verifier(current_scene.effacer.is_visible_in_tree(), "Confirmation obligatoire à l’accueil")
	current_scene.retour.pressed.emit()
	current_scene.continuer.pressed.emit()
	await scene_changed
	var reprise: GameSession = current_scene.session
	_verifier(reprise.modal == "pause" and reprise.game.state == "wave" and reprise.game.level.number == 3,
			"Continuer retrouve la vague en pause sur la troisième carte")
	_verifier(is_equal_approx(reprise.game.time, horloge) and reprise.game.towers[2] != null,
			"L’horloge et la défense sont conservées après annulation")
	_solde(restant)
	_toucher(roundi(menu.x), roundi(menu.y))
	await scene_changed
	current_scene.nouvelle.pressed.emit()
	current_scene.effacer.pressed.emit()
	await scene_changed
	var s: GameSession = current_scene.session
	_verifier(s.game.level.number == 1 and s.game.wave == 0 and s.game.life == 12 and s.speed == 1, "Retour au jardin et réinitialisation de la partie")
	_verifier(s.game.towers.count(null) == 15 and s.best == 0 and stockage.records().is_empty(), "Quinze socles libres et aucun record")
	_verifier(s.city.research.learned.is_empty() and s.city.factory.is_empty() and s.city.built.is_empty(), "Ville et achats effacés")
	_verifier(not s.city.modules_revealed, "Retour à l’arbre compact en nouvelle partie")
	_verifier(s.collection.equipped.is_empty() and s.collection.owned.is_empty() and not s.sound, "Inventaire effacé et réglage sonore conservé")
	_solde(0)
	_apparence("pilote", "serre")
	var relance := JARDIN.instantiate()
	relance._storage = stockage
	change_scene_to_node(relance)
	await process_frame
	await process_frame
	_solde(0)
	_verifier(relance.session.collection.owned.is_empty() and relance.session.best == 0 and not relance.session.sound, "Effacement durable après relance")
	_verifier(relance.carte.skin.towers == preload("res://content/styles/orbital.tres").towers, "Tours classiques après réinitialisation")
	relance.set_process(false)
	_verifier(relance.carte.acteurs.get_child_count() == 0, "Aucune tour après rechargement")
	_intro()
	_touche(KEY_1)
	_verifier(relance.session.buy == "luciole" and relance.session.game.towers.count(null) == 15, "Choix avant placement")
	var socle: Vector2 = relance.carte.to_global(relance.session.game.board.slots[2])
	_toucher(roundi(socle.x), roundi(socle.y))
	_verifier(relance.session.game.towers[2] != null and relance.session.game.towers.count(null) == 14, "Première Luciole placée à la main")
	_solde(0)
	# La première Luciole vient d’être placée à la main.
	await _victoire([[]] + PLAN_JARDIN.slice(1), 1101)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Campagne et skins • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
