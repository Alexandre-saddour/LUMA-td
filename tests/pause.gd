extends SceneTree
## Le plateau immobile reste à jour quand des commandes arrivent entre deux pas de jeu.

const OPALE := preload("res://scenes/niveau_02.tscn")
var jeu
var erreurs := 0
var synchros := 0
var dessins := 0
var marquages := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _actualiser() -> void:
	jeu.actualiser(GameSession.STEP)

func _changement(message: String) -> void:
	var precedent := synchros
	_actualiser()
	_verifier(synchros == precedent + 1 and jeu.session.game.time == 0.0, message)

func _tester() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 720)
	jeu = OPALE.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.profile.prologue = "complete"
	s.profile.wallet = GoldWallet.new(100000)
	s.city.unlock_all()
	s.sound = false
	s.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	jeu.set_process_input(false)
	var g := s.game
	var carte: MapView = jeu.carte
	carte.animate.connect(func(_t, _dt, _p): synchros += 1)
	carte.effets.draw.connect(func(): dessins += 1)
	carte.effets._marquages.draw.connect(func(): marquages += 1)
	s.menu("pause")
	# Laisser aboutir la transition et le premier dessin de la fenêtre.
	for i in 60:
		jeu._process(GameSession.STEP)
		await process_frame
	# Fixer le pointeur au centre dans le cadrage définitif du volet.
	# Une sortie de souris de la fenêtre de test ne changera plus la parallaxe.
	jeu.controls.leave()
	_actualiser()
	await process_frame
	if DisplayServer.get_name() != "headless":
		_verifier(dessins > 0 and marquages > 0, "Les effets ont bien dessiné la première image")
	jeu.hud.achievement_toast.clear()
	jeu.hud.achievement_toast._on_unlocked(Achievements.CATALOG.keys()[0])
	synchros = 0
	dessins = 0
	marquages = 0
	for i in 180:
		jeu._process(GameSession.STEP)
		await process_frame
	_verifier(synchros == 0 and dessins == 0 and marquages == 0, "180 images stables sans synchronisation ni dessin des effets")
	_verifier(carte.is_visible_in_tree() and g.time == 0.0, "Le plateau reste visible et figé")
	_verifier(jeu.hud.achievement_toast._elapsed > 2.9, "La bannière continue en pause")
	print("Pause • synchros, effets, marquages sur 180 images ", [synchros, dessins, marquages])
	carte.cible += Vector2(3, 2)
	_changement("Parallaxe du pointeur")
	root.mouse_exited.emit()
	_changement("Sortie du pointeur")
	jeu.hud.hover = "pad0"
	_changement("Survol")
	_verifier(carte.portee.index == 0, "Socle survolé")
	s.buy = "luciole"
	_changement("Aperçu d’achat")
	_verifier(carte.portee.type == "luciole", "Portée du modèle en survol")
	jeu.hud.hover = ""
	s.buy = ""
	s.chosen = 0
	_changement("Sélection")
	s.wallet.admin = true
	_verifier(g.build(0, "luciole"), "Achat à coût nul")
	_changement("Construction")
	_verifier(carte._tours[0] != null, "Acteur installé")
	_verifier(g.improve(0), "Amélioration à coût nul")
	_changement("Gain de rang sans variation du solde")
	_verifier(carte.portee.rang == 1 and carte._tours[0].rang.visible, "Rang et portée")
	s.selected.priority = TowerState.MOST_HP
	_changement("Priorité de tir")
	_verifier(g.equip_module("luciole", 0, Research.HARMONY, s.selected), "Montage local")
	_changement("Équipement du module")
	_verifier(carte._tours[0]._harmonie.visible, "Étoiles d’harmonie")
	s.collection.restore(PackedStringArray(["luciole_A"]), PackedStringArray(["luciole_A"]))
	s.skins_changed.emit()
	_changement("Changement de tenue")
	_verifier(carte._tours[0]._style == carte.skin.towers.luciole, "Apparence sur l’acteur")
	var ruine := g.board.slot_ids.find("Socle_12")
	_verifier(g.repair(ruine), "Réparation à coût nul")
	_changement("Réparation du socle non sélectionné")
	_verifier(not carte._ruines[ruine] and carte._tours[ruine], "Disparition de la ruine")
	_verifier(g.sell(ruine), "Vente de la Comète")
	_changement("Vente du socle non sélectionné")
	_verifier(not carte._tours[ruine], "Disparition de l’acteur vendu")
	carte.position += Vector2(2, 1)
	_changement("Caméra")
	jeu._resize_display()
	_verifier(g.time == 0.0 and carte.is_visible_in_tree(), "Recadrage pendant la pause")
	_verifier(g.launch(), "Changement de vague sans avancer")
	_changement("Changement de vague")
	s.back()
	jeu._process(GameSession.STEP)
	_verifier(g.time == GameSession.STEP and carte.effets.partie == g, "Reprise au premier pas")
	jeu.recommencer()
	_verifier(s.game != g and carte.effets.partie == s.game and s.game.time == 0.0, "Nouveau plateau lors du redémarrage")
	jeu.free()
	await process_frame
	print("Pause • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
