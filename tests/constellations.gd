extends SceneTree
## Achats, unicité, effets collectifs et franchissements entre deux images.

const LEVEL := preload("res://content/levels/jardin.tres")
var errors := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func _initialize() -> void:
	discovery()
	loadouts()
	bonuses()
	mastery()
	range_in_wave()
	geometry()
	for skip in [false, true]:
		thread_and_resume(skip)
	print("Constellations • %d erreur(s)" % errors)
	quit(int(errors > 0))

func arena() -> LevelDefinition:
	var level := LevelDefinition.new()
	level.id = "test_constellations"
	level.towers = LEVEL.towers
	var group := SpawnGroup.new()
	group.species = Luma.campaign().species.pom
	var wave := WaveDefinition.new()
	wave.first_spawn = 90
	wave.groups = [group]
	level.waves = [wave]
	return level

func layout() -> BoardLayout:
	return BoardLayout.new(GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)]), .8))

func session(board: BoardLayout, skip := true) -> GameSession:
	var s := Luma.new_session()
	s.skip_story = skip
	s.profile.wallet = GoldWallet.new(50000)
	s.collection.unlock_all()
	s.city.unlock_all()
	s.start(arena(), board)
	return s

func discovery() -> void:
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(0)
	s.city.restore(PackedStringArray(s.city.sites.keys()), null, {"luciole": {"modules": 2}})
	var r := s.city.research
	var skins := s.collection
	skins.restore(PackedStringArray(["luciole", "luciole_A", "givre_D", "pilote_lunaire", "serre_eclipse"]), null, null, 100)
	check(skins.tower_count() == 1 and skins.tower_count("luciole") == 1, "Migration sans doublon, classiques et autres rayons exclus")
	check(not skins.purchase("luciole_A", s.wallet), "Double achat refusé")
	r.restore_collection({}, null, PackedStringArray(["M104", "M106"]))
	check(not r.owns("M104") and not r.owns("M106"), "Achats incohérents écartés")
	var board := layout()
	board.add_slot(Vector2(100, 50), "luciole")
	s.start(arena(), board)
	var thresholds := {"M104": 5, "M105": 15, "M106": 25, "M107": 35}
	var count := 1
	for skin in SkinCollection.PRICES:
		if skin in skins.owned or skin in SkinCollection.OTHER_PRICES:
			continue
		s.wallet.credit(SkinCollection.PRICES[skin])
		check(skins.purchase(skin, s.wallet) and s.wallet.balance == 0, "Achat au solde exact • " + skin)
		count += 1
		var next := 0
		for id in thresholds:
			check(r.discovered(id) == (count >= thresholds[id]), "Découverte • %s à %d" % [id, count])
			if count < thresholds[id]:
				if not next:
					next = thresholds[id]
				check(not r.learn(id, s.wallet), "Fabrication prématurée • " + id)
			elif count == thresholds[id]:
				check(r.learn(id, s.wallet) and not r.learn(id, s.wallet) and s.wallet.balance == 0, "Fabrication gratuite et unique • " + id)
		check(r.next_constellation() == next, "Prochain palier à %d" % count)
	check(count == 54 and skins.tower_count() == count, "Catalogue complet")
	check(s.game.equip_module("luciole", 0, "M104") and s.game.towers[0].living_skins == 1, "Montage sur une tour offerte")
	s.restore_checkpoint()
	check(skins.tower_count() == 1 and not r.discovered("M104") and not r.owns("M104"), "Défaite avant le palier")
	check(s.game.constellations.bearers.is_empty() and not s.game.towers[0].has_constellation, "Recalcul du montage restauré")

