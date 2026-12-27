extends SceneTree
## Depuis la racine du projet, après import des ressources, exécuter
## godot --headless --script res://tests/balance.gd

const LEVEL := preload("res://content/levels/jardin.tres")
const MAP := preload("res://scenes/jardin.tscn")
const STEP := 1.0 / 60.0
const MAX_STEPS := 14400

# Chaque action précède une vague. [socle, nom] construit, [socle] améliore.
const COMET_FIRST := [
	[7, "comete"], [4, "luciole"], [6, "luciole"], [6], [7], [6]
]
const LASER_FIRST := [
	[1, "luciole"], [4, "luciole"], [6, "comete"], [1], [6], [6]
]

var board: BoardLayout
var failures := 0

# Profil de référence pour tester les tours à budget constant après déblocage.
static func ville_equipee() -> CityState:
	var ville := CityState.new(Luma.campaign())
	ville.restore(PackedStringArray(["technologie", "usine"]),
			PackedStringArray(["explosif", "givre"]), {"givre": {}, "comete": {}})
	return ville


func _initialize() -> void:
	var completed := _check_all()
	if completed and failures == 0:
		print("OK • Jardin d’éveil, achats, revenus de la ville, victoires et défaites.")
		quit(0)
	else:
		quit(1)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _check_all() -> bool:
	var garden := MAP.instantiate()
	var path = garden.get_node("Chemin")
	var width: float = path.largeur
	board = garden.layout()
	_check(LEVEL.validation_error().is_empty(), LEVEL.validation_error())
	_check(board.validation_error(LEVEL).is_empty(), board.validation_error(LEVEL))
	var entrance: Vector2 = garden.get_node("Acces/Entree").position
	var exit_position: Vector2 = garden.get_node("Acces/Sortie").position
	garden.free()
	_check(board.slots.size() == 15, "Quinze socles attendus.")
	_check(board.starters.is_empty(), "Aucune tour dans la scène du jardin.")
	if failures > 0:
		return false
	var game := Simulation.new(LEVEL, board, Luma.campaign(), null, ville_equipee())
	_check(game.towers.count(null) == 15, "Les quinze socles doivent être libres.")
	_check(game.waves.size() == 6, "Six vagues attendues.")
	_check(Array(Bestiary.new(LEVEL).entries[1].counts) == [0, 2, 4, 6, 8, 10], "Carapaces du Jardin")
	_check(game.gold == 150 and game.life == 12, "Budget ou vie de départ incorrects.")
	_check(board.route.sample(0.0).origin.is_equal_approx(entrance), "Le chemin doit partir du portail.")
	_check(board.route.sample(board.route.length).origin.is_equal_approx(exit_position), "Le chemin doit finir à la serre.")
	var clearance := INF
	for s in range(ceili(board.route.length)):
		var point := board.route.sample(float(s)).origin
		for position in board.slots:
			clearance = minf(clearance, board.route.distance(position, point))
	_check(clearance > width * 0.5 + 57.0, "Un socle empiète sur le chemin.")
	print("Parcours • %.2f px, socle le plus proche à %.2f px de l’axe." % [board.route.length, clearance])

	_check(not game.build(-1, "givre"), "Construction sur un socle inexistant.")
	_check(game.build(1, "luciole") and game.gold == 75, "Achat de la première Luciole.")
	_check(not game.build(1, "luciole"), "Construction sur un socle occupé.")
	_check(game.sell(1) and game.gold == 150, "Remboursement intégral avant le lancement.")
	_check(game.build(6, "comete") and game.gold == 0, "Achat de Comète incorrect.")
	_check(not game.improve(6) and not game.build(2, "luciole"), "Le budget peut devenir négatif.")
	_check(game.sell(6) and game.gold == 150, "Remboursement de Comète incorrect.")
	_check(game.build(1, "luciole") and game.gold == 75, "Rachat de la Luciole impossible.")
	_check(game.launch() and game.refund(1) == 56, "Revente en cours de vague incorrecte.")

	var empty := Simulation.new(LEVEL, board, Luma.campaign(), GoldWallet.new(0))
	_check(empty.towers.count(null) == 15 and not empty.build(2, "givre"), "Jardin sans or ni tour.")
	_check(empty.build(1, "luciole") and not empty.build(2, "luciole"), "Une seule Luciole offerte à la fois.")
	_check(empty.sell(1) and empty.gold == 0, "Retirer la Luciole offerte ne crée pas d’or.")
	empty.wallet.credit(74)
	_check(empty.build(4, "luciole") and empty.gold == 74, "Placement avec un solde inférieur au prix minimal.")
	empty.wallet.credit(21)
	_check(empty.improve(4) and empty.gold == 0 and empty.refund(4) == 95, "Seule l’amélioration est remboursable.")
	_check(empty.sell(4) and empty.build(1, "luciole") and empty.gold == 20, "Retour au prix normal.")

	for slot in board.slots.size():
		var opening := Simulation.new(LEVEL, board, Luma.campaign(), GoldWallet.new(0))
		_check(opening.build(slot, "luciole") and opening.launch(), "Première Luciole offerte")
		for tick in MAX_STEPS:
			opening.step(STEP)
			if opening.state != "wave":
				break
		_check(opening.life == 12 and opening.gold == 89, "Ouverture sur le socle %d • %d or, %d cœurs" % [slot + 1, opening.gold, opening.life])

	for plan in [COMET_FIRST, LASER_FIRST]:
		var result := _run(plan)
		_check(result.state == "won" and result.life == 12, "Victoire parfaite attendue.")
		_check(result.gold == 150 + 1816 + 8 * 2 - result.tower_spending, "Économie de référence modifiée.")
		_check(result.defeated == 291, "Les 291 créatures doivent être arrêtées.")
		_check(not result.sell(1) and not result.launch(), "La victoire doit clore la partie.")
	var loss := _run([])
	_check(loss.state == "lost" and loss.life == 0 and loss.wave == 1, "Défaite sans tour attendue à la vague 1.")
	_check(loss.gold == 150 and loss.defeated == 0, "Défaite de référence modifiée.")
	var city := ville_equipee()
	_check(city.research.learn("ARM_07", GoldWallet.new(Research.TECH.ARM_07.gold)), "Assemblage modulaire pour l’Atelier")
	var funds := GoldWallet.new(23085 - 185 - 285)
	for id in city.sites:
		if id not in city.built:
			_check(city.build(id, funds), "Réparation de " + id)
	var win := _run(LASER_FIRST, city)
	_check(win.gold == 150 + 1816 + 8 * 469 - win.tower_spending and win.current_wave.city_income == 2 * 469, "Huit revenus avec 100 de bonheur, dernière vague comprise.")
	var defeat := _run([], city)
	_check(defeat.gold == 150 and defeat.current_wave.city_income == 0, "Aucun revenu de la ville sur la vague perdue.")
	return true


