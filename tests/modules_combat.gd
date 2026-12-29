extends SceneTree
## Un témoin sans équipement pour chaque couple modèle/module du catalogue.
## Les résultats comparés excluent les signaux et les compteurs d'animation.
const LEVEL := preload("res://content/levels/jardin.tres")
const Status := preload("res://scripts/presentation/vfx/module_status.gd")
const Effects := preload("res://scripts/presentation/vfx/module_fx.gd")
var errors := 0
var city := CityState.new(Luma.campaign())
var path := GroundPath.new(PackedVector2Array([Vector2.ZERO, Vector2(300, 0), Vector2(300, 1400)]), .8)
var board := BoardLayout.new(path)

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func prepare_board() -> void:
	city.unlock_all()
	city.skins.unlock_all()
	board.add_slot(Vector2(200, 0))
	board.add_slot(Vector2(210, 0))

func _initialize() -> void:
	prepare_board()
	var count := 0
	for id in Research.MODULES:
		for model in Research.MODULES[id].towers:
			var control := trial(id, model, false)
			var equipped := trial(id, model, true)
			check(equipped != control, "Aucun effet mesurable • %s / %s" % [id, model])
			count += 1
	thresholds()
	durations()
	module_strengths()
	repeated_hits()
	brake()
	bursts()
	reserve()
	isolated()
	copies()
	secondary_impacts()
	rounds_and_relays()
	chain_reactions()
	ground_synergies()
	delayed_sources()
	shot_combinations()
	resume_shots()
	marks_and_resume()
	specializations()
	projectiles()
	refunds()
	print("%d couples module/tour comparés • %d erreur(s)" % [count, errors])
	quit(int(errors > 0))

func session(model: String, a := "", b := "") -> Simulation:
	city.research.equipment.clear()
	var game := Simulation.new(LEVEL, board, Luma.campaign(), GoldWallet.new(20000), city)
	if a:
		check(game.equip_module(model, 0, a), "Montage • " + model + a)
	if b:
		check(game.equip_module(model, 1, b), "Montage • " + model + b)
	check(game.build(0, model) and game.launch(), "Lancement • " + model)
	return game

func enemy(serial: int, distance: float, species := "pom") -> MobState:
	var m := MobState.new(serial, Luma.campaign().species[species], 1, 0, Vector2.ZERO)
	m.place(path, distance)
	m.hp = 10000
	m.max_hp = m.hp
	return m

func resolve(game: Simulation, mobs: Array[MobState], now: float, dt := 0.0) -> void:
	game.time = now
	if not is_same(game.mobs, mobs):
		game.mobs.assign(mobs)
	game._combat.resolve(dt, now, mobs, game.towers)

func shoot(game: Simulation, mobs: Array[MobState], now: float) -> void:
	game.towers[0].cooldown = 0
	resolve(game, mobs, now)
	if game.projectiles:
		var flight := game.projectiles[0].duration
		resolve(game, mobs, now + flight, flight)

func trial(id: String, model: String, equipped: bool) -> Array:
	if id in Research.CONSTELLATIONS:
		return constellation_trial(id, model, equipped)
	var game := session(model, id if equipped else "")
	var t := game.towers[0]
	var key := "%s / %s" % [id, model]
	if id == "M102":
		check(game.build(1, model), "Deuxième exemplaire • " + model)
		var second := game.towers[1]
		var costs := []
		for step in ["Niveau 2", "Niveau 3", "Spécialisation"]:
			var full := second.next_rank.cost if second.next_rank else second.rank.specialization_cost
			check(bool(Status.fill(second, id, game)) == equipped, "Remise visible • " + model)
			check(second.upgrade_cost == (ceili(full * .7) if equipped else full), "Devis %s • %s" % [step, model])
			var before := game.gold
			costs.append(second.upgrade_cost)
			var choices := second.specialization_choices
			check(game.improve(1, choices[0] if choices else "") and before - game.gold == costs.back(),
					"Prix payé %s • %s" % [step, model])
		check(Status.fill(second, id, game) == 0, "Fin de la remise • " + model)
		return costs
	t.priority = TowerState.NEAREST
	var main := enemy(1, 300, "boreole" if id in ["M087", "M094"] else "pom")
	var other := enemy(2, 365)
	var targets: Array[MobState] = [main]
	if id in ["M008", "M009", "M015", "M024", "M025", "M026", "M029", "M030", "M033", "M044", "M075", "M100", "M101"]:
		targets.append(other)
	match id:
		"M003", "M007", "M076", "M081":
			shoot(game, targets, 4)
			if id == "M081":
				other.position = main.position + Vector2(161, 0)
				targets.append(other)
		"M009":
			for i in 3:
				shoot(game, targets, i)
		"M011", "M015", "M033", "M089":
			main.hp = 1
		"M017":
			main.hp = main.max_hp / 5
		"M024":
			main.hp = main.max_hp / 2 + 1
		"M026", "M029", "M030":
			other.position = main.position + Vector2(60, 0)
		"M035":
			shoot(game, targets, 1)
			main.place(path, 1300)
			resolve(game, targets, 2)
			main.place(path, 300)
		"M040":
			main.place(path, 300 + .72 * t.distance_reference)
		"M055":
			resolve(game, [], 0)
			resolve(game, [], 5.1)
			main.place(path, 200)
		"M068":
			main.speed_now = 200
		"M075", "M078", "M080":
			main.slow = .3
		"M082":
			main.marks.heavy = 7.0
		"M083":
			main.marks = {"burn": 8.0, "burn_next": 6.5, "heat": 8}
		"M087":
			main.place(path, 300 + t.radius - 80)
			other = enemy(2, main.distance + 95, "boreole")
			targets.append(other)
		"M091":
			main.phase = "ghost"
		"M092":
			other = enemy(2, 1200, "boreole")
			main.shield = other
			targets.append(other)
	shoot(game, targets, 6)
	match id:
		"M001": resolve(game, targets, game.time + .5)
		"M005", "M006", "M100":
			resolve(game, targets, game.time + .40, .40)
			if game.projectiles:
				var vol := game.projectiles[0].duration
				resolve(game, targets, game.time + vol, vol)
		"M022": main.heal(12, game.time)
		"M030":
			other.position = main.position + (Vector2(68, 41 * .8) if model == "railgun" else Vector2(t.blast_radius * 1.04, 0))
			shoot(game, targets, 7)
		"M073", "M077", "M090":
			var ally := "canon" if model != "canon" else "luciole"
			game.build(1, ally)
			resolve(game, targets, 6.1)
			if id == "M073":
				main.advance(path, 0, 6.2)
		"M079": game._combat.hit(main, 100, false, null, false, true)
		"M085": main.advance(path, 0, 6.1)
		"M093": main.advance(path, 0, 6.1 + t.definition.attack.duration)
		"M094": shoot(game, targets, 6.1)
	if equipped:
		check(id in t.fitted, "Module absent de la vague • " + key)
		if id == "M004":
			check(t.triggered_at.is_empty() and not Status.fill(t, id, game), "Passif sans animation • " + key)
		else:
			check(id in t.triggered_at or Status.fill(t, id, game) > 0, "Aucun retour visuel • " + key)
		check(not Status.label(t, id, game, Status.fill(t, id, game)).is_empty() or id in t.triggered_at, "Bandeau • " + key)
	return [main.hp, other.hp, main.distance, main.slow, main.disabled_until, other.disabled_until, t.cooldown]

