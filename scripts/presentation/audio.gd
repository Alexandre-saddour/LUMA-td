extends Node
## Les récompenses sont préchargées, les autres sons générés en mémoire une seule fois.
## Le mixage et la lecture des échantillons sont assurés par Godot.

const RATE := 22050
const BEAT := 0.625
const ROOTS := [48, 41, 45, 43, 48, 45, 41, 43]
const MELODY := [
	72, 76, 79, 0, 81, 0, 76, 72, 69, 72, 76, 0, 74, 0, 67, 0,
	72, 0, 79, 84, 81, 76, 0, 72, 69, 0, 72, 76, 74, 67, 0, 0,
]

# Notes MIDI, décalage entre les notes, durée, gain, glissando, onde triangulaire.
const CUES := {
	"ui":      [[77], 0.04, 0.095, 0.052, 2, false],
	"select":  [[72, 79], 0.043, 0.145, 0.045, 0, false],
	"sell":    [[76, 72, 67], 0.046, 0.17, 0.05, 0, false],
	"invalid": [[53, 50], 0.071, 0.125, 0.045, -1, true],
	"launch":  [[60, 64, 67, 72], 0.085, 0.32, 0.068, 0, false],
	"laser":   [[82], 0.0, 0.105, 0.027, -16, false],
	"frost":   [[81, 88, 93], 0.041, 0.315, 0.022, 0, false],
	"comet":   [[60], 0.0, 0.235, 0.041, -17, true],
	"burst":   [[68], 0.0, 0.119, 0.034, 9, false],
	"leak":    [[57, 48], 0.117, 0.26, 0.07, -2, false],
	"boss":    [[45, 52, 48, 55], 0.119, 0.44, 0.072, -1, true],
	"charge":  [[52, 59, 64, 71], 0.085, 0.27, 0.062, 2, true],
	"lose":    [[69, 64, 60, 57], 0.18, 0.83, 0.069, 0, false],
}
const REWARDS := {
	"build": preload("res://assets/audio/rewards/build.wav"),
	"upgrade": preload("res://assets/audio/rewards/upgrade.wav"),
	"max_rank": preload("res://assets/audio/rewards/max_rank.wav"),
	"study_start": preload("res://assets/audio/rewards/study_start.wav"),
	"study_ready": preload("res://assets/audio/rewards/study_ready.wav"),
	"study_complete": preload("res://assets/audio/rewards/study_complete.wav"),
	"unlock": preload("res://assets/audio/rewards/unlock.wav"),
	"purchase": preload("res://assets/audio/rewards/purchase.wav"),
	"clear": preload("res://assets/audio/rewards/clear.wav"),
	"win": preload("res://assets/audio/rewards/win.wav"),
}
const GAPS_MS := {"laser": 117, "burst": 140, "frost": 280, "comet": 190, "leak": 240, "story_explosion": 200}
const MENU := ["ui", "select", "invalid", "build", "upgrade", "max_rank", "study_start",
	"study_complete", "unlock", "purchase", "win", "lose", "story_explosion", "story_radio"]

# Seuls les échantillons sont communs aux niveaux. Chaque scène garde son
# mixage, sans resynthétiser les voix au milieu d’un voyage depuis l’atlas.
static var _samples: Dictionary[String, AudioStreamWAV] = {}

var _enabled := true
var _paused := false
var _musical := false
var _effects: Dictionary = {}
var _last: Dictionary = {}
var _bass: AudioStreamPlayer
var _chimes: Array[AudioStreamPlayer] = []
var _beat := 0
var _remaining := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _samples.is_empty():
		for kind in CUES:
			_samples[kind] = _synth(CUES[kind])
		_samples.story_explosion = _noise_clip(1.15, true)
		_samples.story_radio = _noise_clip(0.23, false)
		_samples.bass = _synth([[45, 52], 0.04, 2.5, 0.039, 0, false], true)
		_samples.chime = _synth([[74], 0.0, 1.65, 0.025, 0, false], true)
	for kind in CUES:
		_effects[kind] = _voice(_samples[kind], 4)
	for kind in REWARDS:
		_effects[kind] = _voice(REWARDS[kind], 2)
	for kind in ["story_explosion", "story_radio"]:
		_effects[kind] = _voice(_samples[kind], 3)
	_bass = _voice(_samples.bass)
	for i in 4:
		_chimes.append(_voice(_samples.chime))
	_sync()


func _voice(clip: AudioStreamWAV, polyphony := 1) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = clip
	player.max_polyphony = polyphony
	add_child(player)
	return player


