extends SceneTree
## Vérifie le domaine, le suivi, les conditions de déblocage et la persistance des succès.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const OPALE := preload("res://scenes/niveau_02.tscn")
const FISSURE := preload("res://scenes/niveau_20.tscn")
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
const PLAN_JARDIN := preload("res://tests/campagne.gd").PLAN_JARDIN

var fichier := "user://succes_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0
var couverts := {}

func _observer(a: Achievements) -> void:
	a.unlocked.connect(func(id: String): couverts[id] = true)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _fin_vague(s: GameSession) -> void:
	for i in 2400:
		if s.game.state != "wave":
			return
		s.advance(0.1)
	_verifier(false, "Vague bloquée")

func _mini_level(id := "test_map", number := 1, wave_count := 1, species: Species = null,
		regen := 0, armor := 0, haste := 0, momentum := 0) -> LevelDefinition:
	var lvl := LevelDefinition.new()
	lvl.id = id
	lvl.number = number
	lvl.title = "Test"
	lvl.start_life = 12
	lvl.start_gold = 500
	var towers: Array[TowerDefinition] = []
	for model in CityState.PLAYABLE_TOWERS:
		towers.append(load("res://content/towers/%s.tres" % model))
	lvl.towers = towers
	var sp := species if species else load("res://content/species/pom.tres")
	var ws: Array[WaveDefinition] = []
	for i in wave_count:
		var w := WaveDefinition.new()
		w.title = "Vague %d" % (i + 1)
		w.reward = 50
		w.regen_percent = regen
		w.armor = armor
		w.haste_percent = haste
		w.momentum_armor = momentum
		var g := SpawnGroup.new()
		g.species = sp
		g.count = 1
		g.interval = 0.2
		w.groups = [g]
		ws.append(w)
	lvl.waves = ws
	return lvl

func _mini_board(slot_count := 6, portal_count := 1) -> BoardLayout:
	var curve0 := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	var b := BoardLayout.new(GroundPath.new(curve0, 1.0))
	for p in range(1, portal_count):
		var curve := PackedVector2Array([Vector2(0, p * 40), Vector2(1000, 0)])
		b.add_route(GroundPath.new(curve, 1.0), 1)
	for i in slot_count:
		b.add_slot(Vector2(100 + i * 100, 120))
	return b

func _test_catalogue() -> void:
	var a := Achievements.new(Luma.campaign(), func(): return 123456789)
	_verifier(a.total_count() == 72, "Catalogue complet de 72 succès (%d)" % a.total_count())
	_verifier(a.campaign_species().size() == 33 and a.goal("bestiaire_complet") == 33, "33 espèces principales de campagne")
	var total_by_cat := 0
	for cat in Achievements.CATEGORIES:
		var ids := a.by_category(cat)
		_verifier(not ids.is_empty(), "Catégorie non vide • " + cat)
		total_by_cat += ids.size()
	_verifier(total_by_cat == a.total_count(), "Tous les succès appartiennent à une catégorie connue")
	for id in Achievements.CATALOG:
		var info := a.entry(id)
		_verifier(not str(info.get("name", "")).is_empty(), "Nom présent • " + id)
		_verifier(not str(info.get("desc", "")).is_empty(), "Description présente • " + id)
		_verifier(info.get("category") in Achievements.CATEGORIES, "Catégorie valide • " + id)
		_verifier(info.get("tier") in Achievements.TIERS, "Palier valide • " + id)
		_verifier(int(info.get("goal", 0)) >= 1, "Objectif valide • " + id)
		_verifier(info.get("hidden") is bool, "Drapeau secret valide • " + id)
		_verifier(not a.is_unlocked(id) and a.progress(id) == 0, "État initial vierge • " + id)
	var emises := PackedStringArray()
	a.unlocked.connect(func(id: String): emises.append(id))
	_verifier(a._unlock("premiere_victoire") and not a._unlock("premiere_victoire"), "Un succès ne se débloque qu’une seule fois")
	_verifier(emises == PackedStringArray(["premiere_victoire"]), "Signal unlocked émis exactement une fois")
	_verifier(a.is_unlocked("premiere_victoire") and a.timestamp("premiere_victoire") == 123456789, "Horodatage enregistré")
	_verifier(a.progress("premiere_victoire") == 1 and is_equal_approx(a.progress_ratio("premiere_victoire"), 1.0), "Progression à 100 %")

