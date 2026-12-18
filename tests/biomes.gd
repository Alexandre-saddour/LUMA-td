extends SceneTree
## De la Lune de nacre à la Citadelle, avec la même ville et le même portefeuille.

const DEPARTS := {
	2: [7, 5, 9, 8, 4, 6],
	3: [6, 7, 2, 9, 5, 1],
	4: [9, 2, 7, 10, 4, 1],
	5: [5, 13, 4, 10, 6, 1],
	6: [2, 9, 3, 10, 8, 4],
	7: [8, 5, 6, 4, 2, 9],
	8: [7, 4, 3, 5, 15, 14],
	9: [4, 10, 5, 2, 11, 12],
	10: [10, 2, 1, 6, 5, 7],
	11: [4, 10, 2, 8, 12, 7],
	12: [1, 2, 6, 3, 15, 8],
	13: [3, 14, 12, 7, 4, 11],
	14: [3, 2, 6, 4, 7, 12],
	15: [9, 5, 1, 8, 10, 2],
	16: [10, 1, 5, 4, 7, 12],
	17: [10, 3, 14, 11, 9, 4],
	18: [12, 2, 6, 4, 9, 10],
	19: [6, 2, 11, 10, 12, 5],
	20: [7, 6, 10, 11, 4, 5],
	21: [4, 8, 3, 11, 9, 1],
	22: [10, 2, 9, 11, 3, 4],
	23: [11, 10, 1, 9, 8, 12],
	24: [13, 14, 10, 9, 12, 5],
	25: [8, 12, 11, 4, 3, 5],
	26: [4, 13, 10, 9, 14, 3],
	27: [6, 7, 9, 2, 14, 5],
	28: [6, 7, 3, 9, 8, 10],
	29: [11, 6, 7, 5, 12, 9],
	30: [10, 13, 9, 15, 8, 12],
}
const DISTANCES := [
	3189, 4495, 2955, 4406, 6481, 5280, 8720, 8555, 5606, 5026,
	4642, 6256, 4989, 6220, 5737, 4521, 5407, 6258, 5772, 6357,
	2492, 3736, 4828, 5901, 6699, 3040, 5831, 4877, 8107, 7137,
]
const SOCLES := [
	9, 11, 12, 12, 13, 11, 9, 16, 15, 14, 12, 16, 16, 14, 13,
	12, 16, 14, 14, 16, 13, 14, 16, 15, 15, 15, 17, 16, 16, 17,
]
const BOSS := ["roi", "mycelios", "sirocco", "floe", "azalee", "umbro"]
const BANQUISE := ["luciole", "luciole", "comete", "comete", "givre", "luciole"]
const TOURS := ["comete", "luciole", "givre", "comete", "luciole", "luciole"]
# Chaque numéro désigne le prochain achat ou palier de la tour correspondante.
const ACHATS := [0, 1, 0, 1, 0, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5]
var erreurs := 0

func _initialize() -> void:
	_parcourir.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(p: Vector2) -> void:
	for presse in [true, false]:
		var e := InputEventMouseButton.new()
		e.pressed = presse
		e.position = p
		e.button_index = MOUSE_BUTTON_LEFT
		root.push_input(e, true)

func _geometrie(n: int, carte: MapView, jeu: Simulation) -> void:
	var route := jeu.board.route
	var socles := jeu.board.slots
	_verifier(roundi(route.length) == DISTANCES[n - 1], "Longueur de la carte %d" % n)
	_verifier(jeu.towers.count(null) == socles.size() and socles.size() == SOCLES[n - 1], "Emplacements libres")
	_verifier(route.sample(0).origin.is_equal_approx(carte.get_node("Acces/Entree").position), "Portail")
	_verifier(route.sample(route.length).origin.is_equal_approx(carte.get_node("Acces/Sortie").position), "Serre")
	var points := PackedVector2Array()
	for distance in range(0, ceili(route.length), 2):
		points.append(route.sample(distance).origin)
	for i in socles.size():
		var proche := INF
		for point in points:
			proche = minf(proche, route.distance(point, socles[i]))
		for j in i:
			_verifier(route.distance(socles[i], socles[j]) > 114, "Socles superposés")
		_verifier(proche > 94.0, "Socle sur la piste")
		for tour in jeu.level.towers:
			_verifier(proche < tour.ranks[0].radius, "Socle hors de portée")

