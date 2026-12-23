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

const ScreenTransition := preload("res://scripts/presentation/hud/screen_transition.gd")
const Prologue := preload("res://scripts/presentation/hud/prologue.gd")
var _transition: ScreenTransition
var _prologue: Prologue
var _arrivee := false
var _vignette := Rect2()
var _bouton_depart: HudLayout.ButtonShape
var session: GameSession
var controls: LevelControls
var _extended_sky: ExtendedSky
var preferences := true
var _storage: Preferences
var _board: BoardLayout
var _apercus_en_charge: Dictionary[int, String] = {}
var _windowed_mode := Window.MODE_MAXIMIZED
var _leaving := false
var _save_elapsed := 0.0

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
	var run := {}
	if preferences:
		if session.wallet:
			# Le profil vient de la carte précédente. Seul le record change.
			var saved_records := _storage.records()
			for id in saved_records:
				session.records[id] = maxi(session.records.get(id, 0), saved_records[id])
			session.best = session.records.get(level.id, 0)
		else:
			run = _storage.active_run()
			if _reprendre_carte(run):
				return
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
		var index := autres.bsearch(level.number)
		var prochain: int = autres[index] if index < autres.size() else 0
		# Seule la défaite propose deux raccourcis vers les cartes voisines.
		if autres.size() > 2:
			var debut := clampi(index - 1, 0, autres.size() - 2)
			autres = autres.slice(debut, debut + 2)
		hud.layout.set_destinations(autres, prochain)
		controls.level_requested.connect(_changer_niveau)
	controls.fullscreen_requested.connect(_toggle_fullscreen)
	session.preferences_changed.connect(_save)
	session.achievements.unlocked.connect(_on_achievement_unlocked)
	session.feedback.connect(audio.play)
	session.menu_changed.connect(_afficher_menu)
	get_window().focus_exited.connect(controls.focus_lost)
	get_window().mouse_exited.connect(controls.leave)
	# Le serveur sans écran fournit une fenêtre fictive carrée. Les simulations
	# automatisées utilisent le format de référence sauf si elles fixent leur taille.
	if DisplayServer.get_name() == "headless" and get_window().size == Vector2i(64, 64):
		get_window().size = Vector2i(HudLayout.REFERENCE_SIZE)
	_extended_sky = ExtendedSky.new(carte)
	add_child(_extended_sky)
	_prologue = Prologue.new(session, hud, carte, audio)
	$Interface.add_child(_prologue)
	if DisplayServer.get_name() != "headless":
		_transition = ScreenTransition.new(hud, carte)
		$Interface.add_child(_transition)
	get_viewport().size_changed.connect(_resize_display)
	_resize_display()
	if run.is_empty() or not _storage.resume(session, level, _board, run):
		recommencer()
	if _transition and _arrivee and not session.story_active:
		_transition.arrive(_vignette, _bouton_depart)

func _reprendre_carte(run: Dictionary) -> bool:
	if scene_file_path != ProjectSettings.get_setting("application/run/main_scene") or run.get("id", "") in ["", level.id]:
		return false
	var numero: Variant = run.get("number")
	if not numero is int or not destinations.has(numero):
		return false
	var niveau := _instancier_niveau(numero)
	if not niveau:
		return false
	if niveau.level.id != run.id:
		niveau.free()
		return false
	niveau._storage = _storage
	set_process(false)
	set_process_input(false)
	_ouvrir_sauvegarde.call_deferred(niveau)
	return true

func _ouvrir_sauvegarde(niveau: Node) -> void:
	var result := get_tree().change_scene_to_node(niveau)
	if result != OK:
		niveau.free()
		push_warning("Impossible de rouvrir la carte (%s)." % error_string(result))
		_storage.read(session, level.id)
		set_process(true)
		set_process_input(true)
		_ready()

func _resize_display() -> void:
	if _transition:
		_transition.finish()
	controls.reset()
	hud.resize_display()
	_extended_sky.resize(hud.layout.visible_area)
	if session.game:
		actualiser(0.0)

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

func _on_achievement_unlocked(_id: String) -> void:
	_write_profile()

func _write_profile() -> void:
	if preferences and not _leaving and session and session.game:
		_save_elapsed = 0.0
		var result := _storage.save(session, level.id)
		if result != OK:
			push_warning("Impossible de sauvegarder les préférences (%s)." % error_string(result))