func constellation_trial(id: String, model: String, equipped: bool) -> Array:
	var layout := BoardLayout.new(path)
	layout.add_slot(Vector2(160, -100))
	layout.add_slot(Vector2(160, 100))
	var demo := CityState.new(Luma.campaign())
	demo.unlock_all()
	demo.skins.unlock_all()
	var ally := "canon" if model == "luciole" else "luciole"
	demo.skins.toggle(model + "_A")
	demo.skins.toggle(ally + "_A")
	var game := Simulation.new(LEVEL, layout, Luma.campaign(), GoldWallet.new(20000), demo)
	if equipped:
		check(game.equip_module(model, 0, id), "Équipement • " + id)
	check(game.build(0, model) and game.build(1, ally) and game.launch(), "Montage • " + id)
	var tower := game.towers[0]
	var main := game.reinforce(game.species_by_id.pom, 159)
	main.hp = 10000
	for t in game.towers:
		t.cooldown = 5
	game.step(.1)
	if equipped:
		var fill := Status.fill(tower, id, game)
		check(fill > 0 and Status.label(tower, id, game, fill) != "", "Jauge • " + id + model)
	return [tower.damage, tower.radius, tower.period, game.towers[1].radius, main.hp, main.is_slowed(game.time)]

func thresholds() -> void:
	var game := session("sniper", "M008", "M101")
	var t := game.towers[0]
	var a := enemy(1, 300)
	var b := enemy(2, 340)
	t.cooldown = 2.0
	var fx := Effects.new()
	resolve(game, [a], 1)
	fx.update(game)
	check(fx._lit.is_empty(), "Aucun bonus avec une seule cible")
	resolve(game, [a, b], 1.1)
	fx.update(game)
	check(fx._lit.size() == 2 and t.last_shot == -INF, "Deux conditions visibles avant le premier tir")
	game.build(1, "sniper")
	resolve(game, [a, b], 1.2)
	fx.update(game)
	check(fx._lit[0].fill > 0 and not fx._lit[1].fill, "Un autre Sniper éteint seulement Tour unique")
	b.place(path, 1300)
	resolve(game, [a, b], 1.3)
	fx.update(game)
	check(not fx._lit[0].fill, "Batterie de secours cesse dès la sortie")
	game.time += .21
	fx.update(game)
	check(fx._lit.is_empty(), "Extinction du dernier contour")
	game._shop.sell(1, true)
	b.place(path, 340)
	resolve(game, [a, b], 1.6)
	fx.update(game)
	check(fx._lit.size() == 2, "Les conditions peuvent être réunies à nouveau")
	game._shop.sell(0, true)
	fx.update(game)
	check(fx._lit.is_empty(), "Aucune icône après la vente")

func durations() -> void:
	var game := session("canon", "M005", "M011")
	var t := game.towers[0]
	resolve(game, [], 2.99)
	check(not Status.fill(t, "M005", game), "Pas de réserve immédiate")
	resolve(game, [], 3)
	check(Status.fill(t, "M005", game) == 1, "Réserve prête après trois secondes")
	var a := enemy(1, 300)
	a.hp = 1
	shoot(game, [a], 3.1)
	check(not Status.fill(t, "M005", game) and Status.fill(t, "M011", game) == 1, "Réserve dépensée et Coup de grâce déclenché")
	resolve(game, [], 5.6)
	check(is_equal_approx(Status.fill(t, "M011", game), .5), "Demi-durée du bonus")
	resolve(game, [], 8.1)
	check(not Status.fill(t, "M011", game), "Expiration du bonus")
	t.prepare_wave(8.1)
	check(t.triggered_at.is_empty() and not Status.fill(t, "M005", game), "Pas de report à la vague suivante")

func module_strengths() -> void:
	# Des impacts assez grands pour contrôler les décimales avant l'arrondi en PV.
	var g := session("luciole", "M017")
	var t := g.towers[0]
	var a := enemy(1, 300)
	a.hp = 3000
	check(ModuleImpact.apply(g._combat, t, a, 1, true) == 1, "Finisseur attend le passage sous 30 %")
	check(ModuleImpact.apply(g._combat, t, a, 2000, true) == 3300, "Finisseur ajoute 65 %")
	g = session("sniper", "M008")
	t = g.towers[0]
	a = enemy(1, 300)
	var other := enemy(2, 340)
	shoot(g, [a, other], 1)
	check(a.max_hp - a.hp + other.max_hp - other.hp == roundi(t.damage * 1.25)
			and is_equal_approx(t.cooldown, t.period * 1.10), "Batterie de secours ajoute 25 % au tir et 10 % à sa recharge")
	g = session("givre", "M008", "M032")
	t = g.towers[0]
	a = enemy(1, 200)
	other = enemy(2, 340)
	other.position = t.position + Vector2(t.radius * .9, 0)
	g._combat.effects.advance(g._combat, path, [a, other], g.towers)
	g._combat.effects.track(t, a, [a, other])
	t.definition.attack.fire(g._combat, t, a, [a, other], 100)
	check(a.max_hp - a.hp == 165 and other.max_hp - other.hp == 125, "Batterie sur toute l’onde, Cœur dense ajoute 40 % au centre")
	g = session("luciole", "M078")
	a = enemy(2, 300)
	a.marks = {"wound": 4.0}
	check(ModuleImpact.apply(g._combat, g.towers[0], a, 1000, true) == 1350, "Spectre complet avec un seul malus")
	a.marks.beacon = 4.0
	check(ModuleImpact.apply(g._combat, g.towers[0], a, 1000, true) == 1700, "Spectre complet avec deux malus")
	a.inhibited_until = 4
	a.disabled_until = 4
	check(ModuleImpact.apply(g._combat, g.towers[0], a, 1000, true) == 2050, "Spectre complet plafonne à trois malus")
	g = session("luciole", "M083")
	a = enemy(3, 300)
	a.marks = {"burn": 2.0, "burn_next": .5, "heat": 25}
	check(ModuleImpact.apply(g._combat, g.towers[0], a, 1000, true) == 1180 and not a.marks.has("burn"),
			"Point de fusion augmente de 80 % les 100 dégâts restants, une seule fois")
	check(ModuleImpact.apply(g._combat, g.towers[0], a, 1000, true) == 1000, "La brûlure a été consommée")
	g = session("luciole", "M080")
	a = enemy(3, 300)
	a.slow = .3
	check(ModuleImpact.apply(g._combat, g.towers[0], a, 1000, true) == 1450, "Hors saison ajoute 45 %")
	g = session("canon", "M071")
	a = enemy(4, 300)
	shoot(g, [a], 1)
	check(is_equal_approx(a.distance, 229.8), "Butée repousse de 70,2 unités dans le virage")
	a = enemy(5, 300)
	a.returning = true
	shoot(g, [a], 2)
	a.advance(path, 0, 2.1)
	check(is_equal_approx(a.slow, .81) and is_equal_approx(a.distance, 300), "Butée freine les fuyards de 81 %")
	g = session("givre", "M090")
	a = enemy(6, 300)
	shoot(g, [a], 1)
	check(g.build(1, "luciole"), "Renfort pour Fenêtre de tir")
	check(ModuleImpact.apply(g._combat, g.towers[1], a, 400, true) == 589
			and ModuleImpact.apply(g._combat, g.towers[1], a, 400, true) == 400, "Fenêtre de tir ajoute 47,25 % une seule fois")
	g = session("givre", "M094")
	t = g.towers[0]
	var fields: Array[MobState] = []
	for i in 5:
		fields.append(enemy(i + 1, 300 + i, "boreole"))
	shoot(g, fields, 1)
	check(t.counters.charges == 4, "Aimant à éclats plafonne à quatre charges")
	a = enemy(7, 300)
	g._combat.effects.advance(g._combat, path, [a], g.towers)
	t.definition.attack.fire(g._combat, t, a, [a], 1000)
	check(a.max_hp - a.hp == 1864 and not t.counters.charges, "Aimant à éclats dépense les 86,4 % en une onde")
	g = session("comete", "M030")
	t = g.towers[0]
	shoot(g, fields, 2)
	for voisins in 6:
		check(is_equal_approx(g._combat.effects.next_width(voisins), 1.0 + .20 * mini(3, voisins)),
				"Rang serré gagne 20 % par voisin et plafonne à trois")
	var fill := Status.fill(t, "M030", g)
	check(is_equal_approx(fill, 1) and Status.label(t, "M030", g, fill) == "+60 %", "Rang serré indique le rayon maximal")
	g = session("luciole", Research.HARMONY)
	t = g.towers[0]
	check(Status.label(t, Research.HARMONY, g, Status.fill(t, Research.HARMONY, g)) == "+8 %"
			and Status.label(t, Research.HARMONY, g, 1) == "+40 %", "Harmonie affiche la cadence du premier au cinquième modèle")

