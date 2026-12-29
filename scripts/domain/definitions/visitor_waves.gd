extends RefCounted
## Chaque ligne désigne une vague jouée, pas l'indice de la formation de base.
## Manœuvre, deux espèces déjà rencontrées, effectif ajouté, durée totale.
## La première espèce représente un tiers du groupe. La seconde fournit le reste.
enum { CHASE, PINCER, RELIEF, BURST, CONVOY }
const TITLES := ["La chasse", "Les deux fronts", "La relève", "La percée", "Le convoi"]
const PLANS := {
	8: {
		7: [RELIEF, "pogo", "pom", 12, 57], 9: [PINCER, "pom", "filou", 18, 60],
		11: [CHASE, "pogo", "filou", 18, 58], 12: [BURST, "pogo", "pom", 18, 83],
	},
	9: {
		3: [CHASE, "carapace", "filou", 9, 48], 5: [RELIEF, "pogo", "filou", 15, 52],
		7: [BURST, "carapace", "pogo", 18, 54], 8: [CONVOY, "pogo", "filou", 24, 58],
		10: [PINCER, "carapace", "filou", 30, 52],
	},
	10: {
		4: [PINCER, "carapace", "pom", 12, 44], 6: [BURST, "pom", "filou", 18, 44],
		8: [CHASE, "carapace", "filou", 18, 45], 10: [RELIEF, "pom", "filou", 21, 48],
		11: [CONVOY, "carapace", "pom", 21, 47], 12: [PINCER, "pom", "filou", 24, 50],
		14: [BURST, "carapace", "filou", 27, 47], 15: [CHASE, "carapace", "pom", 36, 46],
	},
	11: {
		3: [CONVOY, "bouchon", "pom", 9, 50], 4: [CHASE, "pom", "vifollet", 12, 53],
		5: [BURST, "bouchon", "pom", 18, 48], 6: [PINCER, "pom", "vifollet", 21, 54],
		7: [RELIEF, "bouchon", "pom", 18, 48], 8: [CONVOY, "bouchon", "vifollet", 36, 67],
	},
	12: {
		3: [BURST, "lampion", "filou", 9, 52], 5: [CHASE, "moussu", "filou", 18, 52],
		6: [CONVOY, "lampion", "moussu", 24, 57], 7: [PINCER, "moussu", "filou", 27, 55],
		8: [RELIEF, "lampion", "filou", 42, 72],
	},
	13: {
		3: [PINCER, "carapace", "meduse", 12, 49], 5: [BURST, "pogo", "meduse", 21, 53],
		6: [CONVOY, "bouchon", "pogo", 24, 53], 8: [RELIEF, "pogo", "meduse", 27, 56],
		9: [CHASE, "carapace", "pogo", 30, 58], 10: [BURST, "bouchon", "meduse", 36, 53],
	},
	14: {
		4: [CHASE, "moussu", "sautille", 18, 54], 6: [CONVOY, "lampion", "pom", 24, 56],
		7: [RELIEF, "pom", "sautille", 27, 59], 9: [PINCER, "moussu", "pom", 36, 57],
		11: [BURST, "lampion", "sautille", 36, 59], 12: [CONVOY, "moussu", "pom", 45, 70],
	},
	15: {
		3: [RELIEF, "bouchon", "filou", 12, 47], 5: [PINCER, "lampion", "pogo", 18, 54],
		6: [CHASE, "pogo", "filou", 24, 51], 8: [BURST, "bouchon", "pogo", 30, 51],
		10: [CONVOY, "lampion", "filou", 30, 54], 12: [CHASE, "bouchon", "filou", 36, 56],
		13: [PINCER, "lampion", "pogo", 36, 58], 15: [RELIEF, "bouchon", "pogo", 39, 81],
	},
	16: {
		3: [CHASE, "galeo", "pom", 18, 46], 4: [RELIEF, "lampion", "meduse", 21, 52],
		5: [PINCER, "sablot", "pom", 27, 53], 6: [BURST, "galeo", "meduse", 36, 50],
		7: [CONVOY, "lampion", "pom", 42, 52], 8: [CHASE, "sablot", "meduse", 30, 78],
	},
	17: {
		3: [BURST, "carapace", "vifollet", 18, 48], 4: [CONVOY, "bouchon", "figue", 24, 48],
		5: [RELIEF, "galeo", "vifollet", 30, 49], 6: [CHASE, "bouchon", "vifollet", 39, 52],
		7: [PINCER, "galeo", "figue", 24, 54], 8: [BURST, "bouchon", "vifollet", 24, 54],
	},
	18: {
		3: [PINCER, "moussu", "filou", 18, 45], 4: [BURST, "bouchon", "chapardeur", 24, 40],
		5: [CHASE, "galeo", "filou", 36, 42], 7: [CONVOY, "bouchon", "filou", 30, 53],
		8: [RELIEF, "galeo", "chapardeur", 33, 54], 10: [PINCER, "moussu", "filou", 33, 57],
		11: [CHASE, "bouchon", "chapardeur", 42, 59], 12: [BURST, "galeo", "filou", 42, 65],
	},
	19: {
		3: [RELIEF, "sablot", "pom", 15, 51], 5: [CONVOY, "lampion", "meduse", 21, 55],
		6: [PINCER, "pogo", "pom", 24, 52], 7: [BURST, "sablot", "meduse", 30, 52],
		8: [CHASE, "pogo", "meduse", 33, 55], 10: [CONVOY, "lampion", "pom", 39, 51],
		11: [RELIEF, "pogo", "pom", 30, 63],
	},
	20: {
		3: [CONVOY, "lampion", "galeo", 12, 57], 5: [PINCER, "galeo", "sautille", 18, 60],
		7: [CHASE, "bouchon", "sautille", 18, 62], 8: [BURST, "galeo", "meduse", 21, 65],
		10: [RELIEF, "bouchon", "meduse", 24, 67], 11: [PINCER, "lampion", "sautille", 24, 72],
	},
	21: {
		3: [BURST, "perline", "vifollet", 21, 48], 4: [PINCER, "duvet", "filou", 27, 49],
		5: [CONVOY, "lampion", "figue", 33, 51], 6: [RELIEF, "duvet", "vifollet", 42, 56],
		8: [CHASE, "perline", "filou", 15, 87],
	},
	22: {
		3: [RELIEF, "galeo", "pom", 21, 45], 4: [CHASE, "moumoute", "meduse", 27, 50],
		5: [BURST, "duvet", "pom", 30, 53], 6: [CONVOY, "lampion", "meduse", 42, 53],
		8: [PINCER, "galeo", "pom", 54, 87],
	},
	23: {
		3: [CONVOY, "boreole", "sautille", 18, 54], 4: [BURST, "moussu", "chapardeur", 27, 52],
		5: [RELIEF, "bouchon", "sautille", 30, 57], 6: [CHASE, "duvet", "chapardeur", 36, 54],
		7: [CONVOY, "boreole", "duvet", 18, 63], 9: [PINCER, "bouchon", "chapardeur", 27, 70],
	},
	24: {
		3: [CHASE, "glissou", "meduse", 15, 48], 5: [RELIEF, "carapace", "glissou", 21, 58],
		6: [PINCER, "sablot", "meduse", 24, 56], 8: [CONVOY, "lampion", "glissou", 30, 58],
		11: [BURST, "duvet", "meduse", 24, 66], 12: [CHASE, "sablot", "glissou", 30, 85],
	},
	25: {
		3: [PINCER, "figue", "filou", 15, 54], 5: [CHASE, "galeo", "filou", 24, 58],
		7: [CONVOY, "boreole", "duvet", 27, 60], 8: [BURST, "lampion", "figue", 30, 57],
		10: [RELIEF, "duvet", "filou", 36, 63], 12: [PINCER, "galeo", "filou", 42, 64],
		14: [CONVOY, "lampion", "duvet", 48, 65], 15: [BURST, "boreole", "galeo", 48, 71],
	},
	26: {
		3: [CHASE, "duolys", "pom", 30, 42], 4: [PINCER, "glissou", "meduse", 48, 39],
		5: [CONVOY, "lampion", "galeo", 45, 54], 8: [BURST, "glissou", "meduse", 75, 58],
	},
	27: {
		3: [BURST, "perline", "meduse", 18, 52], 4: [RELIEF, "carapace", "figue", 24, 51],
		5: [CHASE, "duvet", "meduse", 30, 55], 6: [PINCER, "carillon", "perline", 27, 65],
		8: [CONVOY, "carillon", "duvet", 39, 76],
	},
	28: {
		3: [PINCER, "glissou", "chapardeur", 18, 57], 5: [RELIEF, "vifollet", "chapardeur", 15, 61],
		8: [CHASE, "glissou", "filou", 18, 66], 9: [BURST, "transporteur", "chapardeur", 24, 70],
		12: [CONVOY, "moumoute", "vifollet", 24, 83],
	},
	29: {
		3: [RELIEF, "moussu", "pom", 21, 53], 4: [CONVOY, "boreole", "meduse", 24, 51],
		6: [BURST, "ruchou", "pom", 24, 54], 7: [CHASE, "sablot", "meduse", 30, 56],
		9: [PINCER, "moussu", "pom", 30, 66], 11: [RELIEF, "sablot", "meduse", 42, 64],
		12: [CONVOY, "boreole", "pom", 48, 72],
	},
	30: {
		3: [CONVOY, "lampion", "galeo", 21, 52], 4: [PINCER, "duvet", "sautille", 24, 50],
		6: [CHASE, "galeo", "sautille", 27, 54], 8: [RELIEF, "carillon", "duvet", 30, 59],
		9: [BURST, "lampion", "sautille", 36, 63], 11: [CHASE, "duvet", "sautille", 42, 62],
		12: [CONVOY, "boreole", "galeo", 48, 65], 14: [PINCER, "carillon", "duvet", 54, 69],
		15: [RELIEF, "boreole", "sautille", 60, 74],
	},
}

