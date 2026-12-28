extends SceneTree
## Réglages Admin et progression accélérée sur un profil isolé.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var fichier := "user://admin_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var jeu
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _toucher(point: Vector2) -> void:
	for presse in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = presse
		root.push_input(event, true)
	if is_instance_valid(jeu) and jeu.is_inside_tree():
		jeu.actualiser(0.0)

func _bouton(action: String) -> void:
	var boutons: Dictionary = jeu.hud.layout.menu_buttons(jeu.session.modal)
	_verifier(action in boutons, "Bouton disponible • " + action)
	if action in boutons:
		_toucher(boutons[action].get_center())

func _basculer(actif: bool) -> void:
	_toucher(HudLayout.HEADER.pause.get_center())
	_bouton("admin")
	_bouton("free_purchases")
	_bouton("close")
	_bouton("resume")
	var profil := Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_verifier(jeu.session.wallet.admin == actif and profil.wallet.admin == actif, "Réglage Admin appliqué et sauvegardé")
	_verifier(profil.wallet.balance == jeu.session.game.gold, "Le solde réel est sauvegardé")

func _basculer_victoire(actif: bool) -> void:
	_toucher(HudLayout.HEADER.pause.get_center())
	_bouton("admin")
	_bouton("auto_victory")
	_bouton("close")
	_bouton("resume")
	var profil := Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_verifier(jeu.session.auto_victory == actif and profil.auto_victory == actif, "Victoire automatique appliquée et sauvegardée")

func _fin_vague(s: GameSession) -> void:
	for i in 1600:
		if s.game.state != "wave":
			return
		s.advance(0.1)
	_verifier(false, "Vague bloquée")

func _deblocages(s: GameSession) -> void:
	_verifier(s.profile.all_maps_unlocked, "Déblocage de toutes les cartes")
	for number in range(1, 31):
		_verifier(s.can_visit_map_number(number), "Carte débloquée • %d" % number)
	_verifier(s.city.built.size() == s.city.sites.size(), "Tous les bâtiments réparés")
	_verifier(s.city.research.learned.size() == Research.TECH.size(), "Toutes les technologies acquises")
	_verifier(s.city.research.studies.size() == Research.GEN.size() and s.city.research.active_study.is_empty(), "Toutes les études validées")
	_verifier(s.city.research.modules.size() == Research.MODULES.size(), "Tous les modules acquis")
	for model in CityState.FACTORY_TOWERS:
		_verifier(s.city.can_build_tower(model), "Modèle débloqué • " + model)
		for stat in CityState.UPGRADE_LIMITS:
			_verifier(s.city.upgrade_level(model, stat) == CityState.UPGRADE_LIMITS[stat], "Amélioration maximale • %s / %s" % [model, stat])
	for id in SkinCollection.PRICES:
		_verifier(id in s.collection.owned, "Déblocage des skins • " + id)
	for id in SkinCollection.CITY_REWARDS:
		_verifier(id in s.collection.owned, "Récompense de la ville complète • " + id)

