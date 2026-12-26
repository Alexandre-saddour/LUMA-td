extends SceneTree
## Tour cassée sur la carte 2 (Le sillon d’opale) : affichage, réparation à 75 %, combat et reprise.

const OPALE := preload("res://scenes/niveau_02.tscn")
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")

var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _tester() -> void:
	var scene := OPALE.instantiate()
	scene.preferences = false
	var s: GameSession = scene.session
	s.sound = false
	s.skip_story = true
	s.profile.prologue = "complete"
	s.profile.wallet = GoldWallet.new(100)
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	await process_frame

	var g := s.game
	var slot := g.board.slot_ids.find("Socle_12")
	_verifier(slot == 11, "Socle_12 présent sur la carte 2")
	_verifier(g.is_broken(slot) and g.broken_tower(slot).id == "comete", "Comète cassée présente au départ")
	_verifier(g.towers[slot] == null and scene.carte._ruines[slot] != null, "Tour cassée affichée sans tour active")
	_verifier(not s.city.owns_model("comete") and not s.city.can_build_tower("comete"), "Comète encore verrouillée à l’usine")
	_verifier(g.repair_cost(slot) == 113, "Réparation à 75 % du prix normal (150 -> 113)")
	_verifier(not g.build(slot, "luciole"), "Impossible de construire sur une tour cassée")
	_verifier(not g.can_repair(slot) and not g.repair(slot), "Réparation refusée sans assez d’or")

	# Sélection au HUD et refus avec montant manquant exact.
	var refus := []
	s.refused.connect(func(reason: GameSession.Refusal, _m: TowerDefinition, missing: int): refus.append([reason, missing]))
	s.select_slot(slot)
	scene.actualiser(0.0)
	_verifier(s.selected_broken != null and s.selected_broken.id == "comete" and s.selected == null, "Sélection de la tour cassée")
	_verifier(scene.hud.hit(HudLayout.MANAGE_BROKEN.repair.get_center()) == "repair", "Bouton Réparer actif dans le HUD")
	_verifier(scene.hud.hit(HudLayout.MANAGE_BROKEN.cancel.get_center()) == "cancel", "Bouton Fermer actif dans le HUD")
	_verifier(scene.hud.towers.visible == false, "Rangée d’achat masquée pendant la fiche cassée")
	_verifier(scene.carte.portee.type == "comete", "Aperçu de portée de Comète sur la tour cassée")
	s.repair()
	_verifier(refus == [[GameSession.Refusal.MISSING_GOLD, 13]], "Montant manquant annoncé (13 or)")

	# La tour cassée ne bloque pas le prêt de vague 1 et ne tire pas en combat.
	var pauvre := Simulation.new(g.level, g.board, Luma.campaign(), GoldWallet.new(0))
	_verifier(pauvre.needs_gold and pauvre.opening_missing == 1, "Une tour cassée ne dispense pas du prêt de vague 1")
	pauvre.launch()
	for i in 600:
		pauvre.step(GameSession.STEP)
	_verifier(pauvre.projectiles.is_empty() and pauvre.defeated == 0, "Une tour cassée ne tire pas")

	# Sauvegarde avant réparation : l’état cassé est préservé.
	var snap_avant := Snapshot.capture(s)
	var relu_avant := Luma.new_session()
	relu_avant.profile.wallet = GoldWallet.new(g.gold)
	_verifier(Snapshot.resume(relu_avant, g.level, g.board, snap_avant), "Reprise avant réparation")
	_verifier(relu_avant.game.is_broken(slot) and relu_avant.game.towers[slot] == null, "Comète toujours cassée après reprise")

	# Mode admin : réparation gratuite.
	s.toggle_admin()
	_verifier(g.repair_cost(slot) == 0 and g.can_repair(slot), "Réparation gratuite en mode admin")
	s.toggle_admin()
	_verifier(g.repair_cost(slot) == 113, "Retour au tarif normal")

	# Réparation réussie même si Comète n’est pas débloquée à l’usine : message d’histoire avec icône d’usine.
	s.skip_story = false
	s.wallet.credit(50)
	scene.actualiser(0.0)
	_verifier(g.gold == 150 and g.can_repair(slot), "Solde suffisant pour réparer")
	s.repair()
	scene.actualiser(0.0)
	_verifier(not g.is_broken(slot) and g.towers[slot] != null and g.towers[slot].definition.id == "comete", "Comète réparée et active")
	_verifier(g.gold == 37 and g.towers[slot].paid == 113 and g.tower_spending == 113, "Coût de 113 or débité et comptabilisé")
	_verifier(s.selected == g.towers[slot] and s.selected_broken == null, "La tour réparée reste sélectionnée")
	_verifier(scene.carte._ruines[slot] == null and scene.carte._tours[slot] != null, "L’acteur cassé laisse place à la tour Comète")
	_verifier(s.dialogue == StoryCatalog.COMET_REPAIRED and scene._prologue.dialogue_visible, "Message d’histoire affiché à la réparation de Comète")
	_verifier("{usine}" in StoryCatalog.lines_for(StoryCatalog.COMET_REPAIRED)[0].text, "Icône d’usine insérée dans le texte du dialogue")
	_verifier(scene.hud.notices.label.is_empty(), "Pas de bandeau en haut en doublon du message d’histoire")
	s.finish_dialogue()
	scene.actualiser(0.0)
	_verifier(not scene._prologue.dialogue_visible and s.profile.has_seen_story(StoryCatalog.COMET_REPAIRED), "Fin du dialogue enregistrée")
	_verifier(g.refund(slot) == 113, "Remboursement intégral avant la vague 1")

	# Avec Skip story activé, aucun dialogue bloquant à la réparation.
	var s_skip := Luma.new_session()
	s_skip.skip_story = true
	s_skip.profile.prologue = "complete"
	s_skip.profile.wallet = GoldWallet.new(150)
	s_skip.start(g.level, g.board)
	s_skip.select_slot(slot)
	s_skip.repair()
	_verifier(not s_skip.dialogue_active and s_skip.profile.has_seen_story(StoryCatalog.COMET_REPAIRED), "Skip story ignore le dialogue de Comète")

	# Amélioration possible jusqu’au plafond de base malgré le verrou d’usine.
	s.wallet.credit(500)
	_verifier(g.improve(slot) and g.towers[slot].level == 1, "Amélioration au rang 2")
	_verifier(g.improve(slot) and g.towers[slot].level == 2, "Amélioration au rang 3")
	_verifier(not g.improve(slot), "Plafond de base respecté")

	# Sauvegarde après réparation : reste réparée.
	var snap_apres := Snapshot.capture(s)
	var relu_apres := Luma.new_session()
	relu_apres.profile.wallet = GoldWallet.new(g.gold)
	_verifier(Snapshot.resume(relu_apres, g.level, g.board, snap_apres), "Reprise après réparation")
	_verifier(not relu_apres.game.is_broken(slot) and relu_apres.game.towers[slot] != null and relu_apres.game.towers[slot].level == 2,
		"Comète réparée et améliorée conservée après reprise")

	# Combat réel : la Comète réparée tire sur les ennemis.
	s.launch()
	var a_tire := false
	for i in 4000:
		s.advance(GameSession.STEP)
		if not g.projectiles.is_empty():
			a_tire = true
			break
	_verifier(a_tire, "La Comète réparée tire pendant la vague")

	# Revente puis sauvegarde : ne redevient pas cassée.
	var vente_sim := Simulation.new(g.level, g.board, Luma.campaign(), GoldWallet.new(150))
	_verifier(vente_sim.repair(slot) and vente_sim.gold == 37, "Réparation sur copie propre")
	_verifier(vente_sim.sell(slot) and vente_sim.gold == 150 and not vente_sim.is_broken(slot) and vente_sim.towers[slot] == null,
		"Revente avant vague 1 libère le socle sans recasser la tour")
	var s_vente := Luma.new_session()
	s_vente.profile.wallet = GoldWallet.new(150)
	s_vente.start(g.level, g.board, vente_sim)
	var snap_vente := Snapshot.capture(s_vente)
	var relu_vente := Luma.new_session()
	relu_vente.profile.wallet = GoldWallet.new(150)
	_verifier(Snapshot.resume(relu_vente, g.level, g.board, snap_vente), "Reprise après revente")
	_verifier(not relu_vente.game.is_broken(slot) and relu_vente.game.towers[slot] == null, "Socle vendu reste libre après reprise")

	# Relance de la carte : la tour cassée réapparaît.
	scene.recommencer()
	_verifier(s.game.is_broken(slot) and s.game.towers[slot] == null, "Relance remet la Comète cassée en place")

	# Texture cassée toujours disponible même avec un autre skin de Comète équipé.
	s.collection.unlock_all()
	s.collection.toggle("comete_A")
	scene._equiper()
	_verifier(scene.carte.skin.broken_texture("comete") == preload("res://assets/skins/tours_modulaires/D04_cassee.png"),
		"Texture cassée de base conservée avec un autre skin équipé")

	scene.free()
	print("Tour cassée • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
