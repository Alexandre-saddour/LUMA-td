extends SceneTree
## Partie pilotée par événements Godot, avec souris, écran tactile et clavier.
## Ce scénario ne change pas les réglages ni le meilleur score du joueur.

const SCENE := preload("res://scenes/niveau_01.tscn")
var jeu
var erreurs := 0
var vus := {}

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(valide: bool, texte: String) -> void:
	if not valide:
		erreurs += 1
		push_error(texte)

func _clic(p: Vector2, touche := false) -> void:
	for presse in [true, false]:
		if touche:
			var doigt := InputEventScreenTouch.new()
			doigt.position = p
			doigt.pressed = presse
			root.push_input(doigt, true)
		else:
			var souris := InputEventMouseButton.new()
			souris.position = p
			souris.button_index = MOUSE_BUTTON_LEFT
			souris.pressed = presse
			root.push_input(souris, true)
	jeu.actualiser(0.0)

func _glisser_barre(debut: Vector2, fin: Vector2, touche := false) -> void:
	if touche:
		var appui := InputEventScreenTouch.new()
		appui.position = debut
		appui.pressed = true
		root.push_input(appui, true)
		var glisse := InputEventScreenDrag.new()
		glisse.position = fin
		root.push_input(glisse, true)
		var relache := InputEventScreenTouch.new()
		relache.position = fin
		relache.pressed = false
		root.push_input(relache, true)
	else:
		var appui := InputEventMouseButton.new()
		appui.position = debut
		appui.button_index = MOUSE_BUTTON_LEFT
		appui.pressed = true
		root.push_input(appui, true)
		var glisse := InputEventMouseMotion.new()
		glisse.position = fin
		root.push_input(glisse, true)
		var relache := InputEventMouseButton.new()
		relache.position = fin
		relache.button_index = MOUSE_BUTTON_LEFT
		relache.pressed = false
		root.push_input(relache, true)
	jeu.actualiser(0.0)

func _touche(code: int, maj := false) -> void:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	evenement.shift_pressed = maj
	evenement.pressed = true
	root.push_input(evenement, true)
	jeu.actualiser(0.0)

func _glisser(debut: Vector2, fin: Vector2) -> void:
	var appui := InputEventScreenTouch.new()
	appui.position = debut
	appui.pressed = true
	root.push_input(appui, true)
	var glisse := InputEventScreenDrag.new()
	glisse.position = fin
	root.push_input(glisse, true)
	jeu.actualiser(0.0)
	_verifier(jeu.session.buy == "comete" and jeu.controls.hover_slot == 1, "Aperçu de la Comète")
	var relache := InputEventScreenTouch.new()
	relache.position = fin
	root.push_input(relache, true)
	jeu.actualiser(0.0)

func _fin_vague() -> void:
	var cycles := 0
	while jeu.session.game.state == "wave" and cycles < 750:
		jeu.session.advance(0.1)
		jeu.actualiser(0.1)
		for c in jeu.session.game.mobs:
			vus[c.species.id] = true
		cycles += 1
		if cycles % 12 == 0:
			await process_frame
	_verifier(cycles < 750, "Vague non terminée")
	await process_frame