func _exit_tree() -> void:
	for chemin in _apercus_en_charge.values():
		ResourceLoader.load_threaded_get(chemin)
	_apercus_en_charge.clear()
	if not Engine.is_editor_hint():
		if session and session.achievements.unlocked.is_connected(_on_achievement_unlocked):
			session.achievements.unlocked.disconnect(_on_achievement_unlocked)
		_write_profile()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		_write_profile()

func _toggle_fullscreen() -> void:
	var window := get_window()
	if window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]:
		window.mode = _windowed_mode
	else:
		_windowed_mode = window.mode
		window.mode = Window.MODE_FULLSCREEN

func _afficher_menu(menu: String) -> void:
	if _transition:
		_transition.settle_camera()
	audio.pause(not menu.is_empty())
	if not menu.is_empty():
		_write_profile()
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
	if not destinations.has(numero):
		return
	var suivant := _instancier_niveau(numero)
	if not suivant:
		return
	var continuer := session.modal == "won" and session.services_unlocked and numero == hud.layout.next_level
	if not continuer and not session.can_visit_map(suivant.level.id):
		suivant.free()
		return
	suivant.session.wallet = session.wallet
	suivant.session.collection = session.collection
	suivant.session.city = session.city
	suivant.session.records = session.records.duplicate()
	suivant.session.achievements = session.achievements
	suivant.session.target_defaults = session.target_defaults
	suivant.session.strategic_models = session.strategic_models
	suivant.session.visited_maps = session.visited_maps.duplicate()
	suivant.session.all_maps_unlocked = session.all_maps_unlocked
	suivant.session.prologue = session.prologue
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
	jardin.session.wallet.admin = session.wallet.admin
	jardin.session.prologue = "intro"
	_ouvrir_niveau(jardin)

func _ouvrir_niveau(suivant: Node) -> void:
	suivant._arrivee = true
	if session.backdrop == "atlas":
		suivant._vignette = hud.atlas.picture_rect(suivant.level.number)
	if _transition and not suivant._vignette.has_area():
		var action: String = {"new_game": "erase_progress", "switch": "change", "atlas": "visit", "won": "continue"}.get(
			session.modal, "level%d" % suivant.level.number)
		suivant._bouton_depart = hud.layout.menu_shape(session.modal, action)
	suivant.preferences = preferences
	suivant._storage = _storage
	suivant._windowed_mode = _windowed_mode
	suivant.session.sound = session.sound
	suivant.session.music = session.music
	suivant.session.skip_story = session.skip_story
	suivant.session.one_wave_victory = session.one_wave_victory
	_leaving = true
	var result := get_tree().change_scene_to_node(suivant)
	if result != OK:
		_leaving = false
		suivant.free()
		push_error("Changement de niveau impossible • %s" % error_string(result))

func recommencer() -> void:
	session.start(level, _board)

func _lier_partie() -> void:
	if hud.camera:
		hud.camera.ensemble()
	var game := session.game
	game.events.built.connect(_write_profile.unbind(1))
	game.events.upgraded.connect(_write_profile.unbind(1))
	game.events.sold.connect(_write_profile.unbind(2))
	game.events.launched.connect(_write_profile.unbind(1))
	carte.bind(game, session.collection)
	hud.bind(session, carte.skin)
	audio.listen(game.events, carte.skin)
	actualiser(0.0)
	_write_profile()

func _input(event: InputEvent) -> void:
	# Les événements arrivent dans le repère du viewport. Le jeu utilise le canevas centré.
	if hud.layout.margin != Vector2.ZERO:
		event = event.xformed_by(Transform2D(0.0, -hud.layout.margin))
	if _prologue and _prologue.intercept(event):
		return
	if _transition and _transition.intercept(event):
		return
	controls.handle(event)

func actualiser(dt: float) -> void:
	var delta := dt if session.modal == "" or _prologue.arriving else 0.0
	carte.actualiser(session.game, session.chosen, controls.hover_slot, session.buy, delta)
	_prologue.refresh(dt)
	hud.refresh()
	if _transition:
		_transition.refresh(session, dt)
	_extended_sky.refresh(maxf(_prologue.field_depth, _transition.field_depth if _transition else 0.0),
		_prologue.arriving and session.story_active, _prologue.arrival_settle)

func _process(delta: float) -> void:
	session.advance(minf(delta, 0.1))
	if session.game.state == "wave" and session.modal.is_empty() and preferences:
		_save_elapsed += delta
		if _save_elapsed >= 5.0:
			_write_profile()
	actualiser(delta)
	if session.modal == "atlas":
		_preparer_voisines()
