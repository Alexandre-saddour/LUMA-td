extends SceneTree
## Vérifie le réglage narratif à travers les commandes du jeu et la sauvegarde.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const PLAN := preload("res://tests/campagne.gd").PLAN_JARDIN
var fichier := "user://skip_story_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(point: Vector2) -> void:
	for etat in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point + current_scene.hud.layout.margin
		event.pressed = etat
		current_scene._input(event)
	if current_scene:
		current_scene.actualiser(0.0)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	current_scene._input(event)
	if current_scene:
		current_scene.actualiser(0.0)

func _bouton(id: String) -> void:
	var rect: Rect2 = current_scene.hud.layout.menu_buttons(current_scene.session.modal)[id]
	_clic(rect.get_center())

func _profil() -> GameSession:
	var lu := Luma.new_session()
	stockage.read(lu, current_scene.level.id)
	return lu

func _basculer(actif: bool, clavier := false) -> void:
	var s: GameSession = current_scene.session
	_clic(HudLayout.HEADER.pause.get_center())
	_bouton("admin")
	if clavier:
		for i in 2:
			_touche(KEY_TAB)
		_touche(KEY_SPACE)
	else:
		_bouton("skip_story")
	_verifier(s.skip_story == actif and _profil().skip_story == actif, "Réglage enregistré : " + str(actif))
	_bouton("close")
	_bouton("resume")

func _acces(ouverts: bool) -> void:
	var hud: GameHud = current_scene.hud
	_verifier(not HudLayout.HEADER.has("skins") and "skins" not in hud.combat_actions(), "Aucun bouton Skins dans le bandeau de jeu")
	var point: Vector2 = HudLayout.HEADER.city.get_center()
	_verifier((hud.hit(point) == "city") == ouverts and ("city" in hud.combat_actions()) == ouverts, "Accès city")
	_clic(point)
	if ouverts:
		_verifier(current_scene.session.modal == "city", "Ouverture de city")
		_touche(KEY_ESCAPE)
	_verifier(current_scene.session.modal.is_empty(), "Retour au combat")

func _perdre_sans_ville() -> void:
	var s: GameSession = current_scene.session
	s.launch()
	for i in 1600:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	current_scene.actualiser(0.0)
	_verifier(s.modal == "lost" and not s.services_unlocked and not s.can_visit_city, "Défaite sur la carte 1 : ville verrouillée même avec Skip story")
	_verifier(current_scene.hud.layout.menu_buttons("lost").keys() == ["restart"], "Bouton Ma ville absent du menu de défaite")
	_touche(KEY_C)
	s.menu("city")
	_verifier(s.modal == "lost", "Impossible d’ouvrir la ville depuis la défaite")
	_bouton("restart")
	_verifier(s.modal.is_empty() and s.profile.prologue == "defend", "Relance après défaite sans débloquer la ville")

