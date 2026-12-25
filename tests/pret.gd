extends SceneTree
## Première tour après avoir dépensé tout l’or en ville, sur un profil isolé.

const OPALE := preload("res://scenes/niveau_02.tscn")
const CRATERES := preload("res://scenes/niveau_03.tscn")
const HUIT := preload("res://scenes/niveau_04.tscn")
const CHENE := preload("res://scenes/niveau_10.tscn")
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
	_multi_portails()
	_apres_vague_une(g)
	jeu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Prêt avant la vague 1 • %d erreur(s)" % erreurs)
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

func _multi_portails() -> void:
	# Carte 4 (Le huit) : 2 portails actifs dès la vague 1.
	var carte_huit := HUIT.instantiate()
	var lvl: LevelDefinition = carte_huit.level
	var board: BoardLayout = carte_huit.carte.layout()
	carte_huit.free()
	var ville := preload("res://tests/balance.gd").ville_equipee()

	# Cas du joueur ayant de quoi poser 1 tour (80 or), mais pas 2.
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(80)
	s.profile.city = ville
	var prets_select: Array[int] = []
	var prets_pose: Array[int] = []
	s.model_selected.connect(func(_m: TowerDefinition, loan: int): prets_select.append(loan))
	s.tower_placed.connect(func(_m: TowerDefinition, loan: int): prets_pose.append(loan))
	s.start(lvl, board)
	var g := s.game
	_verifier(g.open_portals == 2 and g.opening_missing == 2 and not g.needs_gold, "Deux portails actifs, première tour payable comptant")
	_verifier(not g.build(0, "comete"), "Pas de prêt tant qu’une tour reste abordable")
	s.select_card(0)
	s.select_slot(0)
	_verifier(g.gold == 5 and g.opening_missing == 1 and g.needs_gold, "Après la première tour, le prêt s’ouvre pour le second portail")
	s.select_card(0)
	s.select_slot(1)
	_verifier(g.gold == -70 and g.opening_missing == 0 and not g.needs_gold, "Deuxième tour posée à crédit partiel")
	_verifier(prets_select == [0, 70] and prets_pose == [0, 70], "Montants de prêt annoncés sur le second portail")
	_verifier(not g.build(2, "luciole") and not g.improve(0), "Pas de troisième tour ni d’amélioration à crédit")
	_verifier(g.sell(1) and g.gold == 5 and g.opening_missing == 1 and g.needs_gold, "Revente de la deuxième tour avant la vague 1")
	_verifier(g.build(1, "comete") and g.gold == -145 and not g.needs_gold, "Second portail à crédit avec un autre modèle débloqué")

	# Départ à 0 or sur carte à 2 portails : deux poses à crédit + sauvegarde intermédiaire + relance.
	var fichier_multi := "user://pret_multi_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var pref := Preferences.new(fichier_multi)
	var s2 := Luma.new_session()
	s2.profile.wallet = GoldWallet.new(0)
	s2.start(lvl, board)
	var select_multi: Array[int] = []
	var pose_multi: Array[int] = []
	s2.model_selected.connect(func(_m: TowerDefinition, loan: int): select_multi.append(loan))
	s2.tower_placed.connect(func(_m: TowerDefinition, loan: int): pose_multi.append(loan))
	_verifier(s2.game.needs_gold and s2.game.opening_missing == 2, "Deux poses à crédit disponibles à 0 or")
	s2.select_card(0)
	s2.select_slot(0)
	_verifier(s2.game.gold == -75 and s2.game.opening_missing == 1 and s2.game.needs_gold, "Première tour à crédit sur carte à 2 portails")
	pref.save(s2, lvl.id)
	var reprise := Luma.new_session()
	pref.read(reprise, lvl.id)
	_verifier(pref.resume(reprise, lvl, board, pref.active_run()), "Reprise avec un seul portail couvert")
	var select_reprise: Array[int] = []
	var pose_reprise: Array[int] = []
	reprise.model_selected.connect(func(_m: TowerDefinition, loan: int): select_reprise.append(loan))
	reprise.tower_placed.connect(func(_m: TowerDefinition, loan: int): pose_reprise.append(loan))
	_verifier(reprise.game.gold == -75 and reprise.game.opening_missing == 1 and reprise.game.needs_gold, "Le second prêt reste disponible après reprise")
	reprise.select_card(0)
	reprise.select_slot(1)
	_verifier(reprise.game.gold == -150 and reprise.game.opening_missing == 0 and not reprise.game.needs_gold, "Deuxième tour à crédit après reprise")
	_verifier(select_multi == [75] and pose_multi == [75] and select_reprise == [75] and pose_reprise == [75], "Prêt de chaque tour annoncé séparément")
	_verifier(not reprise.game.build(2, "luciole"), "Plafond de 2 tours sur carte à 2 portails")
	reprise.start(lvl, board)
	_verifier(reprise.game.fallback_tower == "luciole" and reprise.game.build(0, "luciole")
		and reprise.game.build(1, "luciole") and not reprise.game.build(2, "luciole")
		and reprise.game.gold == -150 and reprise.game.refund(0) == 0 and reprise.game.refund(1) == 0,
		"Relance avec dette : deux tours de secours gratuites sans dette supplémentaire")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier_multi))

	# Carte 3 (Les cratères) : 1 portail en vague 1, le second n’ouvre qu’en vague 5.
	var carte_crateres := CRATERES.instantiate()
	var g3 := Simulation.new(carte_crateres.level, carte_crateres.carte.layout(), Luma.campaign(), GoldWallet.new(0))
	carte_crateres.free()
	_verifier(g3.open_portals == 1 and g3.opening_missing == 1 and g3.build(0, "luciole")
		and not g3.build(1, "luciole"), "Les portails des vagues ultérieures ne donnent pas de prêt en vague 1")

	# Carte 10 (Le chêne) : 3 portails actifs dès la vague 1.
	var carte_chene := CHENE.instantiate()
	var g10 := Simulation.new(carte_chene.level, carte_chene.carte.layout(), Luma.campaign(), GoldWallet.new(0))
	carte_chene.free()
	_verifier(g10.open_portals == 3 and g10.opening_missing == 3
		and g10.build(0, "luciole") and g10.build(1, "luciole") and g10.build(2, "luciole")
		and g10.gold == -225 and not g10.build(3, "luciole"), "Trois tours à crédit pour trois portails actifs en vague 1")

