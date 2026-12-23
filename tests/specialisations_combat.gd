extends SceneTree
## Achats, attaques, capacités autonomes et sauvegardes des spécialisations.
const JARDIN := preload("res://content/levels/jardin.tres")
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
const CHOIX := {
	"comete": [TowerRank.BLAZE, TowerRank.FIRE_RING],
	"sniper": [TowerRank.SKY_EYE, TowerRank.HEADHUNTER],
	"inhibitrice": [TowerRank.TRANSFER, TowerRank.INVERSION],
}
const SUITE := {
	"iem": [TowerRank.MAGNET, TowerRank.SHORT_CIRCUIT],
	"artillerie": [TowerRank.CRUSHER, TowerRank.CARPET],
	"canon": [TowerRank.IMPALE, TowerRank.ROADBLOCK],
}
var erreurs := 0
var plateau: BoardLayout

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	var ligne := PackedVector2Array([Vector2.ZERO, Vector2(5000, 0)])
	plateau = BoardLayout.new(GroundPath.new(ligne, .8))
	for i in 6:
		plateau.add_slot(Vector2(0, i * 40))
	_achats(CHOIX)
	_achats(SUITE)
	_achats({"railgun": [TowerRank.WALL_BOUNCE, TowerRank.GUIDED_SHOT]})
	_lance_acide()
	_comete()
	_cercle_de_feu()
	_sniper()
	_transfert()
	_inversion()
	_reprise()
	_circuit()
	_ecrasante()
	_empalement()
	_barrage()
	_automatiques()
	_rebond()
	_guidage()
	print("Sept tours • 14 spécialisations • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _session() -> GameSession:
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(15000)
	s.city.unlock_all()
	s.start(JARDIN, plateau)
	return s

func _pose(jeu: Simulation, slot: int, modele: String) -> TowerState:
	_verifier(jeu.build(slot, modele), "Pose de " + modele)
	for i in 3:
		_verifier(jeu.improve(slot), "Rang ordinaire de " + modele)
	return jeu.towers[slot]

func _achats(choix: Dictionary) -> void:
	var s := _session()
	var jeu := s.game
	for modele: String in choix:
		for i in 2:
			var slot := choix.keys().find(modele) * 2 + i
			var tour := _pose(jeu, slot, modele)
			var prix := tour.upgrade_cost
			var solde := jeu.gold
			_verifier(not jeu.improve(slot) and not jeu.improve(slot, TowerRank.TEAMWORK)
					and jeu.gold == solde, "Choix obligatoire et propre à " + modele)
			s.select_slot(slot)
			s.improve()
			s.specialize(i)
			_verifier(tour.level == 4 and tour.specialization == choix[modele][i]
					and not jeu.improve(slot, choix[modele][1 - i]) and jeu.gold == solde - prix,
					"Un seul paiement et verrouillage de l’autre choix pour " + modele)
	var donnees := Snapshot.capture(s)
	var relu := _session()
	_verifier(Snapshot.resume(relu, JARDIN, plateau, donnees), "Reprise des choix")
	for i in choix.size() * 2:
		_verifier(relu.game.towers[i].specialization == jeu.towers[i].specialization, "Choix propre au socle")
		var t: Dictionary = donnees.towers[donnees.slots[i]]
		t.erase("specialization")
		t.erase("kills")
		t.erase("boosted_until")
		t.erase("ability_ready_at")
	donnees.erase("abilities")
	_verifier(Snapshot.resume(relu, JARDIN, plateau, donnees), "Compatibilité de l’ancien niveau 5")
	var avant := relu.game.gold
	for i in choix.size() * 2:
		_verifier(relu.game.improve(i, jeu.towers[i].specialization) and relu.game.gold == avant, "Ancien niveau déjà payé")

func _rebond() -> void:
	var murs := Rect2(0, 0, 1000, 800)
	var combat := Combat.new(plateau.route, MatchEvents.new(), murs)
	var t := _tour("railgun", TowerRank.WALL_BOUNCE, Vector2(150, 160))
	var cible := _cible(1, 200)
	cible.position = Vector2(350, 240)
	var loin := _cible(2, 400)
	loin.position = Vector2(850, 440)
	var retour := _cible(3, 500)
	retour.position = Vector2(750, 600)
	var a_cote := _cible(4, 100)
	a_cote.position = Vector2(750, 500)
	var fantome := _cible(5, 800)
	fantome.position = retour.position
	fantome.phase = "ghost"
	combat.resolve(0, 0, [loin, retour, a_cote, fantome], [t])
	_verifier(not t.target and not t.rail, "Le rebond exige une première cible à portée")
	combat.resolve(0, .1, [cible, loin, retour, a_cote, fantome], [t])
	var traverse := roundi(t.damage * .75)
	_verifier(t.target == cible and cible.hp == cible.max_hp - t.damage
			and loin.hp == loin.max_hp - traverse and retour.hp == retour.max_hp - traverse,
			"Deux segments transpercent hors de portée, une seule cible principale")
	_verifier(t.rail.points.size() == 3 and t.rail.points[1].is_equal_approx(Vector2(1000, 500))
			and t.rail.points[2].is_equal_approx(Vector2(250, 800)), "Réflexion oblique et arrêt au mur suivant")
	_verifier(a_cote.hp == a_cote.max_hp and fantome.hp == fantome.max_hp, "Hors axe et intangible")
	var rail := TowerState.RailShot.new()
	rail.bounce(Vector2(300, 360), Vector2(300, 210), murs)
	_verifier(rail.points[1] == Vector2(300, 0) and rail.points[2] == Vector2(300, 800), "Rebond vertical")
	rail = TowerState.RailShot.new()
	rail.bounce(Vector2(500, 400), Vector2(600, 480), murs)
	_verifier(rail.points[1] == murs.end and rail.points[2] == murs.position, "Coin sans deuxième rebond")
	t = _tour("railgun", TowerRank.WALL_BOUNCE, Vector2(150, 400))
	t.fitted = PackedStringArray(["M029", "M030"])
	cible = _cible(6, 200)
	cible.position = Vector2(390, 400)
	var perline := _cible(7, 300, "perline")
	perline.position = Vector2(820, 400)
	retour = _cible(8, 100)
	retour.position = Vector2(40, 400)
	combat.resolve(0, .2, [cible, perline, retour], [t])
	_verifier(cible.hp == cible.max_hp - roundi(t.damage * 1.13) - roundi(traverse * 1.13)
			and perline.charges == 3 and retour.hp == retour.max_hp - roundi(traverse * 1.13),
			"Un impact par passage, protections et bonus par ennemi distinct")
	_verifier(t.counters.aligned == 2 and is_equal_approx(t.counters.width, 1.18), "Deux voisins distincts pour Rang serré")

func _guidage() -> void:
	# Une seconde voie avec un détour hors du cercle, puis une grande courbe.
	var courbe := Curve2D.new()
	courbe.add_point(Vector2(-180, 0))
	courbe.add_point(Vector2(-180, -400))
	courbe.add_point(Vector2(-180, 20), Vector2.ZERO, Vector2(0, 270))
	courbe.add_point(Vector2(180, 20), Vector2(0, 270))
	var voie := PathSampler.from_curve(courbe, .8)
	voie.portal = 1
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var t := _tour("railgun", TowerRank.GUIDED_SHOT)
	var tete := _cible(1, 0)
	tete.place(voie, voie.length - 25)
	var virage := _cible(2, 0)
	virage.place(voie, voie.length - 350)
	var queue := _cible(3, 0)
	queue.place(voie, 650)
	var dehors := _cible(4, 0)
	dehors.place(voie, 500)
	var rentre := _cible(5, 0)
	rentre.place(voie, 30)
	var a_cote := _cible(6, 300)
	var commun := _cible(7, 90)
	commun.position = virage.position
	combat.resolve(0, 0, [tete, virage, queue, dehors, rentre, a_cote, commun], [t])
	_verifier(t.target == tete and tete.hp == tete.max_hp - t.damage
			and virage.hp == virage.max_hp - roundi(t.damage * .75)
			and queue.hp < queue.max_hp and commun.hp < commun.max_hp,
			"Le tir suit la voie ciblée et traverse les ennemis au croisement")
	_verifier(dehors.hp == dehors.max_hp and rentre.hp == rentre.max_hp and a_cote.hp == a_cote.max_hp,
			"Arrêt dès la première sortie sans reprise sur le bras suivant")
	_verifier(is_equal_approx(voie.distance(t.position, t.rail.points[-1]), t.radius)
			and t.rail.points[1] == tete.position, "Limite du tir guidé dans la métrique du sol")
	t = _tour("railgun", TowerRank.GUIDED_SHOT)
	var entree := _cible(8, 40)
	combat.resolve(0, 1, [entree], [t])
	_verifier(t.rail.points[-1] == plateau.route.sample(0).origin, "Arrêt au portail s’il est à portée")

func _lance_acide() -> void:
	var s := _session()
	var jeu := s.game
	var modele := JARDIN.tower("acide")
	var achats := s.city.factory.duplicate(true)
	achats.acide = {"cap": 2}
	s.city.restore(s.city.built, null, achats)
	_verifier(modele and s.city.owns_model("acide") and s.city.upgrade_level("acide", "cap") == 2,
			"Ressources et anciens achats du Lance-acide conservés")
	_verifier(modele not in jeu.catalog and not jeu.build(0, "acide") and not jeu.can_build(modele),
			"Le Lance-acide reste inaccessible avec toutes les recherches")
	_verifier(jeu.catalog[7].id == "iem" and jeu.catalog[8].id == "inhibitrice", "Ordre du bandeau sans trou")
	jeu.wallet.admin = true
	_verifier(not jeu.build(0, "acide"), "Aucune pose même avec la gratuité")
	jeu.wallet.admin = false
	# Reproduire un instantané antérieur au retrait, avec un projectile en vol.
	var t := TowerState.new(0, Vector2.ZERO, modele, s.city)
	jeu.towers[0] = t
	t.level = 1
	t.paid += t.rank.cost
	jeu._shop.spent = t.paid
	jeu.wallet.withdraw(t.paid)
	jeu.launch()
	jeu.reinforce(Luma.campaign().species.pom, 20)
	jeu.step(.01)
	jeu.ground_zones.append({"point": Vector2.ZERO, "left": 2, "next": .4, "radius": 120.0, "damage": 17})
	_verifier(jeu.projectiles.size() == 1, "Ancien tir en cours")
	_verifier(Snapshot.resume(s, JARDIN, plateau, Snapshot.capture(s)), "Ancienne partie avec acide")
	_verifier(not s.game.towers[0] and s.game.gold == 15000 and not s.game.tower_spending
			and s.game.projectiles.is_empty() and s.game.ground_zones.is_empty(), "Socle libéré et or rendu")
	_verifier(Snapshot.resume(s, JARDIN, plateau, Snapshot.capture(s)) and s.game.gold == 15000,
			"Aucun remboursement en double")

func _tour(modele: String, choix := "", position := Vector2.ZERO) -> TowerState:
	var tour := TowerState.new(0, position, JARDIN.tower(modele), CityState.new(Luma.campaign()))
	tour.level = 4
	tour.specialization = choix
	return tour

func _cible(id: int, at: float, espece := "pom") -> MobState:
	var mob := MobState.new(id, Luma.campaign().species[espece], 100, 0.0, Vector2.ZERO)
	mob.place(plateau.route, at)
	return mob

func _comete() -> void:
	var t := _tour("comete", TowerRank.BLAZE)
	var a := _cible(1, 150)
	var b := _cible(2, 600)
	var combat := Combat.new(plateau.route, MatchEvents.new())
	combat.resolve(0, 0, [a, b], [t])
	_verifier(combat.projectiles.size() == 1 and a.hp == a.max_hp, "Vol avant le brasier")
	combat.resolve(.4, .4, [a, b], [])
	_verifier(a.hp == a.max_hp - t.damage and combat.effects.ground_zones.size() == 1, "Impact même après revente")
	a.place(plateau.route, 420)
	b.place(plateau.route, 140)
	for i in 4:
		combat.resolve(.5, .9 + .5 * i, [a, b], [])
		_verifier(b.hp == b.max_hp - (i + 1) * 50 and a.hp == a.max_hp - t.damage, "Le feu reste au sol")
	_verifier(combat.effects.ground_zones.is_empty(), "Extinction du brasier")
	var avant := _tour("comete")
	combat.resolve(0, 4, [b], [avant])
	avant.specialization = TowerRank.BLAZE
	combat.resolve(1, 5, [b], [])
	_verifier(combat.effects.ground_zones.is_empty(), "Un projectile en vol n’acquiert pas de spécialisation")

func _cercle_de_feu() -> void:
	var events := MatchEvents.new()
	var tirs := []
	events.fired.connect(func(tour, _mob): tirs.append(tour))
	var combat := Combat.new(plateau.route, events)
	var t := _tour("comete", TowerRank.FIRE_RING)
	var bord := _cible(1, t.radius)
	var mobile := _cible(2, t.radius + 1)
	var cache := _cible(3, 55)
	cache.phase = "ghost"
	var perle := _cible(4, 65, "perline")
	var blindee := _cible(5, 110)
	blindee.armor = 20
	var groupe: Array[MobState] = [bord, mobile, cache, perle, blindee]
	t.cooldown = 2.0
	combat.resolve(0, 0, groupe, [t])
	_verifier(bord.hp == bord.max_hp, "Pas de décharge initiale sans temps écoulé")
	for i in 120:
		if i == 30:
			mobile.place(plateau.route, 150)
		if i == 60:
			mobile.place(plateau.route, t.radius + 1)
		t.cooldown = maxf(0, t.cooldown - GameSession.STEP)
		combat.resolve(GameSession.STEP, (i + 1) * GameSession.STEP, groupe, [t])
		var duree := (i + 1) * GameSession.STEP
		var exposition := clampf(duree - .5, 0, .5)
		_verifier(bord.hp == bord.max_hp - roundi(duree * t.damage / t.period)
				and mobile.hp == mobile.max_hp - roundi(exposition * t.damage / t.period),
				"Dégâts continus dès l’entrée et arrêt à la sortie du cercle")
	_verifier(not t.can_target and not t.target and tirs.is_empty() and combat.projectiles.is_empty()
			and combat.effects.ground_zones.is_empty(), "Cercle sans tir, cible individuelle, vol ni brasier")
	_verifier(cache.hp == cache.max_hp and perle.hp == perle.max_hp and perle.charges == 3
			and blindee.hp == blindee.max_hp - roundi(2 * (t.damage - 20) / t.period),
			"Immunité, perles et blindage respectés à la cadence d’origine")
	var autre := _tour("comete", TowerRank.FIRE_RING)
	autre.fitted = PackedStringArray(["M001"])
	var cible := _cible(6, 105)
	combat.resolve(.25, 2.25, [cible], [autre])
	combat.resolve(.25, 2.5, [cible], [autre])
	_verifier(cible.hp == cible.max_hp - 72 and cible.marks.get("heat") == 13
			and autre.counters.shots == 1, "Dégâts indépendants du pas et module à sa puissance normale")
	var s := _session()
	var jeu := s.game
	_pose(jeu, 0, "comete")
	jeu.improve(0, TowerRank.FIRE_RING)
	jeu.launch()
	cible = jeu.reinforce(Luma.campaign().species.pom, 120)
	cible.max_hp = 14000
	cible.hp = cible.max_hp
	cible.haste = 0
	jeu.step(.07)
	var relu := _session()
	_verifier(Snapshot.resume(relu, JARDIN, plateau, Snapshot.capture(s)), "Reprise du cercle de feu")
	for i in 90:
		jeu.step(GameSession.STEP)
		relu.game.step(GameSession.STEP)
		_verifier(relu.game.mobs[0].hp == cible.hp, "Même cumul de dégâts après chargement")
	var pv := cible.hp
	jeu.sell(0)
	jeu.step(.2)
	_verifier(cible.hp == pv and pv < cible.max_hp, "La vente éteint immédiatement le cercle")

func _sniper() -> void:
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var t := _tour("sniper")
	var hors := _cible(1, 4200)
	var pres := _cible(2, 130)
	combat.resolve(0, .1, [hors], [t])
	_verifier(not t.target, "Limite du Sniper ordinaire")
	t.specialization = TowerRank.SKY_EYE
	t.fitted = PackedStringArray(["M040"])
	combat.resolve(0, .2, [pres, hors], [t])
	_verifier(t.target == hors and hors.hp == hors.max_hp - 370, "Portée infinie et Longue course plafonnée")
	t.priority = TowerState.NEAREST
	combat.resolve(0, .3, [pres, hors], [t])
	_verifier(t.target == pres, "Œil du ciel conserve les priorités")
	var chasseur := _tour("sniper")
	pres.hp = 5
	combat.resolve(0, .4, [pres], [chasseur])
	_verifier(chasseur.kills == 1 and chasseur.damage == 280, "Historique propre au Sniper avant le choix")
	chasseur.specialization = TowerRank.HEADHUNTER
	chasseur.prepare_wave()
	_verifier(chasseur.kills == 1 and chasseur.damage == 288, "Progression conservée à la vague suivante")
	hors.hp = 1
	combat.hit(hors, 5, true, t)
	combat.hit(hors, 5, true, chasseur)
	_verifier(chasseur.kills == 1 and t.kills == 1 and t.damage == 280, "Aucun cumul sur le tir d’une autre tour ou un cadavre")
	chasseur.fitted = PackedStringArray(["M025"])
	chasseur.cooldown = 0
	var a := _cible(3, 80)
	var b := _cible(4, 90)
	a.hp = 1
	b.hp = 1
	combat.resolve(0, 1, [a, b], [chasseur])
	_verifier(chasseur.kills == 3 and chasseur.damage == 305, "Le ricochet appartient à son tireur")
	var s := _session()
	var sniper := _pose(s.game, 0, "sniper")
	s.game.improve(0, TowerRank.HEADHUNTER)
	sniper.kills = 44
	_verifier(s.game.sell(0) and s.game.build(0, "sniper") and s.game.towers[0].kills == 0, "La revente remet le compteur à zéro")

func _transfert() -> void:
	var s := _session()
	var jeu := s.game
	var source := _pose(jeu, 0, "inhibitrice")
	jeu.improve(0, TowerRank.TRANSFER)
	var allie := _pose(jeu, 1, "sniper")
	var loin := _pose(jeu, 2, "comete")
	loin.position = Vector2(source.radius + 1, 0)
	var base := allie.damage
	jeu.launch()
	var mob := jeu.reinforce(Luma.campaign().species.pom, 100)
	mob.hp = 4000
	mob.max_hp = 4500
	mob.haste = 0
	jeu.step(.01)
	_verifier(allie.damage == base and mob.inhibited_until > jeu.time, "Une cible ordinaire ne produit pas de bonus")
	mob.heal(12, jeu.time)
	_verifier(allie.damage == roundi(base * 1.25) and not source.boosted_until and not loin.boosted_until,
			"Bonus réservé aux alliés à portée")
	jeu.step(.4)
	mob.heal(12, jeu.time)
	_verifier(allie.damage == roundi(base * 1.25) and is_equal_approx(allie.boosted_until, jeu.time + 3),
			"Le bonus se rafraîchit sans se multiplier")
	jeu.sell(0)
	for i in 31:
		jeu.step(.1)
	_verifier(allie.damage == base, "Expiration après trois secondes")
	for espece in ["frisson", "lampion"]:
		var combat := Combat.new(plateau.route, MatchEvents.new())
		var t := _tour("inhibitrice", TowerRank.TRANSFER)
		var voisin := _tour("luciole")
		var cible := _cible(2, 150, espece)
		combat.resolve(0, 1.5, [cible], [t, voisin])
		_verifier(voisin.boosted_until > 0 and not cible.field_active(1.5) and cible.phase != "ghost",
				"Capacité effectivement bloquée de " + espece)
	var fantome := _cible(3, 150, "frisson")
	fantome.phase = "ghost"
	var inhibitrice := _tour("inhibitrice", TowerRank.TRANSFER)
	inhibitrice.fitted = PackedStringArray(["M091"])
	var sniper := _tour("sniper")
	Combat.new(plateau.route, MatchEvents.new()).resolve(0, 1, [fantome], [inhibitrice, sniper])
	_verifier(fantome.targetable and sniper.boosted_until > 1, "Interruption d’une phase fantôme déjà active")

func _inversion() -> void:
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var t := _tour("inhibitrice", TowerRank.INVERSION)
	var autre := _tour("inhibitrice", TowerRank.INVERSION)
	var mob := _cible(1, 100)
	mob.armor = 99
	combat.resolve(0, 1, [mob], [t, autre])
	mob.hp = mob.max_hp
	mob.heal(500, 1.1)
	_verifier(mob.hp == mob.max_hp, "Aucun soin fictif à pleine vie")
	mob.hp -= 250
	mob.heal(500, 1.2)
	_verifier(mob.hp == mob.max_hp - 500, "Une seule inversion, limitée aux PV récupérables, sans armure")
	mob.marks.wound = 2.0
	mob.heal(99, 1.3)
	_verifier(mob.hp == mob.max_hp - 525, "La blessure réduit d’abord le soin effectif")
	mob.heal(100, 3.3)
	_verifier(mob.hp == mob.max_hp - 425, "Retour des soins après la fin de l’inhibition")
	var s := _session()
	var jeu := s.game
	_pose(jeu, 0, "inhibitrice")
	jeu.improve(0, TowerRank.INVERSION)
	jeu.launch()
	jeu._spawn(Luma.campaign().species.pom, 1, 0)
	jeu.towers[0].cooldown = 1.0
	jeu.step(.1)
	mob = jeu.mobs[0]
	mob.hp = 9
	mob.max_hp = 500
	mob.regen = 20
	mob.next_regen = jeu.time
	jeu._combat.inhibit(jeu.towers[0], mob, jeu.time + 2, jeu.towers)
	var solde := jeu.gold
	var morts := jeu.defeated
	jeu.step(.1)
	_verifier(not mob.hp and jeu.defeated == morts + 1 and jeu.gold == solde + mob.loot,
			"La régénération peut tuer, avec un seul butin")

func _reprise() -> void:
	var s := _session()
	var jeu := s.game
	for i in 4:
		var modele: String = ["sniper", "inhibitrice", "inhibitrice", "comete"][i]
		_pose(jeu, i, modele)
		jeu.improve(i, [TowerRank.HEADHUNTER, TowerRank.TRANSFER, TowerRank.INVERSION, TowerRank.BLAZE][i])
	jeu.launch()
	jeu.towers[0].kills = 9
	var cible := jeu.reinforce(Luma.campaign().species.pom, 120)
	cible.max_hp = 14000
	cible.hp = 12000
	cible.haste = 0
	jeu.step(.01)
	cible.heal(321, jeu.time)
	var chemin := "user://specialisations_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(chemin)
	_verifier(stockage.save(s, JARDIN.id) == OK, "Écriture du profil en cours de tir")
	var relu := Luma.new_session()
	stockage.read(relu, JARDIN.id)
	_verifier(stockage.resume(relu, JARDIN, plateau, stockage.active_run()), "Reprise en vol")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))
	var copie := relu.game
	_verifier(copie.projectiles[0].blaze and copie.towers[0].kills == 9
			and copie.towers[0].damage == jeu.towers[0].damage, "Projectile, compteur et bonus restaurés")
	copie.step(.4)
	var pv := copie.mobs[0].hp
	copie.mobs[0].heal(42, copie.time)
	_verifier(copie.mobs[0].hp == pv - 42 and is_equal_approx(copie.towers[0].boosted_until, copie.time + 3),
			"Inhibition restaurée avant la prochaine impulsion")
	_verifier(Snapshot.resume(s, JARDIN, plateau, Snapshot.capture(relu)), "Reprise sur le sol en feu")
	_verifier(s.game.ground_zones.size() == 1 and s.game.ground_zones[0].fire, "Brasier restauré")
	for i in 140:
		copie.step(GameSession.STEP)
		s.game.step(GameSession.STEP)
	_verifier(s.game.mobs[0].hp == copie.mobs[0].hp and s.game.towers[0].damage == copie.towers[0].damage,
			"Même résultat après la reprise")