func _synth(recipe: Array, soft := false) -> AudioStreamWAV:
	var notes: Array = recipe[0]
	var gap := roundi(RATE * float(recipe[1]))
	var count := roundi(RATE * float(recipe[2]))
	var attack := mini(roundi(count * 0.12), roundi(RATE * (0.065 if soft else 0.009)))
	var ramp := roundi(count * 0.8)
	var glide := pow(2.0, float(recipe[4]) / (12.0 * ramp))
	var triangle: bool = recipe[5]
	var data := PackedByteArray()
	data.resize(2 * (count + gap * (notes.size() - 1)))
	for k in notes.size():
		var phase := 0.0
		var step := 440.0 * pow(2.0, (float(notes[k]) - 69.0) / 12.0) / RATE
		var peak := float(recipe[3]) * (0.5 if soft and k > 0 else 1.0)
		var decay := pow(0.00005 / peak, 1.0 / (count - attack))
		var gain := 0.0
		var offset := k * gap
		for i in count:
			gain = peak * i / attack if i < attack else gain * decay
			var signal_value := 1.0 - 4.0 * absf(phase - 0.5) if triangle else sin(TAU * phase)
			var pos := 2 * (offset + i)
			var mixed := data.decode_s16(pos) + roundi(signal_value * gain * 32767.0)
			data.encode_s16(pos, clampi(mixed, -32768, 32767))
			phase += step
			if phase >= 1.0:
				phase -= 1.0
			if i < ramp:
				step *= glide
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = data
	return clip


func _noise_clip(duration: float, explosion: bool) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4207
	var count := roundi(RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var rumble := 0.0
	var phase := 0.0
	for i in count:
		var t := float(i) / RATE
		var noise := rng.randf_range(-1.0, 1.0)
		rumble = lerpf(rumble, noise, 0.045)
		var envelope := minf(t / 0.012, 1.0) * pow(1.0 - t / duration, 2.0)
		var value := (noise - rumble) * 0.065
		if explosion:
			phase += TAU * lerpf(74.0, 26.0, t / duration) / RATE
			value = rumble * 1.4 + sin(phase) * 0.32 + noise * exp(-t * 18.0) * 0.28
		data.encode_s16(i * 2, roundi(clampf(value * envelope, -1.0, 1.0) * 21000))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = data
	return clip


func enable(on: bool) -> void:
	_enabled = on
	_sync()


func pause(on: bool) -> void:
	_paused = on
	_sync()


func music(on: bool) -> void:
	_musical = on
	_sync()


func _sync() -> void:
	if not _bass:
		return
	for kind in _effects:
		if not _enabled or (_paused and kind not in MENU):
			_effects[kind].stop()
	var live := _musical and _enabled and not _paused
	set_process(live)
	if not live:
		_bass.stop()
		for voice in _chimes:
			voice.stop()
		_remaining = 0.0


func play(kind: String) -> void:
	if not _enabled or (_paused and kind not in MENU) or not _effects.has(kind):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(kind, -1000)) < int(GAPS_MS.get(kind, 55)):
		return
	_last[kind] = now
	var voice: AudioStreamPlayer = _effects[kind]
	if GAPS_MS.has(kind) and kind != "leak":
		voice.pitch_scale = pow(2.0, _rng.randf_range(-0.9, 0.9) / 12.0)
	voice.play()

func stop_story() -> void:
	for kind in ["story_explosion", "story_radio"]:
		_effects[kind].stop()


func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining > 0.0:
		return
	_remaining = maxf(_remaining + BEAT, 0.0)
	if _beat % 4 == 0:
		_bass.pitch_scale = pow(2.0, (float(ROOTS[_beat >> 2]) - 45.0) / 12.0)
		_bass.play()
	var note: int = MELODY[_beat]
	if note:
		var voice := _chimes[_beat % _chimes.size()]
		voice.pitch_scale = pow(2.0, (note - 74.0) / 12.0)
		voice.play()
	_beat = (_beat + 1) % MELODY.size()

func listen(events: MatchEvents, skin: GameSkin) -> void:
	events.built.connect(play.bind("build").unbind(1))
	events.upgraded.connect(func(tower: TowerState):
		play("max_rank" if tower.level + 1 == tower.definition.ranks.size() else "upgrade"))
	events.sold.connect(play.bind("sell").unbind(2))
	events.launched.connect(play.bind("launch").unbind(1))
	events.charged.connect(play.bind("charge").unbind(1))
	events.leaked.connect(play.bind("leak").unbind(1))
	events.exploded.connect(play.bind("burst").unbind(1))
	events.cleared.connect(play.bind("clear").unbind(2))
	events.fired.connect(func(tower: TowerState, _target: MobState):
		play(skin.towers[tower.definition.id].effect))
	events.spawned.connect(func(mob: MobState):
		if mob.species.boss:
			play("boss"))
	events.finished.connect(func(won: bool):
		# La fanfare ou le bilan doit rester lisible après les dernières récompenses.
		for kind in REWARDS:
			_effects[kind].stop()
		play("win" if won else "lose"))