func _run(plan: Array, city := ville_equipee()) -> Simulation:
	var game := Simulation.new(LEVEL, board, Luma.campaign(), null, city)
	var events := {"win": 0, "lose": 0, "boss": 0, "clear": 0}
	game.events.finished.connect(func(won: bool): events["win" if won else "lose"] += 1)
	game.events.spawned.connect(func(mob: MobState): events.boss += int(mob.species.boss))
	game.events.cleared.connect(func(_number: int, _reward: int): events.clear += 1)
	for i in range(game.waves.size()):
		if not game.ongoing:
			break
		if i < plan.size():
			var cmd: Array = plan[i]
			if cmd.size() == 2:
				_check(game.build(cmd[0], cmd[1]), "Construction impossible avant la vague %d." % (i + 1))
			elif cmd.size() == 1:
				_check(game.improve(cmd[0]), "Amélioration impossible avant la vague %d." % (i + 1))
		_check(game.launch() and not game.launch(), "Lancement ou verrouillage des vagues incorrect.")
		for tick in range(MAX_STEPS):
			game.step(STEP)
			if game.state != "wave":
				break
		_check(game.state != "wave", "La vague %d ne se termine pas." % (i + 1))
		if i < 2 and not plan.is_empty():
			_check(game.life == 12, "Les deux premières vagues doivent préserver la serre.")
	if plan.is_empty():
		_check(events.get("lose") == 1, "Signal de défaite incorrect.")
	else:
		_check(events.get("win") == 1 and events.get("boss") == 0, "Une victoire sans boss au jardin.")
		_check(events.get("clear") == 5, "Les cinq premières vagues donnent un bonus.")
	print("Vague %d • %d cœurs, %d or, %d créatures arrêtées." % [
		game.wave, game.life, game.gold, game.defeated
	])
	return game