func _circuit() -> void:
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var iem := _tour("iem", TowerRank.SHORT_CIRCUIT)
	var source := _cible(1, iem.radius + 32, "boreole")
	var voisin := _cible(2, iem.radius - 25)
	voisin.shield = source
	var perle := _cible(3, 73, "perline")
	var oisif := _cible(4, 115, "perline")
	oisif.charges = 0
	combat.resolve(0, 1, [voisin, source, perle, oisif], [iem])
	_verifier(source.is_stunned(1) and not voisin.is_stunned(1) and not source.field_active(1),
			"Le porteur du champ est étourdi même quand seul son protégé est à portée")
	_verifier(perle.is_stunned(1) and perle.charges == 0 and not oisif.is_stunned(1)
			and not perle.is_frozen(1), "Court-circuit exige une vraie charge et ne gèle pas")
	source.advance(plateau.route, .24, 1.24)
	var pv := perle.hp
	combat.hit(perle, 20, true)
	_verifier(source.distance == iem.radius + 32 and perle.hp == pv - 20 and perle.is_weakened(1.24),
			"Les contrôlés restent vulnérables et ne bougent pas")
	iem.cooldown = 0
	combat.resolve(.6, 1.6, [voisin, source, perle], [iem])
	source.advance(plateau.route, .1, 2.01)
	_verifier(not source.is_stunned(2.01) and not perle.is_stunned(2.01) and source.distance > iem.radius + 32,
			"Une impulsion sans nouveau pouvoir ne relance pas le contrôle")