func _test_boss_et_combat() -> void:
	var s := Luma.new_session()
	_observer(s.achievements)
	s.profile.wallet = GoldWallet.new(2000)
	s.city.unlock_all()
	var lvl := _mini_level("test_combat", 1, 1)
	var board := _mini_board(6, 1)
	s.start(lvl, board)
	var g := s.game
	var a := s.achievements
	g.launch()

	# Bosses (6 individuels + tous_les_boss)
	for boss_id in Achievements.CAMPAIGN_BOSSES:
		var sp: Species = load("res://content/species/%s.tres" % boss_id)
		var mob := g.reinforce(sp, 200.0)
		g.events.killed.emit(mob)
	for id in ["boss_roi", "boss_mycelios", "boss_sirocco", "boss_floe", "boss_azalee", "boss_umbro", "tous_les_boss"]:
		_verifier(a.is_unlocked(id), "Succès de boss débloqué • " + id)

	# Sautille en plein vol (hors saut -> non, en saut -> oui)
	var sautille_sp: Species = load("res://content/species/sautille.tres")
	var s1 := g.reinforce(sautille_sp, 200.0)
	g.events.killed.emit(s1)
	_verifier(not a.is_unlocked("en_plein_vol"), "Sautille au sol ne débloque pas En plein vol")
	var s2 := g.reinforce(sautille_sp, 200.0)
	s2.phase = "jump"
	g.events.killed.emit(s2)
	_verifier(a.is_unlocked("en_plein_vol"), "Sautille en plein saut débloque En plein vol")

	# Chapardeur (sans or volé -> non ; 1 puis 10 avec or volé -> rends_lor + garde_tresor)
	var chap_sp: Species = load("res://content/species/chapardeur.tres")
	var c0 := g.reinforce(chap_sp, 200.0)
	c0.returning = true
	c0.stolen = 0
	g.events.killed.emit(c0)
	_verifier(not a.is_unlocked("rends_lor"), "Chapardeur sans butin ne débloque pas Rends l’or")
	for i in 10:
		var c := g.reinforce(chap_sp, 200.0)
		c.returning = true
		c.stolen = 25
		g.events.killed.emit(c)
		if i == 0:
			_verifier(a.is_unlocked("rends_lor") and not a.is_unlocked("garde_tresor"), "Premier Chapardeur intercepté")
	_verifier(a.is_unlocked("garde_tresor"), "10 Chapardeurs interceptés")

	# Figuine avant éclosion (retire ne compte pas, 15 kills oui)
	var figue_sp: Species = load("res://content/species/figue.tres")
	var f_ret := g.reinforce(figue_sp, 500.0)
	g.retire(f_ret)
	_verifier(a.progress("avant_eclosion") == 0, "Une Figuine éclose ne compte pas")
	for i in 15:
		var f := g.reinforce(figue_sp, 200.0)
		g.events.killed.emit(f)
	_verifier(a.is_unlocked("avant_eclosion"), "15 Figuines éliminées avant éclosion")

	# Sablot sans enfouissement (ready_at > 0 -> non, ready_at == 0 -> oui)
	var sablot_sp: Species = load("res://content/species/sablot.tres")
	var sb1 := g.reinforce(sablot_sp, 200.0)
	sb1.ready_at = 10.0
	g.events.killed.emit(sb1)
	_verifier(not a.is_unlocked("sans_enfouissement"), "Sablot déjà enfoui ne débloque pas")
	var sb2 := g.reinforce(sablot_sp, 200.0)
	g.events.killed.emit(sb2)
	_verifier(a.is_unlocked("sans_enfouissement"), "Sablot éliminé avant enfouissement")

	# Déraillement (les 2 wagons de Sirocco pendant que Sirocco vit)
	var sirocco_sp: Species = load("res://content/species/sirocco.tres")
	var sir := g.reinforce(sirocco_sp, 300.0)
	var w1 := g.reinforce(Luma.campaign().species.wagon, 155.0, sir, 145.0)
	var w2 := g.reinforce(Luma.campaign().species.wagon, 32.0, sir, 268.0)
	g.events.killed.emit(w1)
	_verifier(not a.is_unlocked("deraillement") and sir.charges == 1, "Un seul wagon détruit ne suffit pas")
	g.events.killed.emit(w2)
	_verifier(a.is_unlocked("deraillement") and sir.charges == 0, "Deux wagons détruits avant Sirocco -> Déraillement")

	# Bourgeons de Dame Azalée (retire ne compte pas, 3 kills oui)
	var b_ret := g.reinforce(Luma.campaign().species.bourgeon, 200.0)
	g.retire(b_ret)
	_verifier(a.progress("taille_printemps") == 0, "Un bourgeon fleuri ne compte pas")
	for i in 3:
		g.events.killed.emit(g.reinforce(Luma.campaign().species.bourgeon, 200.0))
	_verifier(a.is_unlocked("taille_printemps"), "3 bourgeons détruits")

	# Juste devant la porte (returning ou > 120 -> non ; <= 120 -> oui)
	var pom_sp: Species = load("res://content/species/pom.tres")
	var far := g.reinforce(pom_sp, 200.0)
	g.events.killed.emit(far)
	_verifier(not a.is_unlocked("juste_a_temps"), "Élimination loin de la porte ignorée")
	var ret_close := g.reinforce(chap_sp, 950.0)
	ret_close.returning = true
	g.events.killed.emit(ret_close)
	_verifier(not a.is_unlocked("juste_a_temps"), "Voleur en retour ignoré pour Juste devant la porte")
	var close := g.reinforce(pom_sp, 920.0)
	g.events.killed.emit(close)
	_verifier(a.is_unlocked("juste_a_temps"), "Élimination à <= 120 unités de la porte")

	# Éliminations cumulées (500, 3 000, 10 000, 25 000)
	a.counters.kills = 498
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(not a.is_unlocked("eliminations_100"), "Sous 500 éliminations")
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(a.is_unlocked("eliminations_100") and not a.is_unlocked("eliminations_1000"), "Palier 500 éliminations")
	a.counters.kills = 2999
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(a.is_unlocked("eliminations_1000") and not a.is_unlocked("eliminations_5000"), "Palier 3 000 éliminations")
	a.counters.kills = 9999
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(a.is_unlocked("eliminations_5000") and not a.is_unlocked("eliminations_15000"), "Palier 10 000 éliminations")
	a.counters.kills = 24999
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(a.is_unlocked("eliminations_15000"), "Palier 25 000 éliminations")

	# Trésorier & Trésor de l'archipel (via or gagné)
	_verifier(not a.is_unlocked("tresorier"), "Sous 2 500 or au départ")
	s.wallet.credit(3000)
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(a.is_unlocked("tresorier") and not a.is_unlocked("tresor_archipel"), "Palier 2 500 or")
	s.wallet.credit(8000)
	g.events.killed.emit(g.reinforce(pom_sp, 200.0))
	_verifier(a.is_unlocked("tresor_archipel"), "Palier 10 000 or")

