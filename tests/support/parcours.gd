extends RefCounted
## Joueur de référence. Tous les achats passent par la ville et le portefeuille communs.
## Les indices de socle commencent à zéro. Les premières positions couvrent les différentes entrées.
const ORDRE := {
	1: [6, 7, 2, 1, 4, 3, 5, 8, 0],
	2: [6, 8, 7, 3, 4, 5, 1, 2, 9, 0],
	6: [2, 1, 8, 9, 7, 3, 5, 4, 0, 6],
}
const DEFENSE := [
	855, 930, 1550, 1550, 2480, 1960, 2480, 2490, 2700, 3690,
	2700, 3200, 3650, 3650, 4450, 3150, 3150, 4170, 4550, 8000,
	3500, 4300, 6000, 6500, 7750, 8850, 7350, 8460, 9360, 12345,
]
const BUDGET := [
	900, 930, 1250, 1150, 1340, 1460, 1460, 1530, 1700, 2130,
	1800, 1960, 2240, 2150, 2570, 2440, 2520, 3220, 2900, 3150,
	2760, 3110, 3330, 3500, 4270, 3540, 3710, 3990, 4210, 5250,
]
const PRIORITE := ["port-5", "port-2", "port-11", "port-1", "port-4", "ecume-6", "alizes-6", "petales-6"]
const TECH := ["ARM_01", "ARM_03", "CHI_01", "CHI_02", "CHI_04", "ARM_05", "ARM_06", "ENE_01", "ENE_02", "ENE_05"]
const PIECES := {
	"luciole": ["M003", "M007"], "comete": ["M029", "M007"], "givre": ["M085", "M089"],
	"canon": ["M013", "M003"], "railgun": ["M003", "M007"],
	"iem": ["M094", "M089"], "inhibitrice": ["M089", "M094"],
	"artillerie": ["M030", "M029"], "sniper": ["M003", "M013"]
}

const QUATUOR := ["luciole", "comete", "canon", "givre"]
# Lancer avant une carte où la cible déjà rencontrée revient en nombre.
const ETUDES := {
	"parfait": {8: "GEN_01", 13: "GEN_03", 15: "GEN_06", 17: "GEN_04", 18: "GEN_05",
			19: "GEN_07", 20: "GEN_08", 21: "GEN_02", 23: "GEN_09", 28: "GEN_10"},
	"tactique": {11: "GEN_01"},
	"fortune": {11: "GEN_01", 17: "GEN_03"},
	"mixte": {8: "GEN_01", 21: "GEN_02", 23: "GEN_09"},
	"quatuor": {11: "GEN_01", 23: "GEN_09"},
}

var mode: String
var placement: Array
var sequence: Array
var ceiling := 0
var initial := 0
var defense := 0
var earned := 0
var bonus := 0
var purchases := 0

func _init(profile: String) -> void:
	mode = profile

## Décision du pilote des essais, indépendante des commandes du joueur.
static func ameliorer(jeu: Simulation, slot: int) -> bool:
	var tour := jeu.towers[slot]
	var options := tour.specialization_choices
	var choix := TowerRank.TEAMWORK if TowerRank.TEAMWORK in options else options[0] if options else ""
	if TowerRank.INVERSION in options and jeu.waves.any(func(v: WaveRun): return v.definition.regen_percent > 0):
		choix = TowerRank.INVERSION
	return jeu.improve(slot, choix)

static func ordre_initial(jeu: Simulation) -> Array:
	return ORDRE.get(jeu.level.number, range(mini(10, jeu.towers.size()))).duplicate()

## Les profils visant tout l’Atelier terminent la collection après la dernière victoire.
static func _skins_for_workshop(s: GameSession) -> Array:
	if s.game.level.number != 30 or s.game.state != "won":
		return []
	var missing := int(Research.CONSTELLATIONS.values().max()) - s.collection.tower_count()
	if missing <= 0:
		return []
	return SkinCollection.PRICES.keys().filter(func(id):
		return id.get_slice("_", 0) in SkinCollection.TOWER_PRICES and id not in s.collection.owned).slice(0, missing)