func _reparer(session: GameSession) -> void:
	session.menu("city")
	for id in ["port-1", "port-13"]:
		_verifier(session.build_in_city(id), "Réparation • " + id)
	session.menu("tech")
	for id in ["ARM_01", "ARM_03", "CHI_01", "CHI_02", "CHI_04"]:
		_verifier(session.research(id), "Recherche • " + id)
	session.back()
	_verifier(session.build_in_city("port-10"), "Reconstruction de l’Usine")
	session.menu("factory")
	for id in ["comete", "givre"]:
		_verifier(session.buy_model(id), "Achat • " + id)
	session.back()
	session.back()

func _jouer(n: int, session: GameSession) -> void:
	var jeu := session.game
	var depart := jeu.gold
	var livre := Bestiary.new(jeu.level)
	var boss := jeu.waves[11].boss
	_verifier(jeu.waves.size() == 12 and (boss.id if boss else "") == (BOSS[(n - 1) / 5] if n % 5 == 0 else ""), "Vagues et boss")
	var tours := BANQUISE if n in range(16, 21) else TOURS
	var butin := [0]
	jeu.events.killed.connect(func(mob: MobState): butin[0] += mob.loot)
	var achat := 0
	session.cycle_speed()
	session.cycle_speed()
	# Budget de référence indépendant de l'or économisé lors des parties précédentes.
	var reserve := depart - 150
	for i in 12:
		if n == 1:
			if i == 2:
				_reparer(session)
			for action in preload("res://tests/campagne.gd").PLAN_JARDIN[i]:
				_verifier(jeu.improve(action[0]) if action.size() == 1 else jeu.build(action[0], action[1]), "Ouverture du jardin")
		while n > 1 and achat < ACHATS.size():
			var index: int = ACHATS[achat]
			var socle: int = DEPARTS[n][index] - 1
			var tour := jeu.towers[socle]
			var prix := tour.next_rank.cost if tour else jeu.level.tower(tours[index]).ranks[0].cost
			if jeu.gold - reserve < prix:
				break
			_verifier(jeu.improve(socle) if tour else jeu.build(socle, tours[index]), "Achat")
			achat += 1
		session.launch()
		for tick in 2400:
			session.advance(0.05)
			if jeu.state != "wave":
				break
		_verifier(jeu.wave == i + 1 and jeu.state in ["ready", "won"], "Vague %d en échec sur la carte %d" % [i + 1, n])
		if not jeu.ongoing:
			break
	_verifier(jeu.state == "won" and jeu.life == 12 and jeu.mobs.is_empty() and jeu.defeated >= livre.total, "Victoire parfaite au niveau %d" % n)
	var depenses := 0
	for tour in jeu.towers:
		if tour:
			depenses += tour.paid
	var ville := 10 * 3 - 28 if n == 1 else 12 * 3
	# Une Figuine éclose ne rapporte plus son butin et les renforts sont gratuits.
	var gains: int = butin[0]
	for vague in jeu.waves:
		gains += vague.definition.reward
		_verifier(vague.resolved == vague.size, "Tous les renforts sont résolus")
	_verifier(gains <= livre.gold and (n in range(12, 16) or gains == livre.gold), "Plafond du bestiaire")
	_verifier(jeu.gold == depart + gains + ville - depenses, "Butin, achats et revenus de la ville")
	print("Niveau %d • %d px • %d créatures • %d cœurs • %d or" % [n, roundi(jeu.board.route.length), jeu.defeated, jeu.life, jeu.gold])

func _parcourir() -> void:
	var premier := preload("res://scenes/niveau_01.tscn").instantiate()
	premier.preferences = false
	premier.session.sound = false
	var ville: CityState = premier.session.city
	premier.session.wallet = GoldWallet.new(0)
	root.add_child(premier)
	current_scene = premier
	var solde := 0
	for n in range(1, SOCLES.size() + 1):
		var niveau := current_scene
		niveau.set_process(false)
		var session: GameSession = niveau.session
		_verifier(session.game.level.number == n and session.game.gold == solde and session.city == ville, "Continuité de la campagne")
		_geometrie(n, niveau.carte, session.game)
		_jouer(n, session)
		# Les améliorations communes sont financées par la première victoire.
		if session.modal != "won":
			break
		if n == 1:
			session.menu("city")
			session.menu("factory")
			for id in CityState.PLAYABLE_TOWERS:
				for stat in ["range", "speed"]:
					for palier in 3:
						_verifier(session.upgrade_model(id, stat), "Palier financé par le jardin")
			session.back()
			session.back()
		solde = session.game.gold
		if n < SOCLES.size():
			niveau.actualiser(0.0)
			var boutons: Dictionary = niveau.hud.layout.menu_buttons("won")
			_clic(boutons["level%d" % (n + 1)].get_center())
			await process_frame
			await process_frame
	print("Six biomes • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
