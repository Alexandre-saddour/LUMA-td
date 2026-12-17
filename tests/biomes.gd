extends SceneTree
## Parcours des six terrains XL avec la même ville et le même portefeuille.

const DEPARTS := {
	4: [13, 7, 5, 14, 15, 4], 5: [10, 13, 9, 8, 5, 3], 6: [2, 13, 1, 6, 8, 3],
	7: [12, 9, 13, 11, 14, 4], 8: [11, 10, 6, 7, 2, 12], 9: [2, 13, 5, 4, 3, 11],
}
const DISTANCES := [6887, 5455, 7002, 9315, 6256, 7166]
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
	_verifier(roundi(route.length) == DISTANCES[n-4], "Longueur de la carte %d" % n)
	_verifier(jeu.towers.count(null) == socles.size() and socles.size() == (17 if n == 5 else 16), "Emplacements libres")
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
		_verifier(proche > carte.get_node("Chemin").largeur / 2.0 + 57, "Socle sur la piste")
		for tour in jeu.level.towers:
			_verifier(proche < tour.ranks[0].radius, "Socle hors de portée")

func _jouer(n: int, session: GameSession) -> void:
	var jeu := session.game
	var depart := jeu.gold
	var livre := Bestiary.new(jeu.level)
	_verifier(jeu.waves.size() == 12 and jeu.waves.back().boss.id == "roi", "Vagues et boss")
	var achat := 0
	session.cycle_speed()
	session.cycle_speed()
	# Budget de référence indépendant de l'or économisé lors des parties précédentes.
	var reserve := depart - 150
	for i in 12:
		while achat < ACHATS.size():
			var index: int = ACHATS[achat]
			var socle: int = DEPARTS[n][index] - 1
			var tour := jeu.towers[socle]
			var prix := tour.next_rank.cost if tour else jeu.level.tower(TOURS[index]).ranks[0].cost
			if jeu.gold - reserve < prix:
				break
			_verifier(jeu.improve(socle) if tour else jeu.build(socle, TOURS[index]), "Achat")
			achat += 1
		session.launch()
		for tick in 2400:
			session.advance(0.05)
			if jeu.state != "wave":
				break
		_verifier(jeu.wave == i + 1 and jeu.state in ["ready", "won"], "Vague %d en échec sur la carte %d" % [i + 1, n])
		if not jeu.ongoing:
			break
	_verifier(jeu.state == "won" and jeu.life == 12 and jeu.defeated == livre.total, "Victoire parfaite au niveau %d" % n)
	var depenses := 0
	for tour in jeu.towers:
		if tour:
			depenses += tour.paid
	_verifier(jeu.gold == depart + livre.gold + 12 * 2 - depenses, "Butin, bonus et deux lieux réparés")
	print("Niveau %d • %d px • %d créatures • %d cœurs • %d or" % [n, roundi(jeu.board.route.length), jeu.defeated, jeu.life, jeu.gold])

func _parcourir() -> void:
	var premier := preload("res://scenes/niveau_04.tscn").instantiate()
	premier.preferences = false
	premier.session.sound = false
	var ville := preload("res://tests/balance.gd").ville_equipee()
	premier.session.city = ville
	root.add_child(premier)
	current_scene = premier
	var solde := 150
	for n in DEPARTS:
		var niveau := current_scene
		niveau.set_process(false)
		var session: GameSession = niveau.session
		_verifier(session.game.level.number == n and session.game.gold == solde and session.city == ville, "Continuité de la campagne")
		_geometrie(n, niveau.carte, session.game)
		_jouer(n, session)
		solde = session.game.gold
		if n < 9:
			niveau.actualiser(0.0)
			var boutons: Dictionary = niveau.hud.layout.menu_buttons("won")
			_clic(boutons["level%d" % (n + 1)].get_center())
			await process_frame
			await process_frame
	print("Six biomes • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