func bursts() -> void:
	var alternating := session("luciole", "M006", "M013")
	var shooter := alternating.towers[0]
	var target := enemy(1, 300)
	shoot(alternating, [target], 1)
	check(is_equal_approx(shooter.cooldown, shooter.period * 1.75)
			and is_equal_approx(shooter.counters.burst.at - 1, minf(.30, shooter.cooldown * .40) * .72),
			"Alternateur avance le tir léger sans raccourcir le cycle entier de la salve")
	resolve(alternating, [target], 1.31, .31)
	check(target.max_hp - target.hp == roundi(shooter.damage * 1.30) + roundi(roundi(shooter.damage * 1.35) * .75),
			"Le tir léger de la salve conserve son bonus de 35 %")
	for model in Research.MODULES.M006.towers:
		var g := session(model, "M006")
		var t := g.towers[0]
		var a := enemy(1, 300)
		var b := enemy(2, 380)
		var shots := []
		g.events.fired.connect(func(source, target): shots.append([source.last_shot, target.id]))
		resolve(g, [a], 1)
		var initial := t.cooldown
		check(a.hp == a.max_hp - t.damage and shots.size() == 1, "Premier coup seul • " + model)
		resolve(g, [a, b], 1.10, .10)
		check(shots.size() == 1 and t.counters.has("burst"), "Intervalle de la salve • " + model)
		resolve(g, [a, b], 1.31, .21)
		check(shots == [[1.0, 1], [1.31, 1]] and a.hp == a.max_hp - t.damage - roundi(t.damage * 1.35) and b.hp == b.max_hp,
			"Deux tirs distincts sur la même cible • " + model)
		check(is_equal_approx(initial, t.period * 1.75) and t.cooldown == initial and t.counters.shots == 1,
			"Une seule recharge et un seul cycle • " + model)
		var hidden := enemy(3, 300, "frisson")
		shoot(g, [hidden], 2)
		resolve(g, [hidden, b], 2.4, .4)
		check(hidden.phase == "ghost" and shots.size() == 3 and b.hp == b.max_hp, "Frisson esquive la fin • " + model)
		a.hp = 1
		shoot(g, [a], 3)
		resolve(g, [b], 3.4, .4)
		check(shots.size() == 4 and b.hp == b.max_hp, "Pas de nouvelle cible après élimination • " + model)
	var g := session("canon", "M006", "M005")
	var t := g.towers[0]
	var a := enemy(1, 300)
	var b := enemy(2, 380)
	t.priority = TowerState.NEAREST
	resolve(g, [a, b], 4)
	resolve(g, [a, b], 4.30, .30)
	var reserve_power := roundi(t.damage * 2.0)
	var burst_power := t.damage + roundi(t.damage * 1.35)
	check(a.hp == a.max_hp - burst_power and b.hp == b.max_hp, "La salve précède la réserve")
	resolve(g, [a, b], 4.55, .25)
	check(b.hp == b.max_hp - reserve_power and t.counters.shots == 1, "Troisième départ indépendant")
	resolve(g, [a, b], 5, .45)
	check(a.hp == a.max_hp - burst_power and b.hp == b.max_hp - reserve_power - roundi(reserve_power * 1.35)
			and not t.counters.has("combined"), "La réserve produit sa propre salve et s’arrête au quatrième tir")