func loadouts() -> void:
	var board := layout()
	for i in 3:
		board.add_slot(Vector2(200 + i * 120, 80))
	var s := session(board)
	var g := s.game
	s.city.research.restore_equipment({"luciole": PackedStringArray(["M104", "M104"]), "givre": PackedStringArray(["M104", ""])})
	check(s.city.research.loadout("luciole") == PackedStringArray(["M104", ""]) and "M104" not in s.city.research.loadout("givre"), "Montage dupliqué en sauvegarde")
	check(g.equip_module("luciole", 1, "M001") and g.build(2, "luciole") and g.build(0, "luciole"), "Montage de modèle")
	check(g.towers[2].has_constellation and not g.towers[0].has_constellation and "M001" in g.towers[0].modules, "Priorité à la première construction, autre emplacement conservé")
	check(g.build(1, "givre") and not g.equip_module("givre", 0, "M104") and not g.equip_module("givre", 0, "M104", g.towers[1]), "Unicité entre modèles et socles")
	check(g.sell(2) and g.towers[0].has_constellation, "Transmission du montage de modèle à la vente")
	check(g.equip_module("luciole", 0, "M104") and g.equip_module("givre", 0, "M104", g.towers[1]), "Réaffectation sur un socle")
	check(not g.equip_module("luciole", 0, "M104") and g.sell(1) and g.equip_module("luciole", 0, "M104"), "Vente du porteur personnalisé")

func bonuses() -> void:
	var board := layout()
	for x in [100, 145, 180, 210, 220, 970]:
		board.add_slot(Vector2(x, -70))
	board.add_slot(Vector2(100, 80), "comete", "épave", true)
	var s := session(board)
	var g := s.game
	for skin in ["luciole_A", "givre_A", "canon_E", "sniper_A", "comete_A"]:
		s.collection.toggle(skin)
	g.equip_module("luciole", 0, "M104")
	g.equip_module("luciole", 1, "M105")
	g.equip_module("comete", 0, "M106")
	g.equip_module("comete", 1, "M107")
	for model in ["luciole", "canon", "givre", "givre", "luciole", "sniper"]:
		check(g.build(g.towers.size() - g.towers.count(null), model), "Construction • " + model)
	var source := g.towers[0]
	check(source.living_skins == 4 and g.towers[4].living_skins == 0, "Un skin par modèle présent, porteur inclus")
	check(source.damage == roundi(s.city.damage(source.definition, 0) * 1.08) and is_equal_approx(source.radius, s.city.tower_radius(source.definition, 0) * 1.06), "Dégâts et portée de Collection vivante")
	check(g.constellations.relatives == [g.towers[2], g.towers[3], g.towers[4]], "Trois autres tours les plus proches de la même famille")
	check(g.towers[4].range_factor == 1.2 and not source.family_bonus, "Portée des bénéficiaires uniquement")
	check(g.sell(2) and source.living_skins == 4 and g.towers[5].family_bonus, "Remplaçant sans limite de distance")
	check(g.sell(3) and source.living_skins == 3 and g.constellations.relatives.size() == 2, "Dernière tour du modèle vendue")
	check(g.repair(6) and source.living_skins == 4 and g.constellations.bearers.size() == 4 and g.constellations.partner == source, "Réparation et quatre modules simultanés")
	s.collection.toggle("luciole_D")
	check(source.living_skins == 3 and g.constellations.relatives.is_empty() and not g.towers[5].family_bonus, "Apparence classique du porteur")
	s.collection.toggle("comete_D")
	var artist := g.towers[6]
	check(not g.constellations.partner and artist.mastery_skins == 6, "Maîtrise indépendante du skin porté")
	check(artist.damage == roundi(s.city.damage(artist.definition, 0) * 1.24) and is_equal_approx(artist.period, s.city.firing_period(artist.definition, 0) / 1.24), "Maîtrise des dégâts et de la cadence")
	check(artist.rank.blast > 0 and is_equal_approx(artist.blast_radius, artist.rank.blast * 1.24) and is_equal_approx(artist.radius, s.city.tower_radius(artist.definition, 0) * 1.24), "Maîtrise de la zone et de la portée")
	g.equip_module("comete", 0, "M106")
	g.equip_module("givre", 0, "M106")
	check(g.build(2, "givre"), "Construction de Givre")
	var ice := g.towers[2]
	for i in 3:
		check(g.improve(2), "Amélioration de Givre")
	check(g.improve(2, TowerRank.ICE_PRISON) and g.launch(), "Spécialisation et lancement")
	var pom := g.reinforce(g.species_by_id.pom, 180)
	pom.hp = 10000
	g.step(.01)
	check(is_equal_approx(ice.ability_ready_at - g.time, 3.0 / 1.24), "Recharge de la prison de glace")