func _ecrasante() -> void:
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var art := _tour("artillerie", TowerRank.CRUSHER)
	var a := _cible(1, 390, "perline")
	var b := _cible(2, 403, "galeo")
	var c := _cible(3, 412, "sirocco")
	var bouclier := _cible(4, 355, "umbro")
	a.shield = bouclier
	b.armor = 120
	combat.resolve(0, 0, [a, b, c], [art])
	_verifier(combat.projectiles[0].crushing, "Bombe écrasante au départ")
	combat.resolve(1, 1, [a, b, c], [])
	for mob in [a, b, c]:
		_verifier(mob.hp == mob.max_hp - art.damage, "Ignore les protections sur chaque cible")
		mob.heal(100, 1.1)
		_verifier(mob.hp == mob.max_hp - art.damage + 25, "Soins réduits après l’impact")
		mob.regen = 20
		mob.next_regen = 1.2
		mob.advance(plateau.route, .1, 1.2)
		_verifier(mob.hp == mob.max_hp - art.damage + 30, "Même réduction de la régénération")
		mob.heal(100, 5.01)
		_verifier(mob.hp == mob.max_hp - art.damage + 130, "Rétablissement après quatre secondes")
	_verifier(a.charges == 5 and bouclier.field_active(1.2), "Traverser ne consomme pas les protections")
	var simple := _tour("artillerie")
	combat.resolve(0, 6, [a], [simple])
	simple.specialization = TowerRank.CRUSHER
	var avant := a.hp
	combat.resolve(1, 7, [a], [])
	_verifier(a.hp == avant, "Un obus déjà lancé reste ordinaire")

