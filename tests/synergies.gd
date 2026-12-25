extends "res://tests/modules_combat.gd"
## Parcourir chaque paire légale sur chaque arme, classique et spécialisée.
## Les tests de modules_combat vérifient séparément les valeurs et les effets.
func _initialize() -> void:
	prepare_board()
	var count := 0
	for id in Research.MODULES:
		for model in Research.MODULES[id].towers:
			var variants := PackedStringArray([""])
			variants.append_array(LEVEL.tower(model).ranks.back().specializations)
			for other in Research.MODULES:
				if other <= id or model not in Research.MODULES[other].towers:
					continue
				for variant in variants:
					_duo(id, other, model, variant)
					count += 1
	print("%d configurations de combat • %d erreur(s)" % [count, errors])
	quit(int(errors > 0))

func _duo(id: String, other: String, model: String, variant: String) -> void:
	var description := "%s + %s • %s / %s" % [id, other, model, variant]
	var g := session(model, id, other)
	var t := g.towers[0]
	t.level = 4 if variant else 2
	t.specialization = variant
	t.priority = TowerState.NEAREST
	var shots := []
	g.events.fired.connect(func(source, _target):
		if source == t:
			shots.append(source.shot_module))
	# L’attente avant le groupe permet la pose et la mise en réserve.
	resolve(g, [], 0)
	resolve(g, [], 5.1)
	var group: Array[MobState] = [enemy(1, 205), enemy(2, 240), enemy(3, 300),
			enemy(4, 365, "boreole"), enemy(5, 440, "frisson"), enemy(6, 480)]
	group[0].hp = 1
	group[1].hp = 5002
	group[2].slow_down(.45, 8)
	group[2].shield = group[3]
	group[4].phase = "ghost"
	group[4].phase_end = 10
	for step in 35:
		t.cooldown = maxf(0, t.cooldown - .12)
		if step == 15 and "M081" in t.fitted:
			t.counters.missed = true
		if step == 17:
			g.build(1, "luciole" if model != "luciole" else "canon")
		resolve(g, group, 5.25 + .12 * step, .12)
		for module in t.fitted:
			var fill := Status.fill(t, module, g)
			check(is_finite(fill) and fill >= 0 and fill <= 1.00001, "Jauge • " + description)
			Status.label(t, module, g, fill)
	var deaths := 0
	for mob in group:
		deaths += int(mob.hp == 0)
	check(g.defeated == deaths, "Une seule élimination par ennemi • " + description)
	var copies := 1
	for module in ["M100", "M005", "M006"]:
		if module in t.fitted:
			copies *= 2
	check(shots.size() <= copies * shots.count(""), "Départs sans récursion • " + description)
	check(shots or variant == TowerRank.FIRE_RING, "Activation de l’arme • " + description)
