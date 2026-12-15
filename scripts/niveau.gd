@tool
extends Node2D
## Assemblage du niveau. Seule cette scène relie simulation, périphériques et stockage.

## Ressource des vagues, des tours disponibles et des règles économiques.
@export var level: LevelDefinition:
	set(value):
		level = value
		_preview()

## Instance d’une scène héritée de carte.tscn.
@export var carte: MapView:
	set(value):
		carte = value
		_preview()

@onready var audio = $Audio
@onready var hud: GameHud = $Interface/HUD

var session: GameSession
var controls: LevelControls
var preferences := true
var _storage: Preferences
var _board: BoardLayout
var _windowed_mode := Window.MODE_MAXIMIZED

func _init() -> void:
	if not Engine.is_editor_hint():
		session = GameSession.new()
		_storage = Preferences.new()

func _preview() -> void:
	if Engine.is_editor_hint() and is_node_ready():
		hud.preview(level, carte.skin if is_instance_valid(carte) else null)

func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		set_process_input(false)
		_preview()
		return
	var error := _configuration_error()
	if not error.is_empty():
		push_error("%s • %s" % [name, error])
		set_process(false)
		set_process_input(false)
		return
	if preferences:
		_storage.read(session, level.id)
	_apply_audio()
	controls = LevelControls.new(session, carte, hud)
	controls.restart_requested.connect(recommencer)
	controls.fullscreen_requested.connect(_toggle_fullscreen)
	session.preferences_changed.connect(_save)
	session.feedback.connect(audio.play)
	session.menu_changed.connect(func(menu: String): audio.pause(not menu.is_empty()))
	get_window().focus_exited.connect(controls.focus_lost)
	get_window().mouse_exited.connect(controls.leave)
	recommencer()

func _configuration_error() -> String:
	if not level or not carte or not carte.skin:
		return "Choisis le niveau, la carte et son thème."
	var error := level.validation_error()
	if not error.is_empty():
		return error
	error = carte.slot_error()
	if not error.is_empty():
		return error
	_board = carte.layout()
	error = _board.validation_error(level)
	if not error.is_empty():
		return error
	return carte.skin.validation_error(level)

func _apply_audio() -> void:
	audio.enable(session.sound)
	audio.music(session.music)

func _save() -> void:
	_apply_audio()
	if preferences:
		var result := _storage.save(session, level.id)
		if result != OK:
			push_warning("Impossible de sauvegarder les préférences (%s)." % error_string(result))

func _toggle_fullscreen() -> void:
	var window := get_window()
	if window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		window.mode = _windowed_mode
	else:
		_windowed_mode = window.mode
		window.mode = Window.MODE_FULLSCREEN

func recommencer() -> void:
	var game := Simulation.new(level, _board)
	session.start(game)
	carte.bind(game)
	hud.bind(session, carte.skin)
	audio.listen(game.events, carte.skin)
	actualiser(0.0)

func _input(event: InputEvent) -> void:
	controls.handle(event)

func actualiser(dt: float) -> void:
	var delta := dt if session.modal == "" else 0.0
	carte.actualiser(session.game, session.chosen, controls.hover_slot, session.buy, delta)
	hud.refresh()

func _process(delta: float) -> void:
	session.advance(minf(delta, 0.1))
	actualiser(delta)
