@tool
class_name BiomeRoster
extends Resource
## Calendrier des rencontres de la campagne. Les renforts de scénario restent gérés par Encounters.

## Ordre de découverte. À six espèces, la deuxième arrive dès la vague 2
## de la première carte. Les quatre suivantes gardent chacune leur carte.
@export var units: Array[Species]

var companion: Species:
	get:
		return units[1] if units.size() == 6 else null

func discovery(index: int) -> Species:
	if units.size() not in [5, 6]:
		return null
	return units[index + 1 if index > 0 and companion else index]

const VisitorWaves := preload("visitor_waves.gd")
# Temps entre la première et la dernière apparition, en secondes de jeu.
const SPANS := [34, 54, 59, 56, 61, 58, 62, 67, 70, 67, 72, 81, 77, 85, 90]
const CROWD := 3
# Indices de formation. Les parcours courts conservent les rencontres spéciales
# (8 et 9) et la dernière traversée. Les trois renforts précèdent le boss.
const GARDEN := [0, 1, 2, 3, 4, 14]
const SHORT := [0, 1, 2, 3, 4, 8, 9, 14]
const STANDARD := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 14]
const FINALE := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]
const SCHEDULES := [SHORT, SHORT, STANDARD, STANDARD, FINALE]

# Monter progressivement jusqu’aux dernières escortes, sans durcir la
# découverte du premier groupe. Indices dans le parcours joué, après sélection.
const APPROACH := {
	3: [.13, .165, .208, .26, .312, .365, .434, .512, .59, .677, .79, 1.0],
	4: [.085, .107, .136, .17, .204, .237, .283, .334, .385, .441, .575, 1.0],
	6: [.05, .064, .09, .12, .18, .39, .67, 1.0],
	7: [.088, .112, .15, .20, .28, .52, .75, 1.0],
}
const FINISH := {
	3: [54, 10, "Les bonds de Pogo"],
	4: [38, 45, "Les deux croissants"],
	6: [72, 115, "La ronde éclair"],
	7: [45, 30, "Le sprint des lanternes"],
}
# Resserrer les deux dernières escortes sans toucher à leur ordre, aux
# découvertes ou au butin. Durées des deux défilés, puis hâte du dernier.
const RELAYS := {
	9: [52, 48, 40, "La danse des lampions"],
	11: [50, 60, 15, "Le vent des dunes"],
	13: [62, 58, 20, "La fuite des chapardeurs"],
	17: [54, 54, 25, "Les patineurs"],
	19: [63, 62, 10, "La colonne de glace"],
}

const TITLES := ["Les premiers pas", "Sur les talons", "En rangs serrés",
	"Le premier relais", "Deux par deux", "La grande traversée",
	"À contretemps", "Le grand détour", "La poursuite",
	"La relève", "Le rempart", "Les éclaireurs", "La tenaille", "La garde rapprochée",
	"La dernière traversée"]
