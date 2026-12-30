extends SceneTree
## Les événements viennent du même client simulé que les succès. Le test
## exerce une vraie vague sans lire ni écrire la sauvegarde du joueur.

const SteamStore := preload("res://distribution/steam/achievements.gd")
const Client := preload("res://tests/succes_plateformes.gd").Client
const JARDIN := preload("res://scenes/niveau_01.tscn")
const OPALE := preload("res://scenes/niveau_02.tscn")
var client := Client.new()
var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _overlay(actif: bool) -> void:
	client.overlay_toggled.emit(actif, true, client.getAppID())

func _niveau() -> Node:
	var jeu := OPALE.instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	jeu.session.profile.prologue = "complete"
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	jeu._on_focus_entered()
	return jeu

func _tester() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 720)
	var store := SteamStore.new()
	root.add_child(store)
	_verifier(client.overlay_toggled.get_connections().is_empty(), "Aucun abonnement hors build Steam")
	_verifier(store._start(client), "Démarrage du client simulé")
	_verifier(client.coin == Client.POSITION_BOTTOM_LEFT and client.marge == Vector2i(0, 114),
		"Notifications au-dessus du bandeau en 720p")
	if DisplayServer.get_name() == "headless":
		for taille in [Vector2i(2560, 1080), Vector2i(1920, 1200), Vector2i(3840, 2160)]:
			root.size = taille
			await process_frame
			_verifier(client.marge == Vector2i(0, 342 if taille.y == 2160 else 171),
				"Marge en pixels après redimensionnement %s" % taille)
		root.size = Vector2i(1280, 720)
	_overlay(true)
	_overlay(false)
	var jeu := _niveau()
	var s: GameSession = jeu.session
	_overlay(true)
	_overlay(false)
	_verifier(s.modal.is_empty() and s.game.state == "ready", "La préparation reste en attente")
	s.game.build(0, "luciole")
	s.launch()
	s.speed = 2
	jeu._process(0.1)
	var temps := s.game.time
	client.overlay_toggled.emit(true, true, 456)
	_verifier(temps > 0 and s.modal.is_empty(), "Une autre application ne suspend pas la vague")
	_overlay(true)
	_overlay(true)
	var touche := InputEventKey.new()
	touche.pressed = true
	touche.keycode = KEY_SPACE
	jeu._input(touche)
	jeu._process(0.1)
	_verifier(s.modal == "pause" and s.game.time == temps, "Vague figée, commandes ignorées")
	_overlay(false)
	_overlay(false)
	jeu._process(0.1)
	_verifier(s.modal.is_empty() and s.speed == 2 and s.game.time > temps, "Reprise unique à vitesse identique")

	s.menu("pause")
	_overlay(true)
	_overlay(false)
	_verifier(s.modal == "pause", "La pause manuelle est conservée")
	s.menu("settings")
	_overlay(true)
	_overlay(false)
	_verifier(s.modal == "settings", "Les menus ne sont pas fermés")
	s.back()
	s.back()
	_overlay(true)
	s.menu("settings")
	s.back()
	_overlay(false)
	_verifier(s.modal == "pause", "Une navigation annule la reprise de la pause automatique")
	s.back()
	_overlay(true)
	jeu._on_focus_exited()
	_overlay(false)
	jeu._on_focus_entered()
	_verifier(s.modal == "pause", "Pas de reprise après fermeture en arrière-plan")
	s.back()
	s.run_in_background = true
	s.mute_in_background = true
	temps = s.game.time
	client.overlay_toggled.emit(true, false, 0)
	jeu._process(0.1)
	_verifier(s.modal.is_empty() and s.game.time > temps and jeu.audio._background_muted,
		"Jeu en arrière-plan et son coupé, même sans raccourci")
	client.overlay_toggled.emit(false, false, 0)
	_verifier(not jeu.audio._background_muted, "Rétablissement du son")
	s.run_in_background = false
	_overlay(true)
	jeu.recommencer()
	s.menu("pause")
	_overlay(false)
	_verifier(s.modal == "pause", "Une nouvelle tentative ne reprend pas l’ancienne vague")
	_overlay(true)
	var jardin := JARDIN.instantiate()
	jardin.preferences = false
	jardin.session.sound = false
	jardin.session.profile.prologue = "intro"
	jardin.set_process(false)
	_verifier(change_scene_to_node(jardin) == OK, "Changement de carte pendant l’overlay")
	await scene_changed
	var debut: float = jardin._prologue._elapsed
	jardin._process(0.1)
	_verifier(jardin.session.modal == "intro" and jardin._prologue._elapsed == debut,
		"Le prologue de la nouvelle carte attend la fermeture de l’overlay")
	_overlay(false)
	jardin._process(0.1)
	_verifier(jardin.session.modal == "intro" and jardin._prologue._elapsed > debut,
		"La séquence reprend sans quitter le prologue")
	jardin.free()
	jeu = _niveau()
	jeu.session.launch()
	jeu.session.menu("pause")
	_overlay(true)
	_overlay(false)
	_verifier(jeu.session.modal == "pause", "La pause d’une autre carte reste active")
	jeu.session.back()
	_overlay(true)
	store.free()
	_verifier(client.ferme and client.overlay_toggled.get_connections().is_empty()
		and jeu.session.modal.is_empty(), "Arrêt du fournisseur sans bloquer la partie")
	jeu.free()
	print("Overlay • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
