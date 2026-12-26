extends Node
## Le plateau suit la caméra. Le rythme du mixage suit le temps d’écran,
## même quand la simulation exécute cinq fois plus de tirs par seconde.

const SHOTS := {
	"luciole": preload("res://assets/audio/combat/luciole.wav"),
	"canon": preload("res://assets/audio/combat/canon.wav"),
	"sniper": preload("res://assets/audio/combat/sniper.wav"),
	"comete": preload("res://assets/audio/combat/comete.wav"),
	"artillerie": preload("res://assets/audio/combat/artillerie.wav"),
	"railgun": preload("res://assets/audio/combat/railgun.wav"),
	"givre": preload("res://assets/audio/combat/givre.wav"),
	"iem": preload("res://assets/audio/combat/iem.wav"),
	"inhibitrice": preload("res://assets/audio/combat/inhibitrice.wav"),
}
const EFFECTS := {
	"impact_comete": preload("res://assets/audio/combat/impact_comete.wav"),
	"impact_artillerie": preload("res://assets/audio/combat/impact_artillerie.wav"),
	"relay": preload("res://assets/audio/combat/relay.wav"),
	"prison": preload("res://assets/audio/combat/prison.wav"),
	"magnet": preload("res://assets/audio/combat/magnet.wav"),
	"carpet": preload("res://assets/audio/combat/carpet.wav"),
	"impale": preload("res://assets/audio/combat/impale.wav"),
	"boost": preload("res://assets/audio/combat/boost.wav"),
	"invert": preload("res://assets/audio/combat/invert.wav"),
	"score": preload("res://assets/audio/combat/score.wav"),
	"module": preload("res://assets/audio/combat/module.wav"),
	"spawn": preload("res://assets/audio/combat/spawn.wav"),
	"pop": preload("res://assets/audio/combat/pop.wav"),
	"puff": preload("res://assets/audio/combat/puff.wav"),
	"heavy": preload("res://assets/audio/combat/heavy.wav"),
	"armor": preload("res://assets/audio/combat/armor.wav"),
}
const VOICES := 14
const SALVO := 3.0
const SHOTS_PER_SECOND := 10.0
# Ces sons tombent souvent sur le même temps que le tir ou la disparition.
const TRIM_DB := {"spawn": -3.0, "kill": -3.0, "impact": -2.0, "inhibitrice": -1.5}

var _map: MapView
var _voices: Array[AudioStreamPlayer2D] = []
var _voice_db: Array[float] = []
var _volume_db := 0.0
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _next: Dictionary[String, float] = {}
var _budget := SALVO
var _quiet_until := 0.0
var _cursor := 0


func _ready() -> void:
	for i in VOICES:
		var voice := AudioStreamPlayer2D.new()
		# La profondeur du plateau ne doit pas étouffer les tours du fond.
		voice.max_distance = 100000.0
		voice.panning_strength = 1.45
		add_child(voice)
		_voices.append(voice)
		_voice_db.append(0.0)


func set_volume_db(db: float) -> void:
	_volume_db = db
	for i in _voices.size():
		_voices[i].volume_db = _voice_db[i] + _volume_db


func listen(events: MatchEvents, view: MapView) -> void:
	reset()
	_map = view
	events.fired.connect(_fire)
	events.exploded.connect(_impact)
	events.detonation.connect(_detonate)
	events.spawned.connect(_spawn)
	events.killed.connect(_pop)
	events.damaged.connect(_damage)
	events.module_triggered.connect(_module)
	events.relayed.connect(func(_tower, origin, _target, _rail): _play("relay", origin.position, .14))
	events.imprisoned.connect(func(_tower, mob): _play("prison", mob.position, .32))
	events.boosted.connect(func(_source, ally): _play("boost", ally.position, .42))
	events.inverted.connect(func(mob, _damage): _play("invert", mob.position, .45))
	events.scored.connect(func(sniper): _play("score", sniper.position, .38))


func reset() -> void:
	for voice in _voices:
		voice.stop()
	_next.clear()
	_budget = SALVO
	_quiet_until = 0.0


func focus_alert(duration: float) -> void:
	_quiet_until = maxf(_quiet_until, _time + duration)


func _process(delta: float) -> void:
	_time += delta
	_budget = minf(SALVO, _budget + delta * SHOTS_PER_SECOND)


func _fire(tower: TowerState, _target: MobState) -> void:
	var model := tower.definition.id
	if _budget < 1.0 or not SHOTS.has(model):
		return
	var interval := .19 if tower.definition.attack.is_direct() else .26
	if model == "luciole":
		interval = .13
	if _play(model, tower.position, interval):
		_budget -= 1.0


func _impact(shot: Projectile) -> void:
	_play("impact_" + shot.source.definition.id, shot.position, .19, "impact")


func _detonate(kind: String, point: Vector2, _radius: float) -> void:
	_play(kind, point, .115)


func _spawn(mob: MobState) -> void:
	if not mob.species.boss and not mob.summoned:
		_play("spawn", mob.position, 1.28)


func _pop(mob: MobState) -> void:
	if mob.species.boss or mob.species.strategic:
		_play("heavy", mob.position, .35)
	else:
		_play("pop" if mob.id % 2 else "puff", mob.position, .205, "kill")


func _damage(source: TowerState, mob: MobState, _amount: int, _effective: int) -> void:
	# Les dégâts de zone et les brûlures n’ajoutent pas un clic par victime.
	if mob.hp > 0 and (mob.armor or mob.momentum_armor) and source and source.definition.attack.is_direct():
		_play("armor", mob.position, .25)


func _module(_tower: TowerState, _id: String, point: Vector2, origin: Vector2, radius: float) -> void:
	# Une activation groupée suffit pour les marques persistantes et les relais.
	if radius > 0 or origin.is_finite():
		_play("module", point, .46)


func _play(kind: String, point: Vector2, gap: float, group := "") -> bool:
	var key := kind if group.is_empty() else group
	if not is_processing() or _time < _next.get(key, 0.0):
		return false
	var clip: AudioStreamWAV = SHOTS.get(kind, EFFECTS.get(kind))
	if not clip:
		return false
	# Ne pas voler une voix encore audible. Les alertes et les récompenses
	# disposent de leurs propres lecteurs centrés dans le mixage.
	var count := 0
	var available := -1
	for i in VOICES:
		var index := (_cursor + i) % VOICES
		if _voices[index].playing:
			count += 1
		elif available < 0:
			available = index
	if available < 0:
		return false
	var voice := _voices[available]
	_cursor = (available + 1) % VOICES
	_next[key] = _time + gap
	var center := get_viewport().get_visible_rect().get_center()
	var x := _map.to_global(point).x
	voice.position = Vector2(clampf(x, center.x * .25, center.x * 1.75), center.y)
	voice.stream = clip
	voice.pitch_scale = _rng.randf_range(.951, 1.053)
	var base_db: float = 3.0 + TRIM_DB.get(key, 0.0) - maxf(0, count - 2)
	if _time < _quiet_until:
		base_db -= 5.0
	_voice_db[available] = base_db
	voice.volume_db = base_db + _volume_db
	voice.play()
	return true