func _buy(s: GameSession, item: String, reserve: int) -> bool:
	var city := s.city
	var r := city.research
	var ok := false
	var available := s.game.gold - reserve
	var modele := item.get_slice(" ", 0)
	if mode in ["mixte", "fortune"] and modele == "inhibitrice":
		return true
	if mode == "quatuor" and modele in Research.TOWERS and modele not in QUATUOR:
		return true
	if item in city.sites:
		if item in city.built:
			return true
		if available >= city.sites[item].coutOr:
			ok = s.build_in_city(item)
	elif item in SkinCollection.PRICES:
		if available >= SkinCollection.PRICES[item] and s.can_open_skin_shop:
			s.menu("skins")
			s.select_skin(item)
			s.confirm_skin()
			ok = item in s.collection.owned
			s.back()
	elif item in Research.TECH or item in Research.GEN or item in Research.MODULES:
		if r.owns(item):
			return true
		if r.can_learn(item) and available >= Research.entry(item).gold:
			s.menu("tech" if item in Research.TECH else "lab" if item in Research.GEN else "workshop")
			ok = s.research(item)
			s.back()
	elif item in Research.TOWERS:
		if city.owns_model(item):
			return true
		if available >= CityState.MODEL_COST[item]:
			s.menu("factory")
			ok = s.buy_model(item)
			s.back()
	else:
		var model := item.get_slice(" ", 0)
		var stat := item.get_slice(" ", 1)
		if city.upgrade_level(model, stat) >= item.get_slice(" ", 2).to_int():
			return true
		if available >= city.upgrade_price(model, stat):
			s.menu("factory")
			ok = s.upgrade_model(model, stat)
			s.back()
	return ok

