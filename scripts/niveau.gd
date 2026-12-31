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
const DisplayCadence := preload("res://scripts/presentation/display_cadence.gd")
const BackgroundLoad := preload("res://scripts/presentation/background_load.gd")

# Une seule scène jouable, uniquement pendant la confirmation de visite.
class Destination:
	var chemin := ""
	var en_cours := false
	var scene: PackedScene
	var fichiers_audio := PackedStringArray()
	var pistes: Array[AudioStream] = []

var _planches := preload("res://scripts/presentation/style/tower_rigs.gd").new()
var _cadence: DisplayCadence
var _transition: ScreenTransition
var _prologue: Prologue
var _arrivee := false
var _vignette := Rect2()
var _bouton_depart: HudLayout.ButtonShape
var _voyage := {}
var _voyage_cible := {}
var session: GameSession
var controls: LevelControls
var _extended_sky: ExtendedSky
var _clouds: BattleClouds
var _combat_masque := false
var preferences := true
var _storage: Preferences
## Lors d'un essai autonome, le menu garde le profil de campagne.
var _stockage_accueil: Preferences
var _board: BoardLayout
var _destination := Destination.new()
var _pistes_arrivee: Array[AudioStream] = []
var _window_focused := true
var _overlay_active := false
var _overlay_pause: Simulation
var _leaving := false
var _save_elapsed := 0.0
var _save_pending := false

func _init() -> void:
	if not Engine.is_editor_hint():
		session = Luma.new_session()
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
			var saved_records := _storage.records()
			for id in saved_records:
				session.profile.record_stars(id, saved_records[id])
		else:
			run = _storage.active_run()
			if _reprendre_carte(run):
				return
			_storage.read(session, level.id)
		if not _stockage_accueil and get_viewport() == get_tree().root:
			var store := get_node_or_null("/root/PlatformAchievements") as AchievementStore
			if store:
				store.follow(session.achievements)
	# Les aperçus, les captures et les bancs dans un SubViewport n'ont pas
	# à modifier la cadence de l’application qui les héberge.
	if preferences and get_viewport() == get_tree().root and DisplayServer.get_name() != "headless":
		if not _cadence:
			_cadence = DisplayCadence.new()
		_cadence.attach(get_window(), session.mode_affichage)
		hud.layout.game_fps_cap = _cadence.game_limit
	session.started.connect(_lier_partie)
	session.skins_changed.connect(_equiper)
	_window_focused = DisplayServer.get_name() == "headless" or get_window().has_focus()
	_apply_audio()
	controls = LevelControls.new(session, carte, hud)
	controls.restart_requested.connect(_relancer_niveau)
	controls.main_menu_requested.connect(_retour_accueil)
	controls.new_game_requested.connect(_nouvelle_partie)
	session.configure_destinations(level.number, destinations.keys())
	session.level_requested.connect(_changer_niveau)
	controls.fullscreen_requested.connect(_toggle_fullscreen)
	session.preferences_changed.connect(_save)
	session.preferences_changed.connect(carte.invalider)
	session.audio_changed.connect(_apply_audio)
	session.achievements.unlocked.connect(_on_achievement_unlocked)
	# La confirmation émet son retour avant que la fermeture n’efface le skin acheté.
	session.feedback.connect(func(cue: String): audio.play(cue, session.pending_skin))
	controls.feedback.connect(audio.play)
	hud.city.feedback.connect(audio.play)
	hud.city.carte.debut_chantier.connect(audio.play_construction)
	hud.city.carte.fin_chantier.connect(audio.stop_construction)
	hud.shop.feedback.connect(audio.play)
	hud.achievement_toast.replay_started.connect(audio.play.bind("replay"))
	hud.achievement_toast.awarded.connect(audio.play)
	hud.get_node("Menus").star_earned.connect(audio.reveal_star)
	hud.research_tree.feedback.connect(audio.play)
	hud.research_tree.factory.piece_placed.connect(audio.place_piece)
	hud.research_tree.ui.reveal.medal_arrived.connect(audio.reveal_medal)
	hud.research_tree.ui.reveal.comet_launched.connect(audio.play.bind("comet"))
	session.menu_changed.connect(_afficher_menu)
	get_window().focus_exited.connect(_on_focus_exited)
	get_window().focus_entered.connect(_on_focus_entered)
	get_window().mouse_exited.connect(controls.leave)
	# Le serveur sans écran fournit une fenêtre fictive carrée. Les simulations
	# automatisées utilisent le format de référence sauf si elles fixent leur taille.
	if DisplayServer.get_name() == "headless" and get_window().size == Vector2i(64, 64):
		get_window().size = Vector2i(HudLayout.REFERENCE_SIZE)
	_extended_sky = ExtendedSky.new(carte)
	add_child(_extended_sky)
	_clouds = BattleClouds.new()
	add_child(_clouds)
	hud.clouds = _clouds
	hud.extended_sky = _extended_sky
	var map_planet := carte.get_node_or_null("Decor/Planete") as Sprite2D
	if map_planet:
		hud.shop.art.planet_texture = map_planet.texture
	_prologue = Prologue.new(session, hud, carte, audio)
	$Interface.add_child(_prologue)
	if DisplayServer.get_name() != "headless" or not _voyage.is_empty():
		_transition = ScreenTransition.new(hud, carte)
		$Interface.add_child(_transition)
		_prologue.transition = _transition
	get_viewport().size_changed.connect(_resize_display)
	_resize_display()
	if run.is_empty() or not _storage.resume(session, level, _board, run):
		if run.get("id") == level.id and run.get("data") is Dictionary and run.data.has("checkpoint"):
			var saved_cp := LevelCheckpoint.new(session.wallet, session.city, session.collection)
			if saved_cp.restore_state(run.data.checkpoint):
				saved_cp.restore(session.wallet, session.city, session.collection)
		recommencer()
	if _transition and _arrivee and not session.story_active:
		audio.play("travel")
		if _voyage.get("from_city", false):
			_transition.arrive_from_city(_voyage.city_centre, _voyage.city_zoom)
			_voyage = {}
		elif not _voyage.is_empty():
			_transition.arrive_upward(_voyage)
			_voyage = {}
		else:
			_transition.arrive(_vignette, _bouton_depart)
		_prologue.refresh(0.0)
	elif not _voyage.is_empty():
		_liberer_voyage()
	_update_cadence()

