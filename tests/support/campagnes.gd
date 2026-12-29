extends SceneTree
## godot --headless --script res://tests/support/campagnes.gd -- apres mixte
## Une ligne JSON par tentative, y compris les défaites annulées par le jeu.
const Joueur := preload("res://tests/support/joueur.gd")
const Variante := preload("res://tests/support/variantes.gd")
var joueur: Joueur
var permanents := 0
var vague: Dictionary
var passages: Array
var jeu: Simulation
var pose := 0
var rang := 0
var reprise := 0
var prix := {}
var depart := 0.0
var maxi := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dossier := "res://build/eval/" + (args[0] if args else "apres")
	var profils := Array(args.slice(1)) if args.size() > 1 else Joueur.PROFILS.keys()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))
	for id in profils:
		if id not in Joueur.PROFILS and id not in Variante.BASE:
			push_error("Profil inconnu " + id)
			quit(1)
			return
		_jouer(id, dossier)
	quit()

func _jouer(id: String, dossier: String) -> void:
	var sortie := FileAccess.open(dossier.path_join(id + ".jsonl"), FileAccess.WRITE)
	joueur = Variante.new(id) if id in Variante.BASE else Joueur.new(id)
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(0)
	s.profile.prologue = "intro"
	s.skip_story = true
	for n in range(1,31):
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var board: BoardLayout = scene.carte.layout()
		var level: LevelDefinition = scene.level
		scene.free()
		var secteurs := Joueur.secteurs(board)
		var gagne := false
		for e in joueur.regles[5]:
			s.start(level, board)
			jeu = s.game
			_observer()
			gagne = joueur.tentative(s, secteurs, e)
			_fin()
			assert(jeu.tower_spending == pose + rang - reprise)
			var r := s.city.research
			var bilan := {"n":n,"nom":level.title,"biome":level.biome,"essai":e+1,
				"vie":jeu.life,"depart":joueur.initial,"fin":jeu.gold,"gains":joueur.earned,
				"ville":joueur.bonus,"defense":jeu.tower_spending,"achats":joueur.purchases,
				"pose":pose,"rang":rang,"revente":reprise,"lieux":s.city.built.size(),
				"rente":s.city.income_per_wave,"tech":r.learned.size(),"etudes":r.studies.size(),
				"modules":r.modules.size(),"usine":s.city.factory,"erreurs":joueur.erreurs,
				"panier":joueur.achats,"vagues":passages,"socles":jeu.towers.size(),
				"echec":jeu.last_leak.id if jeu.last_leak else ""}
			sortie.store_line(JSON.stringify(bilan))
			sortie.flush()
			print("%s %02d.%d V%d • %d cœurs • %d or +%d -%d -%d → %d • %d lieux • %s" % [
				id,n,e+1,jeu.wave,jeu.life,joueur.initial,joueur.earned,jeu.tower_spending,
				joueur.purchases,jeu.gold,bilan.lieux,bilan.echec])
			if gagne:
				break
		if not gagne:
			break
	sortie.close()

func _observer() -> void:
	passages = []
	prix = {}
	pose = 0
	rang = 0
	reprise = 0
	jeu.events.built.connect(func(t):
		pose += t.paid
		prix[t.slot] = t.paid)
	jeu.events.upgraded.connect(func(t):
		rang += t.paid - prix[t.slot]
		prix[t.slot] = t.paid)
	jeu.events.sold.connect(func(_t, or_rendu): reprise += or_rendu)
	jeu.events.launched.connect(_debut)
	jeu.events.fired.connect(func(t, _m): vague.tours[str(t.slot+1)][5] += 1)
	jeu.events.damaged.connect(_impact)
	jeu.events.spawned.connect(_apparition)
	jeu.events.killed.connect(func(m):
		vague.trajet = maxf(vague.trajet, m.distance/m.route.length)
		vague.butin += m.loot
		vague.restitue += m.stolen)
	jeu.events.robbed.connect(func(m): vague.vol += m.stolen)
	jeu.events.leaked.connect(func(m):
		var id: String = m.species.id
		vague.fuites[id] = vague.fuites.get(id, 0) + 1)

func _debut(numero: int) -> void:
	if numero > 1:
		_fin()
	depart = jeu.time
	var spec := jeu.current_wave.definition
	vague = {"titre":spec.title,"or":jeu.gold,"vie":jeu.life,"depense":jeu.tower_spending,
		"portails":jeu.open_portals,"degats":0,"soins":0,"exces":0,"butin":0,"vol":0,
		"restitue":0,"trajet":0.0,"pic":0,"tours":{},"fuites":{},"pv":0,"pvRenforts":0}
	if numero > 1 and joueur.purchases != permanents:
		vague.investi = joueur.purchases - permanents
	permanents = joueur.purchases
	for t in jeu.towers:
		if t:
			vague.tours[str(t.slot+1)] = [t.definition.id,t.level+1,t.paid,t.specialization,t.fitted.duplicate(),0,0]
	passages.append(vague)

func _apparition(m: MobState) -> void:
	if not m.twin:
		if m.summoned:
			vague.pvRenforts += m.max_hp
		else:
			vague.pv += m.max_hp
	m.healed.connect(func(montant, _reduit, _temps): vague.soins += montant)
	vague.pic = maxi(vague.pic, jeu.mobs.size())

func _impact(source: TowerState, _mob: MobState, puissance: int, effectif: int) -> void:
	vague.degats += effectif
	vague.exces += puissance - effectif
	if source:
		vague.tours[str(source.slot+1)][6] += effectif

func _fin() -> void:
	var w := jeu.waves[passages.size()-1]
	var gagne := jeu.state != "lost"
	vague.trajet = roundi(100 * vague.trajet)
	vague.secondes = snappedf(jeu.time - depart, .01)
	vague.gains = w.income
	vague.ville = w.city_income
	vague.prime = w.definition.reward if gagne and w.kills > 0 else 0
	vague.morts = w.kills
	vague.renforts = w.reinforcements
	vague.reste = jeu.life
	assert(w.income == vague.butin + vague.prime + vague.ville - vague.vol + vague.restitue)