func _invest(s: GameSession, reserve: int) -> void:
	var city := s.city
	var before := s.game.gold
	s.menu("city")
	if city.research.can_validate(city.research.active_study):
		s.menu("lab")
		s.validate_study(city.research.active_study)
		s.back()
	var study: String = ETUDES.get(mode, {}).get(s.game.level.number, "")
	var route := []
	if mode != "prodigue":
		route += PRIORITE.slice(0, 3)
		if mode == "parfait":
			route += PRIORITE.slice(3, 6)
	route += ["port-13", "ARM_01", "port-10", "ARM_03", "CHI_01", "comete", "CHI_02", "CHI_04", "givre"]
	if mode != "prodigue":
		route += PRIORITE
	if mode != "sans":
		route += ["luciole range 1", "comete range 1", "comete speed 1", "luciole speed 1"]
	var sites := city.sites.keys()
	var target := 0
	if mode != "prodigue":
		target = 22 if mode == "tactique" else (32 if mode == "mixte" else 44)
	if mode == "quatuor":
		target = 26
	if target > 0:
		route.append(Research.WORKSHOP_UNLOCK)
	route += sites.slice(0, mini(14, target))
	if study:
		route.append(study)
	if mode in ["parfait", "fortune", "mixte", "tactique", "quatuor"]:
		route += ["luciole specialization 1", "comete specialization 1", "ARM_05", "M003", "luciole modules 1"]
	if mode not in ["sans", "prodigue"]:
		route += ["ARM_05", "M003", "luciole modules 1"]
		if city.research.owns("GEN_01"):
			route += ["comete modules 1", "M029"]
	if mode != "sans":
		route += ["luciole specialization 1", "comete specialization 1", "givre range 1"]
	if target > 14:
		route += sites.slice(14, mini(22, target))
	if mode != "sans":
		route += ["comete range 2", "luciole range 2", "luciole speed 2", "comete speed 2"]
	if mode not in ["sans", "prodigue"]:
		route += TECH + ["luciole modules 2", "M007", "comete modules 2", "givre modules 1", "M089"]
	if target > 22:
		route += sites.slice(22, target)
	if mode != "sans":
		for stat in ["range 3", "speed 3"]:
			for model in ["luciole", "comete"]:
				route.append(model + " " + stat)
		if mode != "tactique":
			route += ["givre specialization 1", "givre range 2", "givre speed 1", "givre speed 2", "givre range 3", "givre speed 3"]
	if mode not in ["sans", "prodigue"]:
		route += ["ARM_02", "canon", "canon range 1", "canon speed 1", "canon specialization 1", "canon range 2", "canon speed 2", "canon range 3", "canon speed 3", "canon modules 1", "canon modules 2"]
		route += ["CHI_05", "inhibitrice", "inhibitrice range 1", "inhibitrice speed 1", "inhibitrice specialization 1", "iem", "iem range 1", "iem speed 1"]
		if mode in ["mixte", "quatuor"] and city.research.owns("GEN_09"):
			route.append("M022")
		route += ["M013", "M025", "ENE_03", "M094", "inhibitrice range 2", "inhibitrice speed 2", "inhibitrice range 3", "inhibitrice speed 3", "inhibitrice modules 1", "inhibitrice modules 2", "iem modules 1", "iem modules 2"]
		if mode in ["parfait", "fortune","mixte"]:
			route += ["CHI_08", "railgun", "ARM_04", "sniper", "artillerie"]
		if mode == "mixte":
			route += ["givre modules 2", "M073", "artillerie modules 1", "artillerie modules 2", "M030"]
		if mode == "fortune":
			route += ["givre modules 2", "M013", "M025", "ARM_08", "M041", "ENE_03", "M094", "M030", "M002"]
			for model in CityState.PLAYABLE_TOWERS.slice(3):
				for stat in CityState.UPGRADE_LIMITS:
					for tier in range(1, CityState.UPGRADE_LIMITS[stat] + 1):
						route.append("%s %s %d" % [model, stat, tier])
		if mode == "tactique":
			route += ["givre specialization 1", "givre range 2", "givre speed 1", "givre speed 2", "givre range 3", "givre speed 3", "givre modules 2"]
	for item in route:
		if not _buy(s, item, reserve):
			break
	if mode == "parfait" and city.built.size() == 44 and city.upgrade_level("givre", "speed") == 3:
		for item in Research.TECH.keys() + CityState.FACTORY_TOWERS + _skins_for_workshop(s) + Research.MODULES.keys():
			if item in Research.MODULES and not city.research.can_learn(item):
				continue
			if not _buy(s, item, reserve):
				break
		for model in CityState.PLAYABLE_TOWERS:
			if not city.owns_model(model):
				break
			for stat in CityState.UPGRADE_LIMITS:
				for tier in range(1, CityState.UPGRADE_LIMITS[stat] + 1):
					if not _buy(s, "%s %s %d" % [model, stat, tier], reserve):
						break
	if CityState.STRATEGIC.atelier in city.built:
		s.menu("workshop")
		for model in PIECES:
			for i in 2:
				var id: String = PIECES[model][i]
				if s.game.level.number in [27, 29] and mode in ["mixte", "quatuor", "parfait"]:
					if model in ["canon", "sniper", "railgun", "luciole"] and id == "M003":
						id = "M022"
				if mode == "parfait" and s.game.level.number == 29 and model == "luciole" and i == 1:
					id = "M013"
				if mode == "parfait" and s.game.level.number == 30 and model == "luciole":
					id = "M003" if i == 0 else "M013"
				if mode == "parfait" and s.game.level.number in [28, 30] and model in ["sniper", "canon"] and id == "M003":
					id = "M040"
				if mode == "parfait" and s.game.level.number == 26:
					if model == "comete" and i == 1:
						id = "M032"
					if model == "givre":
						id = "M073" if i == 0 else "M085"
				if city.research.owns(id) and id not in city.research.loadout(model):
					s.equip_module(model, i, id)
		s.back()
	s.back()
	purchases += before - s.game.gold