func _test_vagues_speciales_et_defis() -> void:
	# Floraison, Plaques de grès, Vent arrière, La déferlante + vagues 50 / 200
	var cas := [
		["brise_floraison", 12, 0, 0, 0],
		["brise_gres", 0, 40, 0, 0],
		["brise_vent", 0, 0, 80, 0],
		["brise_deferlante", 0, 40, 205, 260],
	]
	for item in cas:
		var s := Luma.new_session()
		_observer(s.achievements)
		s.profile.wallet = GoldWallet.new(1000)
		var lvl := _mini_level("spec_" + item[0], 1, 2, null, item[1], item[2], item[3], item[4])
		s.start(lvl, _mini_board(4, 1))
		s.game.launch()
		# Fuite pendant la vague -> ne doit pas débloquer
		s.game.events.leaked.emit(s.game.reinforce(load("res://content/species/pom.tres"), 500.0))
		s.game.current_wave.kills = 1
		s.game.events.cleared.emit(1, 50)
		_verifier(not s.achievements.is_unlocked(item[0]), "Fuite bloque le succès de vague spéciale • " + item[0])
		# Seconde vague sans fuite -> débloque
		s.game.wave = 2
		s.game.events.launched.emit(2)
		s.game.current_wave.kills = 1
		s.game.events.cleared.emit(2, 50)
		_verifier(s.achievements.is_unlocked(item[0]), "Vague spéciale réussie sans fuite • " + item[0])

	# Vagues cumulées 50 et 200
	var sv := Luma.new_session()
	_observer(sv.achievements)
	sv.profile.wallet = GoldWallet.new(500)
	sv.start(_mini_level("vagues", 1, 2), _mini_board(4, 1))
	sv.game.launch()
	sv.game.current_wave.kills = 1
	sv.achievements.counters.waves = 49
	sv.game.events.cleared.emit(1, 50)
	_verifier(sv.achievements.is_unlocked("vagues_50") and not sv.achievements.is_unlocked("vagues_200"), "Palier 50 vagues")
	sv.achievements.counters.waves = 199
	sv.game.events.cleared.emit(1, 50)
	_verifier(sv.achievements.is_unlocked("vagues_200"), "Palier 200 vagues")

	# Défis de fin de carte : sans_faute, sans_vente, tout_luciole, plateau_complet
	var s1 := Luma.new_session()
	_observer(s1.achievements)
	s1.profile.wallet = GoldWallet.new(5000)
	s1.start(_mini_level("defi_1", 1, 1), _mini_board(3, 1))
	_verifier(s1.game.build(0, "luciole") and s1.game.build(1, "luciole"), "Pose de deux Lucioles")
	_verifier(not s1.achievements.is_unlocked("plateau_complet"), "Un socle encore libre")
	_verifier(s1.game.build(2, "luciole"), "Dernier socle occupé")
	_verifier(s1.achievements.is_unlocked("plateau_complet"), "Plateau complet débloqué")
	s1.game.launch()
	s1.game.current_wave.kills = 1
	s1.game.events.finished.emit(true)
	_verifier(s1.achievements.is_unlocked("premiere_victoire"), "Première victoire")
	_verifier(s1.achievements.is_unlocked("sans_faute"), "3 étoiles -> Serre intacte")
	_verifier(s1.achievements.is_unlocked("sans_vente"), "Aucune vente -> Plan infaillible")
	_verifier(s1.achievements.is_unlocked("tout_luciole"), "Uniquement Lucioles -> Pure lumière")
	_verifier(not s1.achievements.is_unlocked("sur_le_fil"), "12 cœurs != Sur le fil")
	_verifier(not s1.achievements.is_unlocked("quatre_horizons"), "1 portail != Quatre horizons")
	_verifier(not s1.achievements.is_unlocked("orchestre_defense"), "1 modèle != Orchestre")

	# Vente + modèle différent vendu -> ni sans_vente ni tout_luciole ; 1 cœur -> sur_le_fil ; 5 modèles -> orchestre_defense
	var s2 := Luma.new_session()
	_observer(s2.achievements)
	s2.profile.wallet = GoldWallet.new(5000)
	s2.city.unlock_all()
	s2.start(_mini_level("defi_2", 1, 1), _mini_board(6, 4))
	s2.game.build(0, "luciole")
	s2.game.build(1, "givre")
	s2.game.sell(1)
	s2.game.build(1, "givre")
	s2.game.build(2, "comete")
	s2.game.build(3, "canon")
	s2.game.build(4, "sniper")
	s2.game.life = 1
	s2.game.launch()
	s2.game.current_wave.kills = 1
	s2.game.events.finished.emit(true)
	_verifier(not s2.achievements.is_unlocked("sans_vente"), "Une vente empêche Plan infaillible")
	_verifier(not s2.achievements.is_unlocked("tout_luciole"), "Autres modèles empêchent Pure lumière")
	_verifier(s2.achievements.is_unlocked("sur_le_fil"), "Victoire à 1 cœur -> Sur le fil")
	_verifier(s2.achievements.is_unlocked("orchestre_defense"), "5 modèles en place -> Orchestre de défense")
	_verifier(not s2.achievements.is_unlocked("quatre_horizons"), "1 cœur sur 4 portails != Quatre horizons")

	# Quatre horizons (4 portails, 3 étoiles)
	var s3 := Luma.new_session()
	_observer(s3.achievements)
	s3.profile.wallet = GoldWallet.new(5000)
	s3.start(_mini_level("defi_4p", 20, 1), _mini_board(4, 4))
	s3.game.build(0, "luciole")
	s3.game.launch()
	s3.game.current_wave.kills = 1
	s3.game.events.finished.emit(true)
	_verifier(s3.achievements.is_unlocked("quatre_horizons"), "3 étoiles sur 4 portails -> Quatre horizons")

	# Victoire automatique (Admin) ne donne pas les défis de carte complète, même sur la dernière vague
	var s4 := Luma.new_session()
	s4.profile.wallet = GoldWallet.new(5000)
	s4.auto_victory = true
	var niveau := _mini_level(Luma.campaign().level_ids[20], 20, 8)
	s4.start(niveau, _mini_board(4, 4))
	s4.game.build(0, "luciole")
	s4.game.launch()
	_verifier(s4.game.state == "won" and s4.game.auto_won and not s4.achievements.is_unlocked("premiere_victoire") \
		and not s4.achievements.is_unlocked("sans_faute") and not s4.achievements.is_unlocked("tout_luciole") \
		and not s4.achievements.is_unlocked("quatre_horizons") and s4.achievements.counters.waves == 0,
		"Victoire automatique (vague 1 sur 8) ne débloque pas les succès de victoire de carte")
	var s5 := Luma.new_session()
	s5.profile.wallet = GoldWallet.new(5000)
	s5.auto_victory = true
	s5.start(niveau, _mini_board(4, 4))
	s5.game.build(0, "luciole")
	s5.game.wave = niveau.waves.size() - 1
	s5.game.launch()
	_verifier(s5.game.state == "won" and s5.game.wave == niveau.waves.size() and s5.game.auto_won \
		and not s5.achievements.is_unlocked("premiere_victoire") and not s5.achievements.is_unlocked("sans_faute") \
		and not s5.achievements.is_unlocked("quatre_horizons") and s5.achievements.counters.waves == 0,
		"Victoire automatique sur la dernière vague ne débloque pas non plus les succès")
	var pref := Preferences.new(fichier + ".rapide")
	s4.toggle_auto_victory()
	_verifier(pref.save(s4, niveau.id) == OK, "Sauvegarde après désactivation de la victoire automatique")
	var relu := Luma.new_session()
	pref.read(relu, niveau.id)
	_verifier(relu.best == 3 and not relu.achievements.is_unlocked("premiere_victoire")
		and not relu.achievements.is_unlocked("sans_faute") and not relu.achievements.is_unlocked("quatre_horizons")
		and relu.achievements.progress("etoiles_30") == 0, "Les étoiles de victoire automatique restent réservées à l’atlas après relecture")
	relu.start(niveau, _mini_board(4, 4))
	relu.game.wave = niveau.waves.size()
	relu.game.life -= 1
	relu.game.events.finished.emit(true)
	_verifier(pref.save(relu, niveau.id) == OK, "Sauvegarde de la victoire complète à deux étoiles")
	pref.read(s4, niveau.id)
	_verifier(s4.best == 3 and s4.achievements.is_unlocked("premiere_victoire")
		and not s4.achievements.is_unlocked("sans_faute") and not s4.achievements.is_unlocked("quatre_horizons")
		and s4.achievements.progress("etoiles_30") == 2, "Un meilleur score abrégé ne masque pas une vraie victoire")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pref._path))

