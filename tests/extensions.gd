extends SceneTree
## Une autre carte, une quatrième tour, une attaque et une espèce locales au test.
## Le niveau et le thème de production doivent rester intacts.

const SCENE := preload("res://scenes/niveau.tscn")
const MAP := preload("res://tests/plaine.tscn")
const LEVEL := preload("res://content/levels/jardin.tres")
const SKIN := preload("res://content/styles/orbital.tres")

class DoubleHit extends TowerAttack:
	func fire(combat: Combat, tower: TowerState, first: MobState, _nearby: Array[MobState], damage: int) -> void:
		ModuleImpact.apply(combat, tower, first, damage, true)
		ModuleImpact.apply(combat, tower, first, damage, true)

var _failures := 0
var _scene

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		push_error(message)

func _level() -> LevelDefinition:
	var tower := TowerDefinition.new()
	tower.id = "aurore"
	tower.display_name = "Aurore"
	tower.tag = "Double tir"
	tower.summary = "Touche deux fois la première cible."
	tower.attack = DoubleHit.new()
	for i in 4:
		var rank := TowerRank.new()
		rank.cost = 10 * (i + 1)
		rank.damage = 10 * (i + 1)
		rank.radius = 400
		tower.ranks.append(rank)

	var enemy := Species.new()
	enemy.id = "nuage"
	enemy.display_name = "Nuage"
	enemy.hp = 160
	enemy.loot = 7
	enemy.boss = true
	enemy.scale_hp = false
	var group := SpawnGroup.new()
	group.species = enemy
	var wave := WaveDefinition.new()
	wave.title = "Traversée"
	wave.power = 4.0
	wave.groups.append(group)

	var level := LevelDefinition.new()
	level.id = "plaine"
	level.number = 12
	level.title = "La plaine"
	level.start_life = 5
	level.start_gold = 110
	level.towers = LEVEL.towers.slice(0, 3)
	level.towers.append(tower)
	level.waves.append(wave)
	return level

func _skin() -> GameSkin:
	var skin := SKIN.duplicate() as GameSkin
	skin.towers = SKIN.towers.duplicate()
	skin.creatures = SKIN.creatures.duplicate()
	skin.towers["aurore"] = SKIN.towers.luciole
	skin.creatures["nuage"] = SKIN.creatures.meduse
	skin.mint = Color.GOLD
	skin.path_middle = Color.PINK
	return skin

func _key(code: int, shift := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.shift_pressed = shift
	event.pressed = true
	root.push_input(event, true)
	_scene.actualiser(0.0)

func _check_row() -> void:
	var hud: GameHud = _scene.hud
	_check(not hud.layout.scrollable and hud.layout.cards.size() == 4, "Quatre tours visibles ensemble.")
	for i in 4:
		var center := HudLayout.TOWER_ROW.get_center() + Vector2((i - 1.5) * HudLayout.TOWER_STRIDE, 0)
		_check(hud.hit(center) == "buy%d" % i, "Ordre de la liste de quatre tours.")

func _click(point: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = down
		root.push_input(event, true)
	_scene.actualiser(0.0)

func _run() -> void:
	_scene = SCENE.instantiate()
	_scene.preferences = false
	_scene.session.sound = false
	_scene.level = _level()
	_scene.carte = MAP.instantiate()
	_scene.carte.skin = _skin()
	_scene.add_child(_scene.carte)
	root.add_child(_scene)
	_scene.set_process(false)
	await process_frame
	var session: GameSession = _scene.session
	var game := session.game
	var hud: GameHud = _scene.hud
	var board := game.board
	_check(board.route.sample(0).origin == Vector2(225, 350), "Translation du chemin.")
	_check(board.route.y_scale == 0.5 and board.slots.size() == 2, "Projection et taille de la carte.")
	_check(board.slots[0] == Vector2(375, 450), "Translation des socles.")
	_check(game.life == 5 and game.gold == 110 and game.waves.size() == 1, "Paramètres du niveau.")
	_check(game.waves[0].boss.id == "nuage", "Boss de la nouvelle vague.")
	_check(hud.skin.mint == Color.GOLD and hud.layout.tower_count == 4, "Thème et catalogue.")
	_check_row()
	_key(KEY_B)
	_check(hud.atlas.pages.size() == 1 and hud.atlas.current.book.level == game.level, "Carte indépendante dans le bestiaire.")
	_check(hud.atlas.entry.species.id == "nuage" and hud.atlas.entry.counts.size() == 1, "Bestiaire de la vague de test.")
	_check(hud.atlas.current.theme.creatures.has("nuage"), "Thème personnalisé du bestiaire.")
	await process_frame
	_key(KEY_ESCAPE)
	_check(_scene.carte.get_node("Chemin").skin.path_middle == Color.PINK and SKIN.path_middle != Color.PINK,
			"Couleurs du chemin indépendantes du jardin.")
	_check_row()
	_click(hud.layout.cards[3].get_center())
	_check(session.buy == "aurore", "Choix de la quatrième tour à la souris.")
	_key(KEY_ESCAPE)
	hud.hover = "start"
	_key(KEY_TAB, true)
	_check(hud.hover == "buy3", "Maj + Tab revient sur la quatrième tour.")
	_key(KEY_TAB, true)
	_check(hud.hover == "buy2", "Navigation vers la tour précédente.")
	_key(KEY_TAB)
	_check(hud.hover == "buy3", "Tab avance vers la quatrième tour.")
	_key(KEY_TAB)
	_check(hud.hover == "start", "Le lancement suit la dernière tour.")
	_key(KEY_4)
	_check_row()
	_check(session.buy == "aurore" and hud.hit(hud.layout.cards[3].get_center()) == "buy3", "La quatrième tour reste à droite.")
	_click(board.slots[0])
	_click(board.slots[0])
	for i in 4:
		_key(KEY_A)
	var tower := game.towers[0]
	_check(tower.level == 2 and not tower.next_rank and game.gold == 50, "Niveau 3 maximal même avec un quatrième rang fourni.")
	_check(game.refund(0) == 60, "Remboursement de tous les rangs.")
	await process_frame
	_key(KEY_SPACE)
	session.advance(0.35)
	_scene.actualiser(0.0)
	_check(game.mobs.size() == 1 and game.mobs[0].hp == 100, "Points de vie fixes et double impact.")
	await process_frame
	session.advance(2.05)
	_scene.actualiser(0.0)
	_check(session.modal == "won" and game.gold == 57 and game.defeated == 1, "Double tir et récompense.")
	_check(session.best == 3 and game.level.stars(3) == 2 and game.level.stars(2) == 1, "Étoiles sur cinq cœurs.")
	await process_frame
	_key(KEY_ENTER)
	_check(session.game.towers[0] == null and session.game.gold == 57, "Nouvelle carte, solde conservé.")
	_check(LEVEL.towers.size() == 9 and SKIN.towers.size() == 9 and not SKIN.creatures.has("nuage") and SKIN.creatures.size() == 37,
			"Aucun effet sur les ressources partagées du jardin.")
	_scene.queue_free()
	await process_frame
	print("Extensions • %d erreur(s)" % _failures)
	quit(0 if _failures == 0 else 1)
