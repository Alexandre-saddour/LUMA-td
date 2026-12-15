class_name TowerShop
extends RefCounted
## Centralise les transactions, y compris le cumul des prix payés.

var gold: int
var towers: Array[TowerState] = []
var _level: LevelDefinition
var _board: BoardLayout
var _events: MatchEvents

func _init(level: LevelDefinition, board: BoardLayout, events: MatchEvents) -> void:
	_level = level
	_board = board
	_events = events
	gold = level.start_gold
	towers.resize(board.slots.size())
	for i in board.starters:
		towers[i] = TowerState.new(i, board.slots[i], level.tower(board.starters[i]))

func credit(amount: int) -> void:
	gold += amount

func _valid(i: int) -> bool:
	return i >= 0 and i < towers.size()

func build(i: int, kind: String, now: float) -> bool:
	if not _valid(i) or towers[i]:
		return false
	var definition := _level.tower(kind)
	if not definition or gold < definition.ranks[0].cost:
		return false
	var tower := TowerState.new(i, _board.slots[i], definition)
	gold -= tower.paid
	tower.changed_at = now
	towers[i] = tower
	_events.built.emit(tower)
	return true

func improve(i: int, now: float) -> bool:
	if not _valid(i) or not towers[i]:
		return false
	var tower := towers[i]
	var rank := tower.next_rank
	if not rank or gold < rank.cost:
		return false
	gold -= rank.cost
	tower.paid += rank.cost
	tower.level += 1
	tower.changed_at = now
	_events.upgraded.emit(tower)
	return true

func refund(i: int, started: bool) -> int:
	if not _valid(i) or not towers[i]:
		return 0
	var paid := towers[i].paid
	return floori(paid * _level.resale_factor) if started else paid

func sell(i: int, started: bool) -> bool:
	if not _valid(i) or not towers[i]:
		return false
	var amount := refund(i, started)
	var tower := towers[i]
	gold += amount
	towers[i] = null
	_events.sold.emit(tower, amount)
	return true
