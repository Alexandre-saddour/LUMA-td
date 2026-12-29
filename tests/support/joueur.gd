extends "res://tests/support/parcours.gd"
## Décisions reproductibles, sans lire les résultats futurs ni modifier l'état de combat.
## Difficulté de placement = nombre de candidats considérés dans un virage.
## Le budget est une intention, jamais un crédit. Chaque commande passe par la session.
const PROFILS := {
	# Politique, budget (%), dispersion des poses, oubli toutes les N cartes, revente, essais.
	"decouverte": ["retard", 102, 9, 2, 3, 2],
	"depensier": ["prodigue", 144, 5, 3, 2, 2],
	"prudent": ["ville", 119, 5, 4, 3, 3],
	"collection": ["catalogue", 108, 4, 3, 4, 3],
	"impatient": ["retard", 110, 4, 2, 4, 3],
	"mixte": ["mixte", 106, 3, 4, 2, 3],
	"batisseur": ["ville", 102, 3, 5, 4, 3],
	"minimaliste": ["mixte", 72, 2, 4, 5, 2],
	"tacticien": ["tech", 93, 2, 5, 6, 3],
	"specialiste": ["catalogue", 96, 2, 6, 7, 3],
	"reference": ["ville", 100, 1, 0, 0, 1],
	"integral": ["ville", 100, 1, 0, 0, 1],
}
const DEPENSE := [
	1165, 1200, 1500, 2340, 2550, 2500, 2540, 2340, 2650, 3120,
	2340, 2340, 3120, 3120, 3900, 2340, 3120, 3120, 3120, 5460,
	3120, 3900, 4680, 4680, 6240, 8500, 5460, 7480, 7800, 9450,
]
# Témoin séparé des dix parties avec erreurs. Les réserves sont conservées
# pour les premières vagues de la carte suivante, même si un achat est possible.
const EXEMPLAIRE := [
	855, 980, 1410, 2190, 2340, 2350, 2580, 2340, 2340, 2840,
	1870, 1890, 2650, 2650, 3520, 1870, 2650, 3000, 2800, 5940,
	2650, 3520, 4390, 4980, 6550, 9070, 5460, 8250, 9180, 9720,
]
# Autre témoin. Une ligne spécialisée aux Jardins, puis un Sniper par
# entrée à la Herse pour couvrir les rapides après les plaques de grès.
const RENFORTS := {21: 3890, 22: 4560, 23: 5855, 24: 5760, 25: 7330, 28: 12060, 30: 11350}
const MONTAGES := {
	"luciole": ["M013", "M025"], "canon": ["M013", "M003"], "comete": ["M029", "M007"],
	"sniper": ["M013", "M003"], "givre": ["M085", "M089"], "railgun": ["M029", "M025"],
	"artillerie": ["M029", "M030"], "iem": ["M094", "M089"], "inhibitrice": ["M094", "M089"]
}
const RECHERCHES := ["GEN_01","GEN_02","GEN_03","GEN_04","GEN_05","GEN_06","GEN_07","GEN_08","GEN_09","GEN_10"]
var profil: String
var politique: String
var essai: int
var regles: Array
var achats: Array
var erreurs: Array
var rangs: Array
var voies: Array
var optimise: bool
var n: int

func _init(id: String) -> void:
	super("simulation")
	profil = id
	optimise = id in ["reference","integral"]
	regles = PROFILS[id]
	politique = regles[0]

func _payer(s: GameSession, id: String, reserve: int) -> bool:
	var g := s.game
	var avant := g.gold
	if not _buy(s, id, reserve):
		return false
	if g.gold < avant:
		var famille := "lieu" if id in s.city.sites else "tech" if id in Research.TECH else "étude" if id in Research.GEN else "module" if id in Research.MODULES else "modèle" if id in Research.TOWERS else "usine"
		achats.append(["skin" if id in SkinCollection.PRICES else famille, id, avant - g.gold])
		purchases += avant - g.gold
	return true

