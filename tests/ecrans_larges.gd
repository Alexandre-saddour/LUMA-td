extends SceneTree
## Vérifie les entrées dans le viewport étendu et le redimensionnement pendant une partie.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var jeu: Node
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error("%s • %s" % [root.size, texte])

func _clic(point: Vector2, tactile := false) -> void:
	# push_input attend des coordonnées du viewport, avant la translation du canevas.
	var ecran: Vector2 = point + jeu.hud.layout.margin
	for presse in [true, false]:
		if tactile:
			var doigt := InputEventScreenTouch.new()
			doigt.position = ecran
			doigt.pressed = presse
			root.push_input(doigt, true)
		else:
			var souris := InputEventMouseButton.new()
			souris.position = ecran
			souris.button_index = MOUSE_BUTTON_LEFT
			souris.pressed = presse
			root.push_input(souris, true)
	jeu.actualiser(0.0)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	jeu.actualiser(0.0)

func _boutique(marge: Vector2) -> void:
	var zones: Dictionary = jeu.hud.layout.menu_buttons("skins")
	_clic(zones.tab_0.get_center() + Vector2(marge.x, 0))
	if jeu.hud.shop.gallery.preview == "comete_D":
		_clic(zones.pick_luciole_D.get_center() + Vector2(marge.x, 0), true)
	_clic(zones.pick_comete_D.get_center() + Vector2(marge.x, 0))
	_verifier(jeu.hud.shop.gallery.preview == "comete_D", "Sélection dans le panneau ancré")
	for i in [4, 6, 0]:
		var famille: String = jeu.hud.layout.tower_tabs[i]
		var bouton: Rect2 = zones["collection_%d" % i]
		_clic(bouton.get_center() - Vector2(marge.x, 0), i != 6)
		_verifier(jeu.hud.shop.gallery.preview == "comete_" + famille, "Famille à gauche • " + SkinCollection.FAMILIES[famille])
	_clic(zones.preview_comete_D.get_center(), true)
	_verifier(jeu.hud.shop.gallery.layer == "preview", "Aperçu central entre les deux panneaux")
	_clic(zones.close.get_center())
	_verifier(jeu.hud.shop.gallery.layer.is_empty(), "Retour aux familles")
	_verifier(jeu.hud.hit(Vector2(1832, 73) + Vector2(marge.x, 0)) != "back", "Ancienne croix de la boutique inactive")
	_clic(zones.close.get_center() - Vector2(marge.x, 0), true)
	_verifier(jeu.session.modal == "city", "Fermeture de la boutique vers la ville")

func _ville(marge: Vector2) -> void:
	_clic(HudLayout.HEADER.city.get_center() + Vector2(marge.x, -marge.y))
	_verifier(jeu.session.modal == "city", "Ville accessible")
	var vue: CityView = jeu.hud.city
	_clic(vue.skins_button.get_center() - Vector2(marge.x, 0))
	_verifier(jeu.session.modal == "skins", "Boutique accessible depuis la gauche de la ville")
	_boutique(marge)
	_clic(CityView.BILAN.get_center() - Vector2(0, marge.y))
	_verifier(vue.panneau == "bilan" and is_equal_approx(vue.panel_area().end.x, 1920 + marge.x), "Panneau de bonheur au bord de l’écran")
	_clic(HudLayout.PANEL_CLOSE.get_center() + Vector2(marge.x, 0))
	_clic(CityView.LIEUX.get_center() - Vector2(0, marge.y))
	_clic(vue._ligne_lieu(0).get_center() + Vector2(marge.x, 0), true)
	_verifier(vue.panneau == "fiche", "Accès à la fiche")
	_clic(CityView.COMPARER.get_center() + Vector2(marge.x, 0))
	_verifier(vue.panneau == "details", "Aperçu avant réparation")
	_clic(CityView.RETOUR_FICHE.get_center() + Vector2(marge.x, 0))
	_clic(HudLayout.PANEL_CLOSE.get_center() + Vector2(marge.x, 0))
	_clic(HudLayout.PANEL_CLOSE.get_center() + Vector2(marge.x, 0))
	_verifier(vue.panneau.is_empty(), "Retour à la carte")
	_clic(vue._raccourci(0).get_center() - Vector2(marge.x, 0))
	_verifier(jeu.session.modal == "tech", "Centre technique accessible")
	var zones: Dictionary = jeu.hud.layout.menu_buttons("tech")
	_verifier("tech_catalog" not in zones, "Bouton catalogue supprimé du Centre technique")
	_clic(zones.tech_reset.get_center())
	_verifier(jeu.hud.research_tree._dialog == "reset", "Fenêtre modale de réinitialisation")
	_clic(zones.tech_close.get_center())
	_verifier(jeu.hud.hit(Vector2(1851, 69) + Vector2(marge.x, 0)).is_empty(), "Ancienne croix inactive")
	_clic(zones.back.get_center() - Vector2(marge.x, 0))
	_verifier(jeu.session.modal == "city", "Retour du centre")
	_clic(CityView.RETOUR.get_center() - marge)
	_verifier(jeu.session.modal.is_empty(), "Retour au combat")

