class_name MobState
extends RefCounted

var id: int
var species: Species
var hp: int
var max_hp: int
var distance := 0.0
var position: Vector2
var angle := 0.0
var spawned_at: float
var last_hit := -INF
var slow := 0.0
var charging: bool:
	get:
		return species.charge_factor > 1.0 and hp > 0 and hp * 2 <= max_hp

var _slows: Dictionary[float, float] = {}

func _init(serial: int, spec: Species, power: float, now: float, start: Vector2) -> void:
	id = serial
	species = spec
	spawned_at = now
	position = start
	max_hp = species.health_at(power)
	hp = max_hp

func slow_down(strength: float, until: float) -> void:
	if strength > 0.0:
		_slows[strength] = maxf(until, _slows.get(strength, 0.0))

func advance(route: GroundPath, dt: float, now: float) -> void:
	# Les effets faibles encore actifs reprennent à l’expiration du plus fort.
	slow = 0.0
	for strength in _slows.keys():
		if _slows[strength] <= now:
			_slows.erase(strength)
		else:
			slow = maxf(slow, strength * species.slow_factor)
	var speed := species.speed * (species.charge_factor if charging else 1.0)
	distance += speed * (1.0 - slow) * dt
	var pose := route.sample(distance)
	position = pose.origin
	angle = pose.get_rotation()
