class_name GameSession
extends RefCounted
## Commandes de jeu indépendantes du périphérique, de l’affichage et du stockage.

signal menu_changed(name: String)
signal preferences_changed
signal feedback(cue: String)

const STEP := 1.0 / 60.0

var game: Simulation
var chosen := -1
var buy := ""
var confirm_sell := false
var message := {}
var modal := ""
var speed := 1
var sound := true
var music := false
var best := 0

var _return_to := ""
var _sell_timeout := 0.0
var _reserve := 0.0

var selected: TowerState:
	get:
		return game.towers[chosen] if chosen >= 0 else null

func start(simulation: Simulation) -> void:
	game = simulation
	game.events.launched.connect(_on_launch)
	game.events.spawned.connect(_on_spawn)
	game.events.cleared.connect(_on_clear)
	game.events.finished.connect(_on_finish)
	speed = 1
	_reserve = 0.0
	_return_to = ""
	cancel()
	menu("")

func advance(dt: float) -> void:
	if modal != "":
		return
	if message:
		message.time -= dt
		if message.time <= 0:
			message = {}
	if confirm_sell:
		_sell_timeout -= dt
		if _sell_timeout <= 0:
			confirm_sell = false
	_reserve += dt * (speed if game.state == "wave" else 1)
	while _reserve >= STEP and modal == "":
		_reserve -= STEP
		game.step(STEP)

func menu(name: String) -> void:
	if name == "help" or name == "retry":
		_return_to = modal
	modal = name
	confirm_sell = false
	menu_changed.emit(name)

func back() -> void:
	menu(_return_to)

func toggle_sound() -> void:
	sound = not sound
	preferences_changed.emit()

func toggle_music() -> void:
	music = not music
	if music:
		sound = true
	preferences_changed.emit()

func cancel() -> void:
	buy = ""
	chosen = -1
	confirm_sell = false
	_sell_timeout = 0.0
	message = {}

func launch() -> void:
	if modal == "" and game.state == "ready":
		cancel()
		game.launch()

func select_slot(i: int) -> void:
	if modal != "" or i < 0 or i >= game.towers.size():
		return
	if buy != "" and not game.towers[i]:
		_purchase(i, game.level.tower(buy))
		return
	var next := -1 if chosen == i else i
	cancel()
	chosen = next
	if chosen >= 0 and not selected:
		_notify("Sélectionne la tour à construire sur ce socle.")
	feedback.emit("select")

func select_card(index: int, drag := false) -> void:
	if modal != "" or index < 0 or index >= game.level.towers.size():
		return
	var tower := game.level.towers[index]
	var cost := tower.ranks[0].cost
	if game.gold < cost:
		_missing_gold(cost)
		return
	if not drag and chosen >= 0 and not selected:
		_purchase(chosen, tower)
		return
	var keep := drag or buy != tower.id
	cancel()
	if keep:
		if not game.towers.has(null):
			_refuse("Tous les socles sont occupés. Sélectionne une tour.")
			return
		buy = tower.id
		if drag:
			return
		_notify(tower.summary, false, 2.6)
	feedback.emit("select")

func _purchase(index: int, tower: TowerDefinition) -> void:
	if game.build(index, tower.id):
		cancel()
		_notify("%s en place !" % tower.display_name, false, 1.3)
	elif game.towers[index]:
		_refuse("Choisis un socle libre.")
	else:
		_missing_gold(tower.ranks[0].cost)

func improve() -> void:
	var tower := selected
	if modal != "" or not tower:
		return
	confirm_sell = false
	if not tower.next_rank:
		_refuse("Cette tour est déjà au niveau maximal.")
	elif game.improve(chosen):
		_notify("%s     •     Niveau %d" % [tower.definition.display_name, tower.level + 1], false, 1.5)
	else:
		_missing_gold(tower.next_rank.cost)

func sell() -> void:
	if modal != "" or not selected:
		return
	if not confirm_sell:
		confirm_sell = true
		_sell_timeout = 4.0
		feedback.emit("select")
		return
	var refund := game.refund(chosen)
	if game.sell(chosen):
		cancel()
		_notify("Tour vendue     •     +%d cristaux" % refund)

func _missing_gold(cost: int) -> void:
	_refuse("Il manque %d cristaux." % (cost - game.gold))

func _refuse(text: String) -> void:
	_notify(text, true)
	feedback.emit("invalid")

func _notify(text: String, alert := false, duration := 2.1) -> void:
	message = {"label": text, "bad": alert, "time": duration}

func _on_launch(number: int) -> void:
	_notify("Vague %d / %d     •     %s" % [number, game.waves.size(), game.current_wave.definition.title])

func _on_spawn(mob: MobState) -> void:
	if mob.species.boss:
		_notify("%s est là !     •     %d cœurs en jeu." % [mob.species.display_name, mob.species.hurt], true, 3.0)

func _on_clear(number: int, reward: int) -> void:
	_notify("Vague %d réussie     •     Bonus  +%d cristaux" % [number, reward], false, 2.4)

func _on_finish(won: bool) -> void:
	if won:
		best = maxi(best, game.level.stars(game.life))
		preferences_changed.emit()
	cancel()
	menu(game.state)
