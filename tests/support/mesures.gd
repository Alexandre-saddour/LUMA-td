extends SceneTree
## godot --headless --script res://tests/support/mesures.gd [-- indice nombre [module]]
## Essais isolés sur des vagues réelles. Les caisses et les déblocages ne sont
## testés que par les parcours de campagne, jamais à partir de ces instantanés.
const Pilote := preload("res://tests/support/parcours.gd")
# Carte, vague, palier d’usine, emplacement à échanger dans l'ordre de placement.
const CAS := [
	[8, 11, 1, 0], [10, 15, 1, 1], [15, 11, 2, 2], [16, 7, 2, 1],
	[18, 12, 2, 0], [19, 11, 2, 2], [20, 15, 3, 0], [21, 8, 3, 1],
	[22, 7, 3, 0], [23, 12, 3, 1], [24, 11, 3, 2], [25, 15, 3, 3],
	[26, 7, 3, 0], [27, 7, 3, 1], [28, 12, 3, 2], [29, 11, 3, 0],
	[30, 15, 3, 2], [26, 6, 3, 0], [28, 10, 3, 0], [29, 10, 3, 1],
]
var niveau: LevelDefinition
var plateau: BoardLayout
var ville := CityState.new(Luma.campaign())
var essais := {}
var cas: Array
var cache := {}
var echecs := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var debut := int(args[0]) if args.size() else 0
	var pas := int(args[1]) if args.size() > 1 else 1
	var filtre := args[2] if args.size() > 2 else ""
	if pas <= 0 or debut < 0 or (filtre and (filtre not in Research.MODULES or filtre == "M102")):
		push_error("Indice, pas ou module de combat invalide")
		quit(1)
		return
	ville.restore(PackedStringArray(ville.sites.keys()))
	ville.skins.unlock_all()
	for modele in CityState.PLAYABLE_TOWERS:
		ville.skins.toggle(modele + "_A")
	ville.research.restore_collection({}, null, PackedStringArray(Research.MODULES.keys()))
	for i in range(debut, CAS.size(), pas):
		if filtre and i >= 17:
			break
		cas = CAS[i]
		var scene = load("res://scenes/niveau_%02d.tscn" % cas[0]).instantiate()
		niveau = scene.level
		plateau = scene.carte.layout()
		scene.free()
		cache.clear()
		for id in CityState.PLAYABLE_TOWERS:
			ville.factory[id] = {"range":cas[2], "speed":cas[2], "specialization":int(cas[2] == 3)}
		var result := {"cas":cas, "modules":{}}
		if not filtre:
			result.vide = _mesure("")
			result.tours = {}
			for id in CityState.PLAYABLE_TOWERS:
				result.tours[id] = _mesure(id)
		for piece in Research.MODULES:
			if filtre and piece != filtre:
				continue
			# Épreuves spécialisées supplémentaires pour chaque modèle jouable seul.
			if i >= 17:
				break
			if piece == "M102":
				continue # Son apport se calcule en or, jamais en dégâts.
			var tests := []
			for id in Research.MODULES[piece].towers:
				if id not in CityState.PLAYABLE_TOWERS:
					continue
				var pair := "M001" if piece in ["M080", "M083"] else ""
				if pair and not ville.research.can_fit(id,pair):
					continue
				tests.append([id, pair, _mesure(id, pair), _mesure(id, pair, piece)])
			result.modules[piece] = tests
		essais[str(i)] = result
		print("Carte %d · vague %d · %d combats" % [cas[0], cas[1], cache.size()])
	var suffixe := "-" + filtre if filtre else ""
	var out := FileAccess.open("user://mesures-%d%s.json" % [debut, suffixe], FileAccess.WRITE)
	out.store_string(JSON.stringify(essais))
	print(out.get_path_absolute())
	out.close()
	quit(int(echecs > 0))

func _mesure(modele: String, a := "", b := "") -> Array:
	var cle := modele + a + b
	if cle in cache:
		return cache[cle]
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(50000), ville)
	# Laisser toutes les créatures finir leur parcours, même au-delà de 12 cœurs.
	jeu.life = 10000
	jeu.wave = cas[1] - 1
	var ordre := Pilote.ordre_initial(jeu)
	var cibles := ["comete", "luciole", "givre"]
	if cas[2] == 3:
		cibles.pop_back()
	if cas[0] in [20,25,30]:
		cibles.append("canon")
	if modele:
		cibles.insert(cas[3], modele)
	var cout := 0
	for i in cibles.size():
		var j: int = i if modele or i < cas[3] else i + 1
		var slot: int = ordre[j]
		if not jeu.build(slot, cibles[i]):
			push_error("Pose refusée " + str(cibles[i]))
			echecs += 1
			return []
		var t := jeu.towers[slot]
		while t.next_rank or t.can_specialize:
			if not Pilote.ameliorer(jeu, slot):
				echecs += 1
				return []
		if j == cas[3]:
			t.custom_modules = PackedStringArray([a,b])
			cout = t.paid
	var bilan := {"pv":0, "arretes":0.0, "tirs":0}
	jeu.events.spawned.connect(func(m):
		if not m.summoned:
			bilan.pv += m.max_hp)
	jeu.events.killed.connect(func(m):
		if not m.summoned:
			bilan.arretes += m.max_hp * (1.0 - clampf(m.distance / m.route.length, 0, 1)))
	jeu.events.fired.connect(func(t, _m):
		if t.slot == ordre[cas[3]]:
			bilan.tirs += 1)
	jeu.launch()
	for tick in 28800:
		jeu.step(GameSession.STEP)
		if jeu.state != "wave":
			break
	if jeu.state == "wave" or bilan.pv == 0:
		push_error("Vague non résolue " + str(cas))
		echecs += 1
	var valeurs := [snappedf(100.0*bilan.arretes/maxi(1,bilan.pv),.001),10000-jeu.life,cout,bilan.tirs]
	cache[cle] = valeurs
	return valeurs