func _test_specialisations_et_arsenal() -> void:
	var s := Luma.new_session()
	_observer(s.achievements)
	s.profile.wallet = GoldWallet.new(500000)
	s.city.unlock_all()
	var lvl := _mini_level("specs", 1, 1)
	var board := _mini_board(20, 1)
	s.start(lvl, board)
	var g := s.game
	var a := s.achievements

	# Toutes les 18 spécialisations de rang 5
	var slot := 0
	for model in CityState.PLAYABLE_TOWERS:
		var def := lvl.tower(model)
		var choices := def.ranks[4].specializations
		_verifier(choices.size() == 2, "Deux spécialisations pour " + model)
		for choice in choices:
			_verifier(g.build(slot, model), "Pose " + model)
			for r in 3:
				_verifier(g.improve(slot), "Rang %d %s" % [r + 2, model])
			_verifier(g.improve(slot, choice), "Spécialisation " + choice)
			slot += 1
	_verifier(a.is_unlocked("premiere_spec"), "Première spécialisation")
	_verifier(a.is_unlocked("toutes_specs") and a.progress("toutes_specs") == 18, "Les 18 spécialisations choisies")

	# Ciblage enregistré
	s.select_slot(0)
	s.menu("targeting")
	s.select_priority(TowerState.MOST_HP)
	s.apply_priority_to_model()
	_verifier(a.is_unlocked("ligne_de_mire"), "Ciblage enregistré -> Ligne de mire")

	# Tableau de chasse (50 éliminations)
	var sniper := g.towers[9] # 5e tour = sniper, 2e choix = headhunter
	for t in g.towers:
		if t and t.specialization == TowerRank.HEADHUNTER:
			sniper = t
			break
	sniper.kills = 49
	g.events.scored.emit(sniper)
	_verifier(not a.is_unlocked("chasseur_tetes") and a.progress("chasseur_tetes") == 49, "49 éliminations sur Sniper")
	sniper.kills = 50
	g.events.scored.emit(sniper)
	_verifier(a.is_unlocked("chasseur_tetes"), "50 éliminations sur Sniper Tableau de chasse")

	# Inversion fatale via le vrai flux Combat.inhibit + MobState.heal (non fatale -> non, fatale -> oui)
	g.launch()
	var inhib: TowerState
	for t in g.towers:
		if t and t.specialization == TowerRank.INVERSION:
			inhib = t
			break
	var mob := g.reinforce(load("res://content/species/moussu.tres"), 200.0)
	mob.max_hp = 200
	mob.hp = 50
	g._combat.time = 1.0
	g._combat.inhibit(inhib, mob, 5.0, g.towers)
	mob.heal(30, 1.5)
	_verifier(not a.is_unlocked("retour_envoyeur") and mob.hp == 20, "Inversion non fatale retire 30 PV sans débloquer")
	mob.heal(25, 2.0)
	_verifier(a.is_unlocked("retour_envoyeur") and mob.hp == 0, "Inversion fatale tue la cible -> Retour à l’envoyeur")

	# Sniper atteignant 50 kills AVANT de choisir Tableau de chasse
	var sp_s := Luma.new_session()
	sp_s.profile.wallet = GoldWallet.new(50000)
	sp_s.city.unlock_all()
	sp_s.start(_mini_level("sniper_pre", 1, 1), _mini_board(2, 1))
	sp_s.game.build(0, "sniper")
	for r in 3:
		sp_s.game.improve(0)
	sp_s.game.towers[0].kills = 50
	sp_s.game.improve(0, TowerRank.HEADHUNTER)
	_verifier(sp_s.achievements.is_unlocked("chasseur_tetes"), "50 kills déjà cumulés avant Tableau de chasse débloquent aussitôt")

	# Neutralisation individuelle (50 gels)
	var givre: TowerState
	for t in g.towers:
		if t and t.specialization == TowerRank.ICE_PRISON:
			givre = t
			break
	var mob_gel := g.reinforce(load("res://content/species/pom.tres"), 200.0)
	for i in 49:
		g.events.imprisoned.emit(givre, mob_gel)
	_verifier(not a.is_unlocked("cage_de_glace") and a.progress("cage_de_glace") == 49, "49 gels")
	g.events.imprisoned.emit(givre, mob_gel)
	_verifier(a.is_unlocked("cage_de_glace"), "50 gels -> Sculpteur de givre")

	# Empalement (25 détonations ; aimant et tapis ne comptent pas)
	g.events.detonation.emit(TowerRank.MAGNET, Vector2.ZERO, 100.0)
	g.events.detonation.emit(TowerRank.CARPET, Vector2.ZERO, 100.0)
	_verifier(a.progress("puissance_empalement") == 0, "Aimant et Tapis ne comptent pas pour Empalement")
	for i in 25:
		g.events.detonation.emit(TowerRank.IMPALE, Vector2.ZERO, 107.0)
	_verifier(a.is_unlocked("puissance_empalement"), "25 explosions d’Empalement")