func _investir(s: GameSession, reserve: int) -> void:
	var ville := s.city
	var r := ville.research
	s.menu("city")
	if r.can_validate(r.active_study):
		s.menu("lab")
		s.validate_study(r.active_study)
		s.back()
	# Les études attendent une espèce déjà découverte qui revient sur la carte.
	if "port-14" in ville.built and not r.active_study:
		for id in RECHERCHES:
			if r.can_learn(id) and s.game.waves.any(func(v: WaveRun):
				return v.definition.groups.any(func(g: SpawnGroup): return g.species.id == Research.GEN[id].mob_id)):
				_payer(s, id, reserve)
				break
	var lieux := ["port-5","port-2","port-11","port-9","port-4","ecume-6","alizes-6","petales-6"]
	for id in ville.sites:
		if id not in lieux and id not in CityState.STRATEGIC.values():
			lieux.append(id)
	var eco := politique == "ville"
	var retard := politique == "retard"
	if politique == "prodigue":
		lieux = []
	var route := []
	if eco or politique == "catalogue":
		route += lieux.slice(0, 2)
	route += ["port-13","ARM_01","port-10","luciole range 1","luciole speed 1","luciole specialization 1"]
	if eco and not optimise:
		route += lieux.slice(2, 5)
	route += ["luciole speed 2","luciole range 2","ARM_02","ARM_07","ARM_06","port-8",
		"M013","luciole modules 1","ARM_03","luciole modules 2","M025"]
	if not retard:
		route += lieux.slice(0, 8)
	route += ["luciole speed 3","luciole range 3","canon","CHI_01","comete","CHI_02","CHI_04","givre","port-14"]
	if politique == "tech" or retard:
		route += ["ARM_05","M003","ARM_04","sniper"]
	var lot := 22 if eco else 19 if politique in ["catalogue", "mixte"] else 13
	if profil == "collection":
		route += ["ARM_04","sniper","ENE_01","ENE_02","railgun","iem","artillerie"]
	if profil == "tacticien":
		route += ["sniper specialization 1","sniper speed 1","sniper modules 1"]
	if retard:
		lot = 4
	route += lieux.slice(0, lot)
	for modele in ["canon","givre","comete"]:
		for stat in ["speed 1","range 1","specialization 1","range 2","speed 2"]:
			route.append(modele + " " + stat)
	route += ["ARM_05","M003","canon modules 1","canon modules 2","M085","givre modules 1"]
	if eco:
		route += lieux
	route += ["ENE_01","ENE_02","ENE_05","M007","M089","givre modules 2","comete modules 1",
		"comete modules 2","CHI_05","inhibitrice","ARM_04","sniper","iem","railgun","artillerie"]
	for modele in ["canon","givre","comete"]:
		route += [modele + " range 3", modele + " speed 3"]
	if politique in ["tech","retard"]:
		route += lieux.slice(0, 16)
	else:
		route += lieux
	for modele in ["sniper","inhibitrice","railgun","iem","artillerie"]:
		for stat in CityState.UPGRADE_LIMITS:
			for i in CityState.UPGRADE_LIMITS[stat]:
				route.append("%s %s %d" % [modele,stat,i+1])
	route += lieux
	route += Research.TECH.keys()
	if optimise:
		route += _skins_for_workshop(s)
	for id in route:
		if not _payer(s, id, reserve):
			break
	if "port-8" in ville.built:
		for id in ["M029","M022","M094","M030","M032","M040"]:
			if r.can_learn(id):
				_payer(s, id, reserve)
		if r.learned.size() == Research.TECH.size():
			for id in Research.MODULES:
				if r.can_learn(id) and not _payer(s, id, reserve):
					break
		s.menu("workshop")
		for modele in MONTAGES:
			if not ville.owns_model(modele):
				continue
			var pieces: Array = MONTAGES[modele].duplicate()
			if n in [22,27,29] and r.owns("M022") and modele in ["luciole","canon","sniper"]:
				pieces[1] = "M022"
			if n == 28 and modele in ["canon","sniper"] and r.owns("M040"):
				pieces[1] = "M040"
			if n == 26 and modele == "comete" and r.owns("M032"):
				pieces[1] = "M032"
			for i in ville.module_slots(modele):
				if r.can_fit(modele, pieces[i]) and pieces[i] not in r.loadout(modele):
					s.equip_module(modele, i, pieces[i])
		s.back()
	s.back()

