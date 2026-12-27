extends RefCounted
## Un seul propriétaire de la limite globale, attaché à la fenêtre du jeu.
## Les mesures restent en mémoire, indépendantes du profil et de la simulation.

const IDLE_US := 1_250_000
const MINIMIZED_FPS := 30
const WARMUP_US := 2_000_000
const WINDOW_US := 4_000_000
const RECOVERY_US := 60_000_000
const MAX_RECOVERY_US := 8 * RECOVERY_US

var _window: Window
var _external := 0
var _written := 0
var _screen := -1
var _size := Vector2i.ZERO
var _window_mode := -1
var _next_check := 0
var _awake_until := 0
var _idle_pause := false
var _mode := ""
var _target := 60
var _reduced := false
var _trial := false
var _cooldown := RECOVERY_US
var _active_us := 0
var _game := 0
var _wave := 0
var _last_time := -1
var _last_drawn := 0
var _start := 0
var _intervals := PackedInt32Array()
var _slow := 0
var _good := 0

var game_limit: int:
	get:
		return 60 if _reduced and not _trial else _target

func attach(window: Window, mode: String) -> void:
	_window = window
	_written = Engine.max_fps
	_external = _written
	refresh_display(mode)
	_apply(game_limit)

func detach() -> void:
	if _window and Engine.max_fps == _written:
		Engine.max_fps = _external
	_window = null
	_idle_pause = false
	_discard_samples()

func refresh_display(mode: String) -> void:
	if not _window:
		return
	var screen := _window.current_screen
	var hz := DisplayServer.screen_get_refresh_rate(screen)
	_configure(mode, hz, screen, _window.size, _window.mode, _external)
	_next_check = Time.get_ticks_usec() + 1_000_000

func _configure(mode: String, hz: float, screen: int, size: Vector2i, window_mode: int, external: int) -> void:
	var target := 60
	if mode == "fluidite":
		target = 120
	elif mode == "auto" and is_finite(hz) and hz > 0.0:
		target = clampi(roundi(hz), 1, 120)
	if external > 0:
		target = mini(target, external)
	# Une minimisation seule ne remet pas en cause le palier appris en combat.
	if window_mode == Window.MODE_MINIMIZED:
		window_mode = _window_mode
	if _mode == mode and _screen == screen and _size == size and _window_mode == window_mode and _target == target:
		return
	_mode = mode
	_screen = screen
	_size = size
	_window_mode = window_mode
	_target = target
	_discard_samples()
	_reduced = false
	_cooldown = RECOVERY_US

func _apply(limit: int) -> void:
	_written = mini(limit, _external) if _external > 0 else limit
	if Engine.max_fps != _written:
		Engine.max_fps = _written

func change_mode(mode: String) -> void:
	if mode != _mode:
		refresh_display(mode)

func wake() -> void:
	_awake_until = Time.get_ticks_usec() + IDLE_US
	if _window and _written == 15 and Engine.max_fps == _written:
		_apply(60)

func interrupt() -> void:
	_discard_samples()
	wake()

func game_delta(delta: float) -> float:
	# L’entrée réveille la fenêtre avant _process, mais Godot fournit encore
	# l’intervalle de la pause à 15 FPS. Ne jouer qu’une trame à la reprise.
	return minf(delta, 1.0 / game_limit) if _idle_pause else delta

func frame(session: GameSession, hud: GameHud, focused: bool, transition: bool, visible: bool) -> void:
	if not _window:
		return
	var now := Time.get_ticks_usec()
	if Engine.max_fps != _written:
		_external = Engine.max_fps
		_next_check = 0
	if now >= _next_check or _mode != session.mode_affichage:
		refresh_display(session.mode_affichage)
	var menu := transition or not session.modal.is_empty() or hud.dialogue_visible
	var game := session.game
	var minimized := _window.mode == Window.MODE_MINIMIZED
	var combat := _mode == "auto" and _target > 60 and not menu and focused and visible \
		and game.state == "wave" and _window.has_focus() \
		and not minimized and _window.visible and DisplayServer.window_can_draw(_window.get_window_id())
	if combat:
		_observe(now, Engine.get_frames_drawn(), game.get_instance_id(), game.wave)
	elif _last_time >= 0:
		_discard_samples()
	var limit := game_limit
	_idle_pause = false
	if menu:
		var busy := session.modal != "pause" or transition or hud.dialogue_visible or hud.achievement_toast.active \
			or (not hud.hover.is_empty() and not hud.keyboard_selection) or hud.towers.is_processing()
		if busy:
			_awake_until = now + IDLE_US
		_idle_pause = now >= _awake_until
		limit = 15 if _idle_pause else 60
	if minimized and session.run_in_background:
		limit = mini(limit, MINIMIZED_FPS)
	_apply(limit)
	if hud.layout.game_fps_cap != game_limit:
		hud.layout.game_fps_cap = game_limit

func _discard_samples() -> void:
	_last_time = -1
	_intervals.clear()
	_slow = 0
	_good = 0
	if _trial:
		_trial = false
		_active_us = 0

func _observe(now: int, drawn: int, game: int, wave: int) -> void:
	if game != _game or wave != _wave:
		_discard_samples()
		_game = game
		_wave = wave
		if _reduced and _active_us >= _cooldown:
			_trial = true
			_active_us = 0
	if _last_time < 0:
		_last_drawn = drawn
		_last_time = now
		_start = now + WARMUP_US
		return
	# Une boucle sans rendu ne compte pas comme image. Une interruption
	# prolongée (occultation, veille) invalide la fenêtre de mesure.
	var elapsed := now - _last_time
	if elapsed > 250_000 or drawn < _last_drawn:
		_discard_samples()
		return
	if drawn == _last_drawn:
		return
	var frames := drawn - _last_drawn
	var warming := _last_time < _start
	_last_time = now
	_last_drawn = drawn
	if _reduced and not _trial:
		_active_us += elapsed
		return
	if warming:
		return
	# Une fenêtre à 120 Hz contient normalement 480 images.
	if _intervals.size() + frames > 1024:
		_discard_samples()
		return
	for i in frames:
		_intervals.append(roundi(float(elapsed) / frames))
	if now - _start < WINDOW_US:
		return
	_intervals.sort()
	var fps := _intervals.size() * 1_000_000.0 / (now - _start)
	var p95 := _intervals[ceili(0.95 * _intervals.size()) - 1]
	_start = now
	_intervals.clear()
	var overloaded := fps < _target * 0.8 and p95 > 1_500_000.0 / _target
	_slow = _slow + 1 if overloaded else 0
	_good = 0 if overloaded else _good + 1
	if _slow >= 3:
		if _trial:
			_cooldown = mini(_cooldown * 2, MAX_RECOVERY_US)
		_reduced = true
		_trial = false
		_active_us = 0
		_discard_samples()
	elif _trial and _good >= 3:
		_trial = false
		_reduced = false
		_cooldown = RECOVERY_US