func _format(taille: Vector2i) -> void:
	root.size = taille
	await process_frame
	jeu.actualiser(0.0)
	var marge: Vector2 = jeu.hud.layout.margin
	var viewport := root.get_visible_rect().size
	_verifier(absf(viewport.x / viewport.y - float(taille.x) / taille.y) <= 1.0 / viewport.y, "Le viewport occupe tout le format")
	_verifier(root.canvas_transform.origin.is_equal_approx(marge), "Carte centrée")
	_verifier(jeu.get_node("Interface").offset.is_equal_approx(marge), "HUD centré")
	var bandeau: HudLayout = jeu.hud.layout
	_verifier(bandeau.cards.size() == 9 and not bandeau.scrollable, "Les neuf tours tiennent sur une rangée")
	for i in bandeau.cards:
		var carte: Rect2 = bandeau.cards[i]
		var centre := carte.get_center() + Vector2(0, marge.y)
		for decalage in [Vector2(-44, -52), Vector2.ZERO, Vector2(0, 56)]:
			_verifier(jeu.hud.hit(centre + decalage) == "buy%d" % i, "Raccourci, tour et prix cliquables • %d" % i)
	for decalage in [Vector2(120, 38), Vector2(60, 80), Vector2(262, 56)]:
		_verifier(jeu.hud.hit(HudLayout.START.position + marge + decalage) == "start", "Lancement par le libellé, la vague et l’orbite")
	_verifier(jeu.hud.hit(HudLayout.PILOT_PORTRAIT.get_center() + Vector2(-marge.x, marge.y)) == "pilots", "Pilote en bas à gauche")
	var terrain: Rect2 = jeu.hud.camera.terrain_area()
	var decor: Node2D = jeu.carte.get_node("Decor")
	var zone := decor.global_transform * TerrainCamera.CADRE_ILE
	_verifier(zone.get_center().is_equal_approx(terrain.get_center()), "Île centrée entre les commandes")
	var occupation := zone.size / terrain.size
	_verifier(terrain.encloses(zone) and is_equal_approx(maxf(occupation.x, occupation.y), TerrainCamera.INITIAL),
			"Le cadrage initial occupe 95 % de la largeur ou de la hauteur disponible")
	for i in jeu.session.game.board.slots.size():
		var point: Vector2 = jeu.carte.to_global(jeu.session.game.board.slots[i])
		_verifier(terrain.grow(-42).has_point(point) and jeu.controls._target(point) == "pad%d" % i, "Socle %d accessible" % i)
	_ville(marge)
	var cadre: Transform2D = jeu.carte.transform
	_clic(HudLayout.HEADER.pause.get_center() + Vector2(marge.x, -marge.y))
	_verifier(jeu.session.modal == "pause", "Pause au bord droit")
	_clic(jeu.hud.layout.menu_buttons("pause").admin.get_center() + Vector2(marge.x, 0), true)
	_verifier(jeu.session.modal == "admin" and MenuNavigation.backdrop(jeu.session.flow) == "pause", "Panneau Admin centré sur la pause")
	_clic(HudLayout.MENUS.admin.auto_victory.get_center())
	_verifier(jeu.session.auto_victory, "Victoire automatique cliquable")
	_clic(HudLayout.MENUS.admin.auto_victory.get_center(), true)
	_verifier(not jeu.session.auto_victory, "Désactivation au toucher")
	_clic(HudLayout.MENUS.admin.close.get_center())
	_clic(jeu.hud.layout.menu_buttons("pause").resume.get_center() + Vector2(marge.x, 0), true)
	_verifier(jeu.session.modal.is_empty() and jeu.carte.transform.is_equal_approx(cadre), "Reprise avec le cadrage d’origine")

func _jouer() -> void:
	root.size = Vector2i(1280, 720)
	jeu = JARDIN.instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.music = false
	jeu.session.profile.wallet = GoldWallet.new(500)
	jeu.session.city.restore(PackedStringArray(["port-13", "port-10", CityState.SKIN_SHOP]))
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	for taille in [Vector2i(1600, 720), Vector2i(2560, 1257), Vector2i(3440, 1440), Vector2i(3840, 1080), Vector2i(1920, 1200), Vector2i(1280, 720)]:
		await _format(taille)
	var centre := TerrainCamera.ECRAN * 0.5
	var point: Vector2 = jeu.carte.to_local(centre + Vector2(150, -45))
	jeu.hud.camera.agrandir(2.0, centre, point)
	root.size = Vector2i(1600, 720)
	await process_frame
	_verifier(jeu.hud.camera.zoom == 2.0 and jeu.carte.to_global(point).is_equal_approx(centre), "Zoom et centre conservés au redimensionnement")
	jeu.hud.camera.ensemble()
	for i in 2:
		_touche(KEY_MINUS)
	root.size = Vector2i(1920, 1200)
	await process_frame
	var ile: Node2D = jeu.carte.get_node("Decor")
	var cadre := ile.global_transform * TerrainCamera.CADRE_ILE
	_verifier(jeu.hud.camera.zoom == TerrainCamera.MINIMUM and cadre.get_center().is_equal_approx(jeu.hud.camera.terrain_area().get_center()), "Recul conservé et île centrée après redimensionnement")
	root.size = Vector2i(1600, 720)
	await process_frame
	_clic(jeu.hud.layout.cards[0].get_center())
	_clic(jeu.carte.to_global(jeu.session.game.board.slots[1]), true)
	_verifier(jeu.session.game.towers[1] != null, "Construction tactile sur grand écran en recul")
	_clic(HudLayout.PILOT_PORTRAIT.get_center() - Vector2(jeu.hud.layout.margin.x, 0))
	_verifier(jeu.session.modal == "pilots", "Sélecteur de pilotes")
	root.size = Vector2i(1280, 720)
	await process_frame
	_touche(KEY_2)
	_touche(KEY_ENTER)
	_verifier(jeu.session.modal.is_empty() and jeu.session.collection.current("pilote") == "pilote_zelie", "Choix du pilote après redimensionnement")
	jeu.queue_free()
	await process_frame
	print("Écrans larges • six formats • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