func reserve() -> void:
	for model in CityState.PLAYABLE_TOWERS:
		var jeu := session(model, "M005")
		var tour := jeu.towers[0]
		var cible := enemy(1, 300)
		var departs := []
		jeu.events.fired.connect(func(source, _target): departs.append(source.shot_module))
		resolve(jeu, [cible], 3.0)
		var recharge := tour.cooldown
		resolve(jeu, [cible], 3.25, .25)
		resolve(jeu, [cible], 4.0, .75)
		check(departs == ["", "M005"] and tour.counters.shots == 1 and tour.cooldown == recharge
				and cible.max_hp - cible.hp == tour.damage + roundi(tour.damage * 2.0),
				"Deux attaques de base à 100 % et 200 % après trois secondes • " + model)
		shoot(jeu, [cible], 6.24)
		check(not tour.counters.has("backup"), "La seconde attaque a réinitialisé la réserve • " + model)
	var luciole := session("luciole", "M005")
	var double_tir := luciole.towers[0]
	double_tir.level = 2
	double_tir.specialization = TowerRank.DOUBLE_SHOT
	var duo: Array[MobState] = [enemy(1, 300), enemy(2, 360)]
	resolve(luciole, duo, 3.0)
	resolve(luciole, duo, 3.25, .25)
	for cible in duo:
		check(cible.max_hp - cible.hp == double_tir.damage + roundi(double_tir.damage * 2.0),
				"Les deux branches de Tir double bénéficient de la réserve")
	var g := session("comete", "M005", "M001")
	var t := g.towers[0]
	t.priority = TowerState.NEAREST
	var a := enemy(1, 300)
	var b := enemy(2, 486)
	var c := enemy(3, 460)
	resolve(g, [a, b, c], 3.01)
	check(g.projectiles.size() == 1 and b.hp == b.max_hp, "Départ du premier projectile")
	resolve(g, [a, b, c], 3.11, .10)
	check(g.projectiles.size() == 2 and a.hp == a.max_hp and b.hp == b.max_hp, "Deux comètes avant tout dégât")
	if g.projectiles.size() != 2:
		return
	var extra := g.projectiles[1]
	check(g.projectiles[0].target == a and extra.target == b and extra.module == "M005"
			and extra.aim == path.ground_delta(t.position, b.position), "Deux trajectoires et deux cibles")
	resolve(g, [a, b, c], 3.28, .17)
	check(a.hp == a.max_hp - t.damage and b.hp == b.max_hp and g.projectiles.size() == 1, "Premier impact seul")
	g._shop.sell(0, true)
	resolve(g, [a, b, c], 3.51, .23)
	check(b.hp == b.max_hp - roundi(t.damage * 2.0) and b.hp == c.hp and g.projectiles.is_empty(),
		"Explosion de réserve à 200 % même après la vente")
	check(a.marks.has("burn") and b.marks.has("burn") and c.marks.has("burn"), "La réserve propage les braises dans toute sa zone")
	g = session("comete", "M005")
	resolve(g, [a], 4)
	resolve(g, [a], 4.10, .10)
	check(g.projectiles.size() == 2 and g.projectiles[1].target == a, "Deux comètes avec une seule cible")
	g = session("givre", "M005")
	t = g.towers[0]
	a = enemy(1, 300)
	b = enemy(2, 365)
	resolve(g, [a, b], 4)
	resolve(g, [a, b], 4.25, .25)
	check(a.hp == a.max_hp - t.damage - roundi(t.damage * 2.0) and b.hp == a.hp, "Deux ondes de Givre")
	a.advance(path, 0, 4.12 + t.definition.attack.duration)
	check(a.slow > 0, "Ralentissement renouvelé par la seconde onde")

func isolated() -> void:
	for model in Research.MODULES.M100.towers:
		var partner: String = {"canon": "M022", "givre": "M079"}.get(model, "M001")
		var g := session(model, "M100", partner)
		var t := g.towers[0]
		t.level = 2
		t.priority = TowerState.NEAREST
		var a := enemy(1, 300)
		var b := enemy(2, 489)
		var shots := []
		g.events.fired.connect(func(source, target): shots.append([source.shot_module, target.id, source.shot_aim]))
		resolve(g, [a, b], 1)
		var extra := roundi(t.damage * .42)
		check(shots.size() == 1 and t.counters.has("isolated") and (b.hp == b.max_hp or model == "givre"),
				"Poste isolé attend le départ de l'arme • " + model)
		resolve(g, [a, b], 1.23, .23)
		check(shots == [["", a.id, path.ground_delta(t.position, a.position)],
				["M100", b.id, path.ground_delta(t.position, b.position)]], "Deux départs et deux visées • " + model)
		check(t.counters.shots == 1 and t.cooldown == t.period and t.target == (a if t.can_target else null),
				"Une recharge et priorité inchangée • " + model)
		if model == "comete":
			check(g.projectiles.size() == 2 and g.projectiles[1].target == b and g.projectiles[1].damage == extra
					and g.projectiles[1].module == "M100" and not b.marks.has("burn"), "Pas de brûlure avant l'impact")
			resolve(g, [a, b], 1.60, .37)
		if model == "givre":
			check(a.hp == b.hp and a.hp == a.max_hp - t.damage - roundi(extra * 1.27)
					and is_equal_approx(b.marks.beacon, 1.23 + 2.5), "Deux ondes complètes avec Balise de tir")
			a.advance(path, 0, 1.10 + t.definition.attack.duration)
			check(a.slow > 0, "La seconde onde prolonge le ralentissement")
			continue
		check(b.hp == b.max_hp - extra and a.hp == a.max_hp - t.damage, "Puissance propre à chaque tir • " + model)
		if partner == "M001":
			var hp := b.hp
			resolve(g, [a, b], g.time + .5, .5)
			check(a.marks.has("burn") and b.marks.has("burn") and hp - b.hp == maxi(1, roundi(extra * .074)),
					"La copie enflamme et inflige ses propres dégâts périodiques • " + model)
		else:
			var hp := b.hp
			b.heal(12, g.time)
			check(a.marks.has("wound") and b.marks.has("wound") and b.hp == hp + 3,
					"Blessure profonde réduit les soins sur la seconde cible")
	var g := session("luciole", "M100", "M001")
	g.towers[0].priority = TowerState.NEAREST
	var a := enemy(1, 300)
	var b := enemy(2, 360)
	resolve(g, [a], 1)
	check(not g.towers[0].counters.has("isolated"), "Une cible ne suffit pas")
	var twin := enemy(3, 340)
	twin.leader = a
	twin.twin = true
	shoot(g, [a, twin], 1.5)
	check(not g.towers[0].counters.M100 and not g.towers[0].counters.has("isolated"), "Deux corps avec les mêmes PV ne suffisent pas")
	shoot(g, [a, b], 2)
	check(g.towers[0].counters.isolated.second == b.id, "La seconde cible est désignée au premier départ")
	g.build(1, "canon")
	g.towers[1].cooldown = INF
	resolve(g, [a, b], 2.2, .2)
	check(b.hp == b.max_hp and not g.towers[0].counters.M100, "Un voisin annule la copie avant son départ")
	g._shop.sell(1, true)
	shoot(g, [a, b], 3)
	b.place(path, 1400)
	resolve(g, [a, b], 3.2, .2)
	check(b.hp == b.max_hp and not g.towers[0].triggered_at.has("M100"), "Aucun tir hors de portée")