func mastery() -> void:
	var board := layout()
	board.add_slot(Vector2(400, 40), "luciole")
	var s := session(board)
	var g := s.game
	var other_skins := SkinCollection.PRICES.keys().filter(func(id): return not id.begins_with("luciole_"))
	s.collection.restore(PackedStringArray(other_skins), null)
	g.equip_module("luciole", 0, "M106")
	g.equip_module("luciole", 1, "M009")
	var tower := g.towers[0]
	check(tower.mastery == 1, "Aucune maîtrise grâce aux autres modèles")
	for family in ["A", "E", "I"]:
		check(s.collection.purchase("luciole_" + family, s.wallet), "Achat pour le modèle équipé")
	s.collection.toggle("luciole_D")
	check(is_equal_approx(tower.mastery, 1.12), "Trois achats pour le modèle, même en apparence classique")
	g.launch()
	tower.counters.rounds = 3
	for at in [480, 365, 360]:
		var mob := g.reinforce(g.species_by_id.pom, at)
		mob.hp = 1000
		mob.haste = 0
	g.step(.01)
	check(g.mobs[1].hp < 1000 and g.mobs[2].hp == 1000, "Point d’orgue atteint 115 unités et reste sous 120")

func range_in_wave() -> void:
	var board := layout()
	board.add_slot(Vector2.ZERO, "luciole")
	board.add_slot(Vector2(50, 0))
	board.add_slot(Vector2(100, 0), "comete", "épave", true)
	var s := session(board)
	var g := s.game
	var factory := s.city.factory.duplicate(true)
	factory.luciole.erase("range")
	s.city.restore(s.city.built, null, factory, s.city.research.learned)
	for skin in ["luciole_A", "canon_A", "comete_A"]:
		s.collection.toggle(skin)
	check(g.equip_module("luciole", 0, Research.LIVING) and g.launch(), "Collection au lancement")
	var source := g.towers[0]
	var base := source.rank.radius
	check(is_equal_approx(source.radius, base * 1.015), "Portée du porteur seul")
	check(g.build(1, "canon") and is_equal_approx(source.radius, base * 1.03), "Construction en vague")
	check(g.repair(2) and is_equal_approx(source.radius, base * 1.045), "Réparation en vague")
	s.collection.toggle("canon_A")
	check(is_equal_approx(source.radius, base * 1.03), "Retrait d’un skin en vague")
	var mob := g.reinforce(g.species_by_id.pom, base * 1.05)
	mob.hp = 10000
	g.step(GameSession.STEP)
	check(not source.target, "Hors de portée avant l’achat")
	check(s.city.upgrade_model("luciole", "range", s.wallet), "Achat de portée en vague")
	g.step(GameSession.STEP)
	check(source.target == mob and is_equal_approx(source.radius, base * 1.06 * 1.03), "Acquisition au pas suivant")
	check(g.improve(0) and is_equal_approx(source.radius, source.rank.radius * 1.06 * 1.03), "Nouveau rang en vague")
	s.city.unlock_all()
	check(is_equal_approx(source.radius, source.rank.radius * 1.18 * 1.03), "Déblocage des paliers")

func geometry() -> void:
	var a := Vector2(300, -100)
	var b := Vector2(300, 100)
	var tangent := GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(300, 0), Vector2(0, 40)]), .8)
	check(tangent.crossings(a, b).is_empty(), "Tangence sans franchissement")
	var loop := GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(300, 0), Vector2(450, 0), Vector2(0, 20), Vector2(1000, 0)]), .8)
	check(loop.crossings(a, b).size() == 3, "Intersections multiples dont un sommet de la piste")
	var board := BoardLayout.new(GroundPath.new(PackedVector2Array([Vector2(0, 250), Vector2(1000, 0)]), .8))
	board.add_route(loop, 2)
	board.add_slot(a, "givre")
	board.add_slot(b, "givre")
	var s := session(board)
	var g := s.game
	s.collection.toggle("givre_A")
	g.equip_module("givre", 0, "M107")
	check(not g.constellations.partner, "Une voie fermée ne suffit pas")
	g.waves.append(WaveRun.new(g.waves[0].definition))
	g.wave = 1
	check(g.launch() and g.constellations.partner == g.towers[1], "Ouverture de la deuxième voie")
	check(g.constellations.thread_damage() == 10.0, "Minimum de 10 dégâts")
	var mob := g.reinforce(g.species_by_id.pom, 0)
	mob.hp = 1000
	mob.place(loop, loop.length)
	g.constellations.cross(g._combat, mob, 0)
	check(mob.hp == 970, "Trois impacts en un pas sur la deuxième voie")
	g.constellations.cross_jump(g._combat, mob, Vector2.ZERO)
	check(mob.hp == 960, "Le saut en ligne droite ne traverse qu’une fois le fil")
	mob.hp = 5
	g.constellations.cross(g._combat, mob, 0)
	check(mob.hp == 0 and g.defeated == 1, "Une seule élimination sur le fil")