func _empalement() -> void:
	var events := MatchEvents.new()
	var combat := Combat.new(plateau.route, events)
	var canon := _tour("canon", TowerRank.IMPALE)
	var a := _cible(1, 45)
	var b := _cible(2, 165)
	var perle := _cible(3, 70, "perline")
	var explosions := []
	events.detonation.connect(func(id, _point, _rayon): explosions.append(id))
	for mob in [a, b, a, perle]:
		canon.cooldown = 0
		combat.resolve(0, 1, [mob], [canon])
	_verifier(a.marks.shells == 2 and b.marks.shells == 1 and not perle.marks.has("shells"),
			"Obus comptés par victime et seulement sur un impact réussi")
	canon.cooldown = 0
	combat.resolve(0, 2, [a], [canon])
	_verifier(a.hp == a.max_hp - 6 * canon.damage and not a.marks.has("shells")
			and explosions == [TowerRank.IMPALE] and b.hp == b.max_hp - canon.damage,
			"Le troisième coup ajoute la puissance des trois obus sur cette seule cible")

func _barrage() -> void:
	var combat := Combat.new(plateau.route, MatchEvents.new())
	var canon := _tour("canon", TowerRank.ROADBLOCK)
	var corps := _cible(1, 300)
	var rapide := _cible(2, 235)
	var passe := _cible(3, 310)
	var autre := _cible(4, 235)
	var ligne := PackedVector2Array([Vector2.ZERO, Vector2(5000, 0)])
	autre.place(GroundPath.new(ligne, .8), 235)
	combat.resolve(0, 1, [corps], [canon])
	var groupe: Array[MobState] = [rapide, passe, autre, corps]
	var fin := 1.75
	_verifier(corps.is_blocking(fin - .001) and not corps.is_blocking(fin)
			and HudCanvas.seconds_label(TowerRank.BLOCK_DURATION) == "0,75 s", "Regroupement immobilise la cible pendant 0,75 s")
	var pas := .05
	for i in range(1, 15):
		var t := 1.0 + pas * i
		combat.abilities.begin_motion(groupe, t)
		for mob in groupe:
			mob.advance(mob.route, pas, t)
			combat.abilities.constrain(mob, pas, t)
	_verifier(rapide.distance < corps.distance and corps.distance == 300 and passe.distance > 310
			and autre.distance > 300, "La cible ne bloque ni une voie superposée ni les ennemis devant")
	var apres := rapide.distance
	combat.abilities.begin_motion(groupe, fin)
	for mob in [corps, rapide]:
		mob.advance(plateau.route, pas, fin)
		combat.abilities.constrain(mob, pas, fin)
	_verifier(corps.distance > 300 and rapide.distance > apres, "La cible et les suivants repartent après 0,75 s")

