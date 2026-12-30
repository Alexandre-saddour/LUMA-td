class_name AccountStats
extends RefCounted
## Historique facultatif du compte, indépendant des succès de la campagne
## et du point de reprise d'une tentative.

const LIMIT := 2_147_483_647
var totals: Dictionary[String, int] = {
	"kills": 0, "boss_kills": 0, "waves": 0, "towers": 0,
	"gold_earned": 0, "max_gold": 0, "wins": 0, "losses": 0, "perfect_maps": 0,
}
var perfect_ids := PackedStringArray()
var _map_count := LIMIT

func increase(key: String, amount := 1) -> void:
	if amount > 0:
		totals[key] = mini(LIMIT, totals[key] + mini(amount, LIMIT))

func keep_best(key: String, value: int) -> void:
	totals[key] = clampi(value, totals[key], _map_count if key == "perfect_maps" else LIMIT)

func perfect(id: String) -> void:
	if id not in perfect_ids:
		perfect_ids.append(id)
		keep_best("perfect_maps", perfect_ids.size())

func restore(saved: Variant, maps: Variant, counters: Dictionary,
		records: Dictionary[String, int], campaign: CampaignData) -> void:
	_map_count = campaign.level_ids.size()
	if saved is Dictionary:
		for key in totals:
			if saved.get(key) is int:
				keep_best(key, saved[key])
	# Les anciens profils ne conservent qu'un minimum prouvé pour les boss
	# et les victoires. Ne jamais additionner un historique déjà synchronisé.
	for key in ["kills", "waves", "max_gold"]:
		keep_best(key, counters[key])
	keep_best("boss_kills", counters.bosses.size())
	var wins := 0
	for id in campaign.level_ids.values():
		if records.has(id):
			wins += 1
		if records.get(id, 0) == 3 or (maps is PackedStringArray and id in maps):
			perfect(id)
	keep_best("wins", wins)
