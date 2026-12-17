class_name TowerState
extends RefCounted

var slot: int
var position: Vector2
var definition: TowerDefinition
var level := 0
var paid: int
var cooldown := 0.0
var aim := Vector2.ZERO
var shot_aim := Vector2.ZERO
var last_shot := -INF
var changed_at := -INF
var _city: CityState

var rank: TowerRank:
	get:
		return definition.ranks[level]

var radius: float:
	get:
		return _city.tower_radius(definition, level)

var period: float:
	get:
		return _city.firing_period(definition, level)

var max_level: int:
	get:
		return _city.level_cap(definition)

var next_rank: TowerRank:
	get:
		if level + 1 >= max_level:
			return null
		return definition.ranks[level + 1]

func _init(index: int, point: Vector2, spec: TowerDefinition, city: CityState) -> void:
	slot = index
	position = point
	definition = spec
	_city = city
	paid = rank.cost
