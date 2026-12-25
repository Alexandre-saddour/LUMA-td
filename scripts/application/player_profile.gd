class_name PlayerProfile
extends RefCounted
## Progression commune aux cartes. Une nouvelle partie reçoit un profil vierge.
## Les préférences du joueur et la tentative en cours restent dans GameSession.

var wallet: GoldWallet
var city: CityState
var collection := SkinCollection.new()
var achievements: Achievements
var prologue := "complete"
var records: Dictionary[String, int] = {}
## Les étoiles de l’atlas incluent les victoires automatiques. Les succès
## gardent le meilleur résultat obtenu en jouant toutes les vagues de la carte.
var full_records: Dictionary[String, int] = {}
var visited_maps := PackedStringArray()
var _first_map: String
var all_maps_unlocked := false
var target_defaults: Dictionary[String, String] = {}
var strategic_models := PackedStringArray()

func _init(campaign: CampaignData, clock: Callable) -> void:
	_first_map = campaign.level_ids.get(1, "")
	record_visit(_first_map)
	city = CityState.new(campaign, false)
	achievements = Achievements.new(campaign, clock)

func record_visit(id: String) -> void:
	if not id.is_empty() and id not in visited_maps:
		visited_maps.append(id)

func record_stars(id: String, stars: int, full_run := false) -> void:
	if stars > records.get(id, 0):
		records[id] = stars
	if full_run and stars > full_records.get(id, 0):
		full_records[id] = stars

func restore_progress(stage: Variant, visited: Variant, scores: Dictionary[String, int],
		last_map: Variant, unlocked: bool, completed: Dictionary) -> void:
	records.clear()
	full_records.clear()
	visited_maps.clear()
	record_visit(_first_map)
	prologue = stage if stage in ["intro", "defend", "rebuild", "complete"] else "complete"
	all_maps_unlocked = unlocked
	city.modules_revealed = unlocked
	if visited is PackedStringArray:
		for id in visited:
			record_visit(id)
	# Les anciens profils ne conservent que les records et la dernière carte jouée.
	for id in scores:
		record_stars(id, scores[id])
		if completed.get(id) is int and completed[id] > 0 and completed[id] <= scores[id]:
			full_records[id] = completed[id]
		record_visit(id)
	if last_map is String:
		record_visit(last_map)

## Les anciens profils peuvent avoir investi dans les modules dès la première carte.
func restore_module_access(revealed: bool) -> void:
	var research := city.research
	var building_skins := Array(collection.owned).any(func(id): return id.begins_with("atelier_"))
	if revealed or building_skins or CityState.STRATEGIC.atelier in city.built \
			or research.active_study or research.studies or research.modules \
			or city.factory.values().any(func(stats): return stats.has("modules")):
		city.modules_revealed = true
	for id in research.learned:
		if id == Research.WORKSHOP_UNLOCK or (id not in Research.INITIAL_TECH and not id.begins_with("CHI_")):
			city.modules_revealed = true
			break

func sync_achievements(grant := false) -> void:
	achievements.sync_profile(city, collection, full_records, wallet, target_defaults, true, grant)

func restore_targeting(priorities: Variant, strategic: Variant) -> void:
	target_defaults.clear()
	strategic_models.clear()
	if not priorities is Dictionary:
		return
	for model in priorities:
		var priority: Variant = priorities[model]
		if model is String and not model.is_empty() and priority is String and priority in TowerState.PRIORITIES:
			target_defaults[model] = priority
			if strategic is PackedStringArray and model in strategic:
				strategic_models.append(model)

func default_priority(model: String) -> String:
	return target_defaults.get(model, TowerState.FIRST)

func apply_default(tower: TowerState) -> void:
	# Les préférences restent en mémoire tant que la recherche est verrouillée.
	var enabled := tower.can_configure_targeting
	tower.priority = default_priority(tower.definition.id) if enabled else TowerState.FIRST
	tower.prioritize_strategic = enabled and tower.definition.id in strategic_models

func save_priority(tower: TowerState) -> void:
	var model := tower.definition.id
	target_defaults[model] = tower.priority
	if not tower.strategic_priority_fixed:
		strategic_models.erase(model)
		if tower.prioritize_strategic:
			strategic_models.append(model)

func apply_defaults(towers: Array[TowerState], model := "") -> void:
	for tower in towers:
		if tower and (model.is_empty() or tower.definition.id == model):
			apply_default(tower)
