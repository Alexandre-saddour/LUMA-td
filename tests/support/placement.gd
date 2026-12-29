extends SceneTree
## Rejoue la dernière carte à partir du livre de comptes du spécialiste, à sa deuxième tentative.
## Seul le socle de la Luciole n°7 change, dès sa construction.
const Joueur := preload("res://tests/support/joueur.gd")
const CANDIDATS := [7,10,24,26,30,50,52]
var plan: Dictionary
var carte: BoardLayout
var niveau: LevelDefinition
var erreurs := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + (args[0] if args else "passe2")
	var fichier := FileAccess.open(dir.path_join("specialiste.jsonl"),FileAccess.READ)
	var recherches := PackedStringArray()
	var modules := PackedStringArray()
	var lieux := PackedStringArray([CityState.LIGHTHOUSE])
	while fichier.get_position() < fichier.get_length():
		plan = JSON.parse_string(fichier.get_line())
		if plan.n == 30 and plan.essai == 2:
			break
		if plan.vie == 0:
			continue
		for achat in plan.panier:
			match achat[0]:
				"lieu": lieux.append(achat[1])
				"tech": recherches.append(achat[1])
				"module": modules.append(achat[1])
	fichier.close()
	if plan.n != 30 or plan.essai != 2 or plan.panier or plan.vagues.size() != 15:
		push_error("Essai de référence différent, vérifier le plan de pose")
		quit(1)
		return
	var scene := preload("res://scenes/porte.tscn").instantiate()
	carte = scene.layout()
	niveau = preload("res://content/levels/porte.tres")
	scene.free()
	for id in plan.usine:
		for stat in plan.usine[id]:
			plan.usine[id][stat] = int(plan.usine[id][stat])
	var secteurs := Joueur.secteurs(carte)
	var debut := int(args[1]) if args.size() > 1 else 0
	var pas := int(args[2]) if args.size() > 2 else 1
	for i in range(debut, CANDIDATS.size(), pas):
		var ville := CityState.new(Luma.campaign())
		ville.research.modules = modules.duplicate()
		ville.restore(lieux, null, plan.usine, recherches)
		assert(ville.factory == plan.usine)
		for tour in plan.vagues.back().tours.values():
			var paire := PackedStringArray(tour[4])
			for id in paire:
				assert(ville.research.can_fit(tour[0],id))
			if paire:
				ville.research.equipment[tour[0]] = paire
		assert(ville.built.size() == plan.lieux and ville.income_per_wave == plan.rente)
		var bilan := _essai(ville, secteurs, CANDIDATS[i])
		print(bilan)
		var sortie := FileAccess.open(dir.path_join("position-%02d.json"%CANDIDATS[i]), FileAccess.WRITE)
		sortie.store_string(JSON.stringify(bilan))
		sortie.close()
	quit(int(erreurs > 0))

func _essai(ville: CityState, secteurs: Array, socle: int) -> Dictionary:
	var s := Luma.new_session()
	s.profile.city = ville
	s.profile.wallet = GoldWallet.new(int(plan.depart))
	s.skip_story = true
	s.start(niveau, carte)
	var g := s.game
	var j := Joueur.new("specialiste")
	j.n = niveau.number
	j.essai = int(plan.essai)-1
	j.ceiling = roundi(Joueur.DEPENSE[j.n-1] * (j.regles[1] * .01 + .22 * j.essai))
	j._plan(s, secteurs)
	assert(socle == 7 or str(socle) not in plan.vagues.back().tours)
	j.placement[j.placement.find(6)] = socle-1
	var bilan := {"socle":socle, "degats":0, "boss":0, "pvBoss":0, "pertes":0}
	g.events.damaged.connect(func(t,m,_brut,utile):
		if m.species.boss:
			bilan.pvBoss = m.hp
		if t and t.slot == socle-1:
			bilan.degats += utile
			if m.species.boss:
				bilan.boss += utile)
	# Un autre emplacement peut changer les fuites et donc le butin.
	# La dépense doit rester identique et le solde refléter les gains réels.
	var recettes := 0
	for i in g.waves.size():
		j._defendre(s,i)
		if g.gold != int(plan.depart) + recettes - g.tower_spending or g.tower_spending != plan.vagues[i].depense:
			push_error("Dépense divergente · V%d · socle %d · or %d · tours %d" % [i+1, socle, g.gold, g.tower_spending])
			erreurs += 1
		if socle == 7:
			assert(g.gold == plan.vagues[i].or)
		bilan.ecart = g.gold - int(plan.vagues[i].or)
		var prevues: Dictionary = plan.vagues[i].tours
		for cle in prevues:
			var indice := socle-1 if cle == "7" else int(cle)-1
			var tour := g.towers[indice]
			assert(tour and tour.definition.id == prevues[cle][0] and tour.level+1 == prevues[cle][1]
					and tour.specialization == prevues[cle][3])
		s.launch()
		for tick in 28800:
			g.step(GameSession.STEP)
			if g.state != "wave":
				break
		assert(g.state != "wave")
		if g.state == "lost":
			break
		recettes += g.current_wave.income
	bilan.pertes = 12-g.life
	bilan.vague = g.wave
	bilan.defense = g.tower_spending
	bilan.solde = g.gold
	bilan.victoire = g.state == "won"
	return bilan