func _test_ville_science_usine_collection() -> void:
	var s := Luma.new_session()
	_observer(s.achievements)
	s.profile.wallet = GoldWallet.new(500000)
	var lvl := _mini_level("meta", 1, 1)
	s.start(lvl, _mini_board(4, 1))
	var a := s.achievements

	# Ville : Phare, 2e île, 4 stratégiques, 50 bonheur, 5 îles, 44 lieux / 100 bonheur
	s.menu("city")
	_verifier(s.build_in_city("port-1"), "Réparation du Phare")
	_verifier(a.is_unlocked("phare_allume"), "Phare reconstruit")
	_verifier(s.build_in_city("port-4"), "Gare des navettes -> 2e île")
	_verifier(a.is_unlocked("nouveaux_horizons"), "Baie d’Écume découverte")
	_verifier(s.build_in_city("technologie"), "Centre technologique")
	# Recherche ARM_01 pour débloquer l’Usine
	s.menu("tech")
	_verifier(s.research("ARM_01"), "Première recherche ARM_01")
	_verifier(a.is_unlocked("premiere_recherche") and not a.is_unlocked("branche_complete"), "Première découverte")
	_verifier(not s.research("ARM_07"), "Assemblage modulaire verrouillé avant la fin de la carte 3")
	s.profile.record_stars("niveau_3", 1)
	_verifier(s.research("ARM_07"), "Assemblage modulaire")
	s.back()
	_verifier(s.build_in_city("usine") and s.build_in_city("genetique"), "Usine et Laboratoire")
	s.menu("tech")
	# Compléter toute la branche ENE (5 recherches)
	for id in ["ENE_01", "ENE_02", "ENE_03", "ENE_04", "ENE_05"]:
		_verifier(s.research(id), "Recherche " + id)
	_verifier(a.is_unlocked("branche_complete") and not a.is_unlocked("savant_citadelle"), "Branche Énergétique complète")
	# Compléter les 21 recherches
	for id in Research.TECH:
		if not s.city.research.owns(id):
			_verifier(s.research(id), "Recherche " + id)
	_verifier(a.is_unlocked("savant_citadelle"), "Les 21 recherches terminées")
	s.back()

	# Finir les 4 bâtiments stratégiques
	_verifier(s.build_in_city("atelier"), "4 bâtiments stratégiques")
	_verifier(a.is_unlocked("coeur_battant"), "Cœur battant débloqué")

	# Réparer le reste des 44 lieux -> 5 îles, 50 bonheur, 100 bonheur + Harmonie gratuite
	for id in s.city.sites.keys():
		if id not in s.city.built:
			_verifier(s.build_in_city(id), "Réparation " + id)
	_verifier(a.is_unlocked("explorateur_archipel"), "5 îles découvertes")
	_verifier(a.is_unlocked("iles_souriantes"), "50 de bonheur atteints")
	_verifier(a.is_unlocked("archipel_emerveille"), "44 lieux et 100 de bonheur")
	# Vérifier que Harmonie (gratuite) ne débloque PAS premier_module et Émerveillement (gratuit) ne débloque PAS premier_skin !
	_verifier(s.city.research.owns(Research.HARMONY) and not a.is_unlocked("premier_module"), "Harmonie gratuite ne débloque pas Premier atelier")
	_verifier(not a.is_unlocked("premier_skin"), "Les tenues Émerveillement gratuites ne débloquent pas Premier style")

	# Usine : premier modèle, 9 modèles, tour élite, 90 améliorations
	s.menu("factory")
	_verifier(s.buy_model("givre"), "Achat Givre")
	_verifier(a.is_unlocked("premier_modele") and not a.is_unlocked("arsenal_complet"), "Première commande")
	for model in CityState.PLAYABLE_TOWERS:
		if not s.city.owns_model(model):
			_verifier(s.buy_model(model), "Achat " + model)
	_verifier(a.is_unlocked("arsenal_complet"), "Arsenal complet (9 tours)")
	for stat in CityState.UPGRADE_LIMITS:
		for i in CityState.UPGRADE_LIMITS[stat]:
			_verifier(s.upgrade_model("luciole", stat), "Amélioration luciole " + stat)
	_verifier(a.is_unlocked("tour_elite") and not a.is_unlocked("usine_maximale"), "Tour d’élite (10/10)")
	for model in CityState.PLAYABLE_TOWERS:
		if model == "luciole":
			continue
		for stat in CityState.UPGRADE_LIMITS:
			for i in CityState.UPGRADE_LIMITS[stat]:
				_verifier(s.upgrade_model(model, stat), "Amélioration %s %s" % [model, stat])
	_verifier(a.is_unlocked("usine_maximale"), "Usine à plein régime (90/90)")
	s.back()
	s.back()

	# Les renforts ne comptent pas pour le bestiaire de campagne.
	for renfort in Achievements.REINFORCEMENTS:
		var sp_r: Species = Luma.campaign().species[renfort]
		s.game.events.spawned.emit(MobState.new(1, sp_r, 1.0, 0.0, Vector2.ZERO))
	_verifier(a.progress("bestiaire_complet") == 0, "Les renforts ne comptent pas pour les 33 espèces principales")
	var esp := a.campaign_species()
	for i in esp.size():
		_verifier(not a.is_unlocked("bestiaire_complet"), "Il reste une espèce à rencontrer")
		var sp_c: Species = Luma.campaign().species[esp[i]]
		s.game.events.spawned.emit(MobState.new(10 + i, sp_c, 1.0, 0.0, Vector2.ZERO))
	_verifier(a.is_unlocked("bestiaire_complet"), "Les 33 espèces principales rencontrées")

	# Laboratoire génétique : 1ère étude puis les 10 études
	s.menu("city")
	s.menu("lab")
	var first_gen := true
	for id in Research.GEN:
		_verifier(s.research(id), "Lancer étude " + id)
		var target_sp: Species = Luma.campaign().species[Research.GEN[id].mob_id]
		for k in Research.GEN[id].kills:
			s.city.research.observe(target_sp.id, true)
		_verifier(s.validate_study(id), "Valider étude " + id)
		if first_gen:
			_verifier(a.is_unlocked("premiere_etude") and not a.is_unlocked("toutes_etudes"), "Première étude validée")
			first_gen = false
	_verifier(a.is_unlocked("toutes_etudes"), "Les 10 études génétiques validées")
	s.back()

	# Harmonie compte dans la collection mais s'obtient sans fabrication.
	var total_modules := Research.MODULES.size()
	_verifier(a.goal("tous_modules") == total_modules and str(total_modules) in a.entry("tous_modules").desc,
		"Objectif et description de Maître de l’Atelier à jour")
	s.menu("workshop")
	var bought_mods := 0
	for id in Research.MODULES:
		if id == Research.HARMONY:
			continue
		if id in Research.CONSTELLATIONS:
			_verifier(not s.research(id), "Constellation inconnue avant les achats • " + id)
			continue
		_verifier(s.research(id), "Fabriquer module " + id)
		bought_mods += 1
		if bought_mods == 1:
			_verifier(a.is_unlocked("premier_module"), "Premier module fabriqué")
		_verifier(a.progress("tous_modules") == bought_mods + 1, "Progression de l’Atelier avec Harmonie • " + id)
		_verifier(a.is_unlocked("tous_modules") == (bought_mods + 1 == total_modules), "Dernier module requis • " + id)
	_verifier(a.is_unlocked("vingt_modules"), "20 modules possédés")
	_verifier(not a.is_unlocked("tous_modules"), "Les Constellations restent à fabriquer")
	s.back()
	s.back()
	# Réglage sur-mesure sur un socle particulier
	_verifier(s.game.build(0, "luciole"), "Pose Luciole pour sur-mesure")
	s.select_slot(0)
	s.menu("city")
	s.menu("workshop")
	_verifier(s.equip_module("luciole", 0, "M004", true), "Montage personnalisé sur socle")
	_verifier(a.is_unlocked("sur_mesure"), "Réglage sur-mesure débloqué")
	s.back()

	# Boutique de skins : premier_skin, famille_complete (9), garde_robe (15), nouveau_pilote
	s.menu("skins")
	var purchased := 0
	for model in CityState.PLAYABLE_TOWERS:
		var skin_id: String = model + "_A"
		s.select_skin(skin_id)
		s.confirm_skin()
		purchased += 1
		if purchased == 1:
			_verifier(a.is_unlocked("premier_skin") and not a.is_unlocked("famille_complete"), "Premier skin acheté")
	_verifier(a.is_unlocked("famille_complete") and not a.is_unlocked("garde_robe"), "Famille complète (9 skins)")
	for model in CityState.PLAYABLE_TOWERS.slice(0, 6):
		s.select_skin(model + "_E")
		s.confirm_skin()
	_verifier(a.is_unlocked("garde_robe"), "15 skins achetés -> Garde-robe stellaire")
	for id in SkinCollection.PRICES:
		if not s.city.research.next_constellation():
			break
		if id not in s.collection.owned and id.get_slice("_", 0) in SkinCollection.TOWER_PRICES:
			s.select_skin(id)
			s.confirm_skin()
	s.back()
	s.menu("workshop")
	for id in Research.CONSTELLATIONS:
		_verifier(s.research(id), "Fabrication après achat des skins • " + id)
		bought_mods += 1
		_verifier(a.progress("tous_modules") == bought_mods + 1 and a.is_unlocked("tous_modules") == (bought_mods + 1 == total_modules), "Progression des Constellations • " + id)
	_verifier(a.is_unlocked("tous_modules"), "Collection complète de l’Atelier")
	s.back()
	s.back()
	_verifier(not a.is_unlocked("nouveau_pilote"), "Encore sur le Guide")
	s.menu("pilots")
	s.select_pilot("pilote_zelie")
	_verifier(a.is_unlocked("nouveau_pilote"), "Changement de pilote -> Nouveau copilote")