func copies() -> void:
	var g := session("comete", "M001", "M100")
	var t := g.towers[0]
	t.level = 2
	t.specialization = TowerRank.BLAZE
	t.priority = TowerState.NEAREST
	var a := enemy(1, 300)
	var b := enemy(2, 490)
	var c := enemy(3, 464)
	resolve(g, [a, b, c], 1)
	resolve(g, [a, b, c], 1.1, .1)
	resolve(g, [a, b, c], 1.5, .4)
	var power := roundi(t.damage * .42)
	check(g.ground_zones.size() == 2 and g.ground_zones[1].point == b.position
			and g.ground_zones[1].damage == roundi(power * TowerRank.BLAZE_PERCENT * .01)
			and b.hp == b.max_hp - power and c.hp == b.hp and c.marks.has("burn"),
			"Deux zones de Brasier et des braises sur les voisins du second impact")
	g = session("comete", "M100", "M001")
	t = g.towers[0]
	t.level = 2
	t.specialization = TowerRank.FIRE_RING
	a = enemy(1, 300)
	b = enemy(2, 360)
	resolve(g, [a, b], 1, .25)
	var normal := roundi(.25 * t.damage / t.period)
	check(g.projectiles.is_empty() and a.hp == b.hp and b.max_hp - b.hp == normal + roundi(.25 * power / t.period)
			and b.marks.heat == roundi(t.damage * .074), "Deux expositions continues et une seule brûlure à pleine puissance")
	g = session("railgun", "M100", "M001")
	t = g.towers[0]
	t.level = 2
	t.specialization = TowerRank.GUIDED_SHOT
	t.priority = TowerState.NEAREST
	a = enemy(1, 300)
	b = enemy(2, 490)
	c = enemy(3, 421)
	resolve(g, [a, b, c], 1)
	var rail := t.rail
	resolve(g, [a, b, c], 1.2, .2)
	check(rail.points[1] == a.position and t.rail.points[1] == b.position
			and c.hp == c.max_hp - roundi(roundi(t.damage * .42) * .75) and c.marks.has("burn"),
			"La copie du Railgun recalcule son guide et traverse aussi les autres cibles")
	for id in ["M005", "M006"]:
		g = session("canon", id, "M100")
		t = g.towers[0]
		t.specialization = TowerRank.IMPALE
		t.priority = TowerState.NEAREST
		a = enemy(1, 300)
		b = enemy(2, 374)
		var shots := []
		g.events.fired.connect(func(source, target): shots.append([source.shot_module, target.id]))
		resolve(g, [a, b], 4)
		for i in 12:
			resolve(g, [a, b], 4 + .05 * (i + 1), .05)
		var fourth := ["M006", 2] if id == "M006" else ["M100", 1]
		check(shots == [["", 1], ["M100", 2], [id, 1 if id == "M006" else 2], fourth] and t.counters.shots == 1
				and a.marks.shells == 2 and b.marks.shells == 2, "Quatre obus, un cycle, aucune récursion • " + id)
		if id == "M005":
			check(a.max_hp - a.hp == t.damage + roundi(t.damage * 2.0 * .42), "La copie de la réserve combine les puissances")
	g = session("canon", "M006", "M076")
	a = enemy(1, 300)
	resolve(g, [a], 1)
	check(g.acid_zones.size() == 1, "La salve dépose sa flaque")
	resolve(g, [a], 1.3, .3)
	var second := roundi(g.towers[0].damage * 1.35)
	check(g.acid_zones.is_empty() and a.max_hp - a.hp == g.towers[0].damage + second + roundi(second * .46),
			"Le tir suivant de la salve consomme la flaque")

func secondary_impacts() -> void:
	for id in ["M025", "M015", "M009", "M024", "M033"]:
		var g := session("luciole", id, "M001")
		var t := g.towers[0]
		var a := enemy(1, 300)
		var b := enemy(2, 365)
		t.priority = TowerState.NEAREST
		if id in ["M015", "M033"]:
			a.hp = 1
		if id == "M009":
			t.counters.rounds = 3
		if id == "M024":
			a.hp = a.max_hp / 2
		resolve(g, [a, b], 1)
		check(b.hp < b.max_hp and b.marks.has("burn"), "Braises sur l'impact dérivé • " + id)
		var hp := b.hp
		resolve(g, [b], 1.5, .5)
		check(b.hp == hp - 1 and b.marks.get("burn") == 3.0, "Aucune propagation par les dégâts périodiques • " + id)
	var g := session("comete", "M005", "M001")
	var a := enemy(1, 300)
	resolve(g, [a], 4)
	resolve(g, [a], 4.1, .1)
	resolve(g, [a], 4.3, .2)
	resolve(g, [a], 4.4, .1)
	check(a.marks.heat == roundi(g.towers[0].damage * 2.0 * .074) and a.marks.burn == 6.4 and a.marks.burn_next == 4.8,
			"La réserve renforce les braises sans retarder la prochaine pulsation")

func rounds_and_relays() -> void:
	var g := session("canon", "M006", "M009")
	var t := g.towers[0]
	t.priority = TowerState.NEAREST
	var a := enemy(1, 300)
	var b := enemy(2, 365)
	shoot(g, [a, b], 1)
	resolve(g, [a, b], 1.3, .3)
	shoot(g, [a, b], 3)
	check(b.hp == b.max_hp, "Point d’orgue attend le quatrième départ")
	resolve(g, [a, b], 3.3, .3)
	check(t.counters.rounds == 4 and t.counters.shots == 2 and b.max_hp - b.hp == roundi(roundi(t.damage * 1.35) * .42),
			"Deux salves déclenchent Point d’orgue")
	g = session("canon", "M006", "M003")
	t = g.towers[0]
	a = enemy(1, 300)
	shoot(g, [a], 1)
	resolve(g, [a], 1.3, .3)
	check(a.max_hp - a.hp == t.damage + roundi(roundi(t.damage * 1.35) * 1.10), "Le second obus profite d’Acharnement")
	g = session("luciole", "M003", "M006")
	t = g.towers[0]
	t.level = 2
	t.specialization = TowerRank.DOUBLE_SHOT
	a = enemy(1, 300)
	b = enemy(2, 365)
	shoot(g, [a, b], 1)
	resolve(g, [a, b], 1.3, .3)
	check(a.hp == b.hp and a.max_hp - a.hp == t.damage + roundi(roundi(t.damage * 1.35) * 1.10),
			"Acharnement sur les deux cibles d’une double salve de Luciole")
	g = session("luciole", "M009", "M082")
	t = g.towers[0]
	t.priority = TowerState.NEAREST
	t.counters.rounds = 3
	shoot(g, [a, b], 1)
	var before := b.hp
	shoot(g, [b], 1.5)
	check(before - b.hp == roundi(t.damage * 1.54), "Point d’orgue prépare Tir combiné pour la même tour")

	g = session("railgun", "M025", "M001")
	t = g.towers[0]
	t.priority = TowerState.NEAREST
	a = enemy(1, 300)
	b = enemy(2, 380)
	var c := enemy(3, 480)
	var beams := []
	g.events.relayed.connect(func(_t, origin, target, _trace): beams.append([origin.id, target.id]))
	shoot(g, [a, b, c], 1)
	var bounced := roundi(t.damage * .37)
	check(beams == [[1, 2]] and b.max_hp - b.hp == bounced and c.max_hp - c.hp == roundi(bounced * .75)
			and b.marks.has("burn") and c.marks.has("burn"), "Le ricochet du Railgun transperce et enflamme")
	g = session("canon", "M015", "M025")
	g.towers[0].priority = TowerState.NEAREST
	a = enemy(1, 300)
	a.hp = 1
	b = enemy(2, 365)
	c = enemy(3, 420)
	beams.clear()
	g.events.relayed.connect(func(_t, origin, target, _trace): beams.append([origin.id, target.id]))
	shoot(g, [a, b, c], 1)
	check(beams == [[1, 3], [3, 2], [1, 2]], "Excédent et Ricochet se combinent sans boucle")

