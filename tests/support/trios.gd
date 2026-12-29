extends SceneTree
## godot --headless --script res://tests/support/trios.gd [-- indice nombre]
## On favorise les trios : atelier complet, changement de formation et 12 cœurs
## neufs à chaque épreuve. Ajouter « libre » après les deux indices pour
## remplir tous les socles au rang 3 spécialisé avec les trios comprenant Luciole.
const Pilote := preload("res://tests/support/parcours.gd")
const TESTS := [[28,10,4100], [29,10,4400], [26,9,3700], [30,12,5350]]
const ORDRES := [[0,1,2], [1,2,0], [2,0,1], [0,2,1], [2,1,0], [1,0,2]]
const MODULES := {
	"luciole":["M013","M025"], "canon":["M013","M003"], "sniper":["M013","M003"],
	"railgun":["M007","M025"], "givre":["M089","M094"],
	"comete":["M007","M029"], "artillerie":["M029","M030"], "iem":["M094","M089"],
	"inhibitrice":["M089","M094"]
}
var ville := CityState.new(Luma.campaign())
var cartes := {}
var erreurs := 0
var libre := false
var cache := {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	libre = "libre" in args
	var debut := int(args[0]) if args.size() else 0
	var pas := int(args[1]) if args.size()>1 else 1
	assert(pas > 0 and debut >= 0)
	ville.restore(PackedStringArray(ville.sites.keys()))
	ville.research.restore_collection({}, null, PackedStringArray(Research.MODULES.keys()))
	for id in MODULES:
		ville.factory[id] = CityState.UPGRADE_LIMITS.duplicate()
		ville.research.equipment[id] = PackedStringArray(MODULES[id])
		for piece in MODULES[id]:
			assert(ville.research.can_fit(id,piece))
	for cas in TESTS:
		var scene = load("res://scenes/niveau_%02d.tscn" % cas[0]).instantiate()
		cartes[cas[0]] = [scene.level,scene.carte.layout()]
		scene.free()
	var ids := CityState.PLAYABLE_TOWERS
	var groupes := []
	for i in ids.size():
		for j in range(i+1,ids.size()):
			for k in range(j+1,ids.size()):
				groupes.append([ids[i],ids[j],ids[k]])
	var result := []
	for index in range(debut,groupes.size(),pas):
		var trio: Array = groupes[index]
		# Après un départ avec Luciole, un trio sans elle implique déjà quatre modèles.
		if libre and "luciole" not in trio:
			continue
		var parcours := []
		for cas in TESTS:
			var pertes := []
			var ordres := ORDRES.duplicate()
			if libre and cas[0] == 26:
				# Essayer aussi une défense spécialisée avec une partie de l’arsenal.
				for a in 3:
					ordres.append([a])
					for b in 3:
						if b != a:
							ordres.append_array([[a,b], [a,a,b], [a,b,a], [b,a,a]])
			for ordre in ordres:
				var choix: Array = ordre.map(func(i): return trio[i])
				pertes.append(_essai(cas,choix))
				if pertes.back()<12:
					break
			parcours.append(pertes)
			if pertes.min()>=12:
				break
		result.append([trio,parcours])
		print(",".join(trio), " ", parcours)
	var fichier := FileAccess.open("user://trios-%s%d.json" % ["libre-" if libre else "", debut], FileAccess.WRITE)
	fichier.store_string(JSON.stringify({"tests":TESTS,"trios":result,"modules":MODULES,"libre":libre}))
	print(fichier.get_path_absolute())
	fichier.close()
	quit(int(erreurs>0))

func _essai(cas: Array, choix: Array) -> int:
	# Les mêmes duos et modèles seuls reviennent dans plusieurs trios.
	var cle := str(cas[0]) + "|" + ",".join(choix)
	if cle not in cache:
		cache[cle] = _jouer(cas, choix)
	return cache[cle]

func _jouer(cas: Array, choix: Array) -> int:
	var n: int = cas[0]
	var jeu := Simulation.new(cartes[n][0], cartes[n][1], Luma.campaign(), GoldWallet.new(20000 if libre else cas[2]), ville)
	jeu.wave = cas[1]-1
	var ordre := Pilote.ordre_initial(jeu)
	if libre:
		for j in jeu.board.slots.size():
			if j not in ordre:
				ordre.append(j)
	for i in ordre.size():
		var emplacement: int = ordre[i]
		var modele: String = choix[i % choix.size()]
		if not jeu.build(emplacement,modele):
			break
		while Pilote.ameliorer(jeu, emplacement):
			pass
	if libre:
		for tour in jeu.towers:
			assert(tour and tour.level == 2 and tour.specialization)
	jeu.launch()
	for tick in 14400:
		jeu.step(GameSession.STEP)
		# La même défense doit absorber les deux vagues rapides successives.
		if n == 26 and jeu.wave == 9 and jeu.state == "ready":
			jeu.launch()
			continue
		if jeu.state != "wave":
			return 12 - jeu.life
	erreurs += 1
	push_error("Épreuve non résolue " + str(cas))
	return 12
