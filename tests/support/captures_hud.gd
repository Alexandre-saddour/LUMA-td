extends SceneTree
## Vérifie le dessin réel des panneaux à taille fixe, sans utiliser le profil local.

func _initialize() -> void:
	_capturer.call_deferred()

func _capturer() -> void:
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" or args.size() != 1:
		push_error("Lancer godot --script res://tests/support/captures_hud.gd -- build/hud")
		quit(1)
		return
	var dossier := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(dossier) != OK:
		push_error("Impossible de créer " + dossier)
		quit(1)
		return
	root.mode = Window.MODE_MINIMIZED
	var vue := SubViewport.new()
	vue.size = Vector2i(HudLayout.REFERENCE_SIZE)
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	var jeu := preload("res://scenes/niveau_01.tscn").instantiate()
	jeu.preferences = false
	var session: GameSession = jeu.session
	session.profile.wallet = GoldWallet.new(12000)
	session.city.unlock_all()
	session.sound = false
	session.skip_story = true
	vue.add_child(jeu)
	# Figer le jeu sous les panneaux et terminer les transitions avant le dessin.
	jeu.process_mode = Node.PROCESS_MODE_DISABLED
	jeu._transition.hide()
	jeu._transition = null
	jeu.carte.hide()
	session.menu("city")
	for page in ["tech", "lab", "workshop", "factory", "skins"]:
		session.menu(page)
		jeu.actualiser(0.0)
		jeu.hud.city.hide()
		jeu.hud.hover = ""
		for i in 3:
			await process_frame
			RenderingServer.force_draw(false)
		var image := vue.get_texture().get_image()
		if session.modal != page or not image or image.save_png(dossier.path_join(page + ".png")) != OK:
			push_error("Échec de la capture de " + page)
			quit(1)
			return
		session.back()
	print("Cinq captures du HUD dans " + dossier)
	quit()