func thread_and_resume(skip: bool) -> void:
	var board := layout()
	for y in [-120, -100, 90, 240, 40]:
		board.add_slot(Vector2(300, y))
	var s := session(board, skip)
	var g := s.game
	s.collection.toggle("luciole_A")
	s.collection.toggle("canon_E")
	g.equip_module("luciole", 0, "M107")
	g.build(0, "luciole")
	g.build(1, "canon")
	g.build(4, "givre")
	check(not g.constellations.partner, "Tour du même côté et tour classique exclues")
	g.build(3, "canon")
	check(g.constellations.partner == g.towers[3], "Lien entre familles différentes")
	g.build(2, "luciole")
	check(g.constellations.partner == g.towers[2] and not g.towers[2].has_constellation, "Même skin et partenaire admissible le plus proche")
	var initial := g.constellations.thread_damage()
	check(g.improve(2) and g.constellations.thread_damage() > initial, "Le fil suit les améliorations du partenaire")
	check(g.equip_module("luciole", 1, "M106", g.towers[0]), "Montage local associé au fil")
	var damage := .375 * (g.towers[0].damage / g.towers[0].period + g.towers[2].damage / g.towers[2].period)
	check(is_equal_approx(g.constellations.thread_damage(), damage), "Moyenne des DPS monocibles")
	check(g.launch(), "Lancement du test de traversée")
	for tower in g.towers:
		tower.cooldown = 99
	var mob := g.reinforce(g.species_by_id.pom, 290)
	mob.hp = 10000
	mob.max_hp = mob.hp
	g.step(.2)
	var after := 10000 - roundi(damage)
	check(mob.hp == after, "Impact sur le trajet aller")
	mob.haste = 0
	g.step(.01)
	check(is_equal_approx(mob.slow, .30) and mob.hp == after, "Ralentissement sans nouvel impact")
	var file := "user://constellations_%d.cfg" % OS.get_process_id()
	var storage := Preferences.new(file)
	check(storage.save(s, g.level.id) == OK, "Sauvegarde en pleine vague")
	var loaded := Luma.new_session()
	storage.read(loaded, g.level.id)
	var resumed := storage.resume(loaded, g.level, board, storage.active_run())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	check(resumed and loaded.skip_story == skip, "Reprise et préférence narrative")
	if not resumed:
		return
	g = loaded.game
	mob = g.mobs[0]
	check(g.constellations.partner == g.towers[2] and is_equal_approx(g.constellations.thread_damage(), damage), "Reprise du lien et de la maîtrise")
	g.step(1.98)
	check(mob.hp == after and is_equal_approx(mob.slow, .30), "Ralentissement conservé à la reprise")
	g.step(.02)
	check(is_zero_approx(mob.slow), "Fin du ralentissement après deux secondes")
	mob.haste = 1
	mob.returning = true
	g.step(.2)
	mob.returning = false
	g.step(.2)
	check(mob.hp == after - 2 * roundi(damage), "Retour et nouvel aller sans délai de réactivation")
	var next := Luma.new_session()
	next.inherit_from(loaded)
	next.start(arena(), board)
	next.game.build(0, "luciole")
	check(next.game.towers[0].modules == PackedStringArray(["M107", ""]) and next.collection.tower_count() == 54, "Seul le montage de modèle suit sur la carte suivante")
	var fresh := Luma.new_session()
	fresh.inherit_from(next, true)
	check(fresh.skip_story == skip and not fresh.services_unlocked and not fresh.city.research.discovered("M104"), "Nouvelle partie sans collection ni contournement du prologue")
