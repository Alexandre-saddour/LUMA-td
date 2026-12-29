extends SceneTree
## Les commandes et les jauges évoluent indépendamment de la portée au sol.
var erreurs := 0
var dessins := {}
var jeu

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _compter(nom: String) -> void:
	dessins[nom] = dessins.get(nom, 0) + 1

func _image() -> void:
	jeu.actualiser(0.0)
	await process_frame
	RenderingServer.force_draw(false)

func _selection(s: GameSession, hud: GameHud) -> void:
	var rang := hud.towers
	var duree := TowerList.AURA_DURATION
	s.select_card(0)
	hud.refresh()
	_verifier(s.buy == "luciole" and rang._aura[0] == 0, "Sélection immédiate, lumière progressive")
	var animation := rang._aura_motion
	animation.custom_step(duree * 0.5)
	var intensite := rang._aura[0]
	_verifier(intensite > 0 and intensite < 1, "Allumage en cours")
	hud.hover = "buy1"
	hud.refresh()
	_verifier(rang._aura_motion == animation and rang._aura[1] == 0, "Le survol laisse l’aura sur le modèle choisi")
	s.select_card(1)
	hud.refresh()
	_verifier(rang._aura[0] == intensite, "Une sélection rapide reprend la luminosité affichée")
	rang._aura_motion.custom_step(duree * 0.5)
	_verifier(rang._aura[0] > 0 and rang._aura[0] < intensite and rang._aura[1] > 0, "Les deux auras se croisent")
	rang._aura_motion.custom_step(duree)
	_verifier(rang._aura[0] == 0 and rang._aura[1] == 1, "Seul le nouveau socle reste allumé")
	s.select_card(1)
	hud.refresh()
	rang._aura_motion.custom_step(duree * 0.5)
	_verifier(s.buy.is_empty() and rang._aura[1] > 0 and rang._aura[1] < 1, "Extinction progressive au second clic")
	rang._aura_motion.custom_step(duree)
	_verifier(rang._aura[1] == 0, "Extinction complète")

func _tester() -> void:
	var vue := SubViewport.new()
	vue.size = Vector2i(1920, 1080)
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	jeu = load("res://scenes/niveau_30.tscn").instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.profile.prologue = "complete"
	s.profile.wallet = GoldWallet.new(100000)
	s.city.unlock_all()
	s.sound = false
	s.skip_story = true
	s.run_in_background = true
	vue.add_child(jeu)
	jeu.set_process(false)
	jeu.set_process_input(false)
	var g := s.game
	var hud: GameHud = jeu.hud
	var portee = jeu.carte.portee
	var panneau := hud._panel
	for node in [hud, panneau, panneau._activity, hud.towers, hud.get_node("Menus"), portee, portee._traces]:
		node.draw.connect(_compter.bind(node.name))

	_verifier(g.equip_module("givre", 0, "M005"), "Réserve équipée")
	_verifier(g.build(0, "givre") and g.build(1, "artillerie"), "Tours posées")
	for i in 2:
		_verifier(g.improve(0), "Amélioration de Givre")
	_verifier(g.improve(0, TowerRank.ICE_PRISON), "Spécialisation avec compte à rebours")
	s.select_slot(1)
	await _image()
	_verifier(is_inf(portee._rayon) and not portee._pointilles.visible, "Portée infinie sans cercle")
	_verifier(portee._passages.size() == g.board.routes.size(), "Toutes les voies couvertes")
	s.launch()
	s.select_slot(0)
	s.selected.ability_ready_at = 2.0
	hud.notices.clear()
	hud.achievement_toast.clear()
	for i in 4:
		await _image()
	_verifier(portee._pointilles.visible and portee._rayon == s.selected.radius, "Rayon de combat")
	_verifier(panneau.visible and panneau._activity.visible, "Panneau et jauges visibles")
	var pose: Transform2D = portee._pointilles.transform
	var anneau: MultiMesh = portee._pointilles.multimesh
	var fixe := hud._revision.duplicate()
	var activite := panneau._activity._revision.duplicate(true)
	dessins.clear()
	# Faire avancer le seul temps du compteur, sans vagues, ennemis ni récompenses.
	for i in 6:
		g.time += 0.1
		await _image()
	_verifier(hud._revision == fixe and activite != panneau._activity._revision, "Seul le compteur change")
	_verifier(portee._pointilles.transform != pose and portee._pointilles.multimesh == anneau, "Balayage sans reconstruire l’anneau")
	if DisplayServer.get_name() != "headless":
		_verifier(dessins == {"Activite": 6}, "Six dessins limités aux compteurs • " + str(dessins))
	print("Dessins en six dixièmes ", dessins)
	hud.hover = "targeting"
	await _image()
	_verifier(panneau.hover == "targeting" and hud.hit(HudLayout.MANAGE.targeting.get_center()) == "targeting", "Survol et action à temps fixe")
	pose = portee._pointilles.transform
	await _image()
	_verifier(portee._pointilles.transform == pose, "Cercle immobile à temps fixe")
	s.cancel()
	await _image()
	_verifier(not panneau.visible and not portee._pointilles.visible and portee._passages.is_empty(), "Aucun vestige après désélection")
	_selection(s, hud)
	jeu.free()
	await process_frame
	print("Indications • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
