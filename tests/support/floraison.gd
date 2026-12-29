extends SceneTree
## godot --headless --script res://tests/support/floraison.gd
## Départ à froid au début de Floraison. Les prix de pose et de rang sont
## réels. La ville complète permet de comparer les montages à paliers égaux.
const Pilote := preload("res://tests/support/parcours.gd")
const BASE := ["canon", "comete", "canon", "luciole"]
const APPUI := ["comete", "inhibitrice", "givre", "comete"]
var ville := CityState.new(Luma.campaign())
var essais := {}
var erreurs := 0

func _initialize() -> void:
	ville.restore(PackedStringArray(ville.sites.keys()))
	ville.research.restore_collection({}, null, PackedStringArray(Research.MODULES.keys()))
	for id in CityState.PLAYABLE_TOWERS:
		ville.factory[id] = CityState.UPGRADE_LIMITS.duplicate()
		ville.research.equipment[id] = PackedStringArray(Pilote.PIECES[id])
	for n in [22, 27, 29]:
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var niveau: LevelDefinition = scene.level
		var plateau: BoardLayout = scene.carte.layout()
		scene.free()
		var cas := {
			"temoin": _essai(niveau, plateau, BASE),
			"module": _essai(niveau, plateau, BASE, true),
			"renfort": _essai(niveau, plateau, BASE + ["sniper", "canon"]),
			"appui": _essai(niveau, plateau, APPUI),
		}
		print(n, "  ", cas)
		if cas.temoin.cout != cas.module.cout or cas.temoin.cout >= cas.renfort.cout:
			erreurs += 1
			push_error("Coûts des défenses incohérents")
		for approche in ["appui", "module", "renfort"]:
			if cas[approche].vie <= 0:
				erreurs += 1
				push_error("Floraison %d • %s" % [n, approche])
		if n == 29 and cas.temoin.vie > 0:
			erreurs += 1
			push_error("La défense témoin passe sans renfort ni réduction des soins")
		essais[str(n)] = cas
	var fichier := FileAccess.open("user://floraison.json", FileAccess.WRITE)
	fichier.store_string(JSON.stringify(essais))
	print(fichier.get_path_absolute())
	fichier.close()
	quit(int(erreurs > 0))

func _essai(niveau: LevelDefinition, plateau: BoardLayout, modeles: Array, blessure := false) -> Dictionary:
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(10000), ville)
	jeu.wave = niveau.waves.find_custom(func(v): return v.regen_percent > 0)
	assert(jeu.wave >= 0)
	var poses := []
	var ordre := Pilote.ordre_initial(jeu)
	for i in modeles.size():
		var j: int = ordre[i]
		var modele: String = modeles[i]
		var ok := jeu.build(j, modele)
		assert(ok)
		while Pilote.ameliorer(jeu, j):
			pass
		var tour := jeu.towers[j]
		assert(tour.level == 2 and tour.specialization)
		if blessure and ville.research.can_fit(modele, "M022"):
			var paire := tour.modules.duplicate()
			var index := paire.find("M003")
			assert(index >= 0)
			paire[index] = "M022"
			tour.custom_modules = paire
		poses.append([j + 1, modele, tour.modules])
	jeu.launch()
	for tick in 28800:
		jeu.step(GameSession.STEP)
		if jeu.state != "wave":
			break
	if jeu.state not in ["ready", "lost"]:
		erreurs += 1
		push_error("Floraison non résolue")
	return {"cout":jeu.tower_spending, "vie":jeu.life, "poses":poses}
