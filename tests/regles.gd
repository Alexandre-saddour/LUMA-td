extends SceneTree
## Contrats de simulation sans carte Godot, HUD, textures ni son.

const LEVEL := preload("res://content/levels/jardin.tres")
var _failures := 0

func _initialize() -> void:
	var curve := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	var path := GroundPath.new(curve, 0.5)
	var board := BoardLayout.new(path)
	board.add_slot(Vector2(100, 50))
	_validation(board)
	_rythme()
	_slows(path)
	_projectiles(board)
	_sessions(board)
	_preferences()
	print("Règles et sauvegarde • %d erreur(s)" % _failures)
	quit(0 if _failures == 0 else 1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)

func _validation(board: BoardLayout) -> void:
	var level := LEVEL.duplicate() as LevelDefinition
	level.towers = LEVEL.towers.duplicate()
	level.towers.append(level.towers.front())
	_check(not level.validation_error().is_empty(), "Deux tours portent le même identifiant.")
	level.towers.pop_back()
	var empty := WaveDefinition.new()
	level.waves = [empty]
	_check(not level.validation_error().is_empty(), "Vague vide acceptée.")
	empty.groups.append(SpawnGroup.new())
	_check(not level.validation_error().is_empty(), "Groupe sans espèce accepté.")
	var invalid := BoardLayout.new(GroundPath.new(PackedVector2Array(), 1))
	invalid.add_slot(Vector2.ZERO)
	_check(not invalid.validation_error(LEVEL).is_empty(), "Chemin vide accepté.")
	board.starters[0] = "inconnue"
	_check(not board.validation_error(LEVEL).is_empty(), "Tour de départ inconnue acceptée.")
	board.starters.clear()
	_check(board.validation_error(LEVEL).is_empty(), "Carte valide refusée.")

func _rythme() -> void:
	var wave := WaveRun.new(LEVEL.waves.front())
	var sorties: Array[int] = []
	var spawn := func(_kind: Species, _power: float, index: int): sorties.append(index)
	_check(wave.size == 21 and wave.definition.groups.size() == 1, "Une seule colonne de 21 Pom.")
	wave.reinforcements = 1
	wave.advance(19.0, spawn)
	_check(sorties.size() > 7 and sorties.size() < 21, "Les départs continuent avec les premiers ennemis en jeu.")
	wave.advance(16.0, spawn)
	_check(sorties == range(21) and wave.size == 22, "Tous les départs ont lieu même si un renfort reste sur la piste.")
	_check(is_equal_approx(wave._times[-1] - wave._times[0], 34.0), "Durée du défilé.")
	var dense := WaveRun.new(LEVEL.waves.back())
	var ecarts: Array[float] = []
	for i in range(1, dense._times.size()):
		ecarts.append(dense._times[i] - dense._times[i - 1])
	_check(ecarts.min() > 0.0 and ecarts.max() > 4 * ecarts.min(), "Accélérations et respirations dans la vague.")
	var libre := WaveDefinition.new()
	libre.groups = wave.definition.groups
	var exacte := WaveRun.new(libre)
	_check(is_equal_approx(exacte._times[-1], libre.first_spawn + 20 * libre.groups[0].interval), "Intervalles manuels conservés.")

func _slows(route: GroundPath) -> void:
	var species := Species.new()
	species.slow_factor = 0.5
	species.speed = 100
	var mob := MobState.new(1, species, 1.5, 0.0, Vector2.ZERO)
	_check(mob.hp == 60, "Multiplicateur de vie.")
	mob.slow_down(0.8, 2.0)
	mob.slow_down(0.4, 3.0)
	mob.slow_down(0.4, 1.0)
	mob.advance(route, 1.0, 1.0)
	_check(is_equal_approx(mob.distance, 60), "Le ralentissement le plus fort doit primer.")
	mob.advance(route, 1.0, 2.0)
	_check(is_equal_approx(mob.distance, 140), "Le ralentissement faible doit reprendre.")
	mob.advance(route, 1.0, 3.0)
	_check(is_equal_approx(mob.distance, 240), "Le dernier ralentissement doit expirer.")