func _automatiques() -> void:
	var events := MatchEvents.new()
	var combat := Combat.new(plateau.route, events)
	var iem := _tour("iem", TowerRank.MAGNET)
	var art := _tour("artillerie", TowerRank.CARPET)
	var tapis: Array[Vector2] = []
	var bombes: Array[Vector2] = []
	events.detonation.connect(func(id, p, _r):
		if id == TowerRank.MAGNET:
			bombes.append(p)
		else:
			tapis.append(p))
	var a := _cible(1, 40)
	var b := _cible(2, 140)
	var c := _cible(3, 240)
	var loin := _cible(4, 1500)
	combat.resolve(0, 1, [loin], [iem])
	_verifier(combat.abilities.casts.is_empty() and not iem.ability_ready_at, "Pas de dépense sans cible")
	iem.cooldown = .5
	combat.resolve(0, 2, [a, b, c, loin], [iem, art])
	_verifier(combat.projectiles.size() == 1 and combat.abilities.casts.size() == 2
			and iem.cooldown == .5 and iem.ability_ready_at == 10 and art.ability_ready_at == 14,
			"Les tirs ordinaires et les capacités ont des horloges indépendantes")
	for i in 13:
		var t := 2.0 + (i + 1) * .1
		for mob in [a, b, c]:
			mob.advance(plateau.route, .1, t)
			combat.abilities.constrain(mob, .1, t)
		combat.resolve(.1, t, [a, b, c, loin], [iem, art])
	_verifier(absf(a.distance - b.distance) < .1 and absf(c.distance - b.distance) < .1,
			"Attraction des deux côtés vers le centre choisi sur la voie")
	combat.resolve(.099, 3.399, [a, b, c, loin], [])
	_verifier(bombes.is_empty(), "La bombe attire encore après 0,999 s au sol")
	var avant := b.hp
	combat.resolve(.001, 3.4, [a, b, c, loin], [])
	_verifier(b.hp == avant - iem.damage * 2 and bombes.size() == 1,
			"Explosion après 0,4 s de vol et 1 s d’attraction, même après revente")
	combat.resolve(1.6, 5, [a, b, c, loin], [])
	_verifier(tapis.size() == 8 and bombes.size() == 1, "Fin du tapis sans seconde explosion magnétique")
	for i in range(1, tapis.size()):
		_verifier(tapis[i].x < tapis[i - 1].x, "Le tapis progresse vers le portail")
	combat.resolve(0, 9.99, [b, loin], [iem, art])
	_verifier(not combat.abilities.casts, "Aucune relance anticipée")
	combat.resolve(0, 10.01, [b, loin], [iem, art])
	_verifier(combat.abilities.casts.size() == 1 and combat.abilities.casts[0].kind == TowerRank.MAGNET,
			"Réactivation automatique même pendant la recharge du tir de base")
	_reprise_capacites()

