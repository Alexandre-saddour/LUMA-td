class_name TowerState
extends RefCounted

var slot: int
var position: Vector2
var definition: TowerDefinition
var level := 0
var paid: int
var cooldown := 0.0
var aim := Vector2.ZERO
var last_shot := -INF
var changed_at := -INF

var rank: TowerRank:
	get:
		return definition.ranks[level]

var next_rank: TowerRank:
	get:
		if level + 1 >= definition.ranks.size():
			return null
		return definition.ranks[level + 1]

func _init(index: int, point: Vector2, spec: TowerDefinition) -> void:
	slot = index
	position = point
	definition = spec
	paid = rank.cost