func chain_reactions() -> void:
	var g := session("luciole", "M001", "M033")
	var t := g.towers[0]
	t.level = 2
	t.priority = TowerState.NEAREST
	var a := enemy(1, 300)
	a.hp = t.damage + 1
	var b := enemy(2, 380)
	b.hp = 1
	var c := enemy(3, 460)
	c.hp = 1
	var d := enemy(4, 540)
	shoot(g, [a, b, c, d], 1)
	resolve(g, [a, b, c, d], 1.5, .5)
	check(g.defeated == 3 and not a.marks.has("burst") and not b.marks.has("burst")
			and not c.marks.has("burst") and d.marks.has("burn") and d.hp < d.max_hp,
			"Une brûlure déclenche trois Derniers souffles, une seule fois par victime")
	g = session("luciole", "M001", "M011")
	a = enemy(1, 300)
	a.hp = g.towers[0].damage + 1
	shoot(g, [a], 1)
	resolve(g, [a], 1.5, .5)
	check(g.towers[0].counters.get("grace") == 6.5, "L’élimination par brûlure active Coup de grâce")
	g = session("canon", "M077")
	b = enemy(2, 380)
	shoot(g, [b], 1)
	g.build(1, "luciole")
	var ally := g.towers[1]
	ally.priority = TowerState.NEAREST
	ally.fitted = PackedStringArray(["M024"])
	a = enemy(1, 300)
	a.hp = a.max_hp / 2
	var hp := b.hp
	resolve(g, [a, b], 1.1)
	check(not b.marks.has("charge") and hp - b.hp == roundi(ally.damage * .60) + g.towers[0].charge_damage,
			"Éclatement déclenche le Détonateur du Canon lourd sans reposer de charge")

func ground_synergies() -> void:
	var g := session("givre", "M055", "M093")
	var t := g.towers[0]
	t.cooldown = INF
	resolve(g, [], 0)
	resolve(g, [], 5)
	var a := enemy(1, 200)
	resolve(g, [a], 5.2)
	check(a.hp < a.max_hp and a.is_slowed(5.2) and t.triggered_at.has("M093") and not is_finite(t.last_shot),
			"Mine de Givre et Onde résiduelle sans tir normal")
	g = session("givre", "M092", "M094")
	a = enemy(1, 300)
	var b := enemy(2, 1000, "boreole")
	a.shield = b
	shoot(g, [a, b], 1)
	check(not b.field_active(1.1) and g.towers[0].counters.charges == 1, "Pont conducteur charge Aimant à éclats")
	g = session("iem", "M091", "M094")
	a = enemy(1, 300, "frisson")
	a.phase = "ghost"
	a.phase_end = 3
	shoot(g, [a], 1)
	check(a.targetable and g.towers[0].counters.charges == 1, "La révélation charge la prochaine onde une fois")
	g = session("comete")
	t = g.towers[0]
	t.level = 2
	t.specialization = TowerRank.BLAZE
	a = enemy(1, 300)
	b = enemy(2, 350)
	shoot(g, [a, b], 1)
	var pool := g.ground_zones[0]
	g.build(1, "luciole")
	var ally := g.towers[1]
	ally.priority = TowerState.NEAREST
	ally.fitted = PackedStringArray(["M083"])
	var hp := a.hp
	var other := b.hp
	resolve(g, [a, b], g.time + .1)
	check(hp - a.hp == ally.damage + roundi(pool.damage * pool.left * 1.80), "Point de fusion libère le feu restant")
	hp = a.hp
	resolve(g, [a, b], pool.next)
	check(a.hp == hp and other - b.hp == pool.damage, "Les autres victimes gardent leur propre exposition au feu")

## Les propriétaires d'effets persistants peuvent déjà avoir été vendus.
func delayed_sources() -> void:
	city.research.equipment.clear()
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(20000)
	s.profile.city = city
	s.start(LEVEL, board)
	var g := s.game
	check(g.equip_module("comete", 0, "M081") and g.equip_module("comete", 1, "M001")
			and g.equip_module("canon", 0, "M076") and g.build(0, "comete") and g.launch(), "Montage des effets différés")
	var t := g.towers[0]
	t.level = 2
	t.specialization = TowerRank.BLAZE
	t.counters.missed = true
	var a := g.reinforce(g.species_by_id.pom, 300)
	a.max_hp = 10000
	a.hp = a.max_hp
	resolve(g, g.mobs, 1)
	check(g.projectiles.size() == 3 and g._shop.sell(0, true), "Trois projectiles autonomes après vente")
	for i in 2:
		var saved := Preferences.RunSnapshot.capture(s)
		s = Luma.new_session()
		s.profile.wallet = GoldWallet.new(g.gold)
		s.profile.city = city
		if not Preferences.RunSnapshot.resume(s, LEVEL, board, saved):
			check(false, "Reprise de la Comète vendue • %d" % i)
			return
		g = s.game
		if i == 0:
			check(g.projectiles.size() == 3 and g.projectiles[1].offset == Vector2(-100, 0)
					and g.projectiles[2].offset == Vector2(100, 0), "Décalage des deux projectiles à la reprise")
			resolve(g, g.mobs, 2, 1)
			check(g.ground_zones.size() == 3 and g.projectiles.is_empty(), "Trois brasiers à l'impact")
			g.build(1, "canon")
			resolve(g, g.mobs, 2.1)
			check(g.acid_zones.size() == 1 and g._shop.sell(1, true), "Une flaque d’une autre tour vendue")
	var ally := g.reinforce(g.species_by_id.pom, 295)
	ally.max_hp = 10000
	ally.hp = ally.max_hp
	resolve(g, g.mobs, 2.5)
	check(g.acid_zones.is_empty() and ally.marks.has("burn") and g.ground_zones.size() == 3,
			"Après deux reprises, le feu allume la flaque et transmet les Braises aux nouveaux arrivants")