func _jouer() -> void:
	jeu = SCENE.instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.profile.city = preload("res://tests/balance.gd").ville_equipee()
	root.add_child(jeu)
	jeu.set_process(false)
	await process_frame
	var initial: Simulation = jeu.session.game
	_touche(KEY_P)
	_clic(HudLayout.MENUS.pause.close.get_center(), true)
	_verifier(jeu.session.modal.is_empty() and jeu.session.game == initial, "La croix reprend la partie")
	_touche(KEY_P)
	_touche(KEY_TAB)
	_touche(KEY_TAB)
	_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(jeu.session.modal.is_empty() and jeu.session.game != initial and jeu.session.game.gold == 150 and jeu.session.city.income_per_wave == 2, "Recommencer au clavier conserve le profil")
	_touche(KEY_C)
	_verifier(jeu.session.modal == "city", "La navigation au clavier ouvre Ma ville")
	# La ville équipée présente les nouveaux bâtiments à la première visite.
	_verifier(jeu.session.dialogue == StoryCatalog.MODULES_BUILDINGS_UNLOCKED, "Annonce des bâtiments en ville")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "city" and not jeu.session.dialogue_active, "Échap termine l’annonce avant la visite")
	_touche(KEY_ESCAPE)
	var places: Array = jeu.session.game.board.slots.map(jeu.carte.to_global)
	_verifier(jeu.carte.acteurs.get_child_count() == 0, "Aucune tour au départ")
	for touche in [KEY_F1, KEY_QUESTION]:
		_touche(touche)
		_verifier(jeu.session.modal.is_empty(), "La touche %s laisse le jeu actif" % OS.get_keycode_string(touche))
	_clic(jeu.hud.layout.cards[0].get_center())
	_clic(places[2])
	_verifier(jeu.session.game.towers[2] != null and jeu.session.game.gold == 75, "Achat à la souris")
	_clic(places[2])
	_clic(HudLayout.MANAGE.sell.get_center())
	_verifier(jeu.session.confirm_sell and jeu.session.game.gold == 75, "Vente à confirmer")
	_clic(HudLayout.MANAGE.sell.get_center())
	_verifier(jeu.session.game.towers[2] == null and jeu.session.game.gold == 150, "Vente au prix initial")
	_glisser(jeu.hud.layout.cards[2].get_center(), places[1])
	_verifier(jeu.session.game.gold == 0 and jeu.session.game.towers[1] != null, "Achat tactile")
	_touche(KEY_1)
	_verifier(jeu.session.buy == "" and jeu.session.game.gold == 0, "Fonds insuffisants")
	# La stratégie Luciole en ouverture conserve les douze cœurs avec l’équilibrage actuel.
	_clic(places[1])
	_clic(HudLayout.MANAGE.sell.get_center())
	_clic(HudLayout.MANAGE.sell.get_center())
	_clic(jeu.hud.layout.cards[0].get_center())
	_clic(places[1])
	_verifier(jeu.session.game.towers[1].definition.id == "luciole" and jeu.session.game.gold == 75, "Changement de tour avant la vague")
	var orbite := Vector2(HudLayout.START.end.x - 72, HudLayout.START.get_center().y)
	var libelle := HudLayout.START.position + Vector2(120, 38)
	_glisser_barre(orbite, Vector2(1570, 850), true)
	_verifier(jeu.session.game.state == "ready" and not jeu.hud.wave_button_pressed, "Relâcher hors de l’orbite annule le lancement")
	_clic(libelle)
	_verifier(jeu.session.game.state == "wave", "Démarrage à la souris")
	_verifier(jeu.hud.hit(orbite) == "pause_wave" and "pause_wave" in jeu.hud.combat_actions(), "Orbite disponible au clavier pour mettre en pause")
	_verifier("city" not in jeu.hud.combat_actions() and "start" not in jeu.hud.combat_actions(), "Le clavier ignore les commandes indisponibles pendant une vague")
	_clic(places[1])
	_verifier(jeu.session.selected != null and "sell" not in jeu.hud.combat_actions() and jeu.hud.hit(HudLayout.MANAGE.sell.get_center()).is_empty(), "Revente verrouillée pendant la vague")
	_clic(HudLayout.MANAGE.sell.get_center())
	_verifier(jeu.session.selected != null and not jeu.session.confirm_sell and jeu.session.game.towers[1] != null, "Clic sur le cadenas de revente sans désélection ni vente")
	jeu.session.sell()
	_verifier(not jeu.session.confirm_sell and jeu.session.game.towers[1] != null and "entre deux vagues" in jeu.hud.notices.label, "Vente refusée pendant la vague")
	_touche(KEY_ESCAPE)
	_touche(KEY_S)
	_verifier(jeu.session.modal.is_empty() and not jeu.session.can_open_skin_shop, "La boutique reste inaccessible depuis le terrain pendant la vague")
	jeu.session.advance(0.7)
	var cadre_combat: Transform2D = jeu.carte.transform
	_clic(orbite, true)
	_verifier(is_equal_approx(jeu.carte.scale.x, cadre_combat.x.x * TerrainCamera.PANEL_SCALE), "Le terrain recule derrière la pause")
	var horloge: float = jeu.session.game.time
	jeu.session.advance(1.0)
	_verifier(jeu.session.game.time == horloge and jeu.session.modal == "pause", "Pause")
	await process_frame
	var boutons: Dictionary = jeu.hud.layout.menu_buttons("pause")
	_verifier(boutons.size() == 8 and jeu.hud.hit(boutons.close.get_center()) == "back", "Huit commandes en pause")
	_verifier(not boutons.has("new_game") and not boutons.has("full"), "Nouvelle partie et plein écran absents de la pause")
	for action in ["resume", "settings", "admin", "restart", "atlas", "achievements", "main_menu"]:
		_verifier(boutons.has(action) and jeu.hud.hit(boutons[action].get_center()) == action, "Bouton en pause • " + action)
	_clic(boutons.settings.get_center(), true)
	var reglages := HudLayout.MENUS.settings
	_verifier(jeu.session.modal == "settings" and MenuNavigation.backdrop(jeu.session.flow) == "pause", "Paramètres au-dessus de la pause")
	_verifier(reglages.keys() == ["close", "sound", "music", "background", "mute_background", "full", "frame_rate"], "Ordre des paramètres")
	for action in reglages:
		var zone: Rect2 = reglages[action]
		_verifier(HudLayout.DIALOGS.settings.encloses(zone) and jeu.hud.hit(zone.get_center()) == ("back" if action == "close" else action), "Zone des paramètres • " + action)
		for autre in reglages:
			_verifier(autre == action or not zone.grow(4).intersects(reglages[autre].grow(4)), "Zones séparées • %s et %s" % [action, autre])
	_verifier(jeu.session.mode_affichage == "auto", "Cadence automatique par défaut")
	_clic(reglages.frame_rate.get_center())
	_verifier(jeu.session.mode_affichage == "fluidite", "Fluidité à la souris")
	_clic(reglages.frame_rate.get_center(), true)
	_verifier(jeu.session.mode_affichage == "eco", "Économie d’énergie au toucher")
	_clic(boutons.resume.get_center())
	jeu.session.advance(1.0)
	_verifier(jeu.session.modal == "settings" and jeu.session.game.time == horloge, "Les paramètres bloquent le jeu et les boutons de pause")
	var piste_son := HudLayout.settings_slider_track("sound")
	var piste_musique := HudLayout.settings_slider_track("music")
	_clic(Vector2(HudLayout.settings_slider_x("sound", 0.50), piste_son.get_center().y))
	_verifier(jeu.session.sound and is_equal_approx(jeu.session.sound_volume, 0.50) and not jeu.session.music, "Volume des sons réglé à la souris")
	_glisser_barre(
		Vector2(HudLayout.settings_slider_x("sound", 0.50), piste_son.get_center().y),
		Vector2(HudLayout.settings_slider_x("sound", 0.75), piste_son.get_center().y),
		false,
	)
	_verifier(is_equal_approx(jeu.session.sound_volume, 0.75) and not jeu.session.music, "Glissement de la barre de volume des sons à la souris")
	_glisser_barre(
		Vector2(HudLayout.settings_slider_x("music", 0.20), piste_musique.get_center().y),
		Vector2(HudLayout.settings_slider_x("music", 0.60), piste_musique.get_center().y),
		true,
	)
	_verifier(jeu.session.music and is_equal_approx(jeu.session.music_volume, 0.60) and is_equal_approx(jeu.session.sound_volume, 0.75),
		"Volume de la musique réglé au toucher indépendamment des sons")
	_clic(HudLayout.settings_mute_rect("sound").get_center())
	_verifier(not jeu.session.sound and jeu.session.music and is_equal_approx(jeu.session.music_volume, 0.60),
		"Icône muet des sons laisse la musique active")
	_clic(HudLayout.settings_mute_rect("sound").get_center())
	_verifier(jeu.session.sound and is_equal_approx(jeu.session.sound_volume, 0.75),
		"Réactivation des sons restaure le volume précédent")
	var molette_bas := InputEventMouseButton.new()
	molette_bas.position = piste_son.get_center()
	molette_bas.button_index = MOUSE_BUTTON_WHEEL_DOWN
	molette_bas.pressed = true
	root.push_input(molette_bas, true)
	var molette_haut := InputEventMouseButton.new()
	molette_haut.position = piste_musique.get_center()
	molette_haut.button_index = MOUSE_BUTTON_WHEEL_UP
	molette_haut.pressed = true
	root.push_input(molette_haut, true)
	jeu.actualiser(0.0)
	_verifier(is_equal_approx(jeu.session.sound_volume, 0.70) and is_equal_approx(jeu.session.music_volume, 0.65),
		"Molette sur les barres de volume")
	_verifier(not jeu.session.run_in_background and not jeu.session.mute_in_background, "Options d’arrière-plan désactivées par défaut")
	_clic(reglages.background.get_center())
	_verifier(jeu.session.run_in_background, "Jeu en arrière-plan activé à la souris")
	_clic(reglages.background.get_center(), true)
	_verifier(not jeu.session.run_in_background, "Jeu en arrière-plan désactivé au toucher")
	_clic(reglages.mute_background.get_center())
	_verifier(jeu.session.mute_in_background, "Muet en arrière-plan activé à la souris")
	_clic(reglages.mute_background.get_center(), true)
	_verifier(not jeu.session.mute_in_background, "Muet en arrière-plan désactivé au toucher")
	_clic(HudLayout.settings_mute_rect("music").get_center(), true)
	_clic(HudLayout.settings_mute_rect("sound").get_center())
	_clic(reglages.close.get_center())
	_verifier(jeu.session.modal == "pause" and not jeu.session.sound and not jeu.session.music, "Retour à la pause par la croix")
	_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(jeu.session.modal == "settings", "Paramètres au clavier")
	_touche(KEY_TAB)
	_touche(KEY_RIGHT)
	_verifier(is_equal_approx(jeu.session.sound_volume, 0.05), "Volume des sons augmenté au clavier")
	_touche(KEY_RIGHT, true)
	_verifier(is_equal_approx(jeu.session.sound_volume, 0.15), "Pas rapide Maj+Droite sur le volume des sons")
	_touche(KEY_SPACE)
	_verifier(not jeu.session.sound, "Coupure des sons par Espace au clavier")
	_touche(KEY_TAB)
	_touche(KEY_RIGHT, true)
	_verifier(is_equal_approx(jeu.session.music_volume, 0.10), "Volume de la musique réglé au clavier")
	_touche(KEY_SPACE)
	_verifier(not jeu.session.music, "Coupure de la musique par Espace au clavier")
	_touche(KEY_TAB)
	_touche(KEY_SPACE)
	_verifier(jeu.session.run_in_background, "Jeu en arrière-plan activé au clavier")
	_touche(KEY_TAB)
	_touche(KEY_SPACE)
	_verifier(jeu.session.mute_in_background, "Muet en arrière-plan activé au clavier")
	_touche(KEY_TAB)
	_verifier(jeu.hud.hover == "full", "Plein écran après les options d’arrière-plan")
	_touche(KEY_SPACE)
	_verifier(jeu.session.fullscreen and jeu.session.modal == "settings", "Plein écran activé au clavier sans quitter les paramètres")
	_touche(KEY_TAB)
	_verifier(jeu.hud.hover == "frame_rate", "Sélecteur après le plein écran")
	_touche(KEY_TAB)
	_verifier(jeu.hud.hover == "back", "Retour après le sélecteur")
	_touche(KEY_TAB, true)
	_touche(KEY_LEFT)
	_verifier(jeu.session.mode_affichage == "fluidite", "Maj+Tab puis flèche gauche")
	_touche(KEY_RIGHT)
	_verifier(jeu.session.mode_affichage == "eco", "Flèche droite")
	_touche(KEY_ENTER)
	_verifier(jeu.session.mode_affichage == "auto", "Retour à Automatique par Entrée")
	_touche(KEY_SPACE)
	_verifier(jeu.session.mode_affichage == "fluidite" and jeu.session.modal == "settings", "Espace applique Fluidité dans les paramètres")
	var pref_path := "user://partie_bg_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var pref := Preferences.new(pref_path)
	jeu.session.set_sound_volume(0.80)
	jeu.session.set_music_volume(0.35)
	_verifier(pref.save(jeu.session, jeu.level.id) == OK, "Sauvegarde des réglages arrière-plan et des volumes")
	var relu := Luma.new_session()
	pref.read(relu, jeu.level.id)
	_verifier(relu.fullscreen and relu.mode_affichage == "fluidite", "Relecture du plein écran et de la cadence manuelle")
	_verifier(relu.run_in_background and relu.mute_in_background and is_equal_approx(relu.sound_volume, 0.80) and is_equal_approx(relu.music_volume, 0.35),
		"Relecture des réglages arrière-plan et des volumes")
	_verifier(pref.reset_progress() == OK, "Réinitialisation conserve les paramètres")
	var apres_reset := Luma.new_session()
	pref.read(apres_reset, jeu.level.id)
	_verifier(apres_reset.fullscreen and apres_reset.mode_affichage == "fluidite", "Plein écran et cadence conservés après nouvelle partie")
	_verifier(apres_reset.run_in_background and apres_reset.mute_in_background and is_equal_approx(apres_reset.sound_volume, 0.80) and is_equal_approx(apres_reset.music_volume, 0.35),
		"Réglages arrière-plan et volumes conservés après nouvelle partie")
	jeu.session.set_sound_volume(0.0)
	jeu.session.set_music_volume(0.0)
	jeu.session.toggle_mute_in_background()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pref_path))
	_touche(KEY_ESCAPE)
	_touche(KEY_TAB)
	_touche(KEY_TAB)
	_touche(KEY_ENTER)
	_verifier(jeu.session.modal == "admin" and MenuNavigation.backdrop(jeu.session.flow) == "pause", "Panneau Admin au clavier")
	_touche(KEY_TAB)
	_touche(KEY_SPACE)
	_verifier(jeu.session.wallet.admin and jeu.session.modal == "admin", "Activation des achats gratuits au clavier")
	_touche(KEY_ENTER)
	_verifier(not jeu.session.wallet.admin, "Désactivation du mode Admin au clavier")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "pause", "Retour au menu pause")
	jeu.session.menu("new_game")
	jeu.session.menu("reset_error")
	_verifier(jeu.session.modal == "reset_error" and MenuNavigation.backdrop(jeu.session.flow) == "pause",
		"Une erreur de réinitialisation remplace la confirmation")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "pause", "Retour direct à la pause après une erreur")
	_touche(KEY_SPACE)
	_verifier(jeu.carte.transform.is_equal_approx(cadre_combat), "Le cadrage de combat est restauré après la pause")
	jeu.controls.focus_lost()
	_verifier(jeu.session.modal.is_empty(), "Perte de focus sans pause quand arrière-plan actif")
	jeu.session.toggle_run_in_background()
	jeu.controls.focus_lost()
	_verifier(jeu.session.modal == "pause", "Perte de focus met en pause par défaut")
	_touche(KEY_SPACE)
	_verifier(jeu.session.modal.is_empty(), "Reprise après pause sur perte de focus")
	var vitesse := HudLayout.HEADER.speed.get_center()
	for facteur in [2, 3, 4, 5]:
		if facteur % 2 == 0:
			_clic(vitesse, facteur == 2)
		else:
			_touche(KEY_V)
		_verifier(jeu.session.speed == facteur, "Sélection de la vitesse ×%d" % facteur)
		horloge = jeu.session.game.time
		jeu.session.advance(0.1)
		_verifier(is_equal_approx(jeu.session.game.time - horloge, 0.1 * facteur), "Temps de vague à ×%d" % facteur)
	_touche(KEY_V)
	_verifier(jeu.session.speed == 1, "Retour à la vitesse normale après ×5")
	for i in 4:
		_clic(vitesse, true)
	_verifier(jeu.session.speed == 5, "Vitesse ×5 au tactile")
	await _fin_vague()
	_verifier(jeu.session.game.gold == 166 and jeu.session.game.life == 12, "Fin de la vague 1")
	_verifier(jeu.session.game.current_wave.income == 84 + 5 + 2, "Butin, bonus et revenu de ville de la première vague")
	_clic(places[1])
	_verifier("sell" in jeu.hud.combat_actions() and jeu.hud.hit(HudLayout.MANAGE.sell.get_center()) == "sell", "Revente déverrouillée entre deux vagues")
	_touche(KEY_ESCAPE)
	var cartes := {}
	for index in jeu.hud.layout.cards:
		cartes[jeu.session.game.catalog[index].id] = jeu.hud.layout.cards[index].get_center()
	for action in preload("res://tests/balance.gd").LASER_FIRST.slice(1):
		if not action.is_empty():
			_clic(places[action[0]], true)
			if action.size() == 1:
				_touche(KEY_A)
			else:
				_clic(cartes[action[1]], true)
		_touche(KEY_SPACE)
		await _fin_vague()
		print("Vague %d • %d cœurs • %d or" % [jeu.session.game.wave, jeu.session.game.life, jeu.session.game.gold])
	_verifier(jeu.session.modal == "won" and jeu.session.game.life == 12 and jeu.session.game.gold == 1237 and jeu.session.best == 3, "Victoire parfaite")
	_verifier(vus.keys() == ["pom", "carapace"] and jeu.session.game.defeated == 291, "Les 291 Pom et Carapaces du jardin")
	_verifier(jeu.hud.hit(HudLayout.PANEL_CLOSE.get_center()).is_empty(), "Aucune croix sur le bilan de victoire")
	for point in [Vector2(1474, 821), Vector2(1752, 821)]:
		_verifier(jeu.hud.hit(point).is_empty(), "Aucun ancien bouton de service sur la victoire")
	var victoire: Dictionary = jeu.hud.layout.menu_buttons("won")
	_verifier(victoire.has("city") and not victoire.has("close"), "Bouton Ma ville sans croix sur la victoire")
	_touche(KEY_S)
	_verifier(jeu.session.modal == "won", "Pas d’accès direct à la boutique depuis la victoire")
	_touche(KEY_B)
	_verifier(jeu.session.modal == "atlas" and jeu.hud.atlas.current.stars == 3, "Bestiaire et nouveau record après la victoire")
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "won", "Retour au résultat après le bestiaire")
	_clic(jeu.hud.layout.menu_buttons("won").restart.get_center())
	_verifier(jeu.session.game.wave == 0 and jeu.session.game.gold == 1237 and jeu.session.speed == 1, "Relance avec le solde conservé")
	_verifier(jeu.session.game.towers.count(null) == 15, "Tous les socles libres après une victoire")
	_touche(KEY_P)
	for point in [Vector2(795, 699), Vector2(762, 789), Vector2(992, 789), Vector2(1189, 789)]:
		_verifier(jeu.hud.hit(point).is_empty(), "Aucune zone invisible à l’emplacement des anciens boutons")
	var avant_pause: Simulation = jeu.session.game
	_clic(boutons.resume.get_center(), true)
	_verifier(jeu.session.modal == "" and jeu.session.game == avant_pause, "Reprise tactile de la même partie")
	_touche(KEY_V)
	_touche(KEY_SPACE)
	await _fin_vague()
	_verifier(jeu.session.modal == "lost" and jeu.session.game.life == 0 and jeu.session.game.wave == 1, "Défaite sans tours")
	_verifier(jeu.session.game.gold == 1237, "Le solde initial est restauré après la défaite")
	var defaite: Dictionary = jeu.hud.layout.menu_buttons("lost")
	_verifier(defaite.keys() == ["city", "restart"], "Seuls Ma ville et Réessayer figurent sur le bilan")
	_verifier(jeu.hud.hit(HudLayout.PANEL_CLOSE.get_center()).is_empty(), "Aucune croix sur le bilan de défaite")
	_clic(defaite.city.get_center(), true)
	_verifier(jeu.session.modal == "city", "Ville après une défaite")
	_clic(CityView.RETOUR.get_center(), true)
	_verifier(jeu.session.modal == "lost", "Retour au résultat après la visite")
	_touche(KEY_S)
	_verifier(jeu.session.modal == "lost", "Pas d’accès direct à la boutique depuis la défaite")
	_touche(KEY_B)
	_verifier(jeu.session.modal == "atlas" and jeu.hud.atlas.current.stars == 3, "Bestiaire après la défaite et record conservé")
	_touche(KEY_B)
	_verifier(jeu.session.modal == "lost", "Retour au résultat depuis le bestiaire")
	_clic(defaite.restart.get_center())
	_verifier(jeu.session.game.gold == 1237 and jeu.session.game.life == 12, "Relance après la défaite")
	_verifier(jeu.session.game.towers.count(null) == 15, "Tous les socles libres après une défaite")
	# Après une victoire, passer par la ville puis quitter ouvre directement la carte suivante.
	jeu.session.game.state = "won"
	jeu.session.game.events.finished.emit(true)
	jeu.actualiser(0.0)
	_clic(jeu.hud.layout.menu_buttons("won").city.get_center(), true)
	_verifier(jeu.session.modal == "city", "Ville depuis le bouton du bilan de victoire")
	_touche(KEY_S)
	_verifier(jeu.session.modal == "city" and jeu.hud.city.selection == CityState.SKIN_SHOP, "Repérage de la boutique dans la ville")
	_clic(jeu.hud.city._bouton_fiche().get_center())
	_verifier(jeu.session.can_open_skin_shop and jeu.session.game.gold == 1057, "Déblocage de la boutique")
	_touche(KEY_S)
	_verifier(jeu.session.modal == "skins", "Boutique ouverte depuis la ville")
	_touche(KEY_DOWN) # Les veilleurs du port
	_touche(KEY_1)
	_touche(KEY_ENTER)
	_touche(KEY_ESCAPE)
	_verifier(jeu.session.modal == "city", "Retour à la ville après achat")
	if jeu.session.dialogue_active:
		_touche(KEY_ESCAPE)
	var precedent: Node = jeu
	_touche(KEY_ESCAPE)
	while not current_scene or current_scene == precedent:
		await process_frame
	jeu = current_scene
	jeu.set_process(false)
	_verifier(jeu.level.number == 2 and jeu.session.modal == "" and jeu.session.game.gold == 1037, "Quitter la ville après une victoire ouvre directement la carte suivante avec le solde à jour")
	await process_frame
	print("Fin du test du niveau • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

