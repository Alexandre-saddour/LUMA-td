extends SceneTree
## Vérifie le bandeau animé de déblocage et l’écran plein cadre des succès.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const Transition := preload("res://scripts/presentation/hud/screen_transition.gd")
const Medal := preload("res://scripts/presentation/vfx/succes/medal.gd")
const Ceremony := preload("res://scripts/presentation/vfx/succes/ceremony.gd")

var jeu
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(point: Vector2, tactile := false) -> void:
	var ecran: Vector2 = point + jeu.hud.layout.margin
	for presse in [true, false]:
		var event
		if tactile:
			event = InputEventScreenTouch.new()
		else:
			event = InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = ecran
		event.pressed = presse
		jeu._input(event)
	jeu.actualiser(0.0)

func _touche(code: int, shift := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.shift_pressed = shift
	event.pressed = true
	jeu._input(event)
	jeu.actualiser(0.0)

func _molette(point: Vector2, bouton: int) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = bouton
	event.position = point + jeu.hud.layout.margin
	event.pressed = true
	event.factor = 1.0
	jeu._input(event)
	jeu.actualiser(0.0)

func _avancer(images := 40, dt := 1.0 / 60.0) -> void:
	for i in images:
		jeu.actualiser(dt)

func _illustrations() -> void:
	var toile := HudCanvas.new()
	root.add_child(toile)
	var rendus := {}
	toile.draw.connect(func():
		for id in Achievements.CATALOG:
			# Pendant le mouvement puis dans la collection.
			Medal.draw(toile, id, Vector2.ZERO, 67., .62, .7, -.2, true, .3)
			rendus[id] = Medal.draw(toile, id, Vector2.ZERO, 41., 1.)
			if Achievements.CATALOG[id].tier == "or":
				var origine := Vector2(640, 160)
				toile.move_draw(origine)
				for style in Ceremony.Gold.Style.values():
					# Apparition, révélation, portrait, repli et lecture du bandeau.
					for instant: float in [.22, .48, .85, 1.43, 1.82]:
						Ceremony.Gold.draw(toile, id, instant, instant - Ceremony.START.or, .6, "1 / 72", false, style)
						_verifier(toile._draw_offset == origine and toile._draw_alpha == 1.,
							"Contexte de dessin rétabli après le succès Or %s, variante %d" % [id, style])
				toile.move_draw(Vector2.ZERO)
	, CONNECT_ONE_SHOT)
	await process_frame
	RenderingServer.force_draw(false)
	for id in Achievements.CATALOG:
		_verifier(rendus.get(id, false), "Illustration propre au succès %s" % id)
	toile.free()

func _jouer() -> void:
	await _illustrations()
	root.size = Vector2i(1280, 720)
	jeu = JARDIN.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.sound = false
	s.profile.wallet = GoldWallet.new(5000)
	s.profile.prologue = "complete"
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	jeu.set_process_input(false)
	await process_frame

	var hud: GameHud = jeu.hud
	var panel: AchievementsPanel = hud.achievements_panel
	var toast: AchievementToast = hud.achievement_toast
	_verifier(not panel.visible and not toast.visible and not toast.active, "Écran et bandeau masqués au départ")
	_verifier(toast.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Le bandeau n’intercepte jamais les clics")

	# 1. File d’attente du bandeau lors de plusieurs déblocages simultanés (ex. plateau complet + dette)
	s.achievements._unlock("premiere_victoire")
	s.achievements._unlock("en_plein_vol")
	s.achievements._unlock("boss_umbro")
	_verifier(toast.active and toast.visible and toast.current_id == "premiere_victoire" and toast.queued_count == 2,
		"Premier succès affiché et deux en file d’attente")
	# Le bandeau avance même en pause et indépendamment de la vitesse de simulation
	_touche(KEY_P)
	_verifier(s.modal == "pause", "Ouverture de la pause pendant le bandeau")
	_avancer(40, 0.05)
	_verifier(toast.active and toast.current_id == "premiere_victoire", "Bandeau toujours visible en pause")
	_avancer(30, 0.05)
	_verifier(toast.active and toast.current_id == "en_plein_vol" and toast.queued_count == 1,
		"Passage automatique au deuxième succès (secret)")
	_avancer(70, 0.05)
	_verifier(toast.active and toast.current_id == "boss_umbro" and toast.queued_count == 0,
		"Passage automatique au troisième succès")
	_verifier(toast.notice_y() > 320., "Avis de combat sous l’illustration pendant la révélation Or")
	_avancer(36, 0.05)
	_verifier(toast.notice_y() == 224., "L’avis remonte sous le bandeau déplié")
	_avancer(54, 0.05)
	_verifier(not toast.active and not toast.visible, "Disparition complète après le dernier succès")
	_verifier(toast.notice_y() == 100., "Retour des avis au sommet de l’écran")

	# 2. Ouverture depuis le menu Pause (bouton Succès)
	var pause_btns := hud.layout.menu_buttons("pause")
	_verifier(pause_btns.has("achievements"), "Bouton Succès présent dans le menu Pause")
	_clic(pause_btns.achievements.get_center(), true)
	_verifier(s.modal == "achievements" and panel.visible, "Ouverture de l’écran Succès depuis la pause")
	_verifier(panel.category == "tous" and panel.filter_mode == "all" and panel._items.size() == 72,
		"Affichage initial : tous les 72 succès")
	_verifier(panel._max_scroll > 0.0, "Grille défilante active sur les 72 succès")

	# Un aperçu emprunte uniquement le temps de présentation. Aucun second déblocage.
	var premiere := AchievementsPanel.GRID_AREA.position + Vector2(68, 143)
	var seconde := premiere + Vector2(AchievementsPanel.CARD_WIDTH + AchievementsPanel.COL_GAP, 0)
	var dates := s.achievements.unlocked_at.duplicate()
	_clic(seconde)
	toast.replay("boss_roi")
	_verifier(not toast.active, "Médaille verrouillée sans aperçu")
	_clic(premiere, true)
	_verifier(toast.current_id == "premiere_victoire" and toast._replaying, "Revoir au toucher")
	_avancer(30)
	_clic(premiere + Vector2(0, AchievementsPanel.ROW_STRIDE * 3))
	_verifier(toast.current_id == "boss_umbro" and toast.queued_count == 0, "Passer directement à l’or")
	var duree_or: float = toast._duration
	_avancer(26, .05)
	toast.replay("en_plein_vol")
	_verifier(toast._duration < duree_or and toast._duration > AchievementToast.DISPLAY_DURATION,
		"Temps de lecture du secret et du couronnement")
	_avancer(96, .05)
	_verifier(not toast.active and not panel._presenting and s.achievements.unlocked_at == dates,
		"Aperçu sans changement de compteurs ou de dates")

	# 3. Navigation par catégories (clic + clavier)
	var zones := hud.layout.menu_buttons("achievements")
	_clic(zones.cat_combat.get_center())
	_verifier(panel.category == "combat" and panel._items.size() == 22, "Catégorie Combat (22 succès)")
	_touche(KEY_RIGHT)
	_verifier(panel.category == "arsenal" and panel._items.size() == 14, "Flèche droite -> Arsenal (14 succès)")
	_touche(KEY_LEFT)
	_verifier(panel.category == "combat", "Flèche gauche -> retour Combat")
	_touche(KEY_5)
	_verifier(panel.category == "archipel" and panel._items.size() == 6 and panel._max_scroll == 0.0,
		"Touche 5 -> Archipel (6 succès sans défilement)")
	_touche(KEY_1)
	_verifier(panel.category == "tous" and panel._items.size() == 72, "Touche 1 -> Tous")

	# 4. Filtres par état (Tous / Obtenus / À faire) au clic et à la touche S
	_clic(zones.filter_unlocked.get_center(), true)
	_verifier(panel.filter_mode == "unlocked" and panel._items.size() == 3, "Filtre Obtenus : 3 succès débloqués")
	_touche(KEY_S)
	_verifier(panel.filter_mode == "locked" and panel._items.size() == 69, "Touche S -> Filtre À faire (69)")
	_touche(KEY_S)
	_verifier(panel.filter_mode == "all" and panel._items.size() == 72, "Touche S -> Retour Tous")

	# 5. Défilement (molette, clavier, glisser tactile, barre de défilement)
	_molette(AchievementsPanel.GRID_AREA.get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	panel.stop_scroll()
	_verifier(panel._scroll > 0.0, "Molette bas fait défiler la liste")
	_touche(KEY_END)
	panel.stop_scroll()
	_verifier(is_equal_approx(panel._scroll, panel._max_scroll), "Touche Fin atteint le bas de la liste")
	_touche(KEY_HOME)
	panel.stop_scroll()
	_verifier(is_equal_approx(panel._scroll, 0.0), "Touche Début revient en haut")

	# Glisser vertical sur la grille
	var p0 := premiere + Vector2(0, AchievementsPanel.ROW_STRIDE * 3) + hud.layout.margin
	var press := InputEventScreenTouch.new()
	press.position = p0
	press.pressed = true
	jeu._input(press)
	var drag := InputEventScreenDrag.new()
	drag.position = p0 - Vector2(0, 260)
	jeu._input(drag)
	var rel := InputEventScreenTouch.new()
	rel.position = drag.position
	rel.pressed = false
	jeu._input(rel)
	_verifier(panel._scroll > 100.0 and not toast.active, "Glisser depuis une médaille sans rejouer")
	_clic(premiere + Vector2(0, AchievementsPanel.ROW_STRIDE * 3 - panel._scroll))
	_verifier(toast.current_id == "boss_umbro", "Revoir après défilement")

	# 6. Retour vers la pause puis raccourci H depuis le combat, la victoire et la défaite
	_clic(zones.close.get_center())
	_verifier(s.modal == "pause" and not panel.visible and not toast.active, "Retour sans conserver l’aperçu")
	_touche(KEY_ESCAPE)
	_verifier(s.modal.is_empty(), "Retour au combat")
	_touche(KEY_H)
	_verifier(s.modal == "achievements" and panel.visible, "Raccourci H ouvre les succès depuis le combat")
	toast.replay("premiere_victoire")
	_verifier(s.achievements._unlock("boss_roi"), "Nouveau succès pendant l’aperçu")
	toast.replay("boss_umbro")
	_verifier(toast.current_id == "boss_roi" and toast.queued_count == 0 and not toast._replaying,
		"Priorité au vrai déblocage dans les deux sens")
	_touche(KEY_H)
	_verifier(s.modal.is_empty() and not panel.visible and toast.active, "La fermeture conserve la vraie notification")
	toast.clear()

	# 7. Déblocage réel dans la ville déclenche le bandeau par-dessus Ma ville
	s.menu("city")
	_verifier(s.build_in_city("port-1"), "Réparation du Phare")
	_verifier(s.modal == "city" and toast.active and toast.current_id == "phare_allume",
		"Bandeau affiché immédiatement au déblocage dans Ma ville")
	toast.clear()
	_touche(KEY_ESCAPE)

	# 8. Mode Admin Tout débloquer ne déclenche PAS de bandeau
	_touche(KEY_P)
	s.menu("admin")
	s.unlock_all_purchases()
	_verifier(not toast.active and toast.queued_count == 0, "Tout débloquer (Admin) n’affiche aucun bandeau")
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)

	# 9. Écrans larges + Transition d’écran
	if not jeu._transition:
		jeu._transition = Transition.new(hud, jeu.carte)
		jeu.get_node("Interface").add_child(jeu._transition)
	for taille in [Vector2i(1600, 720), Vector2i(2560, 1257), Vector2i(1920, 1200), Vector2i(1280, 720)]:
		root.size = taille
		await process_frame
		jeu.actualiser(0.0)
		_touche(KEY_P)
		_avancer(40)
		var btn: Rect2 = hud.layout.menu_buttons("pause").achievements
		_clic(btn.get_center() + Vector2(hud.layout.margin.x, 0))
		_verifier(s.modal == "achievements" and panel.visible, "Ouverture sur format %s" % str(taille))
		_avancer(40)
		_clic(hud.layout.menu_buttons("achievements").cat_science.get_center())
		_avancer(20)
		_verifier(panel.category == "science", "Changement de catégorie avec transition sur %s" % str(taille))
		_clic(hud.layout.menu_buttons("achievements").close.get_center())
		_avancer(40)
		_verifier(s.modal == "pause", "Retour à la pause sur %s" % str(taille))
		_touche(KEY_ESCAPE)
		_avancer(40)

	jeu.free()
	print("Succès UI • bandeau et écran • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
