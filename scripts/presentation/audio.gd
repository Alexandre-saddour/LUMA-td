extends Node
## Effets centrés, menus et musique. Les sources mobiles sont dans CombatAudio.

const MenuAudio := preload("res://scripts/presentation/menu_audio.gd")
const CombatAudio := preload("res://scripts/presentation/combat_audio.gd")
const STAR := preload("res://assets/audio/combat/star.wav")
# Seules les deux pistes du biome joué sont chargées. Les trois notes des
# étoiles sont transposées en demi-tons à partir du la du carillon.
const FIRST_BIOME := "Lune de nacre"
const BIOMES := {
	FIRST_BIOME: {
		"score": "res://assets/audio/combat/aurores.ogg",
		"win": "res://assets/audio/rewards/win.wav", "notes": [0, 2, 5],
	},
	"Nuit des lucioles": {
		"score": "res://assets/audio/combat/lucioles.ogg",
		"win": "res://assets/audio/rewards/win_lucioles.wav", "notes": [-7, -5, -2],
	},
	"Désert solaire": {
		"score": "res://assets/audio/combat/desert.ogg",
		"win": "res://assets/audio/rewards/win_desert.wav", "notes": [0, 4, 5],
	},
	"Banquise céleste": {
		"score": "res://assets/audio/combat/banquise.ogg",
		"win": "res://assets/audio/rewards/win_banquise.wav", "notes": [-3, 0, 5],
	},
	"Jardins du couchant": {
		"score": "res://assets/audio/combat/jardins.ogg",
		"win": "res://assets/audio/rewards/win_jardins.wav", "notes": [-2, 0, 5],
	},
	"Citadelle de l’éclipse": {
		"score": "res://assets/audio/combat/eclipse.ogg",
		"win": "res://assets/audio/rewards/win_eclipse.wav", "notes": [-2, 3, 6],
	},
}
const CUES := {
	"select": preload("res://assets/audio/combat/select.wav"),
	"speed": preload("res://assets/audio/combat/speed.wav"),
	"zoom": preload("res://assets/audio/combat/zoom.wav"),
	"sell": preload("res://assets/audio/combat/sell.wav"),
	"invalid": preload("res://assets/audio/combat/invalid.wav"),
	"launch": preload("res://assets/audio/combat/launch.wav"),
	"build_splash": preload("res://assets/audio/combat/build_splash.wav"),
	"build_pulse": preload("res://assets/audio/combat/build_pulse.wav"),
	"repair": preload("res://assets/audio/combat/repair.wav"),
	"leak": preload("res://assets/audio/combat/leak.wav"),
	"robbed": preload("res://assets/audio/combat/robbed.wav"),
	"boss": preload("res://assets/audio/combat/boss.wav"),
	"charge": preload("res://assets/audio/combat/charge.wav"),
	"story_explosion": preload("res://assets/audio/combat/story_explosion.wav"),
	"story_radio": preload("res://assets/audio/combat/story_radio.wav"),
	"bronze": preload("res://assets/audio/combat/bronze.wav"),
	"argent": preload("res://assets/audio/combat/argent.wav"),
	"or": preload("res://assets/audio/combat/or.wav"),
}
const REWARDS := {
	"build": preload("res://assets/audio/rewards/build.wav"),
	"upgrade": preload("res://assets/audio/rewards/upgrade.wav"),
	"max_rank": preload("res://assets/audio/rewards/max_rank.wav"),
	"study_ready": preload("res://assets/audio/rewards/study_ready.wav"),
	"unlock": preload("res://assets/audio/rewards/unlock.wav"),
	"purchase": MenuAudio.SKIN_PURCHASES.tours,
	"clear": preload("res://assets/audio/rewards/clear.wav"),
	"lose": preload("res://assets/audio/rewards/lose.wav"),
}
const BUILDINGS := {
	"factory": {
		"open": preload("res://assets/audio/batiments/factory_open.wav"),
		"ui": preload("res://assets/audio/batiments/factory_ui.wav"),
		"purchase": preload("res://assets/audio/batiments/factory_purchase.wav"),
		"upgrade": preload("res://assets/audio/batiments/factory_upgrade.wav"),
		"piece": preload("res://assets/audio/batiments/factory_piece.wav"),
		"lock": preload("res://assets/audio/batiments/factory_lock.wav"),
	},
	"tech": {
		"open": preload("res://assets/audio/batiments/tech_open.wav"),
		"ui": preload("res://assets/audio/batiments/tech_ui.wav"),
		"study_complete": preload("res://assets/audio/batiments/tech_complete.wav"),
		"reset": preload("res://assets/audio/batiments/tech_reset.wav"),
		"medal": preload("res://assets/audio/batiments/tech_medal.wav"),
		"comet": preload("res://assets/audio/batiments/tech_comet.wav"),
	},
	"lab": {
		"open": preload("res://assets/audio/batiments/lab_open.wav"),
		"ui": preload("res://assets/audio/batiments/lab_ui.wav"),
		"study_start": preload("res://assets/audio/rewards/study_start.wav"),
		"study_complete": preload("res://assets/audio/rewards/study_complete.wav"),
	},
	"workshop": {
		"open": preload("res://assets/audio/menus/workshop_open.wav"),
		"ui": preload("res://assets/audio/menus/workshop_ui.wav"),
		"select": preload("res://assets/audio/menus/workshop_fit.wav"),
		"unlock": REWARDS.unlock,
	},
}
const DENIED := MenuAudio.CLIPS.denied
const MEDAL_NOTES := [0, 2, 5, 9, 12]
const GAPS_MS := {"boss": 1200, "charge": 465, "robbed": 370, "leak": 240, "zoom": 210, "purchase": 0}
const FOCUS := {"boss": 1.45, "leak": .54, "robbed": .67, "charge": .36, "launch": .67,
	"study_ready": .8, "max_rank": .72, "bronze": .33, "argent": .53, "or": .85}