func _jouer() -> void:
	var jeu := JARDIN.instantiate()
	jeu._storage = stockage
	jeu.session.sound = false
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	var s: GameSession = jeu.session
	_verifier(s.modal == "intro" and not s.skip_story, "Histoire active par défaut")
	var cadre: Transform2D = jeu.carte.transform
	for i in 200:
		jeu.actualiser(0.1)
		if jeu._prologue.arriving:
			break
	jeu.actualiser(0.1)
	s.toggle_skip_story()
	jeu.actualiser(0.0)
	_verifier(s.modal.is_empty() and jeu.carte.transform == cadre and not jeu._prologue.visible, "Séquence interrompue sans décaler le terrain")
	var ciel: ExtendedSky = jeu._extended_sky
	_verifier(not ciel._arrival and ciel._terrain.material == ciel._terrain_material, "Le ciel d'arrivée est désactivé après Skip story")
	_acces(false)
	_basculer(false)
	_acces(false)
	_basculer(true, true)
	_acces(false)
	_verifier(not s.can_visit_map_number(2), "Skip story ne débloque pas les cartes non visitées")
	_perdre_sans_ville()
	for actions in PLAN:
		for action in actions:
			var ok := s.game.improve(action[0]) if action.size() == 1 else s.game.build(action[0], action[1])
			_verifier(ok, "Construction de la défense")
		s.launch()
		for i in 1600:
			s.advance(0.1)
			if s.game.state != "wave":
				break
		jeu.actualiser(0.0)
	_verifier(s.modal == "won" and s.profile.prologue == "complete" and s.services_unlocked and not jeu._prologue.visible, "Première victoire sans transmission ni achat imposé")
	_verifier(s.game.gold == 1101 and s.city.built == PackedStringArray([CityState.LIGHTHOUSE]), "Phare reconstruit gratuitement")
	_verifier(not jeu.hud.city.carte.chantier, "Pas de montage ni d'attente pour le phare avec Skip story")
	var lu := _profil()
	_verifier(stockage.resume(lu, s.game.level, s.game.board, stockage.active_run()) and lu.modal == "won" and lu.services_unlocked and lu.city.built == s.city.built and lu.skip_story, "Victoire et phare restaurés")
	_touche(KEY_C)
	_verifier(not s.shows_skin_shortcut and not jeu.hud.city.skins_button.has_area(), "Bouton Skins absent du volet gauche avant la carte 3")
	jeu.hud.city.activer("lieu_" + CityState.SKIN_SHOP)
	var prix_boutique: int = s.city.sites[CityState.SKIN_SHOP].coutOr
	_touche(KEY_ENTER)
	_verifier(s.can_open_skin_shop and s.game.gold == 1101 - prix_boutique and _profil().can_open_skin_shop, "Boutique débloquée et sauvegardée après la première victoire")
	_verifier(jeu.hud.city.skins_button.has_area(), "Bouton Skins affiché après réparation")
	_verifier(jeu.hud.city.carte.chantier != null, "Les réparations volontaires restent animées avec Skip story")
	_touche(KEY_ENTER)
	_verifier(s.modal == "skins", "Ouverture de la boutique réparée")
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	_verifier(jeu.level.number == 2 and jeu.session.modal == "" and jeu.session.skip_story and jeu.session.services_unlocked, "Quitter la ville après victoire ouvre la carte suivante avec le réglage transmis")
	_acces(true)
	_basculer(false)
	_acces(true)
	# Dialogue d’histoire sur la carte et en ville : masquer le bandeau inférieur sans superposition.
	var s2: GameSession = jeu.session
	_verifier(s2.queue_dialogue(StoryCatalog.map_intro_for("niveau_croissant")), "Dialogue sur carte mis en file")
	jeu.actualiser(0.0)
	_verifier(jeu._prologue.dialogue_visible and jeu.hud.dialogue_visible and not jeu.hud.towers.visible and jeu.hud.hit(HudLayout.HEADER.city.get_center()).is_empty(),
			"Dialogue sur carte masque le bandeau inférieur et bloque les clics dessous")
	_touche(KEY_ESCAPE)
	_verifier(not jeu._prologue.dialogue_visible and not jeu.hud.dialogue_visible and jeu.hud.towers.visible,
			"Fin du dialogue sur carte restaure les cartes de tours")
	s2.menu("city")
	_verifier(s2.queue_dialogue(StoryCatalog.building_scene_for("port-2")), "Dialogue en ville mis en file")
	for i in 60:
		jeu.actualiser(0.1)
		if not jeu._transition or not jeu._transition.visible:
			break
	_verifier(jeu._prologue.dialogue_visible and jeu.hud.city.dialogue_visible and jeu.hud.city.hit(CityView.REPERER.get_center()).is_empty(),
			"Dialogue en ville masque la barre d’objectif dessous")
	_touche(KEY_ESCAPE)
	_verifier(not jeu._prologue.dialogue_visible and not jeu.hud.city.dialogue_visible and jeu.hud.city.hit(CityView.REPERER.get_center()) == "objectif",
			"Fin du dialogue en ville restaure la barre d’objectif")
	s2.back()
	for i in 60:
		jeu.actualiser(0.1)
		if not jeu._transition or not jeu._transition.visible:
			break
	# Arc modules avec Skip story actif : ni dialogue, ni redirection forcée, ni clignotement.
	_basculer(true)
	s2.wallet.credit(3000)
	s2.menu("city")
	for i in 60:
		jeu.actualiser(0.1)
		if not jeu._transition or not jeu._transition.visible:
			break
	_verifier(s2.build_in_city("technologie") and not s2.dialogue_active, "Centre réparé sans dialogue avec Skip story")
	s2.menu("tech")
	_verifier(s2.research("ARM_01"), "Mécanique d’armement")
	s2.back()
	s2.back()
	s2.profile.record_stars("niveau_3", 1)
	s2.menu("city")
	for i in 60:
		jeu.actualiser(0.1)
		if not jeu._transition or not jeu._transition.visible:
			break
	_verifier(s2.modal == "city" and not s2.dialogue_active and not jeu._prologue.dialogue_visible
			and s2.highlight_tech.is_empty() and s2.profile.has_seen_story(StoryCatalog.ASSEMBLY_UNLOCKED),
			"Skip story saute L1-MOD-01 sans redirection ni clignotement")
	s2.menu("tech")
	_verifier(s2.research("ARM_07"), "Achat ARM_07 avec Skip story")
	s2.back()
	jeu.actualiser(0.0)
	_verifier(s2.modal == "city" and not s2.dialogue_active and not jeu._prologue.dialogue_visible
			and s2.profile.has_seen_story(StoryCatalog.MODULES_BUILDINGS_UNLOCKED),
			"Skip story saute L1-MOD-02 au retour en ville")
	_verifier(s2.build_in_city("atelier") and s2.build_in_city("genetique") and not s2.dialogue_active,
			"Skip story saute L1-VILLE-06 et L1-VILLE-07")
	s2.menu("workshop")
	_verifier(s2.research("M100") and not s2.dialogue_active and not jeu._prologue.dialogue_visible
			and s2.profile.has_seen_story(StoryCatalog.FIRST_MODULE_CRAFTED),
			"Skip story saute L1-MOD-03 au premier module fabriqué")
	s2.back()
	s2.back()
	for i in 60:
		jeu.actualiser(0.1)
		if not jeu._transition or not jeu._transition.visible:
			break
	# Basculer Skip story en plein clignotement coupe immédiatement la surbrillance.
	s2.highlight_tech = Research.WORKSHOP_UNLOCK
	s2.skip_story = false
	s2.toggle_skip_story()
	_verifier(s2.highlight_tech.is_empty(), "Activer Skip story efface le clignotement en cours")
	_clic(HudLayout.HEADER.pause.get_center())
	_bouton("main_menu")
	await scene_changed
	current_scene.nouvelle.pressed.emit()
	current_scene.effacer.pressed.emit()
	await scene_changed
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(s.game.level.number == 1 and s.skip_story and s.modal.is_empty() and s.profile.prologue == "defend" and not s.services_unlocked and not jeu._prologue.visible, "Nouvelle partie directement jouable avec services verrouillés")
	_verifier(s.game.gold == 0 and s.city.built.is_empty(), "Progression réinitialisée")
	_acces(false)
	var reprise := _profil()
	_verifier(stockage.resume(reprise, s.game.level, s.game.board, stockage.active_run()) and reprise.modal.is_empty() and reprise.skip_story and not reprise.services_unlocked, "Le mode et le verrouillage sont conservés à la reprise")
	_perdre_sans_ville()
	current_scene.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Skip story • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
