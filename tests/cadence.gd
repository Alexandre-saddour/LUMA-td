extends SceneTree
## Horloge et compteur de dessins injectés. Ne dépend ni de la charge ni de l’écran du poste.

const Cadence := preload("res://scripts/presentation/display_cadence.gd")
const JARDIN := preload("res://scenes/niveau_01.tscn")
const TAILLE := Vector2i(1920, 1080)
var erreurs := 0
var cadence := Cadence.new()
var temps := 0
var dessins := 0

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	_tester.call_deferred()

func _tester() -> void:
	var precedent := Engine.max_fps
	_ecrans()
	_combat()
	_profils()
	_vagues()
	_reprise_directe()
	await _parcours("fluidite", false)
	await _parcours("eco", true)
	_verifier(Engine.max_fps == precedent, "Le test sans fenêtre conserve la limite externe")
	print("Cadence • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _ecrans() -> void:
	for cas in [[59.94, 60], [90, 90], [120, 120], [144, 120], [0, 60], [-1, 60], [NAN, 60], [INF, 60]]:
		cadence._configure("auto", cas[0], 0, TAILLE, 0, 0)
		_verifier(cadence.game_limit == cas[1], "Fréquence %s Hz" % cas[0])
	for hz in [60, 144]:
		cadence._configure("fluidite", hz, 0, TAILLE, 0, 0)
		_verifier(cadence.game_limit == 120, "Fluidité à %d Hz" % hz)
		cadence._configure("eco", hz, 0, TAILLE, 0, 0)
		_verifier(cadence.game_limit == 60, "Économie à %d Hz" % hz)
		for mode in GameSession.DISPLAY_MODES:
			cadence._configure(mode, hz, 0, TAILLE, 0, 42)
			_verifier(cadence.game_limit == 42, "Contrainte externe en " + mode)

func _images(nombre: int, pas_us: int, vague: int, rendues := true) -> void:
	for i in nombre:
		temps += pas_us
		dessins += int(rendues)
		cadence._observe(temps, dessins, 1, vague)

func _combat() -> void:
	cadence._configure("auto", 144, 0, TAILLE, 0, 0)
	_images(2000, 8500, 1)
	_images(1, 170000, 1)
	_images(1800, 8500, 1)
	_verifier(cadence.game_limit == 120, "Combat stable et pic isolé")
	_images(1700, 10000, 2, false)
	_verifier(cadence.game_limit == 120, "Pas de baisse sans dessin")
	_images(400, 20000, 3)
	_images(400, 20000, 4)
	_verifier(cadence.game_limit == 120, "Pas de cumul de vagues courtes à ×5")
	cadence.interrupt()
	_images(680, 20000, 4)
	_verifier(cadence.game_limit == 120, "Deux fenêtres lentes ne suffisent pas")
	_images(40, 20000, 4)
	_verifier(cadence.game_limit == 60, "Surcharge durable")
	cadence.interrupt()
	cadence._configure("auto", 144, 0, TAILLE, Window.MODE_MINIMIZED, 0)
	_verifier(cadence.game_limit == 60 and cadence._reduced, "Palier automatique conservé en minimisant")
	cadence._configure("auto", 144, 0, TAILLE, 0, 0)
	_verifier(cadence.game_limit == 60, "Reprise et notification de taille inchangée")
	_images(2800, 20000, 5)
	_images(400, 20000, 6)
	_verifier(cadence.game_limit == 60, "Aucune relance dans une vague déjà en cours")
	_images(10, 20000, 7)
	_verifier(cadence.game_limit == 120, "Essai dans une nouvelle vague")
	_images(720, 20000, 7)
	_verifier(cadence.game_limit == 60, "Retour à 60 sur échec")
	_images(3500, 20000, 8)
	_images(2700, 20000, 9)
	_verifier(cadence.game_limit == 60, "Repos doublé après échec")
	_images(1800, 8500, 10)
	cadence.interrupt()
	_verifier(cadence.game_limit == 120, "Remontée confirmée par trois fenêtres au plafond haut")
	_images(730, 20000, 11)
	cadence._configure("auto", 90, 1, TAILLE, 0, 0)
	_verifier(cadence.game_limit == 90, "Changement d’écran après réduction")
	for mode in ["fluidite", "eco"]:
		cadence._configure("auto", 144, 0, TAILLE, 0, 0)
		_images(730, 20000, 12)
		_images(3200, 20000, 12)
		_images(300, 20000, 13)
		_verifier(cadence._trial, "Essai en cours avant " + mode)
		cadence._configure(mode, 144, 0, TAILLE, 0, 0)
		_verifier(not cadence._trial and cadence.game_limit == (120 if mode == "fluidite" else 60), "Priorité à " + mode)
		cadence._configure("auto", 144, 0, TAILLE, 0, 0)
		_verifier(cadence.game_limit == 120, "Retour volontaire en Automatique")

func _profils() -> void:
	var path := "user://cadence_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(path)
	var s := Luma.new_session()
	stockage.read(s, "niveau_1")
	_verifier(s.mode_affichage == "auto", "Profil neuf")
	var cfg := ConfigFile.new()
	cfg.set_value("parametres", "arriere_plan", true)
	for valeur in [null, 120, "rapide", "fluidite", "eco"]:
		cfg.set_value("parametres", "mode_affichage", valeur)
		_verifier(cfg.save(path) == OK, "Profil temporaire")
		stockage.read(s, "niveau_1")
		var mode: String = valeur if valeur in ["fluidite", "eco"] else "auto"
		_verifier(s.run_in_background and s.mode_affichage == mode, "Lecture de " + str(valeur))
		for nouvelle in [false, true]:
			var suite := Luma.new_session()
			suite.inherit_from(s, nouvelle)
			_verifier(suite.mode_affichage == mode, "Transfert de " + mode)
		_verifier(stockage.save(s, "niveau_1") == OK and stockage.reset_progress() == OK, "Réinitialisation")
		var reprise := Luma.new_session()
		stockage.read(reprise, "niveau_1")
		_verifier(reprise.mode_affichage == mode and reprise.run_in_background, "Relance après réinitialisation")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _vagues() -> void:
	var jardin := JARDIN.instantiate()
	var board: BoardLayout = jardin.carte.layout()
	var reference := {}
	for mode in GameSession.DISPLAY_MODES:
		for vitesse in [1, 5]:
			var s := Luma.new_session()
			s.mode_affichage = mode
			s.skip_story = true
			s.start(jardin.level, board)
			s.game.build(1, "luciole")
			var trace := []
			var jeu := s.game
			jeu.events.spawned.connect(func(m: MobState): trace.append(["apparition", m.id]))
			jeu.events.fired.connect(func(t: TowerState, m: MobState): trace.append(["tir", t.slot, m.id]))
			jeu.events.killed.connect(func(m: MobState): trace.append(["mort", m.id]))
			s.speed = vitesse
			s.launch()
			var hz := 60 if mode == "eco" else 120
			for i in range(15 * hz / vitesse):
				s.advance(1.0 / hz)
			_verifier(absf(jeu.time - 15.0) <= GameSession.STEP, "Temps simulé " + mode)
			# À ×5, les arrondis peuvent laisser le 900e pas dans la réserve.
			# Comparer les résultats au même pas après 1 μs supplémentaire.
			s.advance(0.000001)
			_verifier(is_equal_approx(jeu.time, 15.0), "Exactement 900 pas de simulation")
			var avant := jeu.time
			s.menu("pause")
			for i in 30:
				s.advance(1.0 / 15)
			_verifier(jeu.time == avant, "Pause stable " + mode)
			var etat := Preferences.RunSnapshot.capture(s)
			etat.erase("speed")
			s.back()
			for i in 90 * hz:
				if jeu.state != "wave":
					break
				s.advance(1.0 / hz)
			var bilan := {"après_900_pas": etat, "événements": trace, "vie": jeu.life, "or": jeu.gold, "éliminés": jeu.defeated}
			if reference.is_empty():
				reference = bilan
			_verifier(jeu.state == "ready" and bilan == reference and not trace.is_empty(), "Instantané à 15 s, événements et résultat de la vague · %s ×%d" % [mode, vitesse])
	jardin.free()

func _reprise_directe() -> void:
	var externe := Engine.max_fps
	var niveau := JARDIN.instantiate()
	niveau.preferences = false
	var s: GameSession = niveau.session
	s.skip_story = true
	s.sound = false
	s.mode_affichage = "fluidite"
	root.add_child(niveau)
	niveau.set_process(false)
	s.launch()
	var animations := []
	niveau.carte.animate.connect(func(_t, dt, _p): animations.append(dt))
	var limite := Cadence.new()
	niveau._cadence = limite
	Engine.max_fps = 0
	limite.attach(root, s.mode_affichage)
	_pause_clavier(niveau, limite)
	limite.detach()
	for plafond in [60, 42, 120]:
		Engine.max_fps = plafond
		limite.attach(root, s.mode_affichage)
		for vitesse in [1, 5]:
			s.speed = vitesse
			s.menu("pause")
			niveau.controls.leave()
			limite._awake_until = 0
			limite.frame(s, niveau.hud, false, false, true)
			_verifier(Engine.max_fps == 15, "Pause inactive avant reprise directe")
			limite.wake()
			s.back()
			var debut := s.game.time + s._reserve
			var attendu := 1.0 / float(plafond)
			niveau.hud.notices.remaining = 1.0
			niveau._process(1.0 / 15.0)
			_verifier(is_equal_approx(s.game.time + s._reserve - debut, attendu * vitesse),
				"Premier dessin après pause à %d FPS ×%d" % [plafond, vitesse])
			_verifier(is_equal_approx(animations.back(), attendu)
				and is_equal_approx(niveau.hud.notices.remaining, 1.0 - attendu), "Animation et bandeau à la reprise")
			debut = s.game.time + s._reserve
			niveau._process(0.05)
			_verifier(is_equal_approx(s.game.time + s._reserve - debut, 0.05 * vitesse),
				"La trame suivante retrouve son delta entier")
		limite.detach()
	_fenetre_minimisee(s, niveau.hud, limite)
	niveau.free()
	Engine.max_fps = externe

func _touche(niveau: Node, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	niveau._input(event)

func _pause_clavier(niveau: Node, limite: Cadence) -> void:
	var s: GameSession = niveau.session
	var hud: GameHud = niveau.hud
	var avant := s.game.time
	_touche(niveau, KEY_P)
	niveau._process(GameSession.STEP)
	for cas in [[KEY_TAB, "settings"], [KEY_RIGHT, "admin"], [KEY_LEFT, "settings"]]:
		_touche(niveau, cas[0])
		_verifier(Engine.max_fps == 60 and hud.hover == cas[1], "Navigation dès le premier appui")
		limite._awake_until = 0
		niveau._process(1.0 / 15)
		_verifier(Engine.max_fps == 15 and hud.hover == cas[1], "Sélection conservée au repos")
	_touche(niveau, KEY_ENTER)
	_verifier(Engine.max_fps == 60 and s.modal == "settings", "Entrée ouvre les paramètres au réveil")
	_touche(niveau, KEY_ESCAPE)
	# Simuler un catalogue plus long que le bandeau de la campagne.
	hud.towers.configure(HudLayout.TOWER_ROW, HudLayout.VISIBLE_TOWERS, HudLayout.VISIBLE_TOWERS + 1, true)
	hud.towers.scroll(1)
	limite._awake_until = 0
	niveau._process(GameSession.STEP)
	_verifier(Engine.max_fps == 60, "Défilement en cours")
	hud.towers.setup(hud.layout, niveau.level, hud.skin, s)
	hud.achievement_toast._on_unlocked(Achievements.CATALOG.keys()[0])
	limite._awake_until = 0
	niveau._process(GameSession.STEP)
	_verifier(Engine.max_fps == 60, "Bandeau animé")
	hud.achievement_toast.clear()
	_touche(niveau, KEY_TAB)
	limite._awake_until = 0
	niveau._process(GameSession.STEP)
	var souris := InputEventMouseMotion.new()
	souris.position = hud.layout.menu_buttons("pause").settings.get_center() + hud.layout.margin * Vector2(2, 1)
	niveau._input(souris)
	limite._awake_until = 0
	niveau._process(GameSession.STEP)
	_verifier(Engine.max_fps == 60 and hud.hover == "settings", "Survol du bouton déjà sélectionné")
	niveau.controls.leave()
	limite._awake_until = 0
	niveau._process(GameSession.STEP)
	_verifier(Engine.max_fps == 15, "Repos avant un geste tactile")
	for appui in [true, false]:
		var toucher := InputEventScreenTouch.new()
		toucher.position = souris.position
		toucher.pressed = appui
		niveau._input(toucher)
	_verifier(s.modal == "settings" and Engine.max_fps == 60 and s.game.time == avant, "Premier geste traité sans avancer")
	s.back()
	s.back()

func _fenetre_minimisee(s: GameSession, hud: GameHud, limite: Cadence) -> void:
	var fenetre := Window.new()
	for mode in GameSession.DISPLAY_MODES:
		s.mode_affichage = mode
		for externe in [0, 24]:
			Engine.max_fps = externe
			limite.attach(fenetre, mode)
			var jeu := limite.game_limit
			s.run_in_background = true
			limite.frame(s, hud, false, false, true)
			_verifier(Engine.max_fps == jeu, "Fenêtre visible sans focus • " + mode)
			fenetre.mode = Window.MODE_MINIMIZED
			limite.frame(s, hud, false, false, false)
			_verifier(Engine.max_fps == mini(jeu, 30) and limite.game_limit == jeu
				and s.mode_affichage == mode and hud.layout.game_fps_cap == jeu, "Plafond temporaire • " + mode)
			s.menu("pause")
			limite._awake_until = 0
			limite.frame(s, hud, false, false, false)
			_verifier(Engine.max_fps == 15, "Repos préservé en fenêtre minimisée")
			s.back()
			s.run_in_background = false
			limite.frame(s, hud, false, false, false)
			_verifier(Engine.max_fps == jeu, "Progression en arrière-plan désactivée")
			s.run_in_background = true
			limite.frame(s, hud, false, false, false)
			fenetre.mode = Window.MODE_WINDOWED
			limite.frame(s, hud, false, false, true)
			_verifier(Engine.max_fps == jeu, "Restauration immédiate sans attendre le focus")
			limite.detach()
			_verifier(Engine.max_fps == externe, "Limite externe restituée")
	fenetre.free()

func _ouvrir(stockage: Preferences) -> void:
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	root.add_child(jardin)
	current_scene = jardin

func _parcours(mode: String, passer: bool) -> void:
	var path := "user://cadence_carte_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(path)
	var cfg := ConfigFile.new()
	cfg.set_value("parametres", "skip_story", passer)
	# Les scènes de ce test sont libérées aussitôt après ouverture du menu.
	# Éviter les voix en cours à la fermeture du pilote audio sans écran.
	cfg.set_value("audio", "sons", false)
	cfg.set_value("audio", "musique", false)
	cfg.set_value("collection", "prologue", "complete")
	_verifier(cfg.save(path) == OK, "Création d’une partie de référence")
	_ouvrir(stockage)
	var s: GameSession = current_scene.session
	s.profile.record_visit(s.campaign.level_ids[2])
	s.menu("pause")
	s.menu("settings")
	s.cycle_display_mode(1 if mode == "fluidite" else -1)
	var lu := Luma.new_session()
	stockage.read(lu, s.game.level.id)
	_verifier(lu.mode_affichage == mode, "Écriture au choix du joueur")
	_verifier(not lu.sound and not lu.music, "La cadence préserve les réglages audio")
	s.back()
	s.back()
	s.request_level(2)
	s.confirm_level()
	await process_frame
	await process_frame
	s = current_scene.session
	_verifier(s.game.level.number == 2 and s.mode_affichage == mode and s.skip_story == passer, "Changement de carte")
	s.launch()
	current_scene.free()
	_ouvrir(stockage)
	for i in 3:
		await process_frame
	s = current_scene.session
	_verifier(s.game.level.number == 2 and s.game.state == "wave" and s.modal == "pause"
		and s.mode_affichage == mode and s.skip_story == passer, "Relance du jeu et reprise en vague")
	s.menu("new_game")
	current_scene._nouvelle_partie()
	await process_frame
	await process_frame
	s = current_scene.session
	_verifier(s.game.level.number == 1 and s.mode_affichage == mode and s.skip_story == passer
		and s.modal == ("" if passer else "intro") and not s.services_unlocked, "Nouvelle partie et accès au prologue")
	current_scene.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