# Fraction de la puissance finale. Le premier biome commence près du PV de base.
const PRESSURE := [0.15, 0.19, 0.24, 0.30, 0.36, 0.42, 0.50, 0.59, 0.68, 0.78, 0.9, 0.92, 0.95, 0.98, 1.0]
# Budget total d'une victoire sans perte de butin. Après les butins de la carte
# et le minimum par vague, les primes se partagent le solde selon ces poids.
const GOLD := [
	1816, 1816, 3360, 3530, 4560,
	2570, 2559, 3450, 3180, 4540,
	2060, 2550, 3510, 3920, 5190,
	2690, 2840, 3890, 3960, 5760,
	2980, 3210, 4450, 4670, 6580,
	6390, 4830, 6080, 6250, 7190,
]
const MIN_REWARD := 5
const WEIGHTS := [80, 101, 122, 134, 144, 153, 162, 165, 171, 175, 180, 188, 196, 205, 213]
# La première rencontre et les épreuves nommées ont leur propre rythme.
# Les autres vagues alternent ces formations, dans un ordre propre à la carte.
enum Pattern { COLUMN, PURSUIT, PAIRS, AMBUSH, SURGE }
const PATTERNS := [
	[Pattern.COLUMN, Pattern.PAIRS, Pattern.SURGE],
	[Pattern.PURSUIT, Pattern.COLUMN, Pattern.AMBUSH, Pattern.PAIRS],
	[Pattern.PAIRS, Pattern.SURGE, Pattern.PURSUIT],
	[Pattern.AMBUSH, Pattern.COLUMN, Pattern.PAIRS, Pattern.SURGE],
	[Pattern.SURGE, Pattern.AMBUSH, Pattern.PURSUIT, Pattern.COLUMN, Pattern.PAIRS],
]
const PATTERN_NAMES := ["La colonne", "La course", "Les binômes", "L’embuscade", "La ruée"]
# Espèce, effectif, intervalle, délai. 0…3 = locaux, 4 = boss.
# -1…-5 désignent les invités dans l’ordre choisi sur la carte.
# Les gardes ouvrent la marche, puis les rapides et porteurs les rattrapent.
const GROUPS := [
	[[0, 7, 1.16, 0]],
	[[0, 4, .96, 0], [-1, 6, .76, .9]],
	[[1, 5, .64, 0], [2, 3, 1.06, 1.2], [-2, 7, .45, .2]],
	[[3, 5, .72, 0], [-1, 7, .52, .4], [1, 4, .76, .95]],
	[[-3, 4, .87, 0], [0, 6, .48, .16], [1, 6, .44, .75], [2, 3, .88, 0]],
	[[2, 4, .75, 0], [3, 5, .5, 0], [-2, 6, .6, .84], [1, 5, .38, 0]],
	[[-4, 5, .63, 0], [0, 7, .41, .15], [-3, 4, .56, .9], [3, 6, .53, 0]],
	[[1, 6, .42, 0], [-1, 6, .46, .7], [2, 5, .68, 1], [-5, 4, .47, 0], [0, 4, .35, 0]],
	[[3, 5, .57, 0], [-2, 6, .34, .1], [1, 6, .42, .62], [-4, 4, .6, .65], [2, 5, .65, .25]],
	[[2, 4, .71, 0], [-5, 4, .57, 0], [-3, 5, .38, .2], [0, 6, .34, .85], [3, 6, .46, 0]],
	[[0, 6, .4, 0], [-4, 4, .5, 0], [1, 6, .37, .1], [3, 5, .5, .5], [-2, 4, .45, 0], [2, 4, .67, .3]],
	[[1, 8, .35, 0], [-2, 6, .4, .6], [0, 7, .42, .3], [-3, 4, .53, 0], [2, 5, .68, .5], [3, 7, .52, .4]],
	[[3, 5, .53, 0], [1, 8, .38, 0], [-4, 6, .5, .8], [2, 5, .57, 0], [0, 8, .41, .5]],
	[[2, 6, .64, 0], [-5, 5, .45, 0], [3, 6, .47, .3], [-1, 5, .52, .2], [0, 6, .39, 0], [1, 7, .32, .6]],
	[[-1, 5, .43, 0], [2, 4, .67, .3], [4, 1, .6, .8], [3, 4, .43, .2],
		[-5, 4, .52, 0], [1, 6, .43, .7], [0, 6, .36, 0]],
]

func is_valid() -> bool:
	if units.size() not in [5, 6]:
		return false
	var seen := {}
	for i in units.size():
		if not units[i] or units[i].boss != (i == units.size() - 1) or seen.has(units[i].id):
			return false
		seen[units[i].id] = true
	return true