func prepare(s: GameSession) -> void:
	var n := s.game.level.number
	initial = s.game.gold
	defense = 0
	purchases = 0
	earned = 0
	bonus = 0
	ceiling = BUDGET[n - 1]
	placement = ordre_initial(s.game)
	if mode in ["fortune", "prodigue", "sans"] and n >= (10 if mode == "fortune" else 4):
		ceiling = roundi(ceiling * (1.14 if n < 12 else 1.28 if n < 21 else 1.36))
		if mode == "prodigue":
			ceiling = roundi(BUDGET[n - 1] * 1.55)
		if n >= 6:
			placement = [placement[1], placement[3], placement[0], placement[5], placement[2], placement[6], placement[4]] + placement.slice(7)
	if mode in ["mixte", "quatuor"] and n >= 8:
		ceiling = roundi(ceiling * 1.12)
		if mode == "mixte" and n != 26:
			placement = [placement[0], placement[3], placement[2], placement[1]] + placement.slice(4)
	if mode == "tactique" and n >= 12:
		ceiling = roundi(ceiling * .88)
	if n == 1:
		ceiling = 855
	if mode == "parfait":
		ceiling = DEFENSE[n - 1]
	if n > 1:
		var reserve := (100 + n * 41) if mode != "prodigue" else 140
		if mode == "parfait" and n >= 4:
			reserve = maxi(reserve, roundi(ceiling * .5))
			if n == 26:
				reserve = 5650
			if n == 28:
				reserve = 2180
			if n == 30:
				reserve = 2200
		_invest(s, mini(ceiling, reserve))
	if mode == "parfait" and s.game.board.routes.size() > 1:
		_repartir(n, s.game.board.routes.size())
		return
	sequence = ["comete", "luciole", "givre", "comete", "luciole", "luciole", "givre", "comete", "luciole", "luciole"]
	if n % 5 == 0:
		sequence = ["luciole", "comete", "luciole", "givre", "luciole", "luciole", "comete", "luciole", "givre", "luciole"]
	if n == 16:
		sequence[0] = "luciole"
		sequence[1] = "comete"
	if mode == "tactique" and n >= 8 and n % 5 != 0:
		sequence[2] = "luciole" if n in [18, 19] else "givre"
	if mode == "tactique" and n % 5 != 0:
		sequence[3] = "luciole"

	if n >= 21:
		if n % 5 == 0:
			sequence[2] = "canon"
		if n in [22,23,27]:
			sequence.insert(2, "inhibitrice" if s.city.owns_model("inhibitrice") else "luciole")
		if n in [23,25,27,30]:
			sequence.insert(3, "iem")
		if n == 27:
			sequence[1] = "sniper"
		if n == 23:
			sequence[0] = "railgun"
		if n == 24:
			sequence[0] = "comete"
	if n == 30:
		if mode == "tactique":
			# Utiliser la réserve pour une dernière Luciole face à la charge d’Umbro.
			ceiling = 4185
			sequence = ["luciole", "canon", "givre", "comete"] + sequence
		if mode == "mixte":
			ceiling = 4850
	if n == 26:
		placement = ordre_initial(s.game)
		if mode == "tactique":
			ceiling = 3650
		# Deux sources de ralentissement possibles face au blindage lié à l’élan.
		if mode == "mixte":
			sequence = ["givre", "givre", "comete", "comete", "luciole"] + sequence
			ceiling = 4560
		else:
			sequence = ["comete", "givre", "comete", "comete", "luciole"] + sequence
	if n == 28:
		placement = ordre_initial(s.game)
		if mode == "fortune":
			sequence = ["sniper", "givre", "sniper", "sniper", "sniper", "comete"] + sequence
		else:
			sequence = ["canon", "givre", "canon", "canon", "comete", "luciole"] + sequence
	if n == 29:
		if mode in ["mixte", "fortune", "quatuor"]:
			placement = ordre_initial(s.game)
		if mode == "fortune":
			ceiling = 6300
			sequence = ["canon", "sniper", "canon", "comete", "canon", "sniper", "canon"] + sequence
		elif mode in ["mixte", "quatuor"]:
			sequence = ["canon", "comete", "canon", "luciole", "comete"] + sequence
		else:
			sequence = ["comete", "inhibitrice", "givre", "comete", "canon", "iem", "luciole", "givre", "comete", "luciole"]
	if mode == "quatuor":
		if n in [25, 28, 29]:
			ceiling = 4180
		if n == 26:
			ceiling = 4290
		if n == 30:
			ceiling = 4550
			sequence = ["luciole", "canon", "givre", "comete", "canon"] + sequence
	if mode == "sans":
		if n in [10, 11, 12, 13, 14]:
			ceiling = 3150
		for i in s.game.board.slots.size():
			if i not in placement:
				placement.append(i)
				sequence.append("luciole")

