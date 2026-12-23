extends SceneTree
## Première tour après avoir dépensé tout l’or en ville, sur un profil isolé.

const OPALE := preload("res://scenes/niveau_02.tscn")
var fichier := "user://pret_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _glisser(debut: Vector2, fin: Vector2) -> void:
	var doigt := InputEventScreenTouch.new()
	doigt.position = debut
	doigt.pressed = true
	root.push_input(doigt, true)
	var geste := InputEventScreenDrag.new()
	geste.position = fin
	root.push_input(geste, true)
	doigt.position = fin
	doigt.pressed = false
	root.push_input(doigt, true)

func _jouer() -> void:
	var jeu := OPALE.instantiate()
	jeu._storage = stockage
	var s: GameSession = jeu.session
	s.sound = false
	s.profile.wallet = GoldWallet.new(85)
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	var g := s.game
	s.menu("city")
	_verifier(s.build_in_city("port-1") and g.gold == 0, "Dernières pièces dépensées en ville")
	s.back()
	jeu.actualiser(0.0)
	_verifier(g.needs_gold and not g.build(-1, "luciole") and not g.build(1, "givre"), "Socles et modèles toujours contrôlés")
	s.select_card(0)
	_verifier(s.buy == "luciole" and g.gold == 0, "Sélection sans débit")
	s.cancel()
	_glisser(jeu.hud.layout.cards[0].get_center(), jeu.carte.to_global(g.board.slots[6]))
	_verifier(g.gold == -75 and g.refund(6) == 75 and g.tower_spending == 75, "Pose tactile au prix normal")
	_verifier(jeu.hud.notices.label.contains("sans intérêt"), "Prêt annoncé à la pose")
	jeu.hud.notices.advance(4.0)
	_verifier(jeu.hud.notices.label.is_empty() and g.gold == -75, "L’expiration du bandeau conserve la dette")
	_verifier(not g.build(1, "luciole") and not g.improve(6) and not g.needs_gold, "Aucune deuxième tour ni amélioration à crédit")
	s.menu("city")
	_verifier(not s.build_in_city("port-4") and not s.collection.purchase("luciole_A", s.wallet), "Aucun crédit en ville ni en boutique")
	s.back()
	_reprise(g)
	_remboursement(s)
	_seuil(g)
	jeu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Prêt pour la première tour • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _reprise(g: Simulation) -> void:
	var reprise := Luma.new_session()
	stockage.read(reprise, g.level.id)
	_verifier(stockage.resume(reprise, g.level, g.board, stockage.active_run()), "Reprise de la partie")
	var suite := reprise.game
	if not suite:
		return
	_verifier(suite.gold == -75 and suite.refund(6) == 75 and not suite.build(0, "luciole"), "Dette et tour conservées au chargement")
	_verifier(suite.sell(6) and suite.gold == 0 and suite.tower_spending == 0, "Revente avant la vague sans création d’or")
	reprise.select_slot(1)
	reprise.select_card(0)
	_verifier(suite.gold == -75 and suite.towers[1] != null, "Sélection du socle avant la carte")
	reprise.start(g.level, g.board)
	suite = reprise.game
	_verifier(suite.build(2, "luciole") and suite.gold == -75 and suite.refund(2) == 0, "Relance sans deuxième prêt ni revente fictive")
	_verifier(not suite.build(3, "luciole"), "Une seule tour de secours après relance")
	reprise.toggle_admin()
	_verifier(suite.build(3, "luciole") and suite.improve(3) and suite.gold == -75, "Admin reste gratuit et conserve la dette")
	reprise.toggle_admin()
	_verifier(not suite.improve(3) and suite.sell(3) and suite.gold == -75, "Retour aux achats normaux sans création d’or")

func _remboursement(s: GameSession) -> void:
	var g := s.game
	s.launch()
	var voleur := g.reinforce(Luma.campaign().species.chapardeur, g.board.route.length)
	Encounters.steal(g, voleur)
	_verifier(voleur.stolen == 0 and g.gold == -75 and g.current_wave.income == 0, "Le Chapardeur ne vole pas la dette")
	for i in 1200:
		s.advance(0.1)
		if g.state != "wave":
			break
	_verifier(g.state == "ready" and g.gold == g.current_wave.income - 75 and g.gold >= 0, "Butin, bonus et revenu remboursent le prêt sans frais")
	_verifier(not g.build(2, "luciole"), "Après remboursement, le prix normal reste dû")
	s.wallet.credit(75 - g.gold)
	_verifier(g.build(2, "luciole") and g.gold == 0, "Deuxième tour payée comptant")

func _seuil(g: Simulation) -> void:
	var ville := preload("res://tests/balance.gd").ville_equipee()
	var partiel := Simulation.new(g.level, g.board, Luma.campaign(), GoldWallet.new(74), ville)
	_verifier(partiel.build(0, "comete") and partiel.gold == -76, "Seul le montant manquant est emprunté")
	_verifier(partiel.sell(0) and partiel.gold == 74, "Restitution du solde initial")
	partiel.wallet.credit(1)
	_verifier(not partiel.build(0, "comete") and partiel.build(0, "luciole") and partiel.gold == 0, "Pas de prêt si une tour est abordable")
	var jardin := Simulation.new(preload("res://content/levels/jardin.tres"), g.board, Luma.campaign(), GoldWallet.new(0), ville)
	_verifier(not jardin.build(0, "comete") and jardin.build(0, "luciole") and jardin.gold == 0, "La Luciole du jardin reste offerte")
