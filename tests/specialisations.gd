extends SceneTree
## Achats sur deux socles, reprise et interactions entre Luciole et Givre.
const JARDIN := preload("res://content/levels/jardin.tres")
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0
var plateau: BoardLayout

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	var ligne := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	plateau = BoardLayout.new(GroundPath.new(ligne, 0.8))
	plateau.add_slot(Vector2.ZERO)
	plateau.add_slot(Vector2(0, 100))
	_achats()
	_tir_double()
	_equipe()
	_tempete()
	_glace()
	_reprise_givre()
	print("Spécialisations de Luciole et Givre • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _session(or_initial: int) -> GameSession:
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(or_initial)
	s.city.factory.luciole = {"specialization": 1}
	s.start(JARDIN, plateau)
	return s

func _achats() -> void:
	var s := _session(889)
	var jeu := s.game
	for i in 2:
		_verifier(jeu.build(i, "luciole"), "Pose sur le socle %d" % i)
		_verifier(not jeu.improve(i, TowerRank.TEAMWORK), "Aucun choix anticipé")
		for rang in 2:
			_verifier(jeu.improve(i), "Amélioration classique au niveau %d" % (rang + 2))
		_verifier(not jeu.improve(i) and not jeu.improve(i, "inconnu"), "Choix valide obligatoire")
	var a := jeu.towers[0]
	var b := jeu.towers[1]
	s.city.factory.luciole.clear()
	_verifier(not a.specialization_choices and not jeu.improve(0, TowerRank.DOUBLE_SHOT), "Déblocage à l’usine requis")
	s.city.factory.luciole.specialization = 1
	s.select_slot(0)
	s.improve()
	s.specialize(0)
	_verifier(s.modal == "specialization" and a.level == 2 and not a.specialization and jeu.gold == 269,
			"Pas de spécialisation ni débit si l’or manque")
	s.back()
	jeu.wallet.credit(271)
	a.priority = TowerState.NEAREST
	s.improve()
	s.specialize(0)
	_verifier(a.specialization == TowerRank.DOUBLE_SHOT and a.priority == TowerState.NEAREST
			and jeu.gold == 270 and jeu.refund(0) == 580 and jeu.tower_spending == 890, "Un seul paiement et priorité conservée")
	_verifier(not jeu.improve(0, TowerRank.DOUBLE_SHOT) and not jeu.improve(0, TowerRank.TEAMWORK)
			and jeu.gold == 270 and not b.specialization, "Choix exclusif et local au socle")
	s.launch()
	s.select_slot(1)
	s.improve()
	var instant := jeu.time
	s.advance(1.0)
	_verifier(s.modal == "specialization" and jeu.time == instant, "La vague attend la décision")
	s.specialize(1)
	_verifier(s.modal.is_empty() and b.specialization == TowerRank.TEAMWORK and jeu.gold == 0
			and jeu.refund(1) == 435 and jeu.tower_spending == 1160, "Achat en vague et revente à 75 %")
	var donnees := Snapshot.capture(s)
	var reprise := _session(0)
	_verifier(Snapshot.resume(reprise, JARDIN, plateau, donnees), "Reprise en vague")
	_verifier(reprise.game.towers[0].specialization == TowerRank.DOUBLE_SHOT
			and reprise.game.towers[1].specialization == TowerRank.TEAMWORK
			and reprise.game.tower_spending == 1160, "Deux choix restaurés sans rachat")
	var ancien: Dictionary = donnees.towers[donnees.slots[0]]
	ancien.specialization = "inconnu"
	_verifier(not Snapshot.resume(reprise, JARDIN, plateau, donnees), "Identifiant inconnu refusé")
	ancien.erase("specialization")
	ancien.erase("second_target")
	ancien.erase("specialization_prepaid")
	_verifier(Snapshot.resume(reprise, JARDIN, plateau, donnees) and not reprise.game.improve(0, TowerRank.TEAMWORK)
			and reprise.game.towers[0].upgrade_cost == 270, "Un ancien niveau 3 doit payer son choix")
	ancien.level = 3
	ancien.paid = 510
	_verifier(Snapshot.resume(reprise, JARDIN, plateau, donnees) and reprise.game.towers[0].level == 2
			and reprise.game.towers[0].paid == 510 and reprise.game.towers[0].upgrade_cost == 270, "Ancien niveau 4 ramené à 3")
	ancien.level = 4
	ancien.paid = 780
	ancien.specialization = TowerRank.DOUBLE_SHOT
	_verifier(Snapshot.resume(reprise, JARDIN, plateau, donnees) and reprise.game.towers[0].level == 2
			and reprise.game.towers[0].specialization == TowerRank.DOUBLE_SHOT and reprise.game.towers[0].damage == 36,
			"Ancien niveau 5 spécialisé, effet conservé au rang 3")
	ancien.erase("specialization")
	_verifier(Snapshot.resume(reprise, JARDIN, plateau, donnees), "Reprise du choix déjà payé")
	donnees = Snapshot.capture(reprise)
	_verifier(Snapshot.resume(reprise, JARDIN, plateau, donnees) and reprise.game.improve(0, TowerRank.TEAMWORK)
			and reprise.game.towers[0].level == 2 and reprise.game.towers[0].paid == 780
			and reprise.game.gold == 0 and not reprise.game.improve(0, TowerRank.DOUBLE_SHOT), "Ancien niveau 5 payé, un choix gratuit")
	_verifier(not jeu.sell(0), "Revente interdite pendant la vague")
	jeu._end_wave()
	_verifier(jeu.sell(0) and jeu.build(0, "luciole") and not jeu.towers[0].specialization, "Nouvelle tour sans héritage")
	jeu.wallet.admin = true
	for i in 2:
		jeu.improve(0)
	_verifier(jeu.improve(0, TowerRank.DOUBLE_SHOT) and jeu.towers[0].paid == 75, "Achats gratuits sans revente fictive")

func _cible(id: int, distance: float) -> MobState:
	var mob := MobState.new(id, Luma.campaign().species.pom, 100, 0.0, Vector2.ZERO)
	mob.place(plateau.route, distance)
	return mob

func _luciole(choix: String) -> TowerState:
	var tour := TowerState.new(0, Vector2.ZERO, JARDIN.tower("luciole"), CityState.new(Luma.campaign()))
	tour.level = 2
	tour.specialization = choix
	return tour

func _tir_double() -> void:
	var file := MatchEvents.new()
	var combat := Combat.new(plateau.route, file)
	var tour := _luciole(TowerRank.DOUBLE_SHOT)
	var proche := _cible(1, 50)
	var milieu := _cible(2, 170)
	var loin := _cible(3, 300)
	var fantome := _cible(4, 25)
	fantome.phase = "ghost"
	var dehors := _cible(5, 400)
	var cibles: Array[MobState] = [loin, dehors, milieu, fantome, proche]
	var tirs := []
	file.fired.connect(func(_t, cible): tirs.append(cible.id))
	tour.priority = TowerState.NEAREST
	tour.fitted = PackedStringArray(["M001"])
	combat.resolve(0, 1, cibles, [tour])
	_verifier(tour.target == proche and tour.second_target == milieu and tirs == [1]
			and tour.cooldown == tour.period and tour.counters.shots == 1, "Deux cibles, une seule salve")
	_verifier(proche.hp == proche.max_hp - 36 and milieu.hp == milieu.max_hp - 36
			and proche.marks.has("burn") and milieu.marks.has("burn") and loin.hp == loin.max_hp,
			"Deux impacts complets avec module, sans troisième impact")
	tour.cooldown = 0
	tour.priority = TowerState.FIRST
	combat.resolve(0, 1.1, [dehors, fantome, loin], [tour])
	_verifier(tour.target == loin and not tour.second_target and loin.hp == loin.max_hp - 36
			and dehors.hp == dehors.max_hp and fantome.hp == fantome.max_hp, "Pas de double dégât sur une cible isolée")
	tour.cooldown = 0
	combat.resolve(0, 1.2, cibles, [tour])
	_verifier(tour.target == loin and tour.second_target == milieu, "La seconde cible suit aussi la priorité")
	var jumelle := _cible(6, 250)
	jumelle.leader = loin
	jumelle.twin = true
	tour.cooldown = 0
	var avant := loin.hp
	combat.resolve(0, 1.3, [milieu, jumelle, loin], [tour])
	_verifier(tour.second_target == milieu and avant - loin.hp == 36, "PV partagés, une seule cible")

func _equipe() -> void:
	var tour := _luciole(TowerRank.TEAMWORK)
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var mob := _cible(1, 120)
	var autre := _cible(2, 80)
	for effet in ["aucun", "blessé sans malus", "ralenti", "bloqué", "inhibé", "blessure", "cumul", "expiré"]:
		var maintenant := 1.0
		match effet:
			"blessé sans malus": mob.marks.heavy = 2.0
			"ralenti": mob.slow_down(0.35, 2.0)
			"bloqué":
				mob.thaw()
				mob.disable_field(1, 1)
			"inhibé":
				mob.disabled_until = 0.0
				mob.inhibited_until = 2.0
			"blessure":
				mob.inhibited_until = 0.0
				mob.marks.wound = 2.0
			"cumul":
				mob.slow_down(1, 2.0)
				mob.disable_field(1, 1)
			"expiré": maintenant = 2.0
		var avant := mob.hp
		tour.cooldown = 0
		combat.resolve(0, maintenant, [mob, autre], [tour])
		var attendu := 36 if effet in ["aucun", "blessé sans malus", "expiré"] else 54
		_verifier(avant - mob.hp == attendu and autre.hp == autre.max_hp, "Travail d’équipe • " + effet)
	var givre := TowerState.new(1, Vector2.ZERO, JARDIN.tower("givre"), CityState.new(Luma.campaign()))
	tour.cooldown = 0
	combat.resolve(0, 3.0, [autre], [givre, tour])
	_verifier(autre.max_hp - autre.hp == givre.damage + 54, "Givre déclenche le bonus dès le même pas de simulation")

func _givre(choix: String) -> TowerState:
	var tour := TowerState.new(1, Vector2.ZERO, JARDIN.tower("givre"), CityState.new(Luma.campaign()))
	tour.level = 2
	tour.specialization = choix
	return tour

func _tempete() -> void:
	var vent := _givre(TowerRank.BLIZZARD)
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var luciole := _luciole(TowerRank.TEAMWORK)
	var centre := _cible(1, 60)
	var limite := _cible(2, 160)
	limite.position = Vector2(0, vent.radius * plateau.route.y_scale - .1)
	var dehors := _cible(3, vent.radius + 1)
	combat.resolve(0, 1, [centre, limite, dehors], [vent])
	_verifier(not vent.can_target and not vent.target and is_equal_approx(centre.slow, .43)
			and is_equal_approx(limite.slow, .43) and dehors.slow == 0, "Vent sur tout le disque projeté et seulement à portée")
	_verifier(centre.max_hp - centre.hp == 15 and limite.max_hp - limite.hp == 15 and dehors.hp == dehors.max_hp,
			"Une impulsion de dégâts au début du cycle")
	limite.place(plateau.route, vent.radius + 1)
	dehors.place(plateau.route, 220)
	combat.resolve(0, 1.1, [centre, limite, dehors], [vent])
	_verifier(vent.cooldown > 0 and not limite.slow and is_equal_approx(dehors.slow, .43)
			and dehors.hp == dehors.max_hp and centre.max_hp - centre.hp == 15, "Entrée et sortie entre les tirs sans nouveaux dégâts")
	var autre := _givre(TowerRank.BLIZZARD)
	autre.cooldown = 1
	var pom := _cible(4, 115)
	combat.resolve(0, 1.2, [pom], [luciole, vent, autre])
	_verifier(is_equal_approx(pom.slow, .43) and pom.hp == pom.max_hp - 54, "Vent sans cumul, même si Luciole tire en premier")
	pom.slow_down(.7, 1.5)
	pom.advance(plateau.route, .1, 1.3)
	_verifier(is_equal_approx(pom.speed_now, pom.species.speed * .3), "Priorité au ralentissement le plus fort")
	pom.advance(plateau.route, .1, 1.6)
	_verifier(is_equal_approx(pom.speed_now, pom.species.speed * .57), "Retour au vent après expiration du ralentissement")
	combat.resolve(0, 1.7, [pom], [])
	_verifier(not pom.slow and not pom.is_weakened(1.7), "Aucun malus de vent si la tour disparaît")
	var sauteur := _cible(5, 40)
	sauteur.phase = "jump"
	sauteur.shortcut = Vector2(40, 240)
	sauteur.phase_end = 2 + MobState.JUMP_DURATION
	combat.apply_wind([sauteur], [vent])
	sauteur.advance(plateau.route, .1, 2.1)
	_verifier(is_equal_approx(sauteur.distance, 40.0 + 200.0 * .057 / MobState.JUMP_DURATION),
			"Le vent freine aussi le saut")
	sauteur.freeze(2.1)
	var hauteur := sauteur.jump_height
	sauteur.advance(plateau.route, .1, 2.2)
	_verifier(sauteur.jump_height == hauteur and sauteur.targetable, "Le bloc suspend le saut en cours")

func _glace() -> void:
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var prioritaire := _givre(TowerRank.ICE_PRISON)
	var pom := _cible(10, 248)
	var lampion := MobState.new(11, Luma.campaign().species.lampion, 100, 0, Vector2.ZERO)
	lampion.place(plateau.route, 85)
	combat.resolve(0, .1, [pom, lampion], [prioritaire])
	_verifier(not prioritaire.can_configure_targeting and prioritaire.target == lampion and lampion.is_frozen(.1)
			and not pom.is_frozen(.1), "Sans recherche Ciblage, Lampion passe avant un Pom plus avancé")
	var seconde := _givre(TowerRank.ICE_PRISON)
	combat.resolve(0, .2, [lampion, pom], [seconde])
	_verifier(seconde.target == pom and pom.is_frozen(.2) and lampion.hp == lampion.max_hp - 30,
			"Une autre prison gèle le Pom et son onde touche aussi Lampion déjà gelé")
	var troisieme := _givre(TowerRank.ICE_PRISON)
	combat.resolve(0, .3, [lampion, pom], [troisieme])
	_verifier(not troisieme.target and troisieme.ability_ready_at == 0.0
			and lampion.hp == lampion.max_hp - 45 and pom.hp == pom.max_hp - 45
			and not lampion.is_frozen(.91) and not pom.is_frozen(1.01),
			"L’onde frappe le groupe déjà gelé sans consommer la prison")
	combat.resolve(0, .91, [lampion, pom], [troisieme])
	_verifier(lampion.is_frozen(.91) and troisieme.last_shot == .3,
			"La prison prête s’active dès qu’une cible redevient disponible")
	var gel := _givre(TowerRank.ICE_PRISON)
	var luciole := _luciole(TowerRank.TEAMWORK)
	var cible := _cible(1, 189)
	var temoin := _cible(2, 100)
	var dehors := _cible(3, maxf(gel.radius, luciole.radius) + 1)
	var avant := cible.position
	combat.resolve(0, 1, [temoin, cible, dehors], [gel, luciole])
	_verifier(gel.affects_all_in_range and gel.can_target and gel.target == cible and cible.is_frozen(1) and cible.targetable
			and cible.hp == cible.max_hp - 15 - 54, "Un bloc, une cible vulnérable, bonus de Travail d’équipe")
	_verifier(temoin.is_weakened(1) and temoin.hp == temoin.max_hp - 15 and not temoin.is_frozen(1)
			and not dehors.is_weakened(1) and dehors.hp == dehors.max_hp, "Le souffle ne touche que les ennemis à portée")
	cible.advance(plateau.route, .2, 1.2)
	temoin.advance(plateau.route, .2, 1.2)
	_verifier(cible.position == avant and cible.speed_now == 0 and is_equal_approx(temoin.speed_now, temoin.species.speed * .57),
			"Le prisonnier s’arrête et son voisin avance au ralenti")
	gel.cooldown = 0
	combat.resolve(0, 1.25, [temoin, cible], [gel])
	_verifier(not temoin.is_frozen(1.25) and gel.last_shot == 1.25 and temoin.hp == temoin.max_hp - 30,
			"Un tir accéléré relance le souffle sans créer une deuxième prison")
	var fin := 1.0 + TowerRank.FREEZE_DURATION
	cible.advance(plateau.route, .1, fin)
	_verifier(cible.position != avant and not cible.is_frozen(fin) and is_equal_approx(cible.speed_now, cible.species.speed * .57),
			"La cible repart au ralenti dès le dégel")
	gel.priority = TowerState.NEAREST
	gel.cooldown = 0
	combat.resolve(0, 2, [temoin, cible], [gel])
	_verifier(gel.target == temoin and not temoin.is_frozen(2) and temoin.hp == temoin.max_hp - 45
			and gel.ability_ready_at == 4.0, "Les ondes suivantes ne raccourcissent pas la recharge de trois secondes")
	combat.resolve(0, 3.999, [temoin, cible], [gel])
	_verifier(not temoin.is_frozen(3.999), "Pas de gel anticipé")
	combat.resolve(0, 4.0, [temoin, cible], [gel])
	_verifier(temoin.is_frozen(4.0) and not cible.is_frozen(4.0) and gel.ability_ready_at == 7.0
			and gel.last_shot == 2 and temoin.hp == temoin.max_hp - 45,
			"La prison suit la nouvelle priorité dès sa recharge, entre deux ondes")
	for modele in ["frisson", "sablot", "lampion"]:
		var mob := MobState.new(3, Luma.campaign().species[modele], 100, 0, Vector2.ZERO)
		mob.place(plateau.route, 128)
		mob.hp = 300
		gel = _givre(TowerRank.ICE_PRISON)
		luciole.cooldown = 0
		combat.resolve(0, 3.0, [mob], [gel, luciole])
		_verifier(mob.targetable and mob.is_frozen(3.0) and not mob.field_active(3.0)
				and mob.hp == 300 - 15 - 54, "Pas de fuite ni de pouvoir pendant le gel • " + modele)
	var roi := MobState.new(4, Luma.campaign().species["roi"], 1.0, 0, Vector2.ZERO)
	roi.freeze(1)
	_verifier(roi.is_frozen(1.1) and not roi.is_frozen(1.0 + TowerRank.FREEZE_DURATION * roi.species.slow_factor),
			"La résistance du boss réduit la durée, sans mouvement pendant le bloc")

func _reprise_givre() -> void:
	var s := _session(1150)
	s.city.restore(PackedStringArray(["technologie", "usine"]), PackedStringArray(["givre"]),
			{"givre": {"specialization": 1}}, PackedStringArray([Research.TARGETING]))
	s.profile.target_defaults.givre = TowerState.NEAREST
	var jeu := s.game
	for i in 2:
		_verifier(jeu.build(i, "givre"), "Construction de Givre")
		for rang in 2:
			_verifier(jeu.improve(i), "Rang ordinaire de Givre")
		var avant := jeu.gold
		_verifier(not jeu.improve(i) and not jeu.improve(i, TowerRank.TEAMWORK) and jeu.gold == avant,
				"Spécialisation obligatoire et propre à Givre")
		s.select_slot(i)
		s.improve()
		s.specialize(i)
		_verifier(jeu.gold == avant - 235 and not jeu.improve(i, jeu.towers[i].specialization_choices[1 - i]),
				"235 pièces une fois et choix définitif")
	_verifier(jeu.gold == 0 and not jeu.towers[0].can_target and not jeu.towers[0].prioritize_strategic
			and jeu.towers[1].can_configure_targeting and jeu.towers[1].prioritize_strategic
			and jeu.towers[1].priority == TowerState.NEAREST, "Seule la prison privilégie les stratégiques et reprend le mode du modèle")
	s.launch()
	var mob := jeu.reinforce(Luma.campaign().species.pom, 100)
	mob.hp = 1000
	mob.max_hp = 1000
	jeu.step(.05)
	_verifier(is_equal_approx(mob.distance, 100 + .05 * mob.species.speed * .57)
			and mob.is_frozen(jeu.time), "Freinage dès le premier déplacement, puis gel")
	jeu.step(.25)
	var donnees := Snapshot.capture(s)
	var chemin := "user://givre_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(chemin)
	_verifier(stockage.save(s, JARDIN.id) == OK, "Écriture du profil en cours de gel")
	var relu := Luma.new_session()
	stockage.read(relu, JARDIN.id)
	_verifier(stockage.resume(relu, JARDIN, plateau, stockage.active_run()), "Reprise de Givre en cours de vague")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
	var copie := relu.game
	_verifier(copie.towers[0].specialization == TowerRank.BLIZZARD and copie.towers[1].specialization == TowerRank.ICE_PRISON
			and copie.towers[1].target == copie.mobs[0] and copie.mobs[0].is_frozen(copie.time), "Deux choix et emprisonnement restaurés")
	_verifier(is_equal_approx(copie.towers[1].ability_ready_at, 3.05) and copie.towers[1].cooldown < 1.0,
			"Les recharges du gel et du souffle sont restaurées séparément")
	for i in 42:
		jeu.step(GameSession.STEP)
		copie.step(GameSession.STEP)
		_verifier(jeu.mobs[0].position == copie.mobs[0].position and jeu.mobs[0].slow == copie.mobs[0].slow
				and jeu.mobs[0].is_frozen(jeu.time) == copie.mobs[0].is_frozen(copie.time), "Reprise à l'image exacte")
	_verifier(not copie.mobs[0].is_frozen(copie.time) and is_equal_approx(copie.mobs[0].slow, .43), "Le vent reste après le dégel")
	var ancien: Dictionary = donnees.towers[donnees.slots[0]]
	ancien.erase("specialization")
	ancien.level = 4
	ancien.paid = 760
	donnees.towers[donnees.slots[1]].prioritize_strategic = false
	_verifier(Snapshot.resume(relu, JARDIN, plateau, donnees) and relu.game.improve(0, TowerRank.BLIZZARD)
			and relu.game.towers[0].paid == 760 and relu.game.gold == 0, "Choix offert sur une ancienne Givre au rang 5")
	_verifier(relu.game.towers[1].prioritize_strategic and relu.game.towers[1].priority == TowerState.NEAREST,
			"Une ancienne prison privilégie les stratégiques sans perdre son mode")