func _apres_vague_une(opale_game: Simulation) -> void:
	# Carte 4 : si on lance la vague 1 avec une seule tour, plus de prêt pendant ni après la vague 1.
	var carte_huit := HUIT.instantiate()
	var g4 := Simulation.new(carte_huit.level, carte_huit.carte.layout(), Luma.campaign(), GoldWallet.new(0))
	carte_huit.free()
	_verifier(g4.build(0, "luciole") and g4.needs_gold and g4.opening_missing == 1, "Un prêt restait disponible avant la vague 1")
	_verifier(g4.launch() and g4.wave == 1 and not g4.needs_gold and g4.opening_missing == 0, "Plus de prêt dès le lancement de la vague 1")
	_verifier(not g4.build(1, "luciole"), "Refus du prêt pendant la vague 1")
	g4.wallet.credit(75)
	_verifier(g4.gold == 0 and not g4.needs_gold and not g4.build(1, "luciole"), "Même avec un solde nul, aucun prêt pendant la vague 1")

	# Entre la vague 1 et la vague 2 : même plateau vide et solde 0, aucun prêt ni tour offerte.
	var g2 := Simulation.new(opale_game.level, opale_game.board, Luma.campaign(), GoldWallet.new(75))
	_verifier(g2.build(0, "luciole") and g2.gold == 0 and g2.launch(), "Départ normal sur Opale")
	g2.state = "ready"
	_verifier(g2.sell(0) and g2.gold == 56 and g2.wallet.spend(56) and g2.gold == 0, "Plateau vide et solde nul après la vague 1")
	_verifier(g2.wave == 1 and not g2.needs_gold and g2.opening_missing == 0 and not g2.build(0, "luciole"),
		"Aucun prêt possible entre deux vagues après la vague 1")

	# Même sur le jardin, plus de tour gratuite après la vague 1.
	var jardin := Simulation.new(preload("res://content/levels/jardin.tres"), opale_game.board, Luma.campaign(), GoldWallet.new(0))
	_verifier(jardin.build(0, "luciole") and jardin.launch(), "Ouverture gratuite sur le jardin")
	jardin.state = "ready"
	_verifier(jardin.sell(0) and jardin.gold == 0 and not jardin.needs_gold and not jardin.build(0, "luciole"),
		"Pas de nouvelle tour gratuite après la vague 1")