func _test_pret() -> void:
	# Prêt annulé par vente -> ne débloque pas ; prêt annulé par défaite -> ne débloque pas ; prêt remboursé au combat -> débloque !
	var opale := OPALE.instantiate()
	var lvl: LevelDefinition = opale.level
	var board: BoardLayout = opale.carte.layout()
	opale.free()

	var s := Luma.new_session()
	_observer(s.achievements)
	s.profile.wallet = GoldWallet.new(20)
	s.start(lvl, board)
	_verifier(s.game.build(0, "luciole") and s.game.gold == -55, "Construction à crédit")
	_verifier(s.game.sell(0) and s.game.gold == 20, "Annulation par revente")
	_verifier(not s.achievements.is_unlocked("a_credit"), "Annuler un prêt par revente ne débloque pas À crédit")

	# Défaite avec dette -> ne débloque pas
	_verifier(s.game.build(0, "luciole") and s.game.gold == -55, "Nouveau prêt")
	s.game.life = 1
	s.game.launch()
	s.game.events.finished.emit(false)
	_verifier(s.wallet.balance == 20 and not s.achievements.is_unlocked("a_credit"), "Restauration de défaite ne rembourse pas le prêt")

	# Remboursement réel au combat
	s.start(lvl, board)
	_verifier(s.game.build(0, "luciole") and s.game.gold == -55, "Prêt pour remboursement au combat")
	s.game.launch()
	s.game.current_wave.kills = 1
	s.wallet.credit(60)
	s.game.events.cleared.emit(1, 50)
	_verifier(s.wallet.balance >= 0 and s.achievements.is_unlocked("a_credit"), "Prêt remboursé au combat -> À crédit, sans souci")