func _reprise_capacites() -> void:
	var s := _session()
	var game := s.game
	for i in 3:
		_pose(game, i, SUITE.keys()[i])
		game.improve(i, [TowerRank.MAGNET, TowerRank.CARPET, TowerRank.IMPALE][i])
	game.launch()
	var mob := game.reinforce(Luma.campaign().species.pom, 188)
	mob.hp = 50000
	mob.max_hp = mob.hp
	for i in 64:
		game.step(GameSession.STEP)
	_verifier(game.active_abilities.size() == 2 and mob.marks.get("shells", 0) == 2, "Tapis, bombe et deux obus en cours")
	var fichier := "user://capacites_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var stockage := Preferences.new(fichier)
	_verifier(stockage.save(s, JARDIN.id) == OK, "Écriture des capacités")
	var relu := Luma.new_session()
	stockage.read(relu, JARDIN.id)
	var ancienne := stockage.active_run()
	for capacite in ancienne.data.abilities:
		if capacite.kind == TowerRank.MAGNET:
			capacite.next = capacite.start + 2.8
	_verifier(stockage.resume(relu, JARDIN, plateau, ancienne), "Reprise avec l’ancien délai de la bombe")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	var copie := relu.game
	_verifier(copie.active_abilities.size() == 2 and copie.mobs[0].marks.get("shells", 0) == 2,
			"Deux obus encore plantés sur la cible au chargement")
	for i in 2:
		var tir := game.active_abilities[i]
		var lu := copie.active_abilities[i]
		_verifier(tir.points == lu.points and tir.index == lu.index and is_equal_approx(tir.next, lu.next)
				and is_equal_approx(copie.towers[i].ability_ready_at, game.towers[i].ability_ready_at),
				"Positions, prochaine frappe et recharge restaurées")
	for i in 200:
		game.step(GameSession.STEP)
		copie.step(GameSession.STEP)
	_verifier(game.mobs[0].hp == copie.mobs[0].hp and game.mobs[0].position == copie.mobs[0].position
			and game.active_abilities == copie.active_abilities, "Même résultat après sauvegarde")