func make_waves(number: int, guests: Array[Species], final_power: float,
		legacy_garden := false, previous_formations := false) -> Array[WaveDefinition]:
	var result: Array[WaveDefinition] = []
	if number < 1 or not is_valid():
		return result
	var latest := (number - 1) % 5
	var garden := number == 1 and not legacy_garden
	var schedule: Array = GARDEN if garden else SCHEDULES[latest]
	var biome := floori((number - 1) / 5.0)
	# Les premières fiches forment la rotation historique. Les suivantes sont
	# réservées aux formations nommées pour préserver les rencontres spéciales.
	var visitors := guests.slice(0, maxi(2, biome)) if number in VisitorWaves.PLANS else guests
	var regulars := mini(latest + 1, 4)
	var loot := 0
	var weights: Array[int] = []
	var weight := 0
	for i: int in schedule:
		var wave := WaveDefinition.new()
		if garden and i in [2, 14]:
			# Huit versements de la ville répartis sur six vagues.
			wave.city_payments = 2
		wave.title = TITLES[i]
		wave.spawn_span = SPANS[i]
		var pressure: float = APPROACH[number][result.size()] if number in APPROACH else PRESSURE[i]
		if garden and i == GARDEN.back():
			# Deux préparations de moins avant la dernière traversée du prologue.
			pressure = .62
		wave.power = maxf(1.0 + .11 * i, final_power * pressure)
		var formation: Array = GROUPS[i]
		if i == 9:
			formation = _special(number, wave, formation)
		if number == 26 and i == 8:
			wave.title = "La déferlante"
			wave.haste_percent = 135
			wave.armor = 40
			wave.momentum_armor = 205
			wave.power *= .86
			wave.hint = "Vitesse +%d %%, armure %d à %d selon la vitesse. Ralentis le groupe avant de tirer." % [
				wave.haste_percent, wave.armor, wave.armor + wave.momentum_armor]
			# Les trois salves rapides sont entrecoupées d’escortes.
			formation = [[0, 18, .025, 0], [-1, 8, .48, .3], [0, 16, .025, .4],
				[-4, 8, .45, .2], [0, 16, .025, .4], [-3, 7, .48, .3]]
		if i == 0 and latest < 4:
			wave.title = discovery(latest).display_name
			wave.hint = discovery(latest).guide
			if latest > 0:
				formation = [[latest, 2, 1.45, 0], [0, 5, 1.05, .35]]
		if i == GROUPS.size() - 1 and latest == 4:
			wave.title = units.back().display_name
			wave.hint = units.back().guide
		# Intercaler une seconde escorte au lieu de répéter le même bloc.
		if latest == 0 and visitors.size() >= 2 and i >= 2:
			formation = _arrival(formation, visitors.size(), i)
		_populate(wave, formation, regulars, visitors, latest == 4)
		var special := wave.armor > 0 or wave.regen_percent > 0 or wave.haste_percent > 0
		if number >= 3 and i > 0 and not special and not (latest == 4 and i == FINALE.back()):
			_arrange(wave, number, biome, result.size(), visitors)
		if number in FINISH and i == FINALE.back():
			var finish: Array = FINISH[number]
			wave.spawn_span = finish[0]
			wave.haste_percent = finish[1]
			wave.title = finish[2]
			wave.hint = "Vitesse +%d %%. Répartis tes tirs sur plusieurs virages avant la serre." % wave.haste_percent
		elif companion and i > 0 and not special:
			_accompany(wave, 2 * result.size() if garden else mini(number, CROWD))
			if latest == 0 and i == 1:
				wave.title = companion.display_name
				wave.hint = companion.guide
		if number in RELAYS and result.size() >= schedule.size() - 2:
			var relay: Array = RELAYS[number]
			var last: bool = i == schedule.back()
			wave.spawn_span = relay[int(last)]
			if last:
				wave.haste_percent = relay[2]
				wave.title = relay[3]
				wave.hint = "Vitesse +%d %%. Couvre chaque portail avant l’arrivée du dernier groupe." % wave.haste_percent
		if number == 26 and i == 4:
			wave.haste_percent = 60
			wave.hint = "Vitesse +%d %%. Prépare des ralentissements avant les trois salves blindées de la prochaine vague." % wave.haste_percent
		for group in wave.groups:
			loot += group.count * group.species.loot
		# Garder la prime d’ouverture du tutoriel et répartir le solde ensuite.
		weights.append(0 if garden and i == 0 else WEIGHTS[i])
		weight += weights.back()
		result.append(wave)
	# Le butin est versé à la mort, donc cette réserve se calcule avant le
	# premier départ. Une fuite ou un vol ne sont jamais compensés ensuite.
	var pool := maxi(0, GOLD[mini(number, GOLD.size()) - 1] - loot - MIN_REWARD * result.size())
	# Financer les ralentissements et les lignes de tirs lourds avant les
	# assauts. Le plafond de la carte et les butins restent indépendants.
	if number in [26, 28, 30] or (number == 7 and not previous_formations):
		weights.reverse()
	if number == 28 and not previous_formations:
		# Sur la Herse, laisser le temps de financer la troisième entrée.
		for j in 3:
			weights[j] += 180
			weight += 180
	for j in result.size():
		var part := weights[j]
		var extra := roundi(float(pool) * part / weight)
		result[j].reward = MIN_REWARD + extra
		pool -= extra
		weight -= part
	if not previous_formations:
		if number in VisitorWaves.PLANS:
			_escorts(result, number, guests)
		# Compter les vagues jouées. Les cartes courtes utilisent aussi la formation 15.
		for i in range(12, result.size()):
			result[i].power *= 1.10
	return result