func chemin_reprise(run: Dictionary) -> String:
	if _arrivee or level.number != 1 or run.get("id", "") in ["", level.id]:
		return ""
	var numero: Variant = run.get("number")
	if not numero is int or not destinations.has(numero):
		return ""
	return destinations[numero]

func niveau_repris(run: Dictionary) -> Node:
	var chemin := chemin_reprise(run)
	if chemin.is_empty():
		return null
	var niveau := _instancier_niveau(run.number, chemin)
	if not niveau:
		return null
	if niveau.level.id != run.id:
		niveau.free()
		return null
	niveau._storage = _storage
	return niveau

func _reprendre_carte(run: Dictionary) -> bool:
	var niveau := niveau_repris(run)
	if not niveau:
		return false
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
	_occulter(false)
	carte.invalider()
	if _cadence:
		_cadence.refresh_display(session.mode_affichage)
	if _transition:
		_transition.finish()
	controls.reset()
	hud.resize_display()
	_extended_sky.resize(hud.layout.visible_area, hud.camera.cadrage if hud.camera else Transform2D.IDENTITY)
	if _prologue.arriving:
		_prologue.resize_arrival()
	if _clouds:
		_clouds.resize(hud.layout.margin, hud.layout.visible_area)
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
	audio.set_sound_volume(session.sound_volume)
	audio.set_music_volume(session.music_volume)
	audio.set_background_muted(session.mute_in_background and (not _window_focused or _overlay_active))

## Une superposition de la plateforme peut rester ouverte pendant un changement
## de scène. Chaque niveau ne reprend que la vague qu'il a lui-même suspendue.
func set_platform_overlay(active: bool) -> void:
	if active == _overlay_active or _leaving or not controls or not session.game:
		return
	_overlay_active = active
	controls.reset()
	_apply_audio()
	if active:
		if not session.run_in_background and session.game.state == "wave" \
				and session.modal.is_empty() and not _prologue.dialogue_visible:
			session.menu("pause")
			if session.modal == "pause":
				_overlay_pause = session.game
		return
	var paused := _overlay_pause
	_overlay_pause = null
	if paused and paused == session.game and paused.state == "wave" \
			and session.modal == "pause" and _window_focused:
		session.back()

func _on_focus_exited() -> void:
	_window_focused = false
	if _cadence:
		_cadence.interrupt()
	if controls:
		controls.focus_lost()
	if audio and session:
		_apply_audio()

