extends SceneTree
## Trois victoires sur le même profil. Les achats entre les cartes sont faits dans le HUD.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const CRATERES := preload("res://scenes/niveau_03.tscn")
const PLAN_JARDIN := [
	[[1, "luciole"]], [[7, "luciole"]], [], [[6, "comete"]],
	[[1]], [[6]], [[6]], [[7], [1]],
	[[2, "givre"], [2]], [[2]], [[7]], [],
]
const PLAN_OPALE := preload("res://tests/opale.gd").PLAN
const PLAN_CRATERES := [
	[[4, "comete"]], [[6, "luciole"]], [], [[4], [6]],
	[], [[4]], [[6], [8, "luciole"]], [[1, "luciole"], [10, "luciole"], [5, "givre"]],
	[[8]], [[8], [1]], [[1], [10]], [[10], [5]],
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
	var profil := GameSession.new()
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

func _debloquer_tours() -> void:
	var s: GameSession = current_scene.session
	var avant := s.game.gold
	_touche(KEY_C)
	# Les trois lieux réparés rapportent chacun 1 or par vague.
	_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier("port-1" in s.city.built, "Le phare finance la suite de la campagne")
	_toucher(89, 395)
	_toucher(1437, 988)
	_toucher(89, 395)
	for action in ["tech_study", "tech_select_ARM_03", "tech_study", "tech_tab_CHI", "tech_select_CHI_01", "tech_study",
			"tech_select_CHI_02", "tech_study", "tech_select_CHI_04", "tech_study"]:
		var rect: Rect2 = current_scene.hud.layout.menu_buttons("tech")[action]
		_toucher(roundi(rect.get_center().x), roundi(rect.get_center().y))
	_verifier(s.modal == "tech" and s.city.research.completed() == ["luciole", "comete", "givre"], "Deux études terminées au Centre")
	_touche(KEY_ESCAPE)
	_toucher(89, 517)
	_toucher(1437, 988)
	_toucher(89, 517)
	_touche(KEY_RIGHT)
	_touche(KEY_TAB)
	for id in ["model_comete", "model_givre"]:
		var bouton: Rect2 = current_scene.hud.layout.menu_buttons("factory")[id]
		_toucher(roundi(bouton.get_center().x), roundi(bouton.get_center().y))
	_verifier(s.modal == "factory" and s.city.factory.size() == 2, "Achat des deux modèles à l’usine")
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)
	_solde(avant - 28)

func _victoire(plan: Array, solde: int) -> void:
	var s: GameSession = current_scene.session
	for actions in plan:
		if s.game.level.number == 1 and s.game.wave == 2:
			_debloquer_tours()
		for action in actions:
			var ok := s.game.improve(action[0]) if action.size() == 1 else s.game.build(action[0], action[1])
			_verifier(ok, "Action %s avant la vague %d avec %d or" % [action, s.game.wave + 1, s.game.gold])
		s.launch()
		for i in 1600:
			s.advance(0.1)
			if s.game.state != "wave":
				break
		current_scene.actualiser(0.0)
	_verifier(s.modal == "won" and s.game.life == 12, "Victoire • " + s.game.level.title)
	_solde(solde)
	print("%s • %d or" % [s.game.level.title, s.game.gold])