static func _group(unit: Species, count: int, interval: float, delay: float) -> SpawnGroup:
	var g := SpawnGroup.new()
	g.species = unit
	g.count = count
	g.interval = interval
	g.delay = delay
	return g

static func arrange(wave: WaveDefinition, number: int, index: int, guests: Dictionary) -> int:
	if number not in PLANS or index not in PLANS[number]:
		return 0
	var plan: Array = PLANS[number][index]
	if not guests.has(plan[1]) or not guests.has(plan[2]):
		return 0
	var leader: Species = guests[plan[1]]
	var followers: Species = guests[plan[2]]
	var count: int = plan[3] / 3
	var groups := wave.groups
	var middle := groups.size() / 2
	wave.spawn_span = plan[4]
	# Ne pas masquer les noms et conseils des rencontres spéciales.
	if wave.hint.is_empty():
		wave.title = TITLES[plan[0]] + " · " + str(index)
	match plan[0]:
		CHASE:
			# Resserrer les intervalles du second groupe derrière la tête.
			groups.insert(0, _group(leader, count, .39, 0))
			groups.insert(1, _group(followers, count * 2, .14, .8))
		PINCER:
			# Une attaque initiale et une deuxième poussée en queue.
			groups.insert(0, _group(leader, count, .21, 0))
			groups.append(_group(followers, count * 2, .17, 1.6))
		RELIEF:
			# Deux départs distincts séparés par un répit.
			groups.insert(middle, _group(leader, count, .24, .4))
			groups.insert(middle + 1, _group(followers, count * 2, .27, 3.2))
		BURST:
			# Une seule percée compacte au milieu de la colonne.
			groups.insert(middle, _group(leader, count, .16, 1.4))
			groups.insert(middle + 1, _group(followers, count * 2, .12, 0))
		CONVOY:
			# Répartir les soutiens à l'intérieur de deux pelotons.
			var first := count / 2
			for i in [middle, 0]:
				var size := first if i == 0 else count - first
				groups.insert(i, _group(leader, size, .24, .5))
				groups.insert(i + 1, _group(followers, size * 2, .29, 0))
	return count * (leader.loot + 2 * followers.loot)