func _on_focus_entered() -> void:
	_window_focused = true
	if _cadence:
		_cadence.interrupt()
		_cadence.refresh_display(session.mode_affichage)
	if audio and session:
		_apply_audio()

func _equiper() -> void:
	carte.equip(session.collection, session.game)
	_planches.configure(session, carte.skin)
	hud.bind(session, carte.skin)
	hud.atlas.refresh_skins(session.collection)

func _save() -> void:
	if _cadence:
		_cadence.change_mode(session.mode_affichage)
		hud.layout.game_fps_cap = _cadence.game_limit
	_apply_audio()
	_write_profile()

func _on_achievement_unlocked(_id: String) -> void:
	# Un tir peut débloquer un succès avant le décompte de sa victime.
	# Attendre la fin de la simulation de cette image avant de la capturer.
	_save_pending = true

func _write_profile() -> Error:
	_save_pending = false
	if preferences and not _leaving and session and session.game:
		_save_elapsed = 0.0
		var result := _storage.save(session, level.id)
		if result != OK:
			push_warning("Impossible de sauvegarder les préférences (%s)." % error_string(result))
		return result
	return OK

func _liberer_voyage() -> void:
	for cle in ["carte", "sky", "menus"]:
		var noeud: Node = _voyage.get(cle)
		if is_instance_valid(noeud) and not noeud.is_inside_tree():
			noeud.free()
	_voyage = {}

func _exit_tree() -> void:
	if _cadence:
		_cadence.detach()
	if not _voyage_cible.is_empty():
		if is_instance_valid(carte) and carte.get_parent():
			carte.get_parent().remove_child(carte)
			carte.owner = null
			_voyage_cible["carte"] = carte
		if is_instance_valid(_extended_sky) and _extended_sky.get_parent():
			_extended_sky.get_parent().remove_child(_extended_sky)
			_extended_sky.owner = null
			_voyage_cible["sky"] = _extended_sky
		var menus := hud.get_node_or_null("Menus") if is_instance_valid(hud) else null
		if menus and menus.get_parent():
			menus.get_parent().remove_child(menus)
			menus.owner = null
			_voyage_cible["menus"] = menus
		_voyage_cible = {}
	if not Engine.is_editor_hint():
		_destination.chemin = ""
		_destination.scene = null
		_destination.pistes = []
		_planches.clear(get_tree())
		if session and session.achievements.unlocked.is_connected(_on_achievement_unlocked):
			session.achievements.unlocked.disconnect(_on_achievement_unlocked)
		_write_profile()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_liberer_voyage()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_on_focus_exited()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_on_focus_entered()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		_on_focus_exited()
		_write_profile()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_on_focus_entered()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_write_profile()

func _toggle_fullscreen() -> void:
	session.fullscreen = not GameWindow.is_fullscreen(get_window())
	GameWindow.set_fullscreen(get_window(), session.fullscreen)
	_write_profile()
	if _cadence:
		_cadence.refresh_display(session.mode_affichage)

func _afficher_menu(menu: String) -> void:
	# Une autre navigation, même suivie d'un retour en pause, annule la reprise.
	_overlay_pause = null
	_occulter(false)
	carte.invalider()
	if _cadence:
		_cadence.interrupt()
	if _transition:
		_transition.settle_camera()
	audio.set_menu(menu, session.flow.parent())
	if menu.is_empty() and session.game:
		_planches.configure(session, carte.skin)
	if not menu.is_empty():
		_write_profile()
	_destination.chemin = destinations.get(session.pending_level, "") if menu == "switch" else ""
	_destination.scene = null
	_destination.fichiers_audio = PackedStringArray()
	_destination.pistes = []
	if _destination.chemin:
		# L'atlas connaît le biome de la carte choisie. Une visite dans le
		# même biome réutilise déjà les deux ressources du lecteur courant.
		var page := hud.atlas.current if not hud.atlas.pages.is_empty() else null
		if page and page.book.level.number == session.pending_level and page.book.level.biome != level.biome:
			var theme: Dictionary = audio.BIOMES.get(page.book.level.biome, {})
			if not theme.is_empty():
				_destination.fichiers_audio = PackedStringArray([theme.score, theme.win])
		if not _destination.en_cours:
			_preparer_destination(get_tree(), _destination)
	if menu != "atlas":
		if not hud.atlas.pages.is_empty() and MenuNavigation.backdrop(session.flow) != "atlas":
			hud.atlas.trim()
		return
	var atlas := hud.atlas
	if atlas.pages.is_empty():
		var numeros := destinations.keys()
		if not numeros.has(level.number):
			numeros.append(level.number)
		numeros.sort()
		atlas.request_preview.connect(_apercu)
		atlas.setup(session, hud.layout, carte.skin, numeros)
	atlas.refresh_record()

