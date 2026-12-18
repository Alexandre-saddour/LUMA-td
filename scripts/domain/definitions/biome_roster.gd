@tool
class_name BiomeRoster
extends Resource
## Un calendrier partagé par les six biomes. Chaque groupe référence un rang
## de découverte, jamais le nom d’une créature d’un autre biome.

@export var units: Array[Species]

const TITLES := ["Les premiers pas", "Sur les talons", "En rangs serrés",
	"Le premier relais", "Deux par deux", "La grande traversée",
	"À contretemps", "Le grand détour", "La poursuite",
	"La relève", "Le dernier rempart", "La dernière traversée"]
const POWER := [1.0, 1.08, 1.27, 1.46, 1.75, 2.1, 2.48, 3.12, 3.8, 4.59, 5.45, 6.3]
# Recette avec tous les ennemis arrêtés, hors ville. Le bonus compense les
# différences de butin pour conserver les achats possibles entre deux vagues.
const INCOME := [80, 101, 120, 147, 158, 172, 194, 188, 209, 212, 239, 321]
# Rang (0 à 3), effectif, intervalle, délai. Le rang 4 désigne le boss.
const GROUPS := [
	[[0, 7, 1.16, 0]],
	[[0, 4, 0.86, 0], [1, 6, 0.81, 1.5]],
	[[0, 8, 0.46, 0], [2, 2, 1.24, 1.3], [0, 5, 0.5, 0.7]],
	[[3, 6, 0.77, 0], [1, 7, 0.56, 1.2], [2, 3, 1.15, 0.85]],
	[[2, 4, 0.92, 0], [0, 7, 0.45, 0.8], [1, 6, 0.44, 0.8], [2, 2, 0.95, 0]],
	[[1, 5, 0.5, 0], [3, 6, 0.6, 1.2], [2, 4, 0.86, 0], [3, 5, 0.48, 0.8]],
	[[2, 5, 0.89, 0], [1, 7, 0.39, 0.45], [3, 7, 0.53, 0.9], [2, 3, 0.84, 0.6]],
	[[0, 7, 0.32, 0], [3, 6, 0.49, 0.7], [2, 5, 0.71, 1.4], [1, 7, 0.38, 0.65]],
	[[3, 8, 0.46, 0], [1, 6, 0.33, 0.6], [3, 7, 0.42, 0.8], [2, 5, 0.76, 1]],
	[[2, 6, 0.75, 0], [0, 5, 0.34, 0.9], [1, 8, 0.31, 0.54], [2, 6, 0.72, 0.75]],
	[[2, 5, 0.75, 0], [3, 7, 0.46, 0.74], [1, 7, 0.33, 0.8], [3, 6, 0.49, 0.63], [2, 4, 0.61, 0.7]],
	[[0, 6, 0.42, 0], [2, 5, 0.77, 0.65], [4, 1, 0.6, 1.4], [1, 8, 0.44, 0.78], [3, 6, 0.52, 0.66], [2, 4, 0.69, 0.8]],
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

func make_waves(number: int) -> Array[WaveDefinition]:
	var result: Array[WaveDefinition] = []
	if number < 1 or not is_valid():
		return result
	var latest := (number - 1) % 5
	var regulars := mini(latest + 1, 4)
	for i in GROUPS.size():
		var wave := WaveDefinition.new()
		wave.title = TITLES[i]
		wave.reward = INCOME[i]
		wave.power = POWER[i]
		var formation: Array = GROUPS[i]
		if i == 0 and latest < 4:
			# Présenter dès l’ouverture la nouvelle mécanique avec peu de voisins.
			wave.title = units[latest].display_name
			wave.hint = units[latest].guide
			if units[latest].id == "carapace":
				formation = [[latest, 1, 2.15, 0], [0, 6, 1.05, 0.35]]
			elif latest > 0:
				formation = [[latest, 2, 1.35, 0], [0, 5, 1.05, 0.35]]
		if i == GROUPS.size() - 1:
			if latest in [1, 3]:
				wave.reward += 25
			if latest == 4:
				wave.title = units[4].display_name
				wave.hint = units[4].guide
		for row in formation:
			var group := SpawnGroup.new()
			var index: int = row[0]
			if index >= regulars and not (index == 4 and latest == 4):
				index %= regulars
			group.species = units[index]
			group.count = row[1]
			group.interval = row[2]
			group.delay = row[3]
			# Espacer les porteurs de renforts, les soutiens et les cibles résistantes.
			match group.species.id:
				"ruchou", "transporteur", "fourgon", "moumoute", "perline":
					group.count = ceili(group.count * 0.4)
					group.interval *= 2.2
				"duolys", "sablot", "aimantin", "boreole", "lampion", "carillon":
					group.count = ceili(group.count * 0.6)
					group.interval *= 1.55
			wave.groups.append(group)
			wave.reward -= group.count * group.species.loot
		result.append(wave)
	return result
