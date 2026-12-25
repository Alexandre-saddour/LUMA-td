class_name WaveRun
extends RefCounted
## Le calendrier d’apparition est propre à une vague et à une partie.

var definition: WaveDefinition
var boss: Species
var resolved := 0
## Les renforts prolongent la vague sans modifier le calendrier de la carte.
var reinforcements := 0
const BAG_SIZE := 25
var theft_left := 4 * BAG_SIZE
## Position du dernier Sautille dans la plage de départs de la vague.
var last_jump_roll := -INF
var kills := 0
var income := 0
## Part du revenu total versée par la ville à la fin de cette vague.
var city_income := 0
var _species: Array[Species] = []
## Ordre conservé lors de la reprise d'un défilé déjà commencé.
var restored_order := false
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
	if wave.spawn_span > 0.0 and _times.size() > 1:
		_set_pace(wave.spawn_span)

## Une seule horloge, indépendante des éliminations. Les intervalles se resserrent
## par endroits et s’étirent ailleurs, sans modifier la durée totale du défilé.
func _set_pace(span: float) -> void:
	var elapsed := 0.0
	var last := _times[0]
	var simultaneous := _times[-1] == last
	for i in range(1, _times.size()):
		var gap := 1.0 if simultaneous else _times[i] - last
		last = _times[i]
		var progress := float(i) / _times.size()
		var pulse := sin(TAU * (1.7 * progress + 2.4 * progress * progress))
		# Sur les petites vagues, les premiers ennemis sortent en binômes.
		var pace := 1.0 + 0.64 * pulse + 0.18 * sin(i * 0.59)
		if _times.size() <= 24:
			pace = (0.34 if i % 2 else 1.66) * (1.0 + 0.24 * pulse)
		elapsed += gap * pace
		_times[i] = elapsed
	for i in range(1, _times.size()):
		_times[i] = _times[0] + span * _times[i] / elapsed

func advance(dt: float, spawn: Callable) -> void:
	_elapsed += dt
	while _next < _species.size() and _elapsed >= _times[_next]:
		_next += 1
		spawn.call(_species[_next - 1], definition.power, _next - 1)

var scheduled: int:
	get:
		return _species.size()
var spawned: int:
	get:
		return _next
var boss_index: int:
	get:
		return _species.find(boss)

func finish_schedule() -> void:
	_next = scheduled
	resolved = size

## Replacer le curseur à la dernière apparition déjà traitée.
func resume_after(count: int) -> void:
	resolved += count - _next
	_next = count
	if _next > 0:
		_elapsed = _times[_next - 1]

## Conserver le temps écoulé si le prochain départ n'a pas changé de côté
## de l'horloge. Sinon, repartir juste après la dernière apparition.
func align_schedule() -> void:
	if _next > 0 and _next < scheduled and (_elapsed < _times[_next-1] or _elapsed >= _times[_next]):
		resume_after(_next)

func keep_order(order: Array[Species]) -> bool:
	if order.size() != scheduled or boss:
		return false
	_species = order
	restored_order = true
	align_schedule()
	return true

func capture_state() -> Dictionary:
	return {
		"resolved": resolved, "reinforcements": reinforcements, "theft_left": theft_left,
		"last_jump_roll": last_jump_roll, "kills": kills, "income": income, "city_income": city_income,
		"_elapsed": _elapsed, "_next": _next,
	}

func restore_state(data: Variant) -> bool:
	if not StateFields.accepts(data, capture_state()):
		return false
	if data._next < 0 or data._next > _species.size():
		return false
	resolved = data.resolved
	reinforcements = data.reinforcements
	theft_left = data.theft_left
	last_jump_roll = data.last_jump_roll
	kills = data.kills
	income = data.income
	city_income = data.city_income
	_elapsed = data._elapsed
	_next = data._next
	return true