# Échantillonnage dans le plan du sol. Les deux passages d'une voie comptent.
static func secteurs(board: BoardLayout, rayon := 360.0) -> Array:
	var result := []
	for path in board.routes:
		var scores := []
		for j in board.slots.size():
			var points := 0.0
			for i in range(0, ceili(path.length), 24):
				if path.distance(path.sample(i).origin, board.slots[j]) <= rayon:
					points += 1.0 - .18 * i / path.length
			if points > 3:
				scores.append([points, j])
		scores.sort()
		scores.reverse()
		result.append(scores.map(func(row): return row[1]))
	return result

func _plan(s: GameSession, secteurs_par_voie: Array) -> void:
	var g := s.game
	var nb := g.board.routes.size()
	placement = []
	sequence = []
	rangs = []
	voies = []
	var dispersion := maxi(1, int(regles[2]) - essai * 4)
	var lignes := ["luciole","luciole","luciole","luciole","luciole","luciole"]
	if n in [10,15,20,25,30]:
		lignes = ["luciole","luciole","canon","sniper","givre","comete"]
	if n in [16,18,21,23,24,27]:
		lignes[1] = "comete" if n in [18,23,27] else "luciole"
	if n >= 10 and n % 5 != 0:
		match profil:
			"collection":
				lignes[1] = ["artillerie","railgun","iem"][n%3]
			"tacticien":
				lignes[1] = "sniper"
			"specialiste":
				lignes[1] = "givre" if n in [16,21] else "comete"
			"prudent":
				lignes[1] = "canon" if n%2 else "luciole"
	if n == 26:
		lignes = ["comete","givre","comete","luciole","givre","comete"]
	if n == 28:
		lignes = ["canon","canon","sniper","givre","luciole","canon"]
	if n == 29:
		lignes = ["luciole","luciole","canon","inhibitrice","comete","luciole"]
	for k in lignes.size():
		for voie in nb:
			var candidats: Array = secteurs_par_voie[voie].filter(func(j): return j not in placement)
			if n == 5 and voie == 2:
				candidats = [4,5,29,44,2,39].filter(func(j): return j not in placement)
			if not candidats:
				continue
			var choix := (n * 17 + k * 7 + voie * 11 + PROFILS.keys().find(profil) * 13) % mini(candidats.size(), dispersion)
			if choix > 0:
				erreurs.append(["socle", candidats[choix]+1, candidats[0]+1])
			placement.append(candidats[choix])
			var modele: String = lignes[k]
			if profil == "integral" and k == 1:
				match n:
					21: modele = "iem"
					22: modele = "inhibitrice"
					23: modele = "artillerie" if voie == 0 else "comete"
					24: modele = "railgun"
			if n % 5 == 0 and k == 1 and n >= 10 and voie == g.waves.back().boss_index % nb:
				modele = "canon"
			if n == 30 and k == 2:
				modele = "sniper"
			if not s.city.can_build_tower(modele):
				modele = "luciole"
			sequence.append(modele)
			rangs.append(s.city.level_cap(g.level.tower(modele)))
			voies.append(voie)
	if n in [20,25,30]:
		# Financer le canon sur la voie du boss dès que chaque portail est couvert.
		var indice: int = nb + g.waves.back().boss_index % nb
		for liste in [placement,sequence,rangs,voies]:
			liste.insert(nb,liste.pop_at(indice))
		if essai > 0 or optimise:
			# Renforcer le passage du boss après une défaite à quatre portails.
			for liste in [placement,sequence,rangs,voies]:
				liste.insert(nb + 1,liste.pop_at(indice + nb))

