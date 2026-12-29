class_name TowerShop
extends RefCounted
## Centralise les transactions, y compris le cumul des prix payés.

const REPAIR_COST_FACTOR := 0.75

var _wallet: GoldWallet
var _city: CityState
var towers: Array[TowerState] = []
var wrecks: Dictionary[int, TowerDefinition] = {}
var _level: LevelDefinition
var _board: BoardLayout
var _events: MatchEvents
var _bulk := {}
var spent := 0
var _last_id := 0

func opening_missing(started := false) -> int:
	if started:
		return 0
	var placed := towers.size() - towers.count(null)
	var usable := towers.size() - wrecks.size()
	var required := mini(_board.open_portals(1), usable)
	return maxi(0, required - placed)

func has_free_slot() -> bool:
	for i in towers.size():
		if towers[i] == null and not wrecks.has(i):
			return true
	return false

func needs_gold(started := false) -> bool:
	return opening_missing(started) > 0 and not _level.can_afford_tower(_wallet, _city)

## Une relance ou un changement de carte peut laisser une dette antérieure.
## Dans ce cas, le modèle de base reste disponible sans cumuler les dettes.
var fallback_tower: String:
	get:
		if _level.fallback_tower and _city.can_build_tower(_level.fallback_tower):
			return _level.fallback_tower
		if _wallet.balance + spent < 0:
			var cheapest := _level.cheapest_tower(_city)
			return cheapest.id if cheapest else ""
		return ""

func _init(level: LevelDefinition, board: BoardLayout, events: MatchEvents, wallet: GoldWallet, city: CityState) -> void:
	_level = level
	_board = board
	_events = events
	_wallet = wallet
	_city = city
	towers.resize(board.slots.size())
	_last_id = towers.size()
	for i in board.starters:
		towers[i] = TowerState.new(i, board.slots[i], level.tower(board.starters[i]), _city)
		# Une tour offerte réapparaît à chaque relance. Seules ses améliorations sont payées.
		towers[i].paid = 0
	for i in board.wrecks:
		wrecks[i] = level.tower(board.wrecks[i])

func reset_discounts() -> void:
	_bulk.clear()
	for tower in towers:
		if tower:
			tower.discount = false

func _valid(i: int) -> bool:
	return i >= 0 and i < towers.size()

func build_cost(definition: TowerDefinition, started := false) -> int:
	if definition.id == fallback_tower and needs_gold(started):
		return 0
	return _wallet.price(definition.ranks[0].cost)

func can_build(definition: TowerDefinition, started := false) -> bool:
	if not definition or not _city.can_build_tower(definition.id):
		return false
	var cost := build_cost(definition, started)
	if _wallet.can_afford(cost):
		return true
	return cost > 0 and fallback_tower.is_empty() and needs_gold(started)

func build(i: int, kind: String, now: float, started := false) -> bool:
	if not _valid(i) or towers[i] or wrecks.has(i):
		return false
	var definition := _level.tower(kind)
	if not can_build(definition, started):
		return false
	var cost := build_cost(definition, started)
	# Avant la vague 1, les constructions peuvent dépasser le solde jusqu’à une
	# tour par portail actif. Les gains suivants remboursent via GoldWallet.credit.
	_wallet.balance -= cost
	var tower := create_tower(i, definition, 0, now)
	spent += cost
	tower.paid = cost
	if cost > 0 and "M102" in tower.modules:
		tower.discount = _bulk.has(kind)
		_bulk[kind] = true
	tower.changed_at = now
	towers[i] = tower
	_events.built.emit(tower)
	return true

func broken_tower(i: int) -> TowerDefinition:
	return wrecks.get(i) if _valid(i) else null

func repair_cost(i: int) -> int:
	var definition := broken_tower(i)
	if not definition:
		return 0
	return _wallet.price(roundi(definition.ranks[0].cost * REPAIR_COST_FACTOR))

func can_repair(i: int) -> bool:
	return broken_tower(i) != null and _wallet.can_afford(repair_cost(i))

func repair(i: int, now: float) -> bool:
	if not _valid(i) or towers[i] or not wrecks.has(i):
		return false
	var definition := wrecks[i]
	var cost := repair_cost(i)
	if not _wallet.withdraw(cost):
		return false
	wrecks.erase(i)
	var tower := create_tower(i, definition, 0, now)
	spent += cost
	tower.paid = cost
	if cost > 0 and "M102" in tower.modules:
		tower.discount = _bulk.has(definition.id)
		_bulk[definition.id] = true
	tower.changed_at = now
	towers[i] = tower
	_events.built.emit(tower)
	return true

func improve(i: int, now: float, choice := "") -> bool:
	if not _valid(i) or not towers[i]:
		return false
	var tower := towers[i]
	if choice:
		if not tower.can_specialize or choice not in tower.specialization_choices:
			return false
	elif not tower.next_rank:
		return false
	var cost := _wallet.price(tower.upgrade_cost)
	if not _wallet.withdraw(cost):
		return false
	spent += cost
	tower.paid += cost
	if choice:
		tower.specialization = choice
		tower.specialization_prepaid = false
		tower.discount = false
	else:
		tower.level += 1
		if not tower.next_rank and not tower.rank.specializations:
			tower.discount = false
	if choice == TowerRank.FIRE_RING:
		tower.target = null
		tower.priority = TowerState.FIRST
		tower.prioritize_strategic = false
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
	reset_discounts()
	spent -= amount
	_wallet.credit(amount)
	towers[i] = null
	_events.sold.emit(tower, amount)
	return true

## Les premiers numéros sont réservés aux tours offertes. Une reconstruction
## sur le même socle ne récupère jamais les effets de la tour vendue.
func create_tower(slot: int, definition: TowerDefinition, saved_id := 0, now := 0.0) -> TowerState:
	var point := _board.slots[slot] if slot >= 0 else Vector2.ZERO
	var tower := TowerState.new(slot, point, definition, _city, now)
	if saved_id > 0:
		tower.build_id = saved_id
		_last_id = maxi(_last_id, saved_id)
	else:
		_last_id += 1
		tower.build_id = _last_id
	return tower

func capture_state() -> Dictionary:
	return {
		"spent": spent, "_bulk": _bulk.duplicate(true), "last_build_id": _last_id,
	}

func restore_state(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	data = data.duplicate()
	data.merge({"last_build_id": towers.size()})
	if not StateFields.accepts(data, capture_state()):
		return false
	if data.last_build_id < 0:
		return false
	spent = data.spent
	_bulk = data._bulk.duplicate(true)
	_last_id = data.last_build_id
	return true