func _escorts(waves: Array[WaveDefinition], number: int, guests: Array[Species]) -> void:
	var units_by_id := {}
	for guest in guests:
		units_by_id[guest.id] = guest
	var cost := 0
	for i in waves.size():
		var wave := waves[i]
		cost += VisitorWaves.arrange(wave, number, i + 1, units_by_id)
		# La garde du Grand Chêne se renforce sur les six dernières vagues.
		if number == 10 and i >= 9:
			wave.power *= 1.0 + .11 * (i - 8)
		# Chaque escorte remplace une partie des primes par du butin.
		# Prendre d'abord sur sa vague et les suivantes pour protéger l'ouverture.
		var paid := mini(cost, wave.reward - MIN_REWARD)
		wave.reward -= paid
		cost -= paid
	for i in range(waves.size() - 1, -1, -1):
		if not cost:
			break
		var paid := mini(cost, waves[i].reward - MIN_REWARD)
		waves[i].reward -= paid
		cost -= paid

## Remplacer la tête du premier groupe local sans modifier les heures de
## départ, les invités, ni le nombre de créatures d'une sauvegarde en cours.
func _accompany(wave: WaveDefinition, count: int) -> void:
	for i in wave.groups.size():
		var group := wave.groups[i]
		if group.species != units[0] or group.count <= count:
			continue
		var escort := SpawnGroup.new()
		escort.species = companion
		escort.count = count
		escort.interval = group.interval
		escort.delay = group.delay
		group.count -= escort.count
		group.delay = 0.0
		wave.groups.insert(i, escort)
		return

func _arrange(wave: WaveDefinition, number: int, biome: int, index: int, visitors: Array[Species]) -> void:
	var cycle: Array = PATTERNS[(number - 1 + biome) % PATTERNS.size()]
	var pattern: int = cycle[(index - 1 + biome) % cycle.size()]
	var groups := wave.groups
	var present := {}
	for group in groups:
		present[group.species] = true
	# Faire revenir en priorité les invités absents de cette vague. Les petits
	# groupes intercalés répartissent aussi les soutiens entre les portails.
	if visitors and index >= 2:
		var count := mini(visitors.size(), 1 + int(biome >= 3) + int(biome >= 4 and index >= 5))
		var start := (number + index) % visitors.size()
		for offset in visitors.size():
			var guest := visitors[(start + offset) % visitors.size()]
			if guest in present:
				continue
			var escort := SpawnGroup.new()
			escort.species = guest
			escort.count = 4 + mini(index, 6) if biome < 3 else 3 + mini(index, 5)
			escort.interval = .38
			groups.insert(1 + (index + offset) % (groups.size() - 1), escort)
			count -= 1
			if count == 0:
				break
		# Sur les premières cartes, tous les invités sont parfois déjà là.
		if count > 0:
			groups[index % groups.size()].count += 3 * count
	wave.title = PATTERN_NAMES[pattern] + " · " + str(index + 1)
	match pattern:
		Pattern.COLUMN:
			# Les gardes ouvrent le passage, les autres s'abritent derrière.
			groups.sort_custom(func(a: SpawnGroup, b: SpawnGroup): return a.species.hp > b.species.hp)
			wave.spawn_span *= .94
		Pattern.PURSUIT:
			groups.sort_custom(func(a: SpawnGroup, b: SpawnGroup): return a.species.speed < b.species.speed)
			groups.back().interval *= .36
		Pattern.PAIRS:
			# Deux lignes resserrées, puis une pause avant la paire suivante.
			for j in groups.size():
				groups[j].interval *= .54
				groups[j].delay = 2.8 if j > 0 and j % 2 == 0 else .06
		Pattern.AMBUSH:
			groups.reverse()
			groups[groups.size() / 2].delay += 3.2
			for j in range(groups.size() / 2, groups.size()):
				groups[j].interval *= .38
		Pattern.SURGE:
			for j in range(1, groups.size(), 2):
				groups[j].interval *= .26
			wave.spawn_span *= .85

