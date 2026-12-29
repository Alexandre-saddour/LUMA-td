extends SceneTree
## Mesure marginale des neuf modèles. Réserves de test uniquement ici.
## godot --headless --script res://tests/support/arsenal.gd -- apres [indice pas]
const Joueur := preload("res://tests/support/joueur.gd")
const CAS := [[3,12],[6,8],[9,11],[14,11],[20,15],[23,10],[26,6],[28,10],[29,10],[30,15]]
var plateau: BoardLayout
var niveau: LevelDefinition
var numero: int
var appuis: Array
var cible: int
var erreurs := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dossier := "res://build/eval/" + (args[0] if args else "apres")
	var debut := int(args[1]) if args.size() > 1 else 0
	var pas := int(args[2]) if args.size() > 2 else 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dossier))
	for i in range(debut, CAS.size(), pas):
		var n: int = CAS[i][0]
		var autre := _preparer(i)
		var mesures := {"n":n,"v":numero,"socle":cible+1,"autre":autre+1,"appuis":appuis.size(),
			"vide":_mesure(""),"tours":{}}
		for id in CityState.PLAYABLE_TOWERS:
			mesures.tours[id] = [_mesure(id,false,false), _mesure(id,false), _mesure(id),
				_mesure(id,true,true,Joueur.MONTAGES[id])]
		mesures.alternateur = _mesure("luciole",true,true,["M013",""])
		mesures.ricochet = _mesure("luciole",true,true,["M025",""])
		cible = autre
		mesures.deplace = _mesure("luciole",true,true,Joueur.MONTAGES.luciole)
		var fichier := FileAccess.open(dossier.path_join("arsenal-%02d.json"%n), FileAccess.WRITE)
		fichier.store_string(JSON.stringify(mesures))
		fichier.close()
		print("Carte %d · vague %d · 40 combats · %d erreur(s)" % [n,numero,erreurs])
	quit(int(erreurs > 0))

## Socle et appuis communs aux mesures du catalogue et aux essais d’Artillerie.
func _preparer(i: int) -> int:
	var n: int = CAS[i][0]
	numero = CAS[i][1]
	var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
	plateau = scene.carte.layout()
	niveau = scene.level
	scene.free()
	var secteurs := Joueur.secteurs(plateau)
	cible = secteurs[0][0]
	appuis = []
	for voie in secteurs:
		var libres: Array = voie.filter(func(k): return k != cible and k not in appuis)
		appuis.append(libres[0])
	# Même défense de soutien, y compris pour le test de déplacement.
	var libres: Array = secteurs[0].filter(func(k): return k != cible and k not in appuis)
	return libres[libres.size()/2]

func _poser(jeu: Simulation, j: int, modele: String, rang: int, specialise := false, branche := "") -> void:
	if not jeu.build(j,modele):
		push_error("Pose refusée " + modele)
		erreurs += 1
		return
	for i in range(1, rang):
		if not jeu.improve(j):
			push_error("Amélioration refusée " + modele)
			erreurs += 1
			return
	if specialise:
		var options := jeu.towers[j].specialization_choices
		if not branche and options:
			branche = TowerRank.INVERSION if TowerRank.INVERSION in options else options[0]
		if not branche or not jeu.improve(j,branche):
			push_error("Spécialisation refusée " + modele)
			erreurs += 1

func _mesure(modele: String, specialise := true, usine := true, modules := [], branche := "") -> Dictionary:
	var ville := CityState.new(Luma.campaign())
	ville.unlock_all()
	if not usine:
		ville.factory[modele] = {}
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(50000), ville)
	jeu.life = 10000
	jeu.wave = numero - 1
	# Un canon par voie. Les appuis gardent leur Usine même si le modèle
	# mesuré est aussi un canon, grâce à une ville distincte pour les appuis.
	var soutien := CityState.new(Luma.campaign())
	soutien.unlock_all()
	for j in appuis:
		jeu.towers[j] = TowerState.new(j, plateau.slots[j], niveau.tower("canon"), soutien)
		for i in (2 if niveau.number < 20 else 3):
			if not Joueur.ameliorer(jeu,j):
				push_error("Rang d’appui refusé")
				erreurs += 1
	var bilan := {"cout":0,"pv":0,"score":0.0,"tirs":0,"degats":0,"exces":0,"modules":modules}
	if modele:
		_poser(jeu, cible, modele, 3, specialise, branche)
		var tour := jeu.towers[cible]
		bilan.cout = tour.paid
		if modules:
			for id in modules:
				if id and not ville.research.can_fit(modele,id):
					erreurs += 1
					push_error("Montage incompatible " + modele + " " + id)
			tour.custom_modules = PackedStringArray(modules)
	jeu.events.spawned.connect(func(m):
		if not m.summoned and not m.twin:
			bilan.pv += m.max_hp)
	jeu.events.killed.connect(func(m):
		if not m.summoned and not m.twin:
			bilan.score += m.max_hp * (1.0 - clampf(m.distance / m.route.length, 0, 1)))
	jeu.events.fired.connect(func(t, _m):
		if t.slot == cible:
			bilan.tirs += 1)
	jeu.events.damaged.connect(func(t, _m, brut, utile):
		if t and t.slot == cible:
			bilan.degats += utile
			bilan.exces += brut - utile)
	jeu.launch()
	for tick in 28800:
		jeu.step(GameSession.STEP)
		if jeu.state != "wave":
			break
	if jeu.state == "wave" or bilan.pv == 0:
		push_error("Vague non résolue")
		erreurs += 1
	bilan.score = snappedf(100.0 * bilan.score / maxi(1,bilan.pv),.001)
	bilan.pertes = 10000 - jeu.life
	return bilan
