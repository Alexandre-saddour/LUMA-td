extends SceneTree
## Rejoue les plans de Référence ajustée en alimentant chaque carte avec le
## solde du journal initial après achats permanents. Aucune recette reportée.
## godot --headless --script res://tests/support/marges.gd -- avant apres retrait [indice pas]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var base := "res://build/eval/" + args[0]
	var dossier := "res://build/eval/" + args[1]
	var mode := args[2]
	var debut := int(args[3]) if args.size() > 3 else 0
	var pas := int(args[4]) if args.size() > 4 else 1
	assert(mode in ["temoin", "retrait", "reduction"] and debut >= 0 and debut < pas)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))
	var fichier := FileAccess.open(base.path_join("sobre.jsonl"), FileAccess.READ)
	var sortie := FileAccess.open(dossier.path_join("%s-%d.jsonl" % [mode, debut]), FileAccess.WRITE)
	var lieux := PackedStringArray([CityState.LIGHTHOUSE])
	var tech := PackedStringArray()
	var modules := PackedStringArray()
	if mode == "reduction":
		# Processus de test séparé, uniquement sur les ressources en mémoire.
		for tour in preload("res://content/levels/jardin.tres").towers:
			for rang in tour.ranks:
				rang.damage = roundi(rang.damage * .9)
	while fichier.get_position() < fichier.get_length():
		var carte: Dictionary = JSON.parse_string(fichier.get_line())
		assert(carte.vie and carte.essai == 1)
		var n := int(carte.n)
		for achat in carte.panier:
			match achat[0]:
				"lieu": lieux.append(achat[1])
				"tech": tech.append(achat[1])
				"module": modules.append(achat[1])
		# La carte 30 mélange les dépenses d'avant et d'après la victoire.
		if n < 6 or n > 29 or (n - 6) % pas != debut:
			continue
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var plateau: BoardLayout = scene.carte.layout()
		var niveau: LevelDefinition = scene.level
		scene.free()
		var ville := CityState.new(Luma.campaign())
		ville.research.modules = modules.duplicate()
		for id in carte.usine:
			for stat in carte.usine[id]:
				carte.usine[id][stat] = int(carte.usine[id][stat])
		ville.restore(lieux, null, carte.usine, tech)
		assert(ville.built.size() == carte.lieux and ville.income_per_wave == carte.rente)
		var bilan := _essai(niveau, plateau, ville, carte, mode)
		print("%s • %d • vague %d • %d cœurs • %d achats reportés" % [
			mode, n, bilan.vague, bilan.vie, bilan.manque])
		sortie.store_line(JSON.stringify(bilan))
		sortie.flush()
	quit()

func _essai(niveau: LevelDefinition, plateau: BoardLayout, ville: CityState, carte: Dictionary, mode: String) -> Dictionary:
	var ignore := ""
	var degats := {}
	for v in carte.vagues:
		for id in v.tours:
			degats[id] = degats.get(id, 0) + v.tours[id][6]
			var t: Array = v.tours[id]
			ville.research.equipment[t[0]] = PackedStringArray(t[4])
	if mode == "retrait":
		# Le plus petit total de dégâts utiles. Les effets de soutien sont
		# perdus avec la tour et peuvent justifier son achat à eux seuls.
		for id in degats:
			if not ignore or degats[id] < degats[ignore]:
				ignore = id
	var argent := int(carte.depart - carte.achats)
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(argent), ville)
	var bilan := {"n":niveau.number, "retrait":ignore, "tirs":0, "degats":0, "pic":0,
		"fuites":0, "trajet":0, "manque":0, "vagues":[]}
	jeu.events.damaged.connect(func(_t, _m, _p, d): bilan.degats += d)
	jeu.events.fired.connect(func(_t, _m): bilan.tirs += 1)
	var presents := jeu.mobs
	jeu.events.spawned.connect(func(_m): bilan.pic = maxi(bilan.pic, presents.size()))
	jeu.events.leaked.connect(func(_m): bilan.fuites += 1)
	jeu.events.killed.connect(func(m): bilan.trajet = maxi(bilan.trajet, roundi(m.distance / m.route.length * 100)))
	for v in carte.vagues:
		for id in v.tours:
			if id == ignore:
				continue
			var j := int(id) - 1
			var t: Array = v.tours[id]
			if not jeu.towers[j] and not jeu.build(j, t[0]):
				bilan.manque += 1
				continue
			while jeu.towers[j].level + 1 < t[1] or (t[3] and not jeu.towers[j].specialization):
				if not jeu.improve(j, t[3] if jeu.towers[j].specialization_choices else ""):
					bilan.manque += 1
					break
		var etat := {"or":jeu.gold, "vie":jeu.life, "defense":jeu.tower_spending,
			"pic":0, "especes":0, "exposition":0.0, "cibles":0}
		var tours := jeu.towers.filter(func(t): return t != null)
		var presents_avant := {}
		jeu.launch()
		for tick in 28800:
			jeu.step(GameSession.STEP)
			if jeu.state != "wave":
				break
			if tick % 15 == 0:
				_exposition(jeu, tours, etat, presents_avant)
		assert(jeu.state != "wave")
		etat.reste = jeu.life
		etat.cibles = presents_avant.size()
		bilan.vagues.append(etat)
		if jeu.state == "lost":
			break
	bilan.vie = jeu.life
	bilan.vague = jeu.wave
	bilan.defense = jeu.tower_spending
	bilan.tours = jeu.towers.size() - jeu.towers.count(null)
	return bilan

## Tous les quarts de seconde, chaque corps ciblable compte une fois,
## même quand plusieurs tours couvrent la même portion du trajet.
func _exposition(jeu: Simulation, tours: Array, etat: Dictionary, vus: Dictionary) -> void:
	var especes := {}
	var couverts := 0
	for mob in jeu.mobs:
		if not mob.targetable:
			continue
		for tour in tours:
			if mob.route.distance(tour.position, mob.position) <= tour.radius:
				vus[mob.id] = true
				especes[mob.species.id] = true
				couverts += 1
				break
	etat.exposition += couverts * 15 * GameSession.STEP
	etat.pic = maxi(etat.pic, couverts)
	etat.especes = maxi(etat.especes, especes.size())
