extends SceneTree
## godot --headless --script res://tests/transitions.gd
## Sans --headless, contrôle aussi les images produites par le compositeur.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const Transition := preload("res://scripts/presentation/hud/screen_transition.gd")
var jeu
var erreurs := 0
var rendu := DisplayServer.get_name() != "headless"

func _initialize() -> void:
	_parcourir.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _plans(combat: bool, archipel: bool, texte: String) -> void:
	_verifier(jeu.carte.is_visible_in_tree() == combat and jeu._extended_sky.is_visible_in_tree() == combat
		and jeu.hud.city.carte.is_visible_in_tree() == archipel and jeu.hud.is_visible_in_tree(), texte)

func _chroma(image: Image, zone: Rect2) -> float:
	var total := 0.0
	for y in 18:
		for x in 24:
			var uv := zone.position + zone.size * Vector2((x + 0.5) / 24, (y + 0.5) / 18)
			var c := image.get_pixelv(Vector2i(uv * Vector2(image.get_size())))
			total += maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))
	return total / (18 * 24)

func _avancer(images := 40) -> void:
	for i in images:
		jeu.actualiser(1.0 / 60.0)

func _dessiner() -> void:
	await process_frame
	if rendu:
		RenderingServer.force_draw(false)

func _clavier(touche: int) -> void:
	var event := InputEventKey.new()
	event.keycode = touche
	event.pressed = true
	jeu._input(event)
	if jeu.is_inside_tree():
		jeu.actualiser(0.0)

func _clic(point: Vector2, tactile := false) -> void:
	for etat in [true, false]:
		var event
		if tactile:
			event = InputEventScreenTouch.new()
		else:
			event = InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = point + jeu.hud.layout.margin
		event.pressed = etat
		jeu._input(event)
	if jeu.is_inside_tree():
		jeu.actualiser(0.0)

func _bouton(rect: Rect2, rayon: float, retour: bool, texte: String) -> void:
	var transition: Transition = jeu._transition
	var box = transition._shader.get_shader_parameter("button")
	var r = transition._shader.get_shader_parameter("corner_radius")
	_verifier(transition.visible and transition._effect == Transition.BUTTON and transition._returning == retour
		and box == Rect2(rect.position + jeu.hud.layout.margin, rect.size) and r == rayon, texte)

func _avance_sur_smoothstep() -> float:
	var transition: Transition = jeu._transition
	var t := transition._time / transition._duration
	var reference := smoothstep(Transition.BUTTON_HOLD, 1.0, 1.0 - t if transition._returning else t)
	var ouverture: float = transition._shader.get_shader_parameter("button_open")
	return reference - ouverture if transition._returning else ouverture - reference

func _parallaxe() -> void:
	var transition: Transition = jeu._transition
	var menus: Node = jeu.hud.get_node("Menus")
	var planete := jeu.carte.get_node("Decor/Planete") as Sprite2D
	var brise := jeu.carte.get_node("Decor/Brise") as Node2D
	var echelle := planete.global_scale.x
	var origine := planete.offset
	var vent := brise.position
	var terrain: Transform2D = jeu.carte.transform
	_clic(HudLayout.PILOT_PORTRAIT.get_center() - Vector2(102, 0), true)
	_avancer(10)
	var recul: float = (terrain.x.x - jeu.carte.scale.x) / (terrain.x.x - transition._to.x.x)
	_verifier(jeu.session.modal == "pilots" and transition._panel_visible > recul and recul > 0.0, "Le volet précède le terrain")
	_verifier(menus.glide > 0.0 and transition.field_depth > 0.0 and transition.field_depth < 1.0, "Glissement des portraits")
	_verifier(planete.global_scale.x / echelle > jeu.carte.scale.x / terrain.x.x, "La planète recule moins que l’île")
	_verifier(brise.position.x < vent.x and planete.offset != origine, "Plans de profondeur indépendants")
	_avancer()
	var decale := planete.offset
	_verifier(menus.glide == 0.0 and transition.field_depth == 1.0, "Les portraits rejoignent les zones de clic")
	_verifier(transition._veil.visible and not transition._filtered_frame.visible, "Terrain grisé derrière les pilotes, compositeur au repos")
	_verifier(jeu.carte.to_global(terrain.affine_inverse() * Transition.CENTER).is_equal_approx(Transition.CENTER), "Le pilote recouvre la carte sans décaler son centre")
	_clavier(KEY_ESCAPE)
	_avancer()
	_verifier(planete.offset == origine and brise.position == vent and transition.field_depth == 0.0, "Retour exact du décor")
	_clavier(KEY_P)
	_avancer()
	_verifier(planete.offset == decale, "Même profondeur pendant la pause")
	_clavier(KEY_ESCAPE)
	_avancer()