# Les premiers socles alternent les voies. Compléter la première ligne par
# des tirs de zone et renforcer le côté où passe le boss de chaque île.
func _repartir(n: int, voies: int) -> void:
	match n:
		5:
			placement = [0, 1, 2, 3, 19, 8, 6, 11, 4, 9]
		8:
			placement = [0, 17, 22, 7, 1, 2, 3, 4, 5, 6]
		20:
			placement = [9, 8, 2, 15, 13, 6, 0, 1, 3, 11]
		25:
			placement = [0, 1, 2, 3, 4, 5, 6, 7, 10, 11]
		26:
			placement = [0, 1, 2, 17, 18, 35, 39, 40, 24]
		27:
			placement = [0, 1, 2, 4, 3, 5, 6, 7]
		28:
			placement = [0, 1, 2, 3, 8, 9, 18, 19, 4, 5, 6, 7]
		29:
			placement = [0, 1, 6, 7, 4, 5, 2, 3, 12, 13, 14, 15]
		30:
			placement = [0, 1, 6, 7, 4, 9, 2, 3, 8, 5, 14, 15, 12, 13, 22]
	sequence = []
	sequence.resize(placement.size())
	sequence.fill("luciole")
	match n:
		20:
			sequence[4] = "givre"
		26:
			sequence.fill("comete")
			for i in [3, 4, 5]:
				sequence[i] = "givre"
		27:
			for i in [0, 2, 3]:
				sequence[i] = "comete"
		28:
			for i in placement.size():
				sequence[i] = ["canon", "sniper", "iem"][i / 4]
		30:
			sequence[6] = "givre"
			for i in [9, 12, 13, 14]:
				sequence[i] = "sniper"
		_:
			if n > 8 and n not in [22, 25, 29]:
				for i in range(voies, 2 * voies):
					sequence[i] = "comete"

func play(s: GameSession) -> bool:
	var g := s.game
	var n := g.level.number
	prepare(s)
	for w in g.waves.size():
		var budget := roundi(ceiling * minf(1, (.48 if n in [16, 18] else .33) + w * .078))
		if mode == "parfait" and n >= 2:
			budget = roundi(ceiling * minf(1, .56 + w * .12))
		if n == 26 and w >= 5:
			budget = ceiling
		if mode == "sans" and n >= 15:
			# Même en dépensant toute la réserve, reste-t-il assez de puissance au rang 3 ?
			budget = defense + g.gold
		if n == 1:
			budget = ceiling if w == g.waves.size() - 1 else mini(ceiling, 75 + w * 95)
		if n == 1 and w == 1:
			if not g.build(placement[1], "luciole"):
				return false
			defense += 75
		if mode == "mixte" and n > 3 and n % 2 == 0 and w == 4:
			# Un placement manqué puis revendu au cours de la carte.
			var bad := g.towers.find(null)
			var before := g.gold
			if bad >= 0 and g.build(bad, "luciole"):
				g.improve(bad)
				g.sell(bad)
				defense += before - g.gold
		for i in placement.size():
			var slot: int = placement[i]
			var model: String = sequence[i] if s.city.can_build_tower(sequence[i]) else "luciole"
			var tower := g.towers[slot]
			if not tower:
				var price := g.build_cost(g.level.tower(model))
				if price + defense > budget or price > g.gold:
					break
				if not g.build(slot, model):
					return false
				tower = g.towers[slot]
				defense += price
			var rang := tower.max_level
			var specialiser := not (mode == "parfait" and n == 26 and model == "givre")
			if mode == "parfait" and n == 28 and model == "iem":
				rang = 1
				specialiser = false
			while tower.level + 1 < rang or (specialiser and tower.can_specialize):
				if tower.upgrade_cost + defense > budget or tower.upgrade_cost > g.gold:
					break
				defense += tower.upgrade_cost
				if not ameliorer(g, slot):
					return false
			if tower.level + 1 < rang or (specialiser and tower.can_specialize):
				break
		s.launch()
		for tick in 28800:
			g.step(GameSession.STEP)
			if g.state != "wave":
				break
		if g.state not in ["ready", "won"]:
			break
		earned += g.current_wave.income
		bonus += g.current_wave.city_income
		if n == 1 and w == g.waves.size() - 2 and mode != "prodigue":
			_invest(s, ceiling - defense)

	if n == 30 and mode == "parfait" and g.state == "won":
		_invest(s, 0)
	if g.tower_spending != defense or (g.state == "won" and g.gold != initial + earned - defense - purchases):
		push_error("Écart de caisse à la carte %d" % n)
		return false
	var r := s.city.research
	print("%s %02d v%02d vie %d, entrée %d, gain %d dont ville %d, tours %d, achats %d, reste %d, lieux %d, usine %d, modules %d" % [mode, n, g.wave, g.life, initial, earned, bonus, defense, purchases, g.gold, s.city.built.size(), s.city.upgrade_level("luciole", "specialization"), r.modules.size()])
	return g.state == "won"