func _defendre(s: GameSession, w: int) -> void:
	var g := s.game
	var budget := roundi(ceiling * minf(1.0, .45 + w * .80 / g.waves.size()))
	if optimise:
		budget = roundi(ceiling * minf(1.0, .66 + w * .11))
	if n == 1 and w == 1:
		g.build(placement[1], "luciole")
		return
	if n == 1:
		budget = mini(ceiling, [0,75,170,310,545,855,925,ceiling][w])
	if n == 5 and w >= 9:
		budget = ceiling
	if n == 26 and w >= 5:
		budget = ceiling
	if n > 1 and essai == 0 and regles[3] and n % int(regles[3]) == 0 and w == 3:
		erreurs.append(["attente",w+1])
		return
	if n > 1 and essai == 0 and regles[4] and n % int(regles[4]) == 0 and w == 2:
		var j := g.towers.find(null)
		var avant := g.gold
		if j >= 0 and g.build(j, "luciole"):
			g.improve(j)
			g.sell(j)
			erreurs.append(["revente",w+1,avant-g.gold])
	# Couvrir d'abord chaque portail, puis améliorer et compléter les lignes.
	for phase in [0,1,2]:
		for i in placement.size():
			if voies[i] >= g.open_portals:
				if phase == 2:
					# Au deuxième essai, anticiper aussi les entrées encore fermées.
					if essai == 0 and not optimise:
						return
				else:
					continue
			if phase < 2 and i >= g.board.routes.size():
				break
			var j: int = placement[i]
			if not g.towers[j]:
				var prix := g.build_cost(g.level.tower(sequence[i]))
				if prix + g.tower_spending > budget or not g.build(j,sequence[i]):
					return
			var t := g.towers[j]
			var rang: int = mini(phase+2, rangs[i]) if phase < 2 else rangs[i]
			while t.level + 1 < rang or (phase == 2 and rang == t.max_level and t.can_specialize):
				if g.tower_spending + t.upgrade_cost > budget:
					return
				var options := t.specialization_choices
				var choix := options[0] if options else ""
				if TowerRank.INVERSION in options:
					choix = TowerRank.INVERSION
				if not g.improve(j,choix):
					return

func tentative(s: GameSession, secteurs_par_voie: Array, tentative_id: int) -> bool:
	var g := s.game
	n = g.level.number
	essai = tentative_id
	erreurs = []
	achats = []
	purchases = 0
	earned = 0
	bonus = 0
	initial = g.gold
	ceiling = roundi(DEPENSE[n-1] * (regles[1] * .01 + .22 * essai))
	var reserve := mini(ceiling, roundi(ceiling * (.58 + .17 * essai)))
	if optimise:
		ceiling = EXEMPLAIRE[n-1]
		reserve = roundi(ceiling * .44)
		if profil == "integral":
			ceiling = RENFORTS.get(n, ceiling)
	if n in [4,6,7]:
		reserve = mini(reserve, 760 if optimise else 960 - 100 * essai)
	if n > 1:
		_investir(s, reserve)
	_plan(s, secteurs_par_voie)
	for w in g.waves.size():
		_defendre(s,w)
		s.launch()
		assert(g.state == "wave")
		for tick in 28800:
			g.step(GameSession.STEP)
			if g.state != "wave":
				break
		assert(g.state != "wave")
		if g.state == "lost":
			assert(g.gold == initial)
			return false
		earned += g.current_wave.income
		bonus += g.current_wave.city_income
	if optimise and n == 30:
		_investir(s, 0)
	defense = g.tower_spending
	assert(g.state == "won" and g.gold == initial + earned - defense - purchases)
	return true