## Un cycle avec toutes les paires légales de modules de tir, sur l'arme
## classique et les deux spécialisations. Les cas ci-dessus mesurent les
## dégâts, celui-ci détecte surtout les copies manquantes ou récursives.
func shot_combinations() -> void:
	var generators := ["M005", "M006", "M100"]
	var count := 0
	for id in generators:
		for model in Research.MODULES[id].towers:
			for other in Research.MODULES:
				if other in generators and other <= id:
					continue
				if model not in Research.MODULES[other].towers:
					continue
				var ranks: Array = LEVEL.tower(model).ranks
				var variants := PackedStringArray([""])
				variants.append_array(ranks.back().specializations)
				for spec in variants:
					var g := session(model, id, other)
					var t := g.towers[0]
					t.level = 2
					t.specialization = spec
					t.priority = TowerState.NEAREST
					var targets: Array[MobState] = [enemy(1, 300), enemy(2, 394), enemy(3, 425)]
					var shots := []
					g.events.fired.connect(func(source, _target): shots.append(source.shot_module))
					for i in 20:
						resolve(g, targets, 4.0 + .05 * i, .05)
					var expected := 4 if other in generators else 2
					var key := "%s + %s • %s / %s" % [id, other, model, spec]
					check(t.counters.shots == 1 and t.triggered_at.has(id) and g.projectiles.is_empty(), "Cycle complet • " + key)
					if spec == TowerRank.FIRE_RING:
						check(shots.is_empty() and t.counters.rings.size() == expected - 1, "Expositions • " + key)
					else:
						check(shots.size() == expected and id in shots and shots.count("") == 1
								and (expected == 2 or other in shots), "Départs • " + key)
						if spec == TowerRank.BLAZE:
							check(g.ground_zones.size() == expected, "Brasiers • " + key)
					count += 1
	print("%d combinaisons de tirs et de spécialisations" % count)

func resume_shots() -> void:
	for id in ["M005", "M006", "M100"]:
		city.research.equipment.clear()
		var model := "sniper" if id == "M006" else "comete"
		var s := Luma.new_session()
		s.profile.wallet = GoldWallet.new(20000)
		s.profile.city = city
		s.start(LEVEL, board)
		var g := s.game
		check(g.equip_module(model, 0, id) and g.build(0, model) and g.launch(), "Montage • " + id)
		var target := g.reinforce(g.species_by_id.pom, 300)
		target.max_hp = 2000
		target.hp = 2000
		if id == "M100":
			g.towers[0].priority = TowerState.NEAREST
			var other := g.reinforce(g.species_by_id.pom, 486)
			other.max_hp = 2000
			other.hp = 2000
		resolve(g, g.mobs, 4)
		var power := g.towers[0].damage
		for i in 2:
			var saved := Preferences.RunSnapshot.capture(s)
			s = Luma.new_session()
			s.profile.wallet = GoldWallet.new(g.gold)
			s.profile.city = city
			check(Preferences.RunSnapshot.resume(s, LEVEL, board, saved), "Reprise du tir • " + id)
			if not s.game:
				return
			g = s.game
			if i == 0:
				resolve(g, g.mobs, 4.12, .12)
			elif model == "comete":
				check(g.projectiles.size() == 2 and g.projectiles[1].module == id, "Deux projectiles restaurés")
		resolve(g, g.mobs, 4.6, .48)
		if id == "M100":
			check(g.mobs[0].hp == 2000 - power and g.mobs[1].hp == 2000 - roundi(.42 * power)
					and g.projectiles.is_empty(), "Deux cibles conservées à la reprise de Poste isolé")
		else:
			var extra := roundi(power * (2.0 if id == "M005" else 1.35))
			check(g.mobs[0].hp == 2000 - power - extra and g.projectiles.is_empty(), "Deux impacts après reprise • " + id)

func repeated_hits() -> void:
	var g := session("luciole", "M003")
	var a := enemy(1, 300)
	var b := enemy(2, 380)
	var t := g.towers[0]
	for i in 9:
		var before := a.hp
		shoot(g, [a], i + 1.0)
		check(before - a.hp == roundi(t.damage * (1.0 + .10 * mini(i, 6))), "Acharnement • tir %d" % (i + 1))
	check(Status.fill(t, "M003", g) == 1 and Status.label(t, "M003", g, 1) == "6 / 6", "Acharnement plafonné")
	shoot(g, [b], 10)
	check(b.hp == b.max_hp - t.damage and not Status.fill(t, "M003", g), "Nouvelle cible, nouvelle série")
	g = session("luciole", "M004")
	t = g.towers[0]
	check(ModuleImpact.apply(g._combat, t, a, 300, true) == 360
			and ModuleImpact.apply(g._combat, t, a, 300, false) == 300, "Pointe renforcée proportionnelle, impact principal seul")
	g = session("luciole", "M020")
	t = g.towers[0]
	g._combat.effects.advance(g._combat, path, [a, b], [t])
	check(ModuleImpact.apply(g._combat, t, a, 100, true) == 100, "Duel inactif avec escorte")
	b.place(path, 1300)
	check(ModuleImpact.apply(g._combat, t, a, 100, true) == 250, "Duel ajoute 150 % sur une cible isolée")
	g = session("canon", "M075")
	t = g.towers[0]
	b = enemy(2, 365)
	a.slow = .3
	g._combat.effects.advance(g._combat, path, [a, b], [t])
	check(ModuleImpact.apply(g._combat, t, a, 100, true) == 100 and b.max_hp - b.hp == 80, "Brise-glace à 80 % sur les voisins")
	g = session("luciole", "M080")
	t = g.towers[0]
	a.slow = .3
	a.marks = {"burn": 2.0, "beacon": 1.0, "wound": 3.0, "extended": true}
	for i in 3:
		ModuleImpact.apply(g._combat, t, a, 100, true)
	check(a.marks.burn == 8 and a.marks.beacon == 7 and a.marks.wound == 9, "Hors saison prolonge à chaque impact malgré une ancienne marque")
	a.slow = 0
	ModuleImpact.apply(g._combat, t, a, 100, true)
	check(a.marks.burn == 8, "Sans ralentissement, la prolongation cesse")
	g = session("luciole", "M035")
	t = g.towers[0]
	a = enemy(1, 300)
	shoot(g, [a], 1)
	check(a.hp == a.max_hp - t.damage, "Déjà-vu attend une première sortie")
	for i in 3:
		if i == 1:
			t.counters.visits[a.id] = "used" # Ancienne sauvegarde.
		a.place(path, 1300)
		resolve(g, [a], 2.0 + i * 3)
		a.place(path, 300)
		var before := a.hp
		shoot(g, [a], 3.0 + i * 3)
		shoot(g, [a], 4.0 + i * 3)
		check(before - a.hp == roundi(t.damage * 1.70) + t.damage, "Déjà-vu, un impact renforcé au retour %d" % (i + 1))

