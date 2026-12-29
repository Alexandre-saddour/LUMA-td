extends "res://tests/support/arsenal.gd"
## Comparaison appariée de tous les modules du catalogue.
## godot --headless --script res://tests/support/classement.gd -- passe2 [indice pas]
# Nom, puissance, durée, armure, régénération, hâte, espèces, appuis, éventuel délai initial.
const SERIES := [
	["Colonne espacée", 19, 15, 0, 0, 0, [["pom", 5], ["meduse", 5]], []],
	["Ruée", 16, 5, 0, 0, 60, [["filou", 10], ["vifollet", 10]], ["luciole"]],
	["Carapaces blindées", 14, 11, 24, 0, 0, [["carapace", 8]], ["canon", "givre"]],
	["Floraison", 14, 10, 0, 18, 0, [["meduse", 7], ["sablot", 6]], ["luciole", "comete"]],
	["Champs protecteurs", 16, 6, 0, 0, 0, [["boreole", 3], ["pom", 9], ["boreole", 3]], ["canon", "comete"]],
	["Tirs croisés", 30, 8, 0, 0, 35, [["vifollet", 6], ["meduse", 10]], ["givre", "comete", "luciole", "canon"]],
	["Approche tardive", 25, 6, 0, 0, 15, [["pom", 4], ["vifollet", 5]], [], 10.0],
	["Mycélios et sa garde", 22, 6, 0, 0, 0, [["carapace", 2], ["mycelios", 1], ["meduse", 4]], ["comete", "givre"]],
]
var cache := {}
var ville := CityState.new(Luma.campaign())

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + (args[0] if args else "passe2")
	var debut := int(args[1]) if args.size() > 1 else 0
	var pas := int(args[2]) if args.size() > 2 else 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	ville.unlock_all()
	ville.skins.unlock_all()
	for modele in CityState.PLAYABLE_TOWERS:
		ville.skins.toggle(modele + "_A")
	plateau = BoardLayout.new(GroundPath.new(PackedVector2Array([
		Vector2(60,360),Vector2(1060,360),Vector2(1210,485),
		Vector2(1060,610),Vector2(360,610),Vector2(160,750)]),.8))
	for p: Vector2 in [Vector2(790,480), Vector2(940,500), Vector2(620,485),
			Vector2(1070,735), Vector2(515,720)]:
		plateau.add_slot(p)
	for i in range(debut, SERIES.size(), pas):
		var cas: Array = SERIES[i]
		niveau = LevelDefinition.new()
		niveau.towers = preload("res://content/levels/jardin.tres").towers
		var vague := WaveDefinition.new()
		vague.power = cas[1]
		vague.spawn_span = cas[2]
		vague.armor = cas[3]
		vague.regen_percent = cas[4]
		vague.haste_percent = cas[5]
		if cas.size() > 8:
			vague.first_spawn = cas[8]
		for groupe in cas[6]:
			var g := SpawnGroup.new()
			g.species = Luma.campaign().species[groupe[0]]
			g.count = groupe[1]
			vague.groups.append(g)
		niveau.waves = [vague]
		appuis = cas[7]
		cache.clear()
		var resultats := {"cas":cas, "essais":{}}
		if i == 0:
			resultats.catalogue = Research.MODULES
			resultats.remises = _remises()
		for piece in Research.MODULES:
			if piece == "M102":
				continue
			var tests := {}
			for id in Research.MODULES[piece].towers:
				var paire := "M001" if piece in ["M080", "M083"] and ville.research.can_fit(id,"M001") else ""
				assert(ville.research.can_fit(id,piece))
				tests[id] = [_essai(id,paire,""), _essai(id,paire,piece), paire]
			resultats.essais[piece] = tests
		resultats.combats = cache.size()
		var f := FileAccess.open(dir.path_join("modules-%d.json" % i), FileAccess.WRITE)
		f.store_string(JSON.stringify(resultats))
		f.close()
		print("%s · %d combats · %d erreur(s)" % [cas[0],cache.size(),erreurs])
	quit(int(erreurs > 0))

func _remises() -> Dictionary:
	var prix := {}
	for id in Research.MODULES.M102.towers:
		ville.research.equipment[id] = PackedStringArray(["M102",""])
		var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(50000), ville)
		_poser(jeu,0,id,1)
		_poser(jeu,1,id,1)
		prix[id] = []
		for etape in ["niveau 2", "niveau 3", "spécialisation"]:
			prix[id].append([jeu.towers[0].upgrade_cost, jeu.towers[1].upgrade_cost])
			for socle in [0, 1]:
				if not Joueur.ameliorer(jeu, socle):
					push_error("Amélioration refusée %s · %s" % [id, etape])
					erreurs += 1
		ville.research.equipment.erase(id)
	return prix

func _essai(id: String, paire: String, piece: String) -> Array:
	var cle := id + paire + piece
	if cle in cache:
		return cache[cle]
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(50000), ville)
	jeu.life = 10000
	_poser(jeu,0,id,3,true)
	jeu.towers[0].custom_modules = PackedStringArray([paire,piece])
	for j in appuis.size():
		_poser(jeu,j+1,appuis[j],3)
	var b := {"pv":0,"degats":0,"soins":0,"avance":0.0,"tirs":0,"signaux":0,"cible":-1}
	var retours := {}
	# Simulation remet les PV à zéro avant le signal de fuite. Comptabiliser
	# les dégâts plafonnés, puis retrancher les soins réellement reçus.
	jeu.events.spawned.connect(func(m):
		b.pv += m.max_hp
		m.healed.connect(func(soin,_reduit,_temps): b.soins += soin))
	jeu.events.damaged.connect(func(t,m,_brut,utile):
		b.degats += utile
		if t and t.slot == 0:
			b.cible = m.id)
	# Les passifs ne signalent pas forcément leur effet. Pour Déjà-vu, le
	# signal suit immédiatement l'impact sur la cible revenue à portée.
	jeu.events.module_triggered.connect(func(t,code,_point,_origine,_rayon):
		if t and t.slot == 0 and code == piece:
			b.signaux += 1
			if code == "M035":
				assert(b.cible >= 0)
				retours[b.cible] = retours.get(b.cible, 0) + 1)
	jeu.events.killed.connect(func(m):
		b.avance += m.max_hp * (1.0 - clampf(m.distance / m.route.length,0,1)))
	jeu.events.fired.connect(func(t,_m):
		if t.slot == 0:
			b.tirs += 1)
	jeu.launch()
	for tick in 7200:
		jeu.step(GameSession.STEP)
		if jeu.state != "wave":
			break
	assert(jeu.state == "won" and b.pv > 0 and b.tirs > 0)
	# PV arrêtés (crédit partiel aux fuites blessées) et éliminations précoces.
	var score: float = 70.0 * (b.degats - b.soins) / b.pv + 30.0 * b.avance/b.pv
	cache[cle] = [snappedf(score,.001), 10000-jeu.life, b.tirs, b.signaux, retours.size()]
	return cache[cle]
