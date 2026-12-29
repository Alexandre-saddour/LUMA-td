extends SceneTree
## Mesures indépendantes de la défense, y compris au-delà du premier blocage.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dossier := "res://build/eval/" + (args[0] if args else "apres")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))
	var cartes := []
	var total := 0
	var ennemis := 0
	var origines := {}
	for n in range(1,31):
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var plateau: BoardLayout = scene.carte.layout()
		var niveau: LevelDefinition = scene.level
		scene.free()
		var vagues := []
		var livre := Bestiary.new(niveau)
		for espece in niveau.discoveries:
			origines[espece.id] = niveau.biome
		total += livre.gold
		ennemis += livre.total
		for definition in niveau.waves:
			var vague := WaveRun.new(definition)
			var groupes := []
			var especes := {}
			var invites := 0
			var biomes := {}
			var pv := 0
			for g in definition.groups:
				var nom := g.species.display_name
				var origine: String = origines[g.species.id]
				biomes[origine] = biomes.get(origine, 0) + g.count
				if origine != niveau.biome:
					invites += g.count
				especes[nom] = especes.get(nom,0) + g.count
				groupes.append([nom,g.count])
				pv += g.species.health_at(definition.power)*g.count
			var debut := 0
			var pic := 0
			for i in vague.scheduled:
				while vague._times[i] - vague._times[debut] >= 5:
					debut += 1
				pic = maxi(pic,i-debut+1)
			vagues.append({"titre":definition.title,"groupes":groupes,"especes":especes,"pv":pv,
				"invites":invites, "origines":biomes,
				"nombre":vague.scheduled,"pic":pic,"duree":definition.spawn_span,
				"prime":definition.reward,"armure":definition.armor,"elan":definition.momentum_armor,
				"soins":definition.regen_percent,"vitesse":definition.haste_percent,
				"voies":plateau.open_portals(vagues.size()+1)})
		var couverture := []
		var rayon := niveau.tower("luciole").ranks[0].radius
		for socle in plateau.slots:
			var distances := []
			for voie in plateau.routes:
				var metres := 0
				for d in range(0, ceili(voie.length), 8):
					if voie.distance(socle,voie.sample(d).origin) <= rayon:
						metres += 8
				distances.append(metres)
			couverture.append(distances)
		cartes.append({"n":n,"nom":niveau.title,"biome":niveau.biome,"vagues":vagues,
			"or":livre.gold,"nombre":livre.total,"couverture":couverture,
			"longueurs":plateau.routes.map(func(v): return roundi(v.length))})
		print("%02d • %d ennemis • %d or" % [n, livre.total, livre.gold])
	var catalogue := {}
	var ville := CityState.new(Luma.campaign())
	for id in ville.sites:
		catalogue[id] = ville.sites[id].name
	var modeles := {}
	ville.unlock_all()
	for definition in preload("res://content/levels/jardin.tres").towers:
		var cout := 0
		var donnees := []
		var tour := TowerState.new(0, Vector2.ZERO, definition, ville)
		for i in definition.ranks.size():
			tour.level = i
			var r := definition.ranks[i]
			cout += r.cost
			var rayon := tour.normal_radius
			donnees.append([cout,r.damage,r.period,null if is_inf(r.radius) else r.radius,ville.damage(definition,i),
				ville.firing_period(definition,i),null if is_inf(rayon) else rayon, r.blast, tour.blast_radius])
		modeles[definition.id] = donnees
		catalogue[definition.id] = definition.display_name
	for famille in [Research.TECH, Research.GEN, Research.MODULES]:
		for id in famille:
			catalogue[id] = famille[id].name
	var couts := {"luciole": 0}
	couts.merge(CityState.MODEL_COST)
	var file := FileAccess.open(dossier.path_join("calendrier.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"cartes":cartes,"catalogue":catalogue,"modeles":modeles,
		"skins":SkinCollection.PRICES, "deblocages":couts, "lieux":ville.sites.size(),
		"constellations":Research.CONSTELLATIONS, "variantes":preload("res://tests/support/variantes.gd").BASE,
		"profils":preload("res://tests/support/joueur.gd").PROFILS}))
	file.close()
	print("%d ennemis • %d or" % [ennemis,total])
	quit()
