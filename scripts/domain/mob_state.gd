class_name MobState
extends RefCounted
## État d’une seule traversée. Les deux fleurs de Duolys ont des positions
## distinctes, mais seule la première porte les PV, les cœurs et le butin.

const FIELD_RADIUS := 163.0
const JUMP_DURATION := 0.94

var id: int
var species: Species
var leader: MobState
var twin := false
var spacing := 0.0
var link_position := Vector2.ZERO
var summoned := false
var hp: int:
	get:
		return leader.hp if twin else hp
	set(value):
		if twin:
			leader.hp = value
		else:
			hp = value
var max_hp: int
var distance := 0.0
var position: Vector2
var angle := 0.0
var spawned_at: float
var last_hit := -INF
var slow := 0.0
var phase := ""
var phase_end := 0.0
var ready_at := 0.0
var charges := 0
var returning := false
var stolen := 0
var boosted := false
var shield: MobState
var disabled_until := 0.0
var inhibited_until := 0.0
var healed_at := -INF
var glide := 0.0
var jump_height := 0.0
var shortcut := Vector2.ZERO
var _buried_hp := 0
var _heading := 0.0
var _slows: Dictionary[float, float] = {}

var charging: bool:
	get:
		if species.id == "umbro":
			return phase == "charge"
		return species.charge_factor > 1.0 and hp > 0 and hp * 2 <= max_hp
var targetable: bool:
	get:
		if leader and (leader.hp <= 0 or (spacing > 0 and distance == 0)):
			return false
		return hp > 0 and phase not in ["buried", "ghost", "bloom"]
var loot: int:
	get:
		return 0 if summoned or returning else species.loot

func _init(serial: int, spec: Species, power: float, now: float, start: Vector2) -> void:
	id = serial
	species = spec
	spawned_at = now
	position = start
	max_hp = species.health_at(power)
	hp = max_hp
	match species.id:
		"perline": charges = 5
		"moussu", "carillon", "noctin", "sirocco": charges = 2
		"ruchou": ready_at = now + 2.8
		"bourgeon": ready_at = now + 2.5
		"floe", "azalee": charges = 3

func slow_down(strength: float, until: float) -> void:
	if twin:
		leader.slow_down(strength, until)
	elif strength > 0.0:
		_slows[strength] = maxf(until, _slows.get(strength, 0.0))

func heal(amount: int, now: float) -> void:
	if hp > 0 and hp < max_hp and now >= inhibited_until:
		hp = mini(max_hp, hp + amount)
		healed_at = now

func disable_field(now: float, duration: float) -> void:
	disabled_until = maxf(disabled_until, now + duration)
	if species.id == "perline":
		charges = 0
	if phase == "ghost":
		phase = ""
		ready_at = now + 4.0

func field_active(now: float) -> bool:
	if hp <= 0 or now < disabled_until:
		return false
	match species.id:
		"boreole", "aimantin": return true
		"umbro": return phase == ""
		"floe": return phase == "signal"
		"lampion": return fmod(now - spawned_at, 4.0) >= 1.0
	return false

func wounded(now: float) -> void:
	match species.id:
		"frisson":
			if now >= maxf(ready_at, disabled_until):
				phase = "ghost"
				phase_end = now + 1.12
		"sablot":
			if hp * 10 <= max_hp * 3 and now >= ready_at:
				_buried_hp = hp
				phase = "buried"
				phase_end = now + 2.0
		"umbro":
			if hp * 4 <= max_hp:
				phase = "charge"
			elif phase == "" and hp * 3 <= max_hp * 2:
				phase = "heal"
				ready_at = now + 0.75

func place(route: GroundPath, at: float) -> void:
	distance = clampf(at, 0.0, route.length)
	var pose := route.sample(distance)
	position = pose.origin
	angle = pose.get_rotation() + (PI if returning else 0.0)

func _jump(route: GroundPath, now: float) -> void:
	var from := route.sample(shortcut.x).origin
	var to := route.sample(shortcut.y).origin
	var u := clampf(1.0 - (phase_end - now) / JUMP_DURATION, 0, 1)
	distance = lerpf(shortcut.x, shortcut.y, u)
	position = from.lerp(to, u)
	angle = from.angle_to_point(to)
	jump_height = 4.0 * u * (1.0 - u) * 112.0
	if u >= 1.0:
		place(route, shortcut.y)
		shortcut = Vector2.ZERO
		phase = ""

func _speed(dt: float) -> float:
	var speed := species.speed
	if charging:
		speed *= species.charge_factor
	elif species.id == "vifollet":
		speed += (1.0 - float(hp) / max_hp) * 76.0
	elif species.id == "glissou":
		if slow > 0 or absf(angle_difference(_heading, angle)) > 0.17:
			glide = 0.0
		if glide == 0:
			_heading = angle
		if slow == 0:
			glide = minf(1.0, glide + dt * 0.92)
		speed += glide * 70.0
	if boosted:
		speed = minf(185.0, speed * 1.28)
	return speed * (1.0 - slow)

func advance(route: GroundPath, dt: float, now: float) -> void:
	if leader and spacing > 0:
		slow = leader.slow
		place(route, leader.distance - spacing)
		link_position = leader.position
		return
	# Les effets faibles encore actifs reprennent à l’expiration du plus fort.
	slow = 0.0
	for strength in _slows.keys():
		if _slows[strength] <= now:
			_slows.erase(strength)
		else:
			slow = maxf(slow, strength * species.slow_factor)
	if phase == "buried":
		var progress := clampf(1.0 - (phase_end - now) / 2.0, 0, 1)
		hp = floori(lerpf(_buried_hp, max_hp, progress))
		if now >= phase_end:
			hp = max_hp
			phase = ""
			ready_at = now + 7.0
		return
	if phase == "ghost" and now >= phase_end:
		phase = ""
		ready_at = now + 4.0
	if phase == "jump":
		_jump(route, now)
		return
	if phase == "signal" or species.id == "bourgeon":
		return
	var next := distance + _speed(dt) * dt * (-1.0 if returning else 1.0)
	if shortcut != Vector2.ZERO and next >= shortcut.x:
		phase = "jump"
		phase_end = now + JUMP_DURATION
		_jump(route, now)
	else:
		place(route, next)