func _preparer_voisines() -> void:
	# Une seule image par trame immobile. Les scènes de repli ne sont
	# instanciées que si leur carte devient visible.
	if hud.atlas.scrolling() or (_transition and _transition.visible):
		return
	for numero in hud.atlas.neighbours():
		if hud.atlas.add_cached(numero, destinations[numero], carte):
			break

func _apercu(numero: int) -> void:
	if hud.atlas.add_cached(numero, destinations.get(numero, scene_file_path), carte):
		return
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

# Une annulation ou un départ peut précéder la fin du décodage. La tâche
# garde seulement le choix, sans référence au niveau ni attente à sa sortie.
static func _preparer_destination(arbre: SceneTree, choix: Destination) -> void:
	choix.en_cours = true
	# Une validation ou une annulation dans la même trame ne doit pas
	# lancer une seconde lecture de cette scène.
	await arbre.process_frame
	while choix.chemin:
		var chemin := choix.chemin
		if ResourceLoader.load_threaded_request(chemin, "PackedScene") != OK:
			break
		var scene := (await BackgroundLoad.finish(arbre, chemin)) as PackedScene
		if chemin != choix.chemin:
			continue
		choix.scene = scene
		# Le choix doit rester seul propriétaire en cas d’arrêt durant une piste.
		scene = null
		# Donner la priorité à la scène. L'arrivée charge normalement toute
		# piste manquante si la confirmation précède la fin de la lecture.
		for fichier in choix.fichiers_audio:
			if ResourceLoader.load_threaded_request(fichier, "AudioStream") != OK:
				break
			var piste := (await BackgroundLoad.finish(arbre, fichier)) as AudioStream
			if chemin != choix.chemin or not piste:
				break
			choix.pistes.append(piste)
		if chemin == choix.chemin:
			break
	choix.en_cours = false

func _instancier_niveau(numero: int, chemin := "") -> Node:
	if chemin.is_empty():
		chemin = destinations[numero]
	var scene := _destination.scene if _destination.chemin == chemin else null
	if not scene:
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
	if not session.can_enter(suivant.level):
		suivant.free()
		return
	suivant.session.inherit_from(session)
	# Maintenir les ressources dans le cache de Godot jusqu'au nouveau lecteur.
	suivant._pistes_arrivee = _destination.pistes
	_ouvrir_niveau(suivant)

func _retour_accueil() -> void:
	if _leaving or session.modal != "pause":
		return
	if _write_profile() != OK:
		hud.show_pause_error("Sauvegarde impossible. La partie reste en pause.")
		return
	var scene := load("res://scenes/accueil.tscn") as PackedScene
	if not scene:
		hud.show_pause_error("Impossible d’ouvrir le menu principal.")
		return
	var accueil := scene.instantiate()
	accueil.stockage = _stockage_accueil if _stockage_accueil else _storage
	controls.leave()
	_leaving = true
	if get_tree().change_scene_to_node(accueil) != OK:
		_leaving = false
		accueil.free()
		hud.show_pause_error("Impossible d’ouvrir le menu principal.")

func _nouvelle_partie() -> void:
	if session.modal != "new_game":
		return
	var depart := _instancier_niveau(1 if destinations.has(1) else level.number)
	if not depart:
		session.menu("reset_error")
		return
	if preferences and _storage.reset_progress() != OK:
		depart.free()
		session.menu("reset_error")
		return
	depart.session.inherit_from(session, true)
	_ouvrir_niveau(depart)

