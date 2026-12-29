extends SceneTree
## godot --headless --script res://tests/support/releve.gd -- quatuor
## Le fichier JSON contient les dépenses réelles, les tours et les socles à
## chaque lancement. Les pertes annulées ne modifient pas le relevé.

const Parcours := preload("res://tests/support/parcours.gd")

func historique(ville: CityState) -> Dictionary:
	var r := ville.research
	var suivis := {"ville": {}, "technologies": {}, "genetique": {}, "modules": {}, "modeles": {}, "usine": {}}
	for id in ville.built:
		suivis.ville[ville.sites[id].name] = ville.sites[id].coutOr
	for centrale in ["technologies", "genetique", "modules"]:
		var ids = {"technologies":r.learned,"genetique":r.studies,"modules":r.modules}[centrale]
		for id in ids:
			var prix = Research.entry(id)
			suivis[centrale][prix.name] = prix.gold
	if r.active_study:
		var etude: Dictionary = Research.GEN[r.active_study]
		suivis.genetique[etude.name] = etude.gold
	for id in ville.factory:
		var titre = Research.TOWERS[id].name
		if id != "luciole":
			suivis.modeles[titre] = CityState.MODEL_COST[id]
		for bonus in ville.factory[id]:
			var libelle = {"speed":"Cadence", "range":"Portée", "specialization":"Spécialisations", "modules":"Modules"}[bonus]
			for i in ville.factory[id][bonus]:
				suivis.usine["%s · %s %d" % [titre, libelle, i + 1]] = CityState.UPGRADE_COST[bonus][i]
	return suivis

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[0] if args else "parfait"
	if mode not in ["parfait", "tactique", "mixte", "fortune", "quatuor", "prodigue", "sans"]:
		push_error("Profil inconnu")
		quit(1)
		return
	var s := Luma.new_session()
	var joueur := Parcours.new(mode)
	s.profile.wallet = GoldWallet.new(0)
	var niveaux := []
	for n in range(1, 31):
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var level: LevelDefinition = scene.level
		s.start(level, scene.carte.layout())
		scene.free()
		var avant := historique(s.city)
		var total := {"pose":0, "rang":0, "revendu":0}
		var paye := {}
		var g := s.game
		g.events.built.connect(func(t):
			total.pose += t.paid
			paye[t.slot] = t.paid)
		g.events.upgraded.connect(func(t):
			total.rang += t.paid - paye[t.slot]
			paye[t.slot] = t.paid)
		g.events.sold.connect(func(_t, montant):
			total.revendu += montant)
		var passages := []
		var frappes := {}
		var poses := {}
		var defense := []
		var montage := {}
		g.events.built.connect(func(t):
			var id: String = t.definition.id
			poses[id] = poses.get(id, 0) + 1)
		g.events.fired.connect(func(t, _victime):
			var id: String = t.definition.id
			frappes[id] = frappes.get(id, 0) + 1
			montage[id] = t.fitted.duplicate())
		var noter := func(_numero):
			var tours := []
			for t in g.towers:
				if t:
					tours.append([t.slot + 1, t.definition.id, t.level + 1, t.paid, t.fitted.duplicate()])
			defense.append([g.life, tours])
			passages.append([g.gold, total.pose, total.rang, total.revendu])
		g.events.launched.connect(noter)
		var succes := joueur.play(s)
		g.events.launched.disconnect(noter)
		assert(total.pose + total.rang - total.revendu == joueur.defense)
		if not succes:
			assert(g.state == "lost" and s.wallet.balance == joueur.initial)
			break
		var acquisitions := historique(s.city)
		var prix := 0
		for famille in acquisitions:
			for id in avant[famille]:
				acquisitions[famille].erase(id)
			for id in acquisitions[famille]:
				prix += acquisitions[famille][id]
		assert(prix == joueur.purchases, "Coût des achats")
		var primes := 0
		for i in g.waves.size():
			var vague := g.waves[i]
			var prime := vague.definition.reward if vague.kills else 0
			primes += prime
			passages[i].append_array([vague.income, vague.city_income, prime])
		niveaux.append({"n":n,"nom":level.title,"biome":level.biome,"depart":joueur.initial,"gains":joueur.earned,
			"ville":joueur.bonus,"primes":primes, "enJeu":joueur.defense,"horsJeu":prix,"fin":g.gold,"vie":g.life,
			"defense":defense, "passages":passages, "frappes":frappes, "poses":poses,"montage":montage, "achats":acquisitions, "tours":total})
	var fichier := FileAccess.open("user://releve-%s.json" % mode, FileAccess.WRITE)
	fichier.store_string(JSON.stringify(niveaux))
	print(fichier.get_path_absolute())
	fichier.close()
	quit()