func brake() -> void:
	var g := session("luciole", "M073")
	var t := g.towers[0]
	var a := enemy(1, 300)
	check(g.build(1, "canon"), "Deuxième zone de portée")
	var other := g.towers[1]
	other.cooldown = INF
	other.position = a.position - Vector2(other.radius - .1, 0)
	shoot(g, [a], 1)
	check(not a.marks.has("relay") and is_equal_approx(Status.braking(t, g), 1.2),
			"Frein immédiat sur le bord de la seconde zone, sans tir allié")
	a.place(path, 330)
	a.advance(path, GameSession.STEP, 1 + GameSession.STEP)
	check(is_equal_approx(a.speed_now, a.species.speed * .3115), "Le frein persiste hors de la zone")
	g.time = 1.8
	check(is_equal_approx(Status.fill(t, "M073", g), .4 / 1.2), "La jauge suit le frein après consommation")
	a.thaw()
	check(not Status.fill(t, "M073", g), "Arrêt du voyant si Brise-glace retire le frein")
	other.position = Vector2(1500, 0)
	shoot(g, [a], 3)
	check(is_equal_approx(Status.fill(t, "M073", g), 1.0) and not Status.braking(t, g),
			"La tour d'origine ne consomme pas la marque")
	other.position = a.position
	resolve(g, [a], 6)
	a.advance(path, 0, 6.1)
	check(a.slow == 0 and not Status.fill(t, "M073", g), "Une entrée après 3 s ne déclenche rien")
	shoot(g, [a], 7)
	a.slow_down(.7, 7.5)
	a.advance(path, 0, 7.1)
	check(is_equal_approx(a.slow, .7), "Un ralentissement supérieur garde la priorité")
	a.advance(path, 0, 7.6)
	check(is_equal_approx(a.slow, .6885), "Le frein prend le relais quand le ralentissement supérieur finit")
	a.advance(path, 0, 8.21)
	check(not a.slow, "Retour à pleine vitesse après le freinage")

func marks_and_resume() -> void:
	city.research.equipment.clear()
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(20000)
	s.profile.city = city
	s.start(LEVEL, board)
	var g := s.game
	check(g.equip_module("canon", 0, "M076") and g.equip_module("canon", 1, "M077")
		and g.build(0, "canon") and g.launch(), "Montage acide et détonateur")
	var victim := g.reinforce(g.species_by_id.pom, 300)
	victim.max_hp = 2000
	victim.hp = victim.max_hp
	shoot(g, g.mobs, 1)
	var saved := Preferences.RunSnapshot.capture(s)
	var replay := Luma.new_session()
	replay.profile.wallet = GoldWallet.new(g.gold)
	replay.profile.city = city
	check(Preferences.RunSnapshot.resume(replay, LEVEL, board, saved), "Reprise avec flaque et charge")
	if not replay.game:
		return
	g = replay.game
	var t := g.towers[0]
	g.time = 2
	check(is_equal_approx(Status.fill(t, "M076", g), 2./3) and is_equal_approx(Status.fill(t, "M077", g), .5),
		"Durées des marques restaurées sans rejouer l’impact")
	check(g.build(1, "luciole"), "Déclencheur d’un autre modèle")
	resolve(g, g.mobs, 2.1)
	check(not Status.fill(t, "M077", g) and Status.fill(t, "M076", g) > 0, "Charge consommée indépendamment de la flaque")
	shoot(g, g.mobs, 2.2)
	check(not Status.fill(t, "M076", g) and g.acid_zones.is_empty(), "La flaque disparaît à l'explosion")
	shoot(g, g.mobs, 3)
	resolve(g, g.mobs, 6)
	check(g.acid_zones.is_empty() and not Status.fill(t, "M077", g), "Les deux marques expirent aussi sans déclencheur")
	var frost := session("iem", "M085", "M093")
	var a := enemy(1, 300)
	shoot(frost, [a], 1)
	frost.time = 1.1 + frost.towers[0].definition.attack.duration
	check(not Status.fill(frost.towers[0], "M085", frost) and Status.fill(frost.towers[0], "M093", frost) > 0,
		"Le voyant d’Onde résiduelle survit à la fin de Tour de rôle")
	a.thaw()
	check(not Status.fill(frost.towers[0], "M093", frost), "Brise-glace éteint immédiatement le freinage")

func specializations() -> void:
	var g := session("comete", "M032", "M030")
	var t := g.towers[0]
	t.level = 2
	t.specialization = TowerRank.FIRE_RING
	var base := t.normal_radius
	var a := enemy(1, 300)
	var b := enemy(2, 350)
	var fringe := enemy(3, 300 + base)
	fringe.position = t.position + Vector2(base * 1.04, 0)
	resolve(g, [a, b, fringe], 1, .2)
	check(is_equal_approx(t.radius, base) and fringe.hp == fringe.max_hp, "Cœur dense conserve le cercle")
	t.cooldown = 0
	resolve(g, [a, b, fringe], 2, .2)
	check(is_equal_approx(t.radius, base * 1.20) and fringe.hp < fringe.max_hp, "Rang serré élargit le cycle suivant")
	g = session("givre", "M085")
	t = g.towers[0]
	t.level = 2
	t.specialization = TowerRank.BLIZZARD
	t.cooldown = 1
	a.boosted = true
	resolve(g, [a], 1)
	check(Status.fill(t, "M085", g) == 1 and is_equal_approx(a.wind_slow, t.rank.slow + .13),
			"Tour de rôle renforce le Blizzard de 13 points, même sur une cible accélérée")
	a.place(path, 1300)
	resolve(g, [a], 1.1)
	check(not Status.fill(t, "M085", g) and not a.wind_slow, "Sortie du Blizzard")

func projectiles() -> void:
	var g := session("comete", "M035", "M081")
	var t := g.towers[0]
	var a := enemy(1, 300)
	resolve(g, [a], 1)
	a.place(path, 1300)
	resolve(g, [a], 1.1, .1)
	resolve(g, [a], 2, 1)
	check(not t.triggered_at.has("M035"), "L’impact hors du secteur ne suffit pas à Déjà-vu")
	a.place(path, 300)
	t.cooldown = 0
	resolve(g, [a], 3)
	t.cooldown = 0
	resolve(g, [a], 3.1)
	check(g.projectiles.size() == 4 and g.projectiles[0].adjusted and g.projectiles[1].module == "M081"
			and g.projectiles[2].module == "M081" and not g.projectiles[3].adjusted, "Un seul tir de réglage même avec plusieurs vols")
	resolve(g, [a], 4, 1)
	check(t.triggered_at.has("M035"), "Déjà-vu au retour de la cible")
	var rail := session("railgun", "M082")
	var b := enemy(2, 340)
	b.position = Vector2(365, 0)
	a.marks.heavy = 5.0
	b.marks.heavy = 5.0
	shoot(rail, [a, b], 4)
	check(is_equal_approx(rail.towers[0].cooldown, rail.towers[0].period * 1.15), "Une recharge par tir combiné multicible")

func refunds() -> void:
	var g := session("givre", "M089")
	check(g.build(1, "givre"), "Deux tours avec Récupération")
	var a := enemy(1, 300)
	resolve(g, [a], 1)
	g._combat.hit(a, a.hp, false, null, false, true)
	for t in g.towers:
		check(is_equal_approx(t.cooldown, .84 * t.period) and t.triggered_at.has("M089"),
			"Chaque propriétaire récupère sa part, y compris sur une élimination de zone")