const MENU := ["unlock", "purchase", "win", "lose", "story_explosion", "story_radio"]

var _sound_volume := 1.0
var _music_volume := 0.0
var _background_muted := false
var _sound_db := 0.0
var _ambience_db := 0.0
var _win_db := 0.0
var _menu := ""
var _effects: Dictionary = {}
var _last: Dictionary = {}
var _construction: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _fade: Tween
var _navigation: AudioStreamPlayer
var _action: AudioStreamPlayer
var _impact: AudioStreamPlayer
var _score: AudioStreamPlayer
var _stars: Array[AudioStreamPlayer] = []
var _combat: CombatAudio
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_combat = CombatAudio.new()
	add_child(_combat)
	for kind in CUES:
		_effects[kind] = _voice(CUES[kind])
	for kind in REWARDS:
		_effects[kind] = _voice(REWARDS[kind])
	_effects.win = _voice(null)
	for i in 3:
		_stars.append(_voice(STAR))
	_construction = _voice(null)
	_ambience = _voice(MenuAudio.AMBIENCE)
	_navigation = _voice(null)
	_action = _voice(null)
	_impact = _voice(null)
	_score = _voice(null)
	_sync()


func _voice(clip: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = clip
	add_child(player)
	return player


static func level_to_db(level: float) -> float:
	var clamped := clampf(level, 0.0, 1.0)
	return -80.0 if clamped <= 0.0 else linear_to_db(pow(clamped, 1.5))


func set_sound_volume(level: float) -> void:
	_sound_volume = clampf(level, 0.0, 1.0)
	_sync()


func set_music_volume(level: float) -> void:
	_music_volume = clampf(level, 0.0, 1.0)
	_sync()


func set_background_muted(muted: bool) -> void:
	if _background_muted == muted:
		return
	_background_muted = muted
	_sync()


func _sfx_enabled() -> bool:
	return _sound_volume > 0.0 and not _background_muted


func enable(on: bool) -> void:
	set_sound_volume(1.0 if on else 0.0)


func set_menu(menu: String, parent: String) -> void:
	if _menu == menu:
		return
	var entering := _menu == parent
	if _menu in BUILDINGS or menu in BUILDINGS or _menu in ["skins", "purchase", "city", "achievements"]:
		_stop_panel()
	# La confirmation revient dans la boutique pendant la fanfare.
	if menu not in ["skins", "purchase"]:
		_effects.purchase.stop()
	if _menu in ["won", "lost", "rebuild"]:
		_stop_result()
	_menu = menu
	_sync()
	if _menu in BUILDINGS:
		play("open")
	elif entering and _menu in MenuAudio.OPENING:
		play(MenuAudio.OPENING[_menu])
	elif _menu == "reset_error":
		play("denied")


func music(on: bool) -> void:
	set_music_volume(1.0 if on else 0.0)


func _apply_volumes() -> void:
	_sound_db = level_to_db(_sound_volume)
	if not _score:
		return
	for kind in _effects:
		var base := _win_db if kind == "win" else 0.0
		_effects[kind].volume_db = base + _sound_db
	for star in _stars:
		star.volume_db = _sound_db
	_construction.volume_db = _sound_db
	_ambience.volume_db = _ambience_db + _sound_db
	_navigation.volume_db = _sound_db
	_action.volume_db = _sound_db
	_impact.volume_db = _sound_db
	_combat.set_volume_db(_sound_db)
	_score.volume_db = level_to_db(_music_volume)


func _sync() -> void:
	if not _score:
		return
	_apply_volumes()
	var sfx_on := _sfx_enabled()
	var music_on := _music_volume > 0.0
	if not sfx_on:
		_stop_panel()
	if not sfx_on or _menu in BUILDINGS:
		stop_construction()
	if sfx_on and _menu == "city":
		if not _ambience.playing:
			_set_ambience_db(-26.0)
			_ambience.play()
			_fade_ambience(0.0, 0.65)
	elif _ambience.playing:
		_ambience.stop()
	for kind in _effects:
		if not sfx_on or not _allowed(kind):
			_effects[kind].stop()
	var combat_live := sfx_on and _menu.is_empty()
	_combat.set_process(combat_live)
	if not combat_live:
		_combat.reset()
	if not sfx_on:
		_stop_result()
	var music_live := music_on and not _background_muted and (_menu.is_empty() or _menu == "settings")
	if not music_on:
		_score.stop()
	elif not music_live:
		_score.stream_paused = true
	elif _score.stream_paused:
		_score.stream_paused = false
	if music_live and _score.stream and not _score.playing:
		_score.play()


func _allowed(kind: String) -> bool:
	if _menu == "specialization" and kind in ["upgrade", "max_rank"]:
		return true
	return _menu.is_empty() or (_menu not in BUILDINGS and kind in MENU)


func play(kind: String, skin_id := "") -> void:
	if not _sfx_enabled():
		return
	if _menu in BUILDINGS:
		_play_building(kind)
		return
	kind = MenuAudio.cue(_menu, kind)
	if kind in MenuAudio.CLIPS:
		_play_navigation(kind, MenuAudio.CLIPS[kind])
		return
	if not _allowed(kind) or not _effects.has(kind):
		return
	var voice: AudioStreamPlayer = _effects[kind]
	if kind == "purchase":
		var clip := MenuAudio.skin_purchase(skin_id)
		if _menu != "purchase" or not clip:
			return
		voice.stream = clip
	var now := Time.get_ticks_msec()
	if now - int(_last.get(kind, -2000)) < int(GAPS_MS.get(kind, 55)):
		return
	_last[kind] = now
	if kind in FOCUS:
		_combat.focus_alert(FOCUS[kind])
	if kind in ["build", "build_splash", "build_pulse"]:
		voice.pitch_scale = _rng.randf_range(.97, 1.03)
	voice.play()

func _stop_panel() -> void:
	_navigation.stop()
	_action.stop()
	_impact.stop()

func _play_navigation(key: String, clip: AudioStreamWAV) -> void:
	var now := Time.get_ticks_msec()
	if _navigation.playing and _navigation.stream == clip and now - int(_last.get(key, -1000)) < 55:
		return
	_last[key] = now
	_navigation.stream = clip
	_navigation.play()

func _play_building(kind: String, pitch := 1.0) -> void:
	# Pas de repli sur le clic ou les récompenses du combat et de la boutique.
	var clip: AudioStreamWAV = DENIED if kind == "invalid" else BUILDINGS[_menu].get(kind)
	if not clip:
		return
	var key := _menu + "_" + kind
	if kind in ["ui", "open", "comet"]:
		_play_navigation(key, clip)
		return
	_last[key] = Time.get_ticks_msec()
	var voice := _impact if kind in ["piece", "lock", "medal"] else _action
	voice.stream = clip
	voice.pitch_scale = pitch
	voice.play()

func place_piece(index: int, last: bool) -> void:
	if _sfx_enabled() and _menu == "factory":
		_play_building("lock" if last else "piece", 1.0 if last else pow(2.0, index / 8.0))

func reveal_medal(index: int) -> void:
	if _sfx_enabled() and _menu == "tech":
		_play_building("medal", pow(2.0, MEDAL_NOTES[index % MEDAL_NOTES.size()] / 12.0))

func play_construction(clip: AudioStreamWAV, elapsed: float) -> void:
	if _sfx_enabled() and _menu not in BUILDINGS and elapsed < clip.get_length():
		_navigation.stop()
		_fade_ambience(-10.0, 0.10)
		_construction.stream = clip
		_construction.play(elapsed)

func stop_construction() -> void:
	_construction.stop()
	_fade_ambience(0.0, 0.36)

func _set_ambience_db(db: float) -> void:
	_ambience_db = db
	if _ambience:
		_ambience.volume_db = _ambience_db + _sound_db

func _fade_ambience(db: float, seconds: float) -> void:
	if not _ambience.playing:
		return
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_method(_set_ambience_db, _ambience_db, db, seconds)

func stop_story() -> void:
	for kind in ["story_explosion", "story_radio"]:
		_effects[kind].stop()


func _stop_result() -> void:
	_effects.win.stop()
	_effects.lose.stop()
	for voice in _stars:
		voice.stop()


func reveal_star(index: int) -> void:
	# La réouverture d’un bilan sauvegardé ne relance pas le carillon.
	if _sfx_enabled() and _menu == "won" and _effects.win.playing:
		_stars[index].play()


func _finish(won: bool) -> void:
	# Le dernier impact ou la perte du dernier cœur cède la place au bilan.
	_combat.reset()
	for voice in _effects.values():
		voice.stop()
	_stop_panel()
	_win_db = -5.0 if _menu == "rebuild" else 0.0
	_effects.win.volume_db = _win_db + _sound_db
	play("win" if won else "lose")


func _set_biome(biome: String) -> void:
	var theme: Dictionary = BIOMES.get(biome, BIOMES[FIRST_BIOME])
	# Une nouvelle tentative sur le même plateau garde la position de lecture.
	if _score.stream and _score.stream.resource_path == theme.score:
		return
	_score.stream = load(theme.score)
	_effects.win.stream = load(theme.win)
	for i in _stars.size():
		_stars[i].pitch_scale = pow(2.0, theme.notes[i] / 12.0)
	_sync()


func listen(game: Simulation, view: MapView) -> void:
	_stop_result()
	_set_biome(game.level.biome)
	var events := game.events
	_combat.listen(events, view)
	# Une réparation et une pose partagent le signal built. Seule la première
	# occupation d'une ruine répare la tour, même après une vente.
	var wrecks := game.wrecks.duplicate()
	events.built.connect(func(tower: TowerState):
		var attack := tower.definition.attack
		if wrecks.erase(tower.slot):
			play("repair")
		elif attack.is_direct():
			play("build")
		else:
			play("build_splash" if attack.uses_target() else "build_pulse"))
	events.upgraded.connect(func(tower: TowerState):
		play("max_rank" if tower.level + 1 == tower.definition.ranks.size() else "upgrade"))
	events.sold.connect(play.bind("sell").unbind(2))
	events.launched.connect(play.bind("launch").unbind(1))
	events.charged.connect(play.bind("charge").unbind(1))
	events.leaked.connect(play.bind("leak").unbind(1))
	events.robbed.connect(play.bind("robbed").unbind(1))
	events.cleared.connect(play.bind("clear").unbind(2))
	events.spawned.connect(func(mob: MobState):
		if mob.species.boss:
			play("boss"))
	events.finished.connect(_finish)
