class_name TowerShop
extends RefCounted
## Centralise les transactions, y compris le cumul des prix payés.

var _wallet: GoldWallet
var _city: CityState
var towers: Array[TowerState] = []
var _level: LevelDefinition
var _board: BoardLayout
var _events: MatchEvents

var needs_gold: bool:
	get:
		return towers.count(null) == towers.size() and not _level.can_afford_tower(_wallet.balance)

func _init(level: LevelDefinition, board: BoardLayout, events: MatchEvents, wallet: GoldWallet, city: CityState) -> void:
	_level = level
	_board = board
	_events = events
	_wallet = wallet
	_city = city
	towers.resize(board.slots.size())
	for i in board.starters:
		towers[i] = TowerState.new(i, board.slots[i], level.tower(board.starters[i]), _city)
		# Une tour offerte réapparaît à chaque relance. Seules ses améliorations sont payées.
		towers[i].paid = 0

func _valid(i: int) -> bool:
	return i >= 0 and i < towers.size()

func build_cost(definition: TowerDefinition) -> int:
	if definition.id == _level.fallback_tower and needs_gold:
		return 0
	return definition.ranks[0].cost

func build(i: int, kind: String, now: float) -> bool:
	if not _valid(i) or towers[i]:
		return false
	var definition := _level.tower(kind)
	if not definition or not _city.can_build_tower(kind):
		return false
	var cost := build_cost(definition)
	if not _wallet.spend(cost):
		return false
	var tower := TowerState.new(i, _board.slots[i], definition, _city)
	tower.paid = cost
	tower.changed_at = now
	towers[i] = tower
	_events.built.emit(tower)
	return true

func improve(i: int, now: float) -> bool:
	if not _valid(i) or not towers[i]:
		return false
	var tower := towers[i]
	var rank := tower.next_rank
	if not rank or not _wallet.spend(rank.cost):
		return false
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
	_wallet.credit(amount)
	towers[i] = null
	_events.sold.emit(tower, amount)
	return true