func _ouvrir_niveau(suivant: Node) -> void:
	_occulter(false)
	suivant._arrivee = true
	if MenuNavigation.backdrop(session.flow) == "atlas":
		suivant._vignette = hud.atlas.picture_rect(suivant.level.number)
	if _transition and not suivant._vignette.has_area():
		if session.modal == "won":
			_transition.finish()
			_extended_sky.refresh(0.0, false, 0.0)
			var origin := carte.transform
			var map_planet := carte.get_node_or_null("Decor/Planete") as Sprite2D
			suivant._voyage = {
				"origin": origin,
				"planet_tex": map_planet.texture if map_planet else null,
				"planet_rect": _transition._planet_screen_rect(origin),
			}
			_voyage_cible = suivant._voyage
		elif session.modal == "city":
			_transition.finish()
			suivant._voyage = {
				"from_city": true,
				"city_centre": hud.city.carte.centre,
				"city_zoom": hud.city.carte.zoom,
			}
		else:
			var action: String = {"new_game": "erase_progress", "switch": "change", "atlas": "visit"}.get(
				session.modal, "level%d" % suivant.level.number)
			suivant._bouton_depart = hud.layout.menu_shape(session.modal, action)
	suivant.preferences = preferences
	suivant._storage = _stockage_accueil if _stockage_accueil else _storage
	suivant._cadence = _cadence
	_leaving = true
	var result := get_tree().change_scene_to_node(suivant)
	if result != OK:
		_leaving = false
		_voyage_cible = {}
		suivant.free()
		push_error("Changement de niveau impossible • %s" % error_string(result))

func _relancer_niveau() -> void:
	if session.game and session.game.ongoing:
		session.restore_checkpoint()
	recommencer()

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
	_planches.configure(session, carte.skin)
	hud.bind(session, carte.skin)
	audio.listen(game, carte)
	_pistes_arrivee = []
	actualiser(0.0)
	_write_profile()

func _input(event: InputEvent) -> void:
	if _overlay_active:
		return
	if _cadence:
		_cadence.wake()
	# Les événements arrivent dans le repère du viewport. Le jeu utilise le canevas centré.
	if hud.layout.margin != Vector2.ZERO:
		event = event.xformed_by(Transform2D(0.0, -hud.layout.margin))
	if _prologue and _prologue.intercept(event):
		return
	if _transition and _transition.intercept(event):
		return
	controls.handle(event)

func _occulter(masquer: bool) -> void:
	# La carte et le ciel partagent le canevas de Niveau. Les calques du HUD,
	# des nuages et de la ville gardent leur visibilité et leurs transformations.
	if _combat_masque != masquer:
		_combat_masque = masquer
		visible = not masquer
	hud.city.recouvrir(masquer and hud.city.visible and session.modal != "city")

func actualiser(dt: float) -> void:
	if _leaving:
		return
	var delta := dt if (session.modal == "" and not (_prologue.dialogue_visible and session.game.state == "wave")) or _prologue.arriving else 0.0
	var fige := delta == 0.0 and not (_transition and _transition.visible) and (
		_combat_masque or MenuNavigation.backdrop(session.flow) == "pause")
	carte.actualiser(session.game, session.chosen, controls.hover_slot, session.buy, delta, fige)
	_prologue.refresh(dt)
	if not hud.differer_avis:
		hud.achievement_toast.advance(dt)
	hud.achievement_toast.visible = hud.achievement_toast.active and not hud.differer_avis
	hud.refresh()
	if _transition:
		var was_visible := _transition.visible
		_transition.refresh(session, dt)
		if was_visible != _transition.visible:
			_prologue.refresh(0.0)
			hud.refresh()
	_occulter(not (_transition and _transition.visible) and hud.covers_battle())
	_extended_sky.refresh(maxf(_prologue.field_depth, _transition.field_depth if _transition else 0.0),
		_prologue.arriving and session.story_active, _prologue.arrival_settle)
	if _planches.loading or not _planches.waiting.is_empty():
		_planches.advance(session, hud.hover)

func _process(delta: float) -> void:
	if _cadence and session.modal.is_empty():
		delta = _cadence.game_delta(delta)
	# Conserver notamment la réplique en cours. L'animation du volet de pause
	# peut se terminer pendant que la vague est déjà arrêtée par la session.
	if _overlay_active and not session.run_in_background and session.modal != "pause":
		delta = 0.0
	var dt := minf(delta, 0.1)
	if session.modal.is_empty() and not hud.differer_avis:
		hud.notices.advance(dt)
	_avancer_partie(dt)
	if session.game.state == "wave" and session.modal.is_empty() and preferences:
		_save_elapsed += delta
	if _save_pending or _save_elapsed >= 5.0:
		_write_profile()
	actualiser(delta)
	if session.modal == "atlas":
		_preparer_voisines()
	_update_cadence()

func _avancer_partie(dt: float) -> void:
	session.advance(dt)

func _update_cadence() -> void:
	if _cadence:
		_cadence.frame(session, hud, _window_focused, _transition and _transition.visible, carte.is_visible_in_tree())