func _projectiles(board: BoardLayout) -> void:
	var game := Simulation.new(LEVEL, board, Luma.campaign(), null, preload("res://tests/balance.gd").ville_equipee())
	_check(not game.build(0, "inconnue") and game.gold == 150, "Achat d’une tour inconnue.")
	_check(game.build(0, "comete") and game.launch(), "Lancement du test de projectile.")
	game.step(0.35)
	_check(game.projectiles.size() == 1, "Projectile absent.")
	_check(not game.sell(0) and game.towers[0] != null and game.gold == 0, "Revente refusée pendant la vague.")
	_check(game._shop.sell(0, true) and game.gold == 112, "Retrait en vol.")
	game.step(0.4)
	_check(game.projectiles.is_empty() and game.mobs[0].hp == 2, "Impact après la revente.")

func _sessions(board: BoardLayout) -> void:
	var a := Luma.new_session()
	var b := Luma.new_session()
	a.start(LEVEL, board)
	b.start(LEVEL, board)
	a.select_card(0)
	a.select_slot(0)
	a.select_slot(0)
	a.sell()
	a.advance(4.1)
	a.sell()
	_check(a.confirm_sell and a.game.towers[0] != null, "Expiration de la confirmation de vente.")
	a.launch()
	a.select_slot(0)
	a.sell()
	_check(not a.confirm_sell and a.game.towers[0] != null, "Vente refusée pendant la vague dans la session.")
	a.cancel()
	a.advance(1.0)
	_check(a.game.wave == 1 and b.game.wave == 0 and b.game.time == 0, "Horloges indépendantes.")
	_check(b.game.towers[0] == null and b.game.gold == 150 and b.game.waves[0].resolved == 0,
			"Deux profils indépendants conservent leurs propres tours, or et vagues.")
	a.game._end_wave()
	var or_avant := a.game.gold
	_check(a.game.state == "ready" and a.game.sell(0) and a.game.gold == or_avant + 56, "Revente autorisée entre deux vagues.")
	a.start(LEVEL, board)
	_check(a.game.gold == or_avant + 56 and a.game.towers[0] == null, "Recommencer conserve le solde du joueur.")

func _preferences() -> void:
	var path := "user://test_luma_%s_%s.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var store := Preferences.new(path)
	var session := Luma.new_session()
	session.profile.record_stars(LEVEL.id, 3)
	session.set_sound_volume(0.65)
	session.toggle_sound()
	_check(store.save(session, LEVEL.id) == OK, "Écriture du premier niveau.")
	var other := Luma.new_session()
	store.read(other, "plaine")
	_check(other.best == 0 and not other.sound and is_equal_approx(other.remembered_sound_volume(), 0.65),
			"Le son et son niveau mémorisé sont globaux, le record local au niveau.")
	other.profile.record_stars("plaine", 2)
	other.set_music_volume(0.42)
	_check(other.music and not other.sound and is_equal_approx(other.music_volume, 0.42),
			"La musique reste indépendante du volume des sons.")
	_check(store.save(other, "plaine") == OK, "Écriture du second niveau.")
	var saved := ConfigFile.new()
	_check(saved.load(path) == OK, "Lecture de la sauvegarde.")
	_check(saved.get_value("niveau_1", "etoiles") == 3 and saved.get_value("plaine", "etoiles") == 2,
			"Conservation du meilleur résultat du jardin.")
	store.read(session, LEVEL.id)
	_check(session.music and not session.sound and is_equal_approx(session.music_volume, 0.42)
			and is_equal_approx(session.remembered_sound_volume(), 0.65), "Partage des volumes audio.")
	session.toggle_sound()
	_check(session.sound and is_equal_approx(session.sound_volume, 0.65), "Réactivation du son au volume mémorisé.")
	# Compatibilité avec les anciennes sauvegardes sans clés de volume.
	var legacy := ConfigFile.new()
	legacy.set_value("audio", "sons", true)
	legacy.set_value("audio", "musique", true)
	_check(legacy.save(path) == OK, "Écriture d’une sauvegarde audio antérieure.")
	var migrated := Luma.new_session()
	store.read(migrated, LEVEL.id)
	_check(migrated.sound and migrated.music and is_equal_approx(migrated.sound_volume, 1.0)
			and is_equal_approx(migrated.music_volume, 1.0), "Anciennes préférences audio converties à 100 %.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