func _jouer() -> void:
	jeu = JARDIN.instantiate()
	jeu._storage = stockage
	jeu.session.sound = false
	jeu.session.profile.wallet = GoldWallet.new(0)
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	var s: GameSession = jeu.session
	var g := s.game
	_verifier(not s.wallet.admin and not s.auto_victory and g.gold == 0 and g.needs_gold, "Admin désactivé au départ")
	_toucher(HudLayout.HEADER.pause.get_center())
	_bouton("atlas")
	var atlas: MapAtlas = jeu.hud.atlas
	_verifier(jeu.hud.layout.menu_buttons("atlas").has("visit"), "La carte de départ est jouable")
	atlas.select_number(2)
	_verifier(not jeu.hud.layout.menu_buttons("atlas").has("visit") and not s.can_visit_map_number(2), "Le Sillon non visité est verrouillé")
	_toucher(MapAtlas.VISIT.get_center())
	var entree := InputEventKey.new()
	entree.keycode = KEY_ENTER
	entree.pressed = true
	root.push_input(entree, true)
	_verifier(s.modal == "atlas" and s.profile.visited_maps == PackedStringArray(["niveau_1"]), "Carte verrouillée au toucher et au clavier, aperçu sans visite")
	_bouton("close")
	_bouton("resume")
	_basculer(true)
	_verifier(not s.can_visit_map_number(2), "Les achats gratuits ne débloquent pas les cartes")
	_verifier(not g.needs_gold and not g.build(1, "givre") and not s.wallet.spend(-1), "Les prérequis et la validation des montants restent actifs")
	_toucher(HudLayout.HEADER.city.get_center())
	var centre: Vector2 = jeu.hud.city._raccourci(0).get_center()
	var usine: Vector2 = jeu.hud.city._raccourci(1).get_center()
	_toucher(centre)
	_toucher(CityView.ACTION.get_center())
	_verifier(not s.build_in_city("usine"), "La recherche reste obligatoire pour l’usine")
	_verifier(not s.build_in_city("atelier") and not s.build_in_city("genetique"), "Les réparations gratuites gardent leurs prérequis")
	_toucher(centre)
	_bouton("tech_study")
	_verifier(s.city.tech_locked("ARM_07") and not jeu.hud.layout.menu_buttons("tech").has("tech_select_ARM_07"),
			"Assemblage modulaire reste verrouillé avant la carte 3 même avec les achats gratuits")
	s.profile.record_stars("niveau_3", 1)
	jeu.hud.research_tree._arrange()
	_bouton("tech_select_ARM_07")
	_bouton("tech_study")
	_bouton("tech_tab_CHI")
	_bouton("tech_study")
	_bouton("tech_select_CHI_02")
	_bouton("tech_study")
	_bouton("back")
	s.clear_dialogues(true)
	jeu.actualiser(0.0)
	_toucher(usine)
	_toucher(CityView.ACTION.get_center())
	_toucher(usine)
	_bouton("tech_model_givre")
	_bouton("model_givre")
	_bouton("improve_givre_range")
	_verifier(not s.upgrade_model("givre", "modules"), "Aucun emplacement gratuit sans l’Atelier")
	_verifier(s.city.upgrade_level("givre", "range") == 1 and g.gold == 0, "Ville, recherches, modèle et amélioration sans or")
	_bouton("back")
	_verifier(s.build_in_city("atelier") and s.build_in_city("genetique"), "Réparer l’atelier et le laboratoire")
	_verifier(s.build_in_city(CityState.SKIN_SHOP), "Réparation gratuite de la boutique")
	s.menu("workshop")
	_verifier(s.research("M004") and g.gold == 0, "Fabrication gratuite d’un module")
	s.back()
	s.city.research.observe("pom")
	s.menu("lab")
	_verifier(s.research("GEN_01") and g.gold == 0 and not s.validate_study("GEN_01"), "Étude gratuite avec objectif à remplir")
	s.back()
	s.clear_dialogues(true)
	jeu.actualiser(0.0)
	_toucher(jeu.hud.city.skins_button.get_center())
	_bouton("collection_1")
	_bouton("skin_luciole_A")
	_bouton("confirm_skin")
	_bouton("close")
	_toucher(CityView.RETOUR.get_center())
	_verifier("luciole_A" in s.collection.equipped and g.gold == 0, "Skin gratuit après confirmation")
	_toucher(jeu.hud.layout.cards[1].get_center())
	_toucher(jeu.carte.to_global(g.board.slots[1]))
	_toucher(jeu.carte.to_global(g.board.slots[1]))
	_toucher(HudLayout.MANAGE.upgrade.get_center())
	_verifier(g.towers[1] and g.towers[1].level == 1 and g.tower_spending == 0 and g.gold == 0, "Pose et amélioration gratuites")
	_basculer(false)
	_verifier(not g.improve(1) and g.sell(1) and g.gold == 0, "Aucune revente fictive après désactivation")
	s.wallet.credit(125)
	_verifier(g.build(1, "givre") and g.gold == 25, "Le prix normal est rétabli")
	_basculer(true)
	_verifier(g.improve(1) and g.gold == 25 and g.refund(1) == 100, "Seul le prix réellement payé est remboursable")
	_verifier(g.sell(1) and g.gold == 125, "Une amélioration gratuite ne crée pas d’or")
	g.launch()
	var voleur := g.reinforce(Luma.campaign().species.chapardeur, g.board.route.length)
	Encounters.steal(g, voleur)
	_verifier(g.gold == 125 - WaveRun.BAG_SIZE, "Les vols ne sont pas des achats")
	_basculer_victoire(true)
	_verifier(g.state == "wave" and g.auto_victory, "Activation pendant la première vague")
	s.menu("pause")
	var profil := Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_verifier(stockage.resume(profil, s.game.level, s.game.board, stockage.active_run()) and profil.game.auto_victory and profil.modal == "pause", "Option conservée en reprenant une vague en cours")
	_bouton("main_menu")
	await scene_changed
	current_scene.nouvelle.pressed.emit()
	current_scene.effacer.pressed.emit()
	await scene_changed
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(s.wallet.admin and s.auto_victory and s.game.gold == 0, "Nouvelle partie à zéro avec les réglages Admin")
	_verifier(s.modal == "intro" and not s.skip_story, "Le prologue reste actif avec la victoire automatique seule")
	s.finish_intro()
	jeu.actualiser(0.0)
	s.launch()
	_verifier(s.game.state == "won" and s.game.wave == 1 and s.game.auto_won and s.best == 3 and s.game.gold == 0 and s.game.defeated == 0, "Victoire automatique immédiate dès le lancement")
	_verifier(s.modal == "rebuild", "Reconstruction du phare après la victoire automatique")
	profil = Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_verifier(stockage.resume(profil, s.game.level, s.game.board, stockage.active_run()) and profil.game.state == "won" and profil.game.wave == 1 and profil.game.auto_won and profil.modal == "rebuild", "La victoire automatique est restaurée")
	_verifier(s.rebuild_lighthouse(), "Reconstruction du phare")
	s.finish_reconstruction()
	jeu.actualiser(0.0)
	_verifier(s.modal == "city", "Reste en ville devant le phare après reconstruction")
	s.back()
	_verifier(current_scene == null, "Quitter la ville lance directement la carte suivante")
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(jeu.level.number == 2 and s.auto_victory and s.game.auto_victory, "Option conservée sur la carte suivante")
	_verifier(s.profile.visited_maps == PackedStringArray(["niveau_1", "niveau_2"]) and s.can_visit_map_number(1) and not s.can_visit_map_number(3), "Continuer débloque la carte visitée, sans sauter la suivante")
	profil = Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_verifier(profil.profile.visited_maps == s.profile.visited_maps, "Cartes visitées enregistrées sans record de victoire")
	_basculer_victoire(false)
	profil = Luma.new_session()
	stockage.read(profil, "niveau_1")
	_verifier(profil.best == 3 and not profil.achievements.is_unlocked("premiere_victoire")
		and not profil.achievements.is_unlocked("sans_faute"), "La victoire automatique résiste au changement de carte sans accorder de succès")
	s.game.life = 1
	s.launch()
	_fin_vague(s)
	_verifier(s.game.state == "lost", "Une défaite reste possible après désactivation")
	jeu.actualiser(0.0)
	_verifier(jeu.hud.layout.menu_buttons("lost").keys() == ["city", "restart"], "Deux boutons après une défaite sur Opale")
	jeu.recommencer()
	_verifier(s.game.build(6, "luciole") and s.game.build(8, "luciole") and s.game.improve(6), "Défense d’Opale")
	s.launch()
	_fin_vague(s)
	_verifier(s.game.state == "ready" and s.game.wave == 1, "La deuxième vague reste jouable après désactivation")
	_basculer_victoire(true)
	var or_vague_1 := s.game.gold
	s.launch()
	_verifier(s.game.state == "won" and s.game.wave == 2 and s.game.auto_won and s.game.gold == or_vague_1 and s.best == 3, "Victoire automatique immédiate au lancement d’une vague ultérieure")
	profil = Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_verifier(stockage.resume(profil, s.game.level, s.game.board, stockage.active_run()) and profil.game.state == "won" and profil.game.wave == 2 and profil.game.auto_won and profil.modal == "won", "La victoire automatique sur une vague ultérieure est restaurée")
	s.toggle_skip_story()
	s.menu("pause")
	s.menu("new_game")
	jeu._nouvelle_partie()
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(s.modal.is_empty() and s.skip_story and s.auto_victory and not s.services_unlocked, "Nouvelle partie avec les deux raccourcis")
	_verifier(s.profile.visited_maps == PackedStringArray(["niveau_1"]) and not s.can_visit_map_number(2), "Nouvelle partie : cartes verrouillées même avec Skip story")
	s.launch()
	_verifier(s.modal == "won" and s.game.wave == 1 and s.game.auto_won and s.profile.prologue == "complete" and s.services_unlocked and s.city.built == PackedStringArray([CityState.LIGHTHOUSE]), "Victoire automatique sans histoire avec phare reconstruit")
	profil = Luma.new_session()
	stockage.read(profil, jeu.level.id)
	profil.auto_victory = false
	_verifier(stockage.resume(profil, s.game.level, s.game.board, stockage.active_run()) and profil.modal == "won" and profil.game.wave == 1 and profil.game.auto_won, "La victoire reste acquise si l’option est désactivée")
	# Migration d’une ancienne préférence one_wave_victory.
	var mig_path := "user://admin_mig_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var cfg := ConfigFile.new()
	cfg.set_value("parametres", "one_wave_victory", true)
	_verifier(cfg.save(mig_path) == OK, "Écriture ancienne préférence one_wave_victory")
	var mig_store := Preferences.new(mig_path)
	var mig_session := Luma.new_session()
	mig_store.read(mig_session, jeu.level.id)
	_verifier(mig_session.auto_victory, "Migration de one_wave_victory vers auto_victory")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mig_path))
	# Le déblocage est ponctuel, fonctionne pendant une vague et survit à la défaite.
	_verifier(s.collection.purchase("luciole_A", s.wallet), "Skin équipé avant le déblocage")
	jeu.recommencer()
	_basculer(false)
	_basculer_victoire(false)
	var solde := s.wallet.balance
	s.game.life = 1
	s.launch()
	s.advance(0.1)
	s.menu("pause")
	_bouton("admin")
	_bouton("unlock_all")
	_deblocages(s)
	_bouton("unlock_all")
	_deblocages(s)
	_verifier(s.wallet.balance == solde and not s.wallet.admin and s.collection.current("luciole") == "luciole_A", "Déblocage gratuit sans modifier les réglages ni les skins équipés")
	profil = Luma.new_session()
	stockage.read(profil, jeu.level.id)
	_deblocages(profil)
	_verifier(stockage.resume(profil, s.game.level, s.game.board, stockage.active_run()), "Reprise après déblocage Admin")
	profil.menu("")
	_fin_vague(profil)
	_verifier(profil.game.state == "lost" and profil.wallet.balance == solde, "Défaite après reprise avec restauration du solde")
	_deblocages(profil)
	_bouton("close")
	_bouton("resume")
	_fin_vague(s)
	_verifier(s.game.state == "lost" and s.wallet.balance == solde, "Défaite avec restauration du solde")
	_deblocages(s)
	jeu.actualiser(0.0)
	_bouton("restart")
	_toucher(HudLayout.HEADER.pause.get_center())
	_bouton("atlas")
	jeu.hud.atlas.select_number(30)
	_verifier(jeu.hud.layout.menu_buttons("atlas").has("visit"), "Dernière carte jouable depuis l’atlas après Tout débloquer")
	_bouton("visit")
	_bouton("change")
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(jeu.level.number == 30, "Accès à la dernière carte via le déblocage Admin")
	_deblocages(s)
	_verifier(s.skip_story and s.services_unlocked, "Services accessibles sur la carte suivante")
	s.toggle_skip_story()
	s.menu("city")
	_verifier(s.modal == "city", "Ville accessible après désactivation de Skip story")
	s.menu("skins")
	_verifier(s.modal == "skins", "Skins accessibles depuis la ville après désactivation de Skip story")
	s.back()
	s.back()
	s.menu("pause")
	s.menu("new_game")
	jeu._nouvelle_partie()
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(s.modal == "intro" and s.city.built.is_empty() and s.collection.owned.is_empty() and s.city.research.learned.is_empty(), "Nouvelle partie sans les déblocages Admin")
	_verifier(not s.profile.all_maps_unlocked and s.profile.visited_maps == PackedStringArray(["niveau_1"]), "Verrouillage des cartes réinitialisé")
	s.finish_intro()
	jeu.actualiser(0.0)
	_toucher(HudLayout.HEADER.pause.get_center())
	_bouton("atlas")
	jeu.hud.atlas.select_number(2)
	_verifier(not jeu.hud.layout.menu_buttons("atlas").has("visit"), "Carte verrouillée au début du prologue")
	_bouton("close")
	_bouton("admin")
	_bouton("unlock_all")
	_bouton("close")
	_bouton("atlas")
	_verifier(not s.skip_story and not s.services_unlocked and jeu.hud.layout.menu_buttons("atlas").has("visit"), "Le déblocage Admin ouvre aussi les cartes sans Skip story")
	current_scene.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Mode Admin • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
