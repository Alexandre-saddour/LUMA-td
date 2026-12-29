extends SceneTree
## Contrôle de la clairière sans crédit ni amélioration de test. Chaque série
## rejoue les cartes précédentes, puis essaie des paires sur toute la carte.
const Joueur := preload("res://tests/support/joueur.gd")
const SOCLES := [1, 3, 5, 7, 11, 15, 17]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + args[0]
	var index := int(args[1]) if args.size() > 1 else 0
	var pas := int(args[2]) if args.size() > 2 else 1
	var batterie := args.size() > 3 and args[3] == "batterie"
	var bombardement := batterie or (args.size() > 3 and args[3] == "artillerie")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(0)
	s.profile.prologue = "intro"
	s.skip_story = true
	var joueur := Joueur.new("reference")
	var entree := []
	for n in range(1, 6):
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var carte: BoardLayout = scene.carte.layout()
		s.start(scene.level, carte)
		scene.free()
		if not joueur.tentative(s, Joueur.secteurs(carte), 0):
			push_error("La référence s’arrête avant la clairière, carte %d" % n)
			quit(1)
			return
		entree.append(s.game.gold)
	var niveau := preload("res://scenes/niveau_06.tscn").instantiate()
	var plateau: BoardLayout = niveau.carte.layout()
	s.start(niveau.level, plateau)
	niveau.free()
	joueur.n = s.game.level.number
	joueur.achats = []
	if bombardement:
		s.menu("city")
		var plan := ["port-14","CHI_01","artillerie","artillerie specialization 1",
				"artillerie speed 1","artillerie speed 2"]
		plan += ["artillerie speed 3"] if batterie else ["luciole modules 2","M025","artillerie range 1"]
		for achat in plan:
			if not joueur._payer(s, achat, 0):
				push_error("Préparation impossible · " + achat)
				quit(1)
				return
		if not batterie:
			s.menu("workshop")
			s.equip_module("luciole", 1, "M025")
			s.back()
		s.back()
	else:
		joueur._investir(s, 760)
	var or_initial := s.game.gold
	var colonnes := []
	if batterie:
		colonnes.append([7, 11])
	elif bombardement:
		for a in SOCLES:
			colonnes.append([a, 11 if a != 11 else 7])
	else:
		for a in SOCLES:
			for b in SOCLES:
				if a < b:
					colonnes.append([a, b])
	for i in range(index, colonnes.size(), pas):
		# La copie utilise les achats, les modules, les cœurs et l'or de la partie.
		# Chaque défense commence avant la première vague sur le même état.
		var g := Simulation.new(s.game.level, plateau, s.campaign, GoldWallet.new(or_initial), s.city)
		var modeles := ["luciole", "luciole"]
		if bombardement:
			modeles = ["artillerie" if batterie else "luciole", "artillerie"]
		var resultat := {"socles":colonnes[i], "entree":entree, "or":or_initial,
			"modeles":modeles, "achats":joueur.achats, "rangs":[],
			"usine":s.city.factory, "paire":s.city.research.loadout("luciole"),
			"vies":[], "cout":0, "degats":0, "fuites":{}}
		g.events.damaged.connect(func(_t,_m,_p,d): resultat.degats += d)
		g.events.leaked.connect(func(m):
			resultat.fuites[m.species.id] = resultat.fuites.get(m.species.id, 0) + 1)
		for k in modeles.size():
			if not g.build(colonnes[i][k] - 1, modeles[k]):
				push_error("Pose impossible avec l’or de départ")
				quit(1)
				return
		for vague in g.waves.size():
			for j in colonnes[i]:
				var tour := g.towers[j - 1]
				while (tour.next_rank or tour.can_specialize) and tour.upgrade_cost <= g.gold:
					if not Joueur.ameliorer(g, j - 1):
						push_error("Amélioration refusée")
						quit(1)
						return
			g.launch()
			for tick in 28800:
				g.step(GameSession.STEP)
				if g.state != "wave":
					break
			assert(g.state != "wave")
			resultat.vies.append(g.life)
			if g.state == "lost":
				break
		resultat.cout = g.tower_spending
		resultat.victoire = g.state == "won"
		for j in colonnes[i]:
			resultat.rangs.append(g.towers[j - 1].level + 1)
		print(resultat)
		var prefixe := "bombardement" if bombardement else "clairiere"
		var numero := i + int(bombardement and not batterie)
		var f := FileAccess.open(dir.path_join("%s-%02d.json" % [prefixe,numero]), FileAccess.WRITE)
		f.store_string(JSON.stringify(resultat))
		f.close()
	quit()