func _test_records_et_migration() -> void:
	# Simuler un ancien profil sans section [succes] ayant 30 cartes à 3 étoiles
	var cfg := ConfigFile.new()
	cfg.set_value("collection", "or", 3000)
	cfg.set_value("collection", "ville", PackedStringArray(["port-1"]))
	for n in range(1, 31):
		cfg.set_value(Luma.campaign().level_ids[n], "etoiles", 3)
	var mig_path := "user://succes_mig_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	_verifier(cfg.save(mig_path) == OK, "Écriture ancien profil")
	var pref := Preferences.new(mig_path)
	var s := Luma.new_session()
	var emises := PackedStringArray()
	s.achievements.unlocked.connect(func(id: String): emises.append(id))
	pref.read(s, "niveau_1")
	_verifier(emises.is_empty(), "Synchronisation silencieuse à la lecture d’un ancien profil")
	for id in ["premiere_victoire", "sans_faute", "biome_parfait", "campagne_terminee",
			"etoiles_30", "etoiles_60", "etoiles_90", "quatre_horizons", "phare_allume", "tresorier"]:
		_verifier(s.achievements.is_unlocked(id), "Migration rétroactive • " + id)
		if s.achievements.is_unlocked(id):
			couverts[id] = true
	# Ancien format avec succès, avant la séparation des records de l’atlas.
	cfg.clear()
	cfg.set_value("niveau_1", "etoiles", 3)
	cfg.set_value("succes", "debloques", {})
	_verifier(cfg.save(mig_path) == OK, "Ancienne victoire rapide")
	pref.read(s, "niveau_1")
	_verifier(s.best == 3 and not s.achievements.is_unlocked("premiere_victoire"),
		"Une ancienne victoire rapide ne devient pas une victoire complète")
	cfg.set_value("niveau_2", "etoiles", 2)
	cfg.set_value("succes", "debloques", {"premiere_victoire": 1})
	_verifier(cfg.save(mig_path) == OK, "Ancien profil avec victoires rapide et complète")
	pref.read(s, "niveau_1")
	_verifier(s.best == 3 and not s.achievements.is_unlocked("sans_faute") and s.achievements.progress("etoiles_30") == 2,
		"La migration garde les deux étoiles de la victoire complète")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mig_path))