func _populate(wave: WaveDefinition, formation: Array, regulars: int,
		visitors: Array[Species], finale: bool) -> void:
	var boss: SpawnGroup
	for row in formation:
		var group := SpawnGroup.new()
		var index: int = row[0]
		if index < 0 and visitors:
			group.species = visitors[(-index - 1) % visitors.size()]
		elif index == 4 and finale:
			boss = group
			group.species = units.back()
		else:
			group.species = discovery(absi(index) % regulars)
		group.count = row[1]
		group.interval = row[2]
		group.delay = row[3]
		# Maintenir la durée du groupe quand il contient des élites.
		match group.species.id:
			"ruchou", "transporteur", "fourgon", "moumoute":
				group.count = ceili(group.count * .4)
				group.interval *= 2.2
			"carapace", "pogo", "duolys", "sablot", "aimantin", "boreole", "lampion", "carillon", "perline":
				group.count = ceili(group.count * .55)
				group.interval *= 1.65
		if not group.species.boss:
			group.count *= CROWD
			wave.groups.append(group)
	if boss:
		# Le boss arrive avec sa garde de fin de vague.
		wave.groups.insert(wave.groups.size() - 1, boss)
		var guard := wave.groups.back() as SpawnGroup
		guard.count += CROWD - 1

## Une première rencontre dans les Jardins précède chaque variante de la Citadelle.
## Le calendrier change la pression sur le chemin, sans examiner la défense.
func _special(number: int, wave: WaveDefinition, original: Array) -> Array:
	match number:
		22, 27, 29:
			wave.regen_percent = {22: 6, 27: 12, 29: 24}[number]
			wave.title = "Floraison"
			wave.hint = "Soins de %d %% par seconde. Blessure profonde réduit les soins. Une Tour inhibitrice les coupe. Des tirs concentrés peuvent aussi suffire." % wave.regen_percent
			if number == 29:
				# Deux lignes de Moussus derrière des Aimantins et des Boréoles.
				return [[3, 5, .47, 0], [-2, 6, .35, 0], [-4, 5, .55, .4],
					[-2, 6, .36, 0], [1, 4, .45, .2]]
		24, 28:
			wave.armor = 26 if number == 24 else 350
			wave.title = "Plaques de grès"
			wave.hint = "Chaque coup perd %d dégâts. Privilégie les tirs lourds." % wave.armor
			if number == 28:
				wave.power *= .86
				return [[-4, 5, .6, 0], [-2, 6, .41, 0], [-5, 5, .57, .3],
					[0, 5, .48, .3], [2, 4, .5, .15]]
		21, 26, 30:
			wave.haste_percent = {21: 25, 26: 135, 30: 55}[number]
			wave.title = "Vent arrière"
			wave.hint = "Vitesse +%d %%. Ralentis le groupe dans une zone de tirs croisés." % wave.haste_percent
			if number == 26:
				return [[-4, 6, .48, 0], [-2, 6, .46, 0], [0, 7, .43, .16],
					[-3, 4, .57, .1], [-1, 6, .4, .2]]
	return original

func _arrival(rows: Array, count: int, wave: int) -> Array:
	var guests := {}
	var local := -1
	var relay := -1
	for i in rows.size():
		var index: int = rows[i][0]
		if index < 0:
			guests[(-index - 1) % count] = true
		elif local < 0:
			local = i
		else:
			relay = i
	if guests.size() != 1 or relay < 0:
		return rows
	var formation := rows.duplicate(true)
	var guest := wave % count
	if guest in guests:
		guest = (guest + 1) % count
	formation[relay][0] = -guest - 1
	return formation
