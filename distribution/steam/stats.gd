extends RefCounted
## Valeurs absolues du seul compte connecté. Le service des succès est
## l'unique propriétaire de storeStats et de sa confirmation asynchrone.

const NAMES := {
	"kills": "STAT_KILLS",
	"boss_kills": "STAT_BOSS_KILLS",
	"waves": "STAT_WAVES_DEFENDED",
	"towers": "STAT_TOWERS_BUILT",
	"gold_earned": "STAT_GOLD_EARNED",
	"max_gold": "STAT_MAX_GOLD",
	"wins": "STAT_WINS",
	"losses": "STAT_LOSSES",
	"perfect_maps": "STAT_PERFECT_MAPS",
}
const INTERVAL := 120.0
var _steam: Object
var _account: AccountStats
var _confirmed: Dictionary[String, int] = {}
var _sent: Dictionary[String, int] = {}
var _remaining := 0.0
var _matches := 0

func _init(api: Object) -> void:
	_steam = api

func follow(account: AccountStats) -> void:
	if not account or account == _account:
		return
	for key in NAMES:
		if not _confirmed.has(key):
			_confirmed[key] = maxi(0, _steam.getStatInt(NAMES[key]))
		account.keep_best(key, _confirmed[key])
		if _account:
			account.keep_best(key, _account.totals[key])
	if _account:
		for id in _account.perfect_ids:
			account.perfect(id)
	_account = account
	_remaining = 0.0

func due(delta: float) -> bool:
	if not _account:
		return false
	_remaining -= delta
	return _remaining <= 0.0 or _matches != _account.totals.wins + _account.totals.losses

func prepare() -> void:
	if not _account:
		return
	for key in NAMES:
		var value := _account.totals[key]
		if value <= _confirmed[key]:
			continue
		var name: String = NAMES[key]
		var cached: int = _steam.getStatInt(name)
		if cached > value:
			_account.keep_best(key, cached)
			_confirmed[key] = cached
		# Une égalité peut provenir de notre propre envoi refusé. Seule
		# la confirmation de storeStats valide la valeur soumise.
		elif _steam.setStatInt(name, value):
			_sent[key] = value
	_matches = _account.totals.wins + _account.totals.losses
	_remaining = INTERVAL

func in_flight() -> bool:
	return not _sent.is_empty()

func complete(success: bool) -> void:
	if success:
		_confirmed.merge(_sent, true)
	else:
		_remaining = 0.0
	_sent.clear()
