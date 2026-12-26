extends SceneTree
## Préparation des tours de la carte courante, y compris si l'achat, le
## changement de collection ou le départ arrivent pendant un décodage.

const LEVEL := preload("res://scenes/niveau_30.tscn")
var errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(valid: bool, message: String) -> void:
	if not valid:
		errors += 1
		push_error(message)

func _run() -> void:
	var level := LEVEL.instantiate()
	level.preferences = false
	var session: GameSession = level.session
	session.profile.prologue = "complete"
	session.profile.wallet = GoldWallet.new(100000)
	session.skip_story = true
	session.sound = false
	root.add_child(level)
	level.set_process(false)
	var cache = level._planches
	_check(cache.ready.is_empty() and not cache.loading, "Aucune lecture au démarrage")
	_check(cache.waiting.keys() == ["luciole"], "Seule la Luciole est disponible")
	session.city.unlock_all()
	session.collection.unlock_all()
	session.skins_changed.emit()
	_check(cache.waiting.size() == 9, "Neuf modèles disponibles après déblocage")
	var start := Engine.get_process_frames()
	while Engine.get_process_frames() == start:
		await process_frame
	level.hud.hover = "buy8"
	level.actualiser(0.0)
	var theme: GameSkin = level.carte.skin
	var priority: TowerSkin = theme.towers[session.game.catalog[8].id]
	_check(cache.loading == priority.rig_path(), "Première carte survolée en priorité • %s / %s" % [cache.loading, priority.rig_path()])
	_check(session.game.build(0, session.game.catalog[8].id), "Pose immédiate")
	level.actualiser(1.0 / 60)
	var actor: Node = level.carte._tours[0]
	_check(actor._rig != null and actor._montage != null, "Montage dès le premier dessin")
	var deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline:
		await process_frame
		level.actualiser(1.0 / 60)
		if cache.waiting.is_empty():
			break
	_check(cache.ready.size() == 9 and cache.waiting.is_empty(), "Préparation terminée • %s / %s / %s" % [cache.ready.keys(), cache.waiting, cache.loading])
	var old_path := theme.towers.luciole.rig_path()
	_check(theme.towers.luciole.combat_rig() == cache.ready.get(old_path), "Planche partagée")
	session.collection.toggle("luciole_A")
	session.skins_changed.emit()
	_check(not cache.ready.has(old_path) and cache.ready.size() == 8, "Libération de l'apparence remplacée")
	await process_frame
	level.actualiser(0.0)
	_check(cache.loading == theme.towers.luciole.rig_path(), "Nouvelle planche uniquement")
	var path: String = cache.loading
	level.free()
	_check(cache.ready.is_empty() and cache.waiting.is_empty() and not cache.loading, "Sortie immédiate")
	deadline = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline:
		await process_frame
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			break
	_check(ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, "Requête libérée")
	print("Planches de tours • %d erreur(s)" % errors)
	quit(int(errors > 0))