func _suivant(x: int, numero: int, solde: int) -> void:
	_toucher(x, 790)
	await process_frame
	await process_frame
	current_scene.set_process(false)
	_verifier(current_scene.level.number == numero and current_scene.session.game.towers.count(null) == current_scene.session.game.board.slots.size(),
			"Nouvelle carte sans tours")
	_verifier(current_scene.session.city.research.completed() == ["luciole", "comete", "givre"], "Technologies conservées")
	_verifier(current_scene.session.city.factory.size() == 2, "Modèles de l’usine conservés")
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
	_verifier(debut.session.game.towers.count(null) == 9, "Première carte sans tours")
	_verifier(debut.session.game.gold == 0, "Premier profil de la Citadelle à zéro or")
	_victoire(PLAN_JARDIN, 758)
	_touche(KEY_B)
	_touche(KEY_ESCAPE)
	_touche(KEY_S)
	_touche(KEY_TAB)
	_touche(KEY_2)
	_touche(KEY_ESCAPE)
	_solde(758)
	_apparence("pilote", "serre")
	_touche(KEY_2)
	_touche(KEY_ENTER)
	_solde(518)
	_boutique("tab_2")
	_boutique("pick_serre_canopee")
	_boutique("skin_serre_canopee")
	_boutique("confirm_skin")
	_solde(517)
	_apparence("pilote_lunaire", "serre_canopee")
	_touche(KEY_S)
	_touche(KEY_B)
	for i in debut.hud.atlas.pages.size():
		debut.hud.atlas.select_map(i)
		var page: MapAtlas.Page = debut.hud.atlas.current
		_verifier(page.simulation.towers.count(null) == page.simulation.board.slots.size(), "Aperçu sans tour • " + page.book.level.title)
		var maison: Sprite2D = page.view.get_node("Acces/Sortie/Serre_01")
		_verifier(maison.texture == page.theme.outfits.serre_canopee, "Mise à jour des aperçus")
	_touche(KEY_ESCAPE)
	await _suivant(990, 2, 517)
	_apparence("pilote_lunaire", "serre_canopee")
	_victoire(PLAN_OPALE, 769)
	_touche(KEY_S)
	_touche(KEY_RIGHT)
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
	_solde(528)
	_touche(KEY_ESCAPE)
	await _suivant(1230, 3, 528)
	_apparence("pilote_amanite", "serre_lagon")
	_victoire(PLAN_CRATERES, 750)
	_toucher(1160, 892)
	_verifier(current_scene.session.modal == "new_game", "Nouvelle partie depuis la victoire")
	_toucher(760, 695)
	_verifier(current_scene.session.modal == "won" and stockage.records().size() == 3, "Annuler conserve les trois records")
	var retour := CRATERES.instantiate()
	retour._storage = stockage
	change_scene_to_node(retour)
	await process_frame
	await process_frame
	_apparence("pilote_amanite", "serre_lagon")
	_solde(750)
	_verifier(retour.session.city.research.completed() == ["luciole", "comete", "givre"], "Technologies rechargées")
	_verifier(retour.session.collection.owned.size() == 4 and retour.session.collection.equipped.size() == 2, "Quatre achats, deux skins actifs")
	retour.set_process(false)
	_touche(KEY_S)
	_touche(KEY_1)
	_touche(KEY_ENTER)
	_touche(KEY_ESCAPE)
	_verifier(retour.session.game.build(2, "comete"), "Défense avant réinitialisation")
	_touche(KEY_V)
	_touche(KEY_SPACE)
	retour.session.advance(0.7)
	var restant: int = retour.session.game.gold
	_touche(KEY_P)
	_toucher(1125, 839)
	_verifier(retour.session.modal == "new_game", "Confirmation obligatoire en pause")
	_touche(KEY_ESCAPE)
	_verifier(retour.session.modal == "pause" and retour.session.game.state == "wave", "La vague reste en pause après annulation")
	_solde(restant)
	_toucher(1125, 839)
	_toucher(1160, 694)
	await process_frame
	await process_frame
	var s: GameSession = current_scene.session
	_verifier(s.game.level.number == 1 and s.game.wave == 0 and s.game.life == 12 and s.speed == 1, "Retour au jardin et réinitialisation de la partie")
	_verifier(s.game.towers.count(null) == 9 and s.best == 0 and stockage.records().is_empty(), "Neuf socles libres et aucun record")
	_verifier(s.city.research.learned.is_empty() and s.city.factory.is_empty() and s.city.built.is_empty(), "Ville et achats effacés")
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
	_touche(KEY_1)
	_verifier(relance.session.buy == "luciole" and relance.session.game.towers.count(null) == 9, "Choix avant placement")
	_toucher(548, 407)
	_verifier(relance.session.game.towers[1] != null and relance.session.game.towers.count(null) == 8, "Première Luciole placée à la main")
	_solde(0)
	# La première Luciole vient d’être placée à la main.
	_victoire([[]] + PLAN_JARDIN.slice(1), 758)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Campagne et skins • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
