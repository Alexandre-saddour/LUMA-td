class_name WaveRun
extends RefCounted
## Le calendrier d’apparition est propre à une vague et à une partie.

var definition: WaveDefinition
var boss: Species
var resolved := 0
## Les renforts prolongent la vague sans modifier le calendrier de la carte.
var reinforcements := 0
var theft_left := 40
var income := 0
## Part du revenu total versée par la ville à la fin de cette vague.
var city_income := 0
var _species: Array[Species] = []
var _times := PackedFloat64Array()
var _elapsed := 0.0
var _next := 0

var size: int:
	get:
		return _species.size() + reinforcements

var next_species: Species:
	get:
		return _species[mini(_next, _species.size() - 1)]

func _init(wave: WaveDefinition) -> void:
	definition = wave
	var time := wave.first_spawn
	for group in wave.groups:
		if group.species.boss and not boss:
			boss = group.species
		time += group.delay
		for i in group.count:
			_species.append(group.species)
			_times.append(time)
			time += group.interval

func advance(dt: float, spawn: Callable) -> void:
	_elapsed += dt
	while _next < _species.size() and _elapsed >= _times[_next]:
		_next += 1
		spawn.call(_species[_next - 1], definition.power)
