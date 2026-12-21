@tool
class_name BiomeRoster
extends Resource
## Calendrier des rencontres de la campagne. Les renforts de scénario restent gérés par Encounters.

@export var units: Array[Species]

# Temps entre la première et la dernière apparition, en secondes de jeu.
const SPANS := [34, 54, 59, 56, 61, 58, 62, 67, 70, 67, 72, 81, 77, 85, 90]
const CROWD := 3
# Indices de formation. Les parcours courts conservent les rencontres spéciales
# (8 et 9) et la dernière traversée. Les trois renforts précèdent le boss.
const SHORT := [0, 1, 2, 3, 4, 8, 9, 14]
const STANDARD := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 14]
const FINALE := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]
const SCHEDULES := [SHORT, SHORT, STANDARD, STANDARD, FINALE]

const TITLES := ["Les premiers pas", "Sur les talons", "En rangs serrés",
	"Le premier relais", "Deux par deux", "La grande traversée",
	"À contretemps", "Le grand détour", "La poursuite",
	"La relève", "Le rempart", "Les éclaireurs", "La tenaille", "La garde rapprochée",
	"La dernière traversée"]
# Fraction de la puissance finale. Le premier biome commence près du PV de base.
const PRESSURE := [0.15, 0.19, 0.24, 0.30, 0.36, 0.42, 0.50, 0.59, 0.68, 0.78, 0.9, 0.92, 0.95, 0.98, 1.0]
const INCOME := [80, 101, 122, 134, 144, 153, 162, 165, 171, 175, 180, 188, 196, 205, 213]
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
	if units.size() != 5:
		return false
	var seen := {}
	for i in units.size():
		if not units[i] or units[i].boss != (i == 4) or seen.has(units[i].id):
			return false
		seen[units[i].id] = true
	return true

func make_waves(number: int, visitors: Array[Species], final_power: float) -> Array[WaveDefinition]:
	var result: Array[WaveDefinition] = []
	if number < 1 or not is_valid():
		return result
	var latest := (number - 1) % 5
	var biome := floori((number - 1) / 5.0)
	var regulars := mini(latest + 1, 4)
	var loot_advance := 0
	for i: int in SCHEDULES[latest]:
		var wave := WaveDefinition.new()
		wave.title = TITLES[i]
		wave.spawn_span = SPANS[i]
		var budget: int = INCOME[i] + biome * 6
		wave.power = maxf(1.0 + .11 * i, final_power * PRESSURE[i])
		var formation: Array = GROUPS[i]
		if i == 9:
			formation = _special(number, wave, formation)
		if number == 26 and i == 8:
			wave.title = "La déferlante"
			wave.haste_percent = 205
			wave.armor = 40
			wave.momentum_armor = 260
			wave.hint = "Vitesse +205 %, armure 40 à 300 selon la vitesse. Ralentis le groupe avant de tirer."
			# Les trois salves rapides sont entrecoupées d’escortes.
			formation = [[0, 18, .025, 0], [-1, 8, .48, .3], [0, 16, .025, .4],
				[-4, 8, .45, .2], [0, 16, .025, .4], [-3, 7, .48, .3]]
		if i == 0 and latest < 4:
			wave.title = units[latest].display_name
			wave.hint = units[latest].guide
			if latest > 0:
				formation = [[latest, 2, 1.45, 0], [0, 5, 1.05, .35]]
		if i == GROUPS.size() - 1 and latest == 4:
			wave.title = units[4].display_name
			wave.hint = units[4].guide
			budget += 100 + units[4].loot
		# Sur la première carte d’un biome, une seule espèce locale existe.
		# Intercaler une seconde escorte au lieu de répéter le même bloc.
		if latest == 0 and visitors.size() >= 2 and i >= 2:
			formation = _arrival(formation, visitors.size(), i)
		var loot := _populate(wave, formation, regulars, visitors, latest == 4)
		# Une foule peut distribuer plus que le budget de sa vague en butin.
		# Garder chaque pièce gagnée et réduire les primes suivantes sur la carte.
		var remaining := budget - loot - loot_advance
		wave.reward = maxi(5, remaining)
		loot_advance = wave.reward - remaining
		result.append(wave)
	return result

func _populate(wave: WaveDefinition, formation: Array, regulars: int,
		visitors: Array[Species], finale: bool) -> int:
	var loot := 0
	var boss: SpawnGroup
	for row in formation:
		var group := SpawnGroup.new()
		var index: int = row[0]
		if index < 0 and visitors:
			group.species = visitors[(-index - 1) % visitors.size()]
		elif index == 4 and finale:
			boss = group
			group.species = units[4]
		else:
			group.species = units[absi(index) % regulars]
		group.count = row[1]
		group.interval = row[2]
		group.delay = row[3]
		# Maintenir la durée du groupe quand il contient des élites.
		match group.species.id:
			"ruchou", "transporteur", "fourgon", "moumoute":
				group.count = ceili(group.count * .4)
				group.interval *= 2.2
			"carapace", "duolys", "sablot", "aimantin", "boreole", "lampion", "carillon", "perline":
				group.count = ceili(group.count * .55)
				group.interval *= 1.65
		if not group.species.boss:
			group.count *= CROWD
			wave.groups.append(group)
			loot += group.count * group.species.loot
	if boss:
		# Le boss arrive avec sa garde de fin de vague.
		wave.groups.insert(wave.groups.size() - 1, boss)
		var guard := wave.groups.back() as SpawnGroup
		guard.count += CROWD - 1
		loot += boss.species.loot + (CROWD - 1) * guard.species.loot
	return loot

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
			wave.haste_percent = {21: 25, 26: 135, 30: 80}[number]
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