func _test_persistance_reprise_skip_story_admin() -> void:
	# 1) Skip story ON : gagner le Jardin reconstruit le phare et débloque phare_allume + premiere_victoire + sans_faute + tout_luciole + sans_vente
	var jeu := JARDIN.instantiate()
	jeu._storage = stockage
	jeu.session.sound = false
	jeu.session.skip_story = true
	jeu.session.profile.prologue = "intro"
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	var s: GameSession = jeu.session
	for actions in PLAN_JARDIN:
		for action in actions:
			var ok := s.game.improve(action[0]) if action.size() == 1 else s.game.build(action[0], action[1])
			_verifier(ok, "Défense du Jardin")
		s.launch()
		_fin_vague(s)
	_verifier(s.game.state == "won" and s.city.built == PackedStringArray([CityState.LIGHTHOUSE]), "Victoire du Jardin avec Skip story")
	for id in ["premiere_victoire", "sans_faute", "sans_vente", "tout_luciole", "phare_allume"]:
		_verifier(s.achievements.is_unlocked(id), "Succès du Jardin (Skip story) • " + id)
	_verifier(not s.achievements.is_unlocked("eliminations_100") and s.achievements.progress("eliminations_100") == s.achievements.counters.kills,
		"Première escarmouche reste en cours après le Jardin")

	# 2) Relecture disque : succès et compteurs conservés
	var relu := Luma.new_session()
	stockage.read(relu, "niveau_1")
	_verifier(relu.achievements.unlocked_count() == s.achievements.unlocked_count(), "Succès sauvegardés et relus")
	_verifier(relu.achievements.counters.kills == s.achievements.counters.kills and relu.achievements.counters.kills >= 400, "Compteur d’éliminations sauvegardé")
	_verifier(relu.achievements.counters.waves == 8, "8 vagues défendues sauvegardées")

	# 3) Transfert de carte + reprise RunSnapshot préservant run_stats (vente enregistrée avant reprise)
	s.profile.record_visit("niveau_2")
	jeu._changer_niveau(2)
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(jeu.level.number == 2 and s.achievements.is_unlocked("phare_allume") and s.profile.records.get("niveau_1", 0) == 3,
		"Succès et records transférés vers la carte suivante")
	_verifier(s.game.build(0, "luciole") and s.game.sell(0), "Vente sur Opale avant sauvegarde")
	var snap := Snapshot.capture(s)
	_verifier(snap.run_stats.sold == 1, "RunSnapshot capture run_stats")
	var copie := Luma.new_session()
	stockage.read(copie, "niveau_2")
	_verifier(Snapshot.resume(copie, s.game.level, s.game.board, snap), "Reprise RunSnapshot")
	_verifier(copie.achievements.run_stats.sold == 1, "run_stats.sold restauré après reprise")

	# 4) Défaite : les succès déjà débloqués restent acquis après restauration du checkpoint
	var count_avant := s.achievements.unlocked_count()
	s.game.life = 1
	s.launch()
	_fin_vague(s)
	_verifier(s.game.state == "lost" and s.achievements.unlocked_count() == count_avant, "Les succès survivent à une défaite")

	# 5) Admin unlock_all ne débloque pas les succès de ville/tech/skins
	s.menu("pause")
	s.menu("admin")
	s.unlock_all_purchases()
	_verifier(not s.achievements.is_unlocked("archipel_emerveille") and not s.achievements.is_unlocked("savant_citadelle") \
		and not s.achievements.is_unlocked("arsenal_complet") and not s.achievements.is_unlocked("premier_skin"),
		"Tout débloquer (Admin) ne débloque pas les succès")
	var relu_admin := Luma.new_session()
	stockage.read(relu_admin, "niveau_2")
	_verifier(not relu_admin.achievements.is_unlocked("archipel_emerveille") and not relu_admin.achievements.is_unlocked("savant_citadelle"),
		"Relecture après Tout débloquer (Admin) ne débloque pas rétroactivement les succès")

	# 6) Nouvelle partie : efface les succès et compteurs
	s.back()
	s.menu("new_game")
	jeu._nouvelle_partie()
	await process_frame
	await process_frame
	jeu = current_scene
	jeu.set_process(false)
	s = jeu.session
	_verifier(s.achievements.unlocked_count() == 0 and s.achievements.counters.kills == 0 and s.profile.records.is_empty(),
		"Nouvelle partie réinitialise succès, compteurs et records")
	var relu_zero := Luma.new_session()
	stockage.read(relu_zero, "niveau_1")
	_verifier(relu_zero.achievements.unlocked_count() == 0 and relu_zero.achievements.counters.kills == 0
		and relu_zero.profile.full_records.is_empty(),
		"Réinitialisation des succès persistée sur disque")

	# 7) Skip story OFF : reconstruire le phare via le prologue débloque phare_allume
	s.skip_story = false
	s.profile.prologue = "rebuild"
	s.start(s.game.level, s.game.board)
	_verifier(s.modal == "rebuild", "La reprise ouvre le prologue de reconstruction")
	_verifier(s.rebuild_lighthouse(), "Reconstruction du phare via le prologue")
	_verifier(s.achievements.is_unlocked("phare_allume"), "Phare reconstruit (Skip story OFF) débloque phare_allume")

	current_scene.free()

func _jouer() -> void:
	_test_catalogue()
	_test_boss_et_combat()
	_test_vagues_speciales_et_defis()
	_test_specialisations_et_arsenal()
	_test_ville_science_usine_collection()
	_test_pret()
	_test_records_et_migration()
	await _test_persistance_reprise_skip_story_admin()
	var manquants := PackedStringArray()
	for id in Achievements.CATALOG:
		if not couverts.has(id):
			manquants.append(id)
	_verifier(manquants.is_empty(), "Tous les 72 succès couverts par les tests (manquants: %s)" % ", ".join(manquants))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Succès • %d/%d définitions vérifiées • %d erreur(s)" % [couverts.size(), Achievements.CATALOG.size(), erreurs])
	quit(int(erreurs > 0))
