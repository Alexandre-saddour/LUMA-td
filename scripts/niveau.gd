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

## Le registre de campagne contient aussi la scène courante. L'atlas la garde à sa place.
@export var destinations: Dictionary[int, String]

@onready var audio = $Audio
@onready var hud: GameHud = $Interface/HUD

var session: GameSession
var controls: LevelControls
var preferences := true
var _storage: Preferences
var _board: BoardLayout
var _apercus_en_charge: Dictionary[int, String] = {}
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
		if session.wallet:
			# Le profil vient de la carte précédente. Seul le record change.
			session.best = _storage.records().get(level.id, 0)
		else:
			_storage.read(session, level.id)
	session.started.connect(_lier_partie)
	session.skins_changed.connect(_equiper)
	_apply_audio()
	controls = LevelControls.new(session, carte, hud)
	controls.restart_requested.connect(recommencer)
	controls.new_game_requested.connect(_nouvelle_partie)
	var autres := destinations.keys()
	autres.erase(level.number)
	autres.sort()
	if not autres.is_empty():
		# Les résultats proposent deux raccourcis. L’atlas garde toutes les destinations.
		if autres.size() > 2:
			var debut := clampi(autres.bsearch(level.number) - 1, 0, autres.size() - 2)
			autres = autres.slice(debut, debut + 2)
		hud.layout.set_destinations(autres)
		controls.level_requested.connect(_changer_niveau)
	controls.fullscreen_requested.connect(_toggle_fullscreen)
	session.preferences_changed.connect(_save)
	session.feedback.connect(audio.play)
	session.menu_changed.connect(_afficher_menu)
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

func _equiper() -> void:
	carte.equip(session.collection, session.game)
	hud.bind(session, carte.skin)
	hud.atlas.refresh_skins(session.collection)

func _save() -> void:
	_apply_audio()
	_write_profile()

func _write_profile() -> void:
	if preferences:
		var result := _storage.save(session, level.id)
		if result != OK:
			push_warning("Impossible de sauvegarder les préférences (%s)." % error_string(result))

func _save_wave() -> void:
	# Sauvegarde le butin d’une vague interrompue sans écrire un fichier par ennemi.
	if session and session.game and session.game.state == "wave":
		_write_profile()

func _exit_tree() -> void:
	for chemin in _apercus_en_charge.values():
		ResourceLoader.load_threaded_get(chemin)
	_apercus_en_charge.clear()
	# Une partie en pause est déjà sauvegardée. Elle peut aussi avoir été effacée.
	if session and session.modal.is_empty():
		_save_wave()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_save_wave()

func _toggle_fullscreen() -> void:
	var window := get_window()
	if window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		window.mode = _windowed_mode
	else:
		_windowed_mode = window.mode
		window.mode = Window.MODE_FULLSCREEN

func _afficher_menu(menu: String) -> void:
	audio.pause(not menu.is_empty())
	if not menu.is_empty():
		_save_wave()
	if menu != "atlas":
		return
	var atlas := hud.atlas
	if atlas.pages.is_empty():
		var numeros := destinations.keys()
		if not numeros.has(level.number):
			numeros.append(level.number)
		numeros.sort()
		atlas.request_preview.connect(_apercu)
		atlas.setup(session, hud.layout, carte.skin, _storage.records() if preferences else {}, numeros)
	atlas.refresh_record()

func _preparer_voisines() -> void:
	# Décoder les textures à l'avance, puis dessiner au plus un aperçu par
	# image quand la rangée est immobile. Aucun niveau voisin n'est lancé.
	for numero in hud.atlas.neighbours():
		if not _apercus_en_charge.has(numero):
			var chemin := destinations[numero]
			if ResourceLoader.load_threaded_request(chemin, "PackedScene") == OK:
				_apercus_en_charge[numero] = chemin
	if hud.atlas.scrolling():
		return
	for numero in _apercus_en_charge.keys():
		if ResourceLoader.load_threaded_get_status(_apercus_en_charge[numero]) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_apercu(numero)
			break

func _apercu(numero: int) -> void:
	if numero == level.number:
		var apercu := (load(carte.scene_file_path) as PackedScene).instantiate() as MapView
		if not apercu.skin:
			apercu.skin = carte.skin
		hud.atlas.add_map(level, apercu, session.collection)
		return
	var autre := _instancier_niveau(numero)
	if not autre:
		return
	# Seule la carte entre dans l'arbre. Aucune autre partie n'est lancée.
	var apercu := autre.get("carte") as MapView
	apercu.owner = null
	apercu.get_parent().remove_child(apercu)
	hud.atlas.add_map(autre.get("level"), apercu, session.collection)
	autre.free()

func _instancier_niveau(numero: int, chemin := "") -> Node:
	if chemin.is_empty():
		chemin = destinations[numero]
	var scene: PackedScene
	if _apercus_en_charge.get(numero) == chemin:
		_apercus_en_charge.erase(numero)
		scene = ResourceLoader.load_threaded_get(chemin) as PackedScene
	else:
		scene = load(chemin) as PackedScene
	if not scene:
		push_error("Niveau introuvable • %s" % chemin)
		return null
	var suivant = scene.instantiate()
	if not suivant.get("level") is LevelDefinition or suivant.level.number != numero or not suivant.get("carte") is MapView:
		suivant.free()
		push_error("La scène %s ne correspond pas au niveau %d." % [chemin, numero])
		return null
	return suivant

func _changer_niveau(numero: int) -> void:
	var suivant := _instancier_niveau(numero)
	if not suivant:
		return
	suivant.session.wallet = session.wallet
	suivant.session.collection = session.collection
	suivant.session.city = session.city
	suivant.session.target_defaults = session.target_defaults
	suivant.session.strategic_models = session.strategic_models
	_ouvrir_niveau(suivant)

func _nouvelle_partie() -> void:
	if session.modal != "new_game":
		return
	var jardin := _instancier_niveau(1, ProjectSettings.get_setting("application/run/main_scene"))
	if not jardin:
		session.reset_failed()
		return
	if preferences and _storage.reset_progress() != OK:
		jardin.free()
		session.reset_failed()
		return
	jardin.session.wallet = GoldWallet.new(0)
	_ouvrir_niveau(jardin)

func _ouvrir_niveau(suivant: Node) -> void:
	suivant.preferences = preferences
	suivant._storage = _storage
	suivant._windowed_mode = _windowed_mode
	suivant.session.sound = session.sound
	suivant.session.music = session.music
	var result := get_tree().change_scene_to_node(suivant)
	if result != OK:
		suivant.free()
		push_error("Changement de niveau impossible • %s" % error_string(result))

func recommencer() -> void:
	_save_wave()
	session.start(level, _board)

func _lier_partie() -> void:
	if hud.camera:
		hud.camera.ensemble()
	var game := session.game
	game.events.built.connect(_write_profile.unbind(1))
	game.events.upgraded.connect(_write_profile.unbind(1))
	game.events.sold.connect(_write_profile.unbind(2))
	carte.bind(game, session.collection)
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
	if session.modal == "atlas":
		_preparer_voisines()