func _parcourir() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 720)
	jeu = JARDIN.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.sound = false
	s.skip_story = true
	s.profile.wallet = GoldWallet.new(1000)
	s.profile.record_visit("niveau_2")
	s.city.restore(PackedStringArray(["port-13", "port-10", CityState.SKIN_SHOP]))
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	# Seuls les événements injectés par _clavier et _clic pilotent ce parcours.
	jeu.set_process_input(false)
	var hud: GameHud = jeu.hud
	if not rendu:
		# Les autres simulations sans écran conservent leurs changements instantanés.
		jeu._transition = Transition.new(hud, jeu.carte)
		jeu.get_node("Interface").add_child(jeu._transition)
	var transition: Transition = jeu._transition
	_parallaxe()
	_clavier(KEY_PLUS)
	hud.camera.deplacer(Vector2(-85, -120))
	var cadre: Transform2D = jeu.carte.transform
	var point: Vector2 = jeu.carte.to_local(Transition.CENTER)
	jeu.actualiser(0.0)
	await _dessiner()
	await _dessiner()
	var avant := root.get_texture().get_image() if rendu else null
	_clavier(KEY_P)
	_verifier(transition.visible and jeu.carte.transform.is_equal_approx(cadre), "Départ depuis le cadrage agrandi")
	await _dessiner()
	if rendu:
		var photo := transition._capture.get_texture().get_image()
		_verifier(photo.get_size() == avant.get_size(), "Copie à la résolution de rendu")
		_verifier(avant.compute_image_metrics(photo, false).mean < 0.01, "Continuité sur la première image")
	_avancer(7)
	var milieu: Transform2D = jeu.carte.transform
	_verifier(milieu.x.x < cadre.x.x and milieu.x.x > cadre.x.x * TerrainCamera.PANEL_SCALE, "Léger recul progressif")
	_verifier(jeu.carte.to_global(point).is_equal_approx(Transition.CENTER), "Le centre du combat reste fixe pendant le recul")
	_verifier(hud.get_node("Menus").position.x > 0 and transition._filtered_frame.visible, "Le volet glisse devant le terrain")
	var profondeur := transition.field_depth
	_clavier(KEY_ESCAPE)
	_verifier(jeu.carte.transform.is_equal_approx(milieu) and transition.field_depth == profondeur, "Demi-tour sans saut de caméra ni de décor")
	_avancer()
	_verifier(not transition.visible and not transition._capture and jeu.carte.transform.is_equal_approx(cadre), "Retour exact et libération de la capture")
	_verifier(not transition._veil.visible, "Retour de la couleur après inversion du volet")
	_clavier(KEY_P)
	_avancer()
	var pause: Transform2D = jeu.carte.transform
	_plans(true, false, "Le combat reste visible sous le volet de pause")
	s.menu("switch")
	_avancer()
	_plans(true, false, "Une confirmation sans atlas garde le combat")
	s.back()
	_avancer()
	_verifier(is_equal_approx(pause.x.x / cadre.x.x, 0.95) and jeu.carte.to_global(point).is_equal_approx(Transition.CENTER), "Pause centrée sur la vue agrandie")
	if rendu:
		await _dessiner()
		var image := root.get_texture().get_image()
		var terrain := Rect2(0.1, 0.25, 0.5, 0.5)
		var panneau := Rect2(0.74, 0.15, 0.22, 0.7)
		_verifier(_chroma(image, terrain) < _chroma(avant, terrain) * 0.45, "La pause désature la scène")
		_verifier(_chroma(image, panneau) > 0.18, "Le panneau conserve ses couleurs")
	s.menu("new_game")
	_avancer()
	_verifier(MenuNavigation.backdrop(s.flow) == "pause" and jeu.carte.transform.is_equal_approx(pause) and transition.field_depth == 1.0, "Confirmation au-dessus de la pause")
	_clavier(KEY_ESCAPE)
	_clavier(KEY_ESCAPE)
	_avancer(4)
	_clavier(KEY_P)
	_avancer()
	_clavier(KEY_P)
	_avancer()
	_verifier(jeu.carte.transform.is_equal_approx(cadre), "Réouverture pendant le retour au jeu")
	_clavier(KEY_C)
	_verifier(transition.visible and transition._effect == Transition.CITY and not transition._returning, "Transition nuageuse du combat vers Ma ville")
	_avancer(18)
	var trajet_ville := transition._city_state
	_verifier(trajet_ville.ribbon_t > 0.1 and jeu.carte.scale.x < cadre.x.x and hud.city.carte.modulate.a > 0.1, "Rideau de nuages, fuite de la carte et montée de la ville")
	var rideau_avant := trajet_ville.ribbon_t
	_clavier(KEY_ESCAPE)
	_verifier(transition.visible and transition._effect == Transition.CITY and transition._returning and is_equal_approx(transition._city_state.ribbon_t, rideau_avant), "Demi-tour combat ↔ ville sans saut")
	_clavier(KEY_C)
	_avancer(75)
	_verifier(not transition.visible and hud.city.visible and hud.city.carte.draw_sky and hud.city.carte.draw_planet and hud.city.carte.modulate.a == 1.0, "Ville stabilisée après le voyage")
	_plans(false, true, "Seul le plateau est occulté à l’arrivée en ville")
	var ville := hud.city.carte.transform
	var raccourci := hud.city._raccourci(0)
	_clic(raccourci.position + Vector2(26, 21), true)
	_bouton(raccourci, 20, false, "Contour du raccourci carré après un toucher excentré")
	_avancer(10)
	_verifier(_avance_sur_smoothstep() > 0.0, "Accélération du raccourci de bâtiment")
	_clavier(KEY_ESCAPE)
	_bouton(raccourci, 20, true, "Le demi-tour conserve le raccourci")
	_avancer(5)
	_verifier(_avance_sur_smoothstep() > 0.05, "Le retour rapide ralentit vers le bouton")
	_avancer()
	_clic(CityView.FICHE.get_center())
	_avancer()
	_clic(HudLayout.PANEL_PRIMARY.get_center())
	_bouton(HudLayout.PANEL_PRIMARY, 24, false, "Ouverture depuis la fiche")
	var selection := hud.city.selection
	_avancer()
	_plans(false, false, "Les recherches recouvrent le plateau et l’archipel")
	_verifier(hud.city.visible and hud.city.selection == selection and not selection.is_empty(), "La visite reste active derrière les recherches")
	_clavier(KEY_ESCAPE)
	_plans(true, true, "Rétablissement des deux plans dès le début du retour")
	_bouton(CityView.ACTION, 24, true, "Retour sur Ouvrir dans le bandeau")
	_avancer()
	_clic(hud.city.skins_button.get_center())
	_verifier(transition.visible and transition._effect == Transition.NUEES and transition._nuees_from_city and not transition._returning and not jeu.carte.visible and not jeu._extended_sky.visible, "Transition Nuées depuis la ville")
	_avancer(18)
	var etat_ville_shop := transition._nuees_state
	_verifier(hud.city.carte.position.y > ville.origin.y and hud.city.carte.modulate.a < 0.9 and etat_ville_shop.west_layers[3] > etat_ville_shop.west_layers[0], "L’archipel descend avec glissement étagé des nuages verticaux")
	_avancer(60)
	_verifier(not transition.visible and hud.shop.visible and not hud.shop.transitioning_out and jeu.carte.visible and jeu._extended_sky.visible, "Boutique Nuées ouverte depuis la ville")
	_plans(false, false, "Les Nuées ont rendu les plans que la boutique recouvre")
	_clavier(KEY_ESCAPE)
	_verifier(transition.visible and transition._effect == Transition.NUEES and transition._nuees_from_city and transition._returning and hud.shop.transitioning_out and not jeu.carte.visible and not jeu._extended_sky.visible, "Retour Nuées de la boutique vers la ville")
	_avancer(75)
	_verifier(not transition.visible and not hud.shop.visible and hud.city.visible and hud.city.carte.transform.is_equal_approx(ville) and hud.city.carte.draw_sky and hud.city.carte.draw_planet and hud.city.carte.modulate.a == 1.0 and jeu.carte.visible and jeu._extended_sky.visible, "Ville rétablie après la boutique")
	_plans(false, true, "L’archipel retrouve son cadrage au retour de la boutique")
	hud.city.activer("lieux")
	_avancer(8)
	_verifier(hud.city.panel_offset > 0 and hud.city.carte.transform != ville, "Recentrage de la ville")
	_clavier(KEY_ESCAPE)
	_avancer()
	_verifier(hud.city.carte.transform.is_equal_approx(ville) and hud.city.panel_offset == 0, "Retour de la ville")
	_clavier(KEY_C)
	_verifier(transition.visible and transition._effect == Transition.CITY and transition._returning and hud.city.transitioning_out, "Retour nuageux de la ville vers le combat")
	_avancer(4)
	root.size = Vector2i(1500, 720)
	await _dessiner()
	_verifier(not transition.visible and not hud.city.visible and hud.self_modulate.a == 1, "Redimensionnement sans voile résiduel")
	_plans(true, false, "Le ciel et le combat retrouvent le format de la fenêtre")
	_clavier(KEY_P)
	_avancer()
	var reglages: Rect2 = hud.layout.menu_buttons("pause").settings
	reglages.position.x += hud.layout.margin.x
	_clic(reglages.end - Vector2(24, 21))
	_verifier(s.modal == "settings" and transition._effect == Transition.DIALOG and transition.field_depth == 1.0, "Paramètres sur écran large sans déplacement du terrain")
	_avancer()
	root.size = Vector2i(1280, 900)
	await _dessiner()
	_clic(HudLayout.MENUS.settings.close.get_center(), true)
	var fenetre: Rect2 = HudLayout.DIALOGS.settings
	fenetre.position += hud.layout.margin
	_verifier(s.modal == "pause" and transition._returning and transition._shader.get_shader_parameter("window_box") == fenetre, "Retour des paramètres après redimensionnement")
	_avancer()
	_clavier(KEY_ESCAPE)
	_avancer()
	root.size = Vector2i(1500, 720)
	await _dessiner()
	var origine_terrain: Vector2 = jeu.carte.position
	_verifier(not jeu._clouds._horizon_layer.visible and not jeu._clouds._cumulus_layer.visible, "Aucun nuage affiché en combat hors transition")
	_clavier(KEY_S)
	_verifier(s.modal.is_empty() and not transition.visible, "Boutique inaccessible directement depuis le combat")
	_clavier(KEY_C)
	_avancer(75)
	_clavier(KEY_S)
	_verifier(transition.visible and transition._effect == Transition.NUEES and transition._nuees_from_city and not transition._returning, "Transition Nuées depuis la ville")
	_avancer(18)
	var etat_entree := transition._nuees_state
	_verifier(etat_entree.west_layers[3] > etat_entree.west_layers[0] and etat_entree.east_layers[3] > etat_entree.east_layers[0], "Glissement étagé des nuages verticaux aligné sur les plans horizontaux")
	var rive_avant := etat_entree.west_layers[0]
	_clavier(KEY_ESCAPE)
	_verifier(transition.visible and transition._effect == Transition.NUEES and transition._returning and is_equal_approx(transition._nuees_state.west_layers[0], rive_avant), "Demi-tour Nuées sans saut")
	_clavier(KEY_S)
	_avancer(75)
	_verifier(not transition.visible and hud.shop.visible and not hud.shop.transitioning_out, "Boutique Nuées stabilisée")
	hud.shop.activate("tab_0")
	_avancer()
	hud.shop.activate("collection_1")
	_avancer()
	hud.shop.activate("skin_luciole_A")
	_avancer()
	_verifier(s.modal == "purchase" and not transition.visible, "Confirmation depuis la liste")
	_plans(false, false, "La boutique couvre les deux plans pendant la confirmation")
	hud.shop.modulate.a = 0.5
	_avancer(1)
	_plans(true, true, "Un fond de boutique transparent laisse voir les deux plans")
	hud.shop.modulate.a = 1.0
	_clavier(KEY_ESCAPE)
	_avancer()
	_verifier(s.modal == "skins" and s.wallet.balance == 1000, "Annulation depuis la liste")
	hud.shop.activate("preview_luciole_A")
	_avancer(5)
	_verifier(transition.visible and transition.size == hud.layout.visible_area.size, "Agrandissement sur écran large")
	hud.shop.activate("skin_luciole_A")
	_avancer(2)
	_verifier(s.modal == "purchase" and hud.shop.gallery.layer == "preview", "Achat depuis le gros plan")
	_clic(hud.layout.menu_buttons("purchase").confirm_skin.get_center())
	_verifier(s.wallet.balance == 1000 and s.modal == "purchase", "Pas de confirmation sous un bouton masqué")
	_avancer()
	_plans(false, false, "L’aperçu couvre aussi les deux plans")
	_clavier(KEY_ESCAPE)
	_clavier(KEY_ESCAPE)
	_clavier(KEY_ESCAPE)
	_verifier(transition.visible and transition._effect == Transition.NUEES and transition._returning and hud.shop.transitioning_out, "Retour Nuées vers la ville")
	_avancer(75)
	_clavier(KEY_C)
	_avancer(75)
	_verifier(not transition.visible and not hud.shop.visible and not jeu._clouds._horizon_layer.visible and not jeu._clouds._cumulus_layer.visible and jeu.carte.position.is_equal_approx(origine_terrain) and jeu.carte.modulate.a == 1.0 and jeu.carte.get_node("Decor/Planete").visible and not jeu._extended_sky.transition_locked and jeu._extended_sky.position == Vector2.ZERO, "Combat entièrement rétabli après le retour")
	s.game.state = "won"
	s.game.wave = s.game.waves.size()
	s.game.events.finished.emit(true)
	_avancer(10)
	_verifier(s.modal == "won" and transition.visible and transition._effect == Transition.DRAWER, "Arrivée des résultats")
	_verifier(not transition._veil.visible, "La victoire conserve ses couleurs")
	var menus := hud.get_node("Menus")
	for i in 12:
		menus._process(0.04)
	await _dessiner()
	_avancer()
	_verifier(menus.visible and menus.position.x == 0.0 and menus._celebration > 0.4, "Animation des étoiles de victoire")
	# Sur la dernière carte (sans carte suivante), quitter la ville revient au bilan.
	s.configure_destinations(s.game.level.number, [s.game.level.number])
	_clic(hud.layout.menu_buttons("won").city.get_center() + Vector2(hud.layout.margin.x, 0), true)
	_verifier(s.modal == "city" and transition._effect == Transition.CITY and not transition._returning, "Même voyage vers la ville depuis la victoire")
	if not transition._city_state:
		quit(1)
		return
	_avancer(18)
	var rideau_victoire := transition._city_state.ribbon_t
	_clavier(KEY_ESCAPE)
	_verifier(s.modal == "won" and transition._returning and not menus.visible and is_equal_approx(transition._city_state.ribbon_t, rideau_victoire), "Demi-tour victoire ↔ ville sans saut ni panneau devant les nuages")
	_avancer(75)
	_verifier(menus.visible and not hud.city.visible and not transition.visible, "Retour au bilan de victoire")
	s.configure_destinations(s.game.level.number, jeu.destinations.keys())
	_clavier(KEY_S)
	_verifier(s.modal == "won" and not transition.visible, "Boutique inaccessible directement depuis la victoire")
	jeu.recommencer()
	_avancer()
	_verifier(not menus.visible and s.game.ongoing, "Reprise du jeu après les résultats")
	s.game.state = "lost"
	s.menu("lost")
	_avancer()
	_clic(hud.layout.menu_buttons("lost").city.get_center() + Vector2(hud.layout.margin.x, 0), true)
	_verifier(s.modal == "city" and transition._effect == Transition.CITY and not transition._returning, "Même voyage vers la ville depuis la défaite")
	if not transition._city_state:
		quit(1)
		return
	_avancer(18)
	var rideau_defaite := transition._city_state.ribbon_t
	_clavier(KEY_ESCAPE)
	_verifier(s.modal == "lost" and transition._returning and not menus.visible and is_equal_approx(transition._city_state.ribbon_t, rideau_defaite), "Demi-tour sans saut ni panneau devant les nuages")
	for i in 75:
		jeu._process(1.0 / 60.0)
	_verifier(menus.visible and not hud.city.visible and not transition.visible, "Retour au bilan de défaite")
	_verifier(s.modal == "lost" and s.game.state == "lost", "Le bilan de défaite reste ouvert sans relance automatique")
	s.game.state = "ready"
	s.menu("")
	_avancer()
	s.profile.record_stars("niveau_3", 1)
	s.menu("city")
	s.menu("tech")
	_verifier(s.research("ARM_01") and s.research("ARM_07"), "Préparation du Laboratoire")
	s.back()
	_verifier(s.build_in_city("genetique"), "Laboratoire réparé")
	s.back()
	s.city.research.restore_collection({"moussu": 5}, PackedStringArray(), PackedStringArray(), "GEN_05")
	_verifier(s.game.build(1, "luciole"), "Défense de la serre pendant toute la vague")
	s.launch()
	s.advance(60.0)
	_avancer()
	var etude := HudLayout.STUDY
	etude.position -= hud.layout.margin
	_clic(etude.get_center())
	_verifier(s.game.state == "ready" and s.modal == "lab" and hud.research_tree.ui.selected_id == "GEN_05", "Clic sur Moussu entre les vagues")
	_bouton(etude, HudLayout.NAV_RADIUS, false, "Ouverture depuis le compteur sur écran large")
	_avancer()
	_clavier(KEY_ESCAPE)
	_bouton(etude, HudLayout.NAV_RADIUS, true, "Retour au compteur")
	_avancer()
	_clavier(KEY_B)
	_avancer()
	_plans(false, false, "L’atlas couvre le combat et le ciel étendu")
	hud.atlas.select_biome(1)
	_avancer(4)
	_verifier(transition.visible and transition._effect == Transition.PAGE, "Changement de biome")
	hud.atlas.select_biome(0)
	_avancer(3)
	_verifier(transition._returning, "Retour rapide au biome précédent")
	_avancer()
	hud.atlas.select_number(2)
	_avancer(3)
	_verifier(transition._effect == Transition.FADE, "Sélection dans la rangée sans déplacer les cartes")
	_avancer()
	var carte := hud.atlas.picture_rect(2)
	_clavier(KEY_ENTER)
	_plans(true, false, "Tous les plans du combat pendant l’ouverture de la confirmation")
	_avancer()
	_verifier(carte.has_area() and hud.atlas.visible and s.modal == "switch", "Vignette conservée derrière la confirmation")
	_plans(false, false, "L’atlas couvre le combat sous la confirmation stabilisée")
	hud.atlas.position.x += 8
	_avancer(1)
	_plans(true, false, "L’atlas décalé ne couvre plus le bord gauche")
	hud.atlas.position.x -= 8
	_clavier(KEY_ESCAPE)
	_avancer()
	_verifier(s.modal == "atlas" and hud.atlas.picture_rect(2) == carte, "Annulation sans perdre la vignette")
	_clavier(KEY_ENTER)
	_avancer()
	_plans(false, false, "Occultation rétablie avant de confirmer le voyage")
	await _dessiner()
	_clavier(KEY_ENTER)
	await process_frame
	await process_frame
	jeu = current_scene
	_verifier(jeu.level.number == 2 and jeu.session.wallet == s.wallet, "Changement de scène sans perte de profil")
	jeu.set_process(false)
	jeu.set_process_input(false)
	if rendu:
		_verifier(jeu._transition.visible and jeu._vignette == carte, "Voyage depuis la vignette choisie")
		_avancer()
		_verifier(jeu.hud.self_modulate.a == 1 and not jeu._transition._capture, "Le HUD revient après le voyage")
	else:
		jeu._transition = Transition.new(jeu.hud, jeu.carte)
		jeu.get_node("Interface").add_child(jeu._transition)
	jeu.session.game.state = "won"
	jeu.session.game.events.finished.emit(true)
	_avancer()
	await _dessiner()
	var depart_victoire: Transform2D = jeu.carte.transform
	var precedent: Node = jeu
	var suivant: Rect2 = jeu.hud.layout.menu_buttons("won")["continue"]
	suivant.position.x += jeu.hud.layout.margin.x
	_clic(suivant.get_center())
	while not current_scene or current_scene == precedent:
		await process_frame
	jeu = current_scene
	jeu.set_process(false)
	jeu.set_process_input(false)
	_verifier(jeu.level.number == 3, "Continuer ouvre la carte suivante")
	transition = jeu._transition
	_verifier(transition != null and transition.visible and transition._effect == Transition.ASCENT and not transition._returning, "Transition nuageuse montante après une victoire")
	var cible_carte: Transform2D = transition._battle_origin
	_verifier(transition._depart_carte != null and transition._depart_origin.is_equal_approx(depart_victoire) and transition._depart_carte.modulate.a > 0.85, "L’ancienne carte part depuis son cadrage de victoire")
	_verifier(transition._depart_menus != null and transition._depart_menus.visible and jeu.carte.position.y < cible_carte.origin.y and jeu.carte.modulate.a < 0.15, "La nouvelle carte attend au-dessus pendant le départ du bilan")
	_verifier(jeu._clouds._ribbon_upward and jeu._clouds._base_sky == null and jeu._clouds._horizon_layer.visible and jeu._clouds._cumulus_layer.visible, "Rideau de nuages descendant sans ciel de ville")
	_avancer(18)
	var montee := transition._city_state
	_verifier(montee.ribbon_t > 0.1 and transition._depart_carte.position.y > depart_victoire.origin.y and transition._depart_carte.scale.x < depart_victoire.x.x and transition._depart_carte.modulate.a < 0.9, "L’ancienne carte descend et s’efface")
	_verifier(jeu.carte.position.y < cible_carte.origin.y and jeu.carte.scale.x < cible_carte.x.x and jeu.carte.modulate.a > 0.1, "La nouvelle carte descend depuis le haut")
	_avancer(75)
	_verifier(not transition.visible and transition._depart_layer == null and transition._depart_menus == null, "Fin propre de la transition montante")
	_verifier(jeu.carte.transform.is_equal_approx(cible_carte) and jeu.carte.modulate.a == 1.0 and jeu.carte.get_node("Decor/Planete").visible and not jeu._extended_sky.transition_locked and not jeu._clouds._horizon_layer.visible and not jeu._clouds._cumulus_layer.visible and jeu.hud.towers.modulate.a == 1.0, "Nouvelle carte et HUD rétablis après la montée")
	jeu.session.game.state = "won"
	jeu.session.game.events.finished.emit(true)
	_avancer()
	precedent = jeu
	_clavier(KEY_ENTER)
	while not current_scene or current_scene == precedent:
		await process_frame
	jeu = current_scene
	jeu.set_process(false)
	jeu.set_process_input(false)
	transition = jeu._transition
	_verifier(jeu.level.number == 4 and transition != null and transition.visible and transition._effect == Transition.ASCENT, "Entrée sur victoire lance aussi la transition montante")
	var cadre_quatre: Transform2D = transition._battle_origin
	_avancer(10)
	_clavier(KEY_P)
	_verifier(jeu.session.modal == "pause" and transition._depart_layer == null and transition._depart_menus == null, "Interrompre la montée par la pause nettoie l’ancienne scène")
	_avancer()
	_clavier(KEY_ESCAPE)
	_avancer()
	_verifier(jeu.carte.transform.is_equal_approx(cadre_quatre), "La caméra revient au cadrage exact après une interruption de la montée")
	# Victoire -> Ma ville -> Retour : arrive directement sur la carte suivante avec le retour nuageux de la ville.
	jeu.session.game.state = "won"
	jeu.session.game.events.finished.emit(true)
	_avancer()
	var ville_btn: Rect2 = jeu.hud.layout.menu_buttons("won").city
	ville_btn.position.x += jeu.hud.layout.margin.x
	_clic(ville_btn.get_center())
	_avancer(75)
	_verifier(jeu.session.modal == "city" and jeu.hud.city.visible and not transition.visible, "Arrivée en ville depuis la victoire")
	precedent = jeu
	_clavier(KEY_ESCAPE)
	while not current_scene or current_scene == precedent:
		await process_frame
	jeu = current_scene
	jeu.set_process(false)
	jeu.set_process_input(false)
	transition = jeu._transition
	_verifier(jeu.level.number == 5 and jeu.session.modal == "" and transition != null and transition.visible and transition._effect == Transition.CITY and transition._returning and jeu.hud.city.visible, "Quitter la ville après victoire ouvre la carte suivante avec transition ville → combat")
	var cadre_cinq: Transform2D = transition._battle_origin
	_avancer(75)
	_verifier(not transition.visible and not jeu.hud.city.visible and jeu.carte.transform.is_equal_approx(cadre_cinq) and jeu.carte.modulate.a == 1.0 and jeu.carte.get_node("Decor/Planete").visible and not jeu._extended_sky.transition_locked and not jeu._clouds._horizon_layer.visible and not jeu._clouds._cumulus_layer.visible, "Carte suivante rétablie après le départ de la ville")
	print("Transitions • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
