class_name Luma
extends RefCounted
## Assemblage Godot commun au jeu, à l’atelier et aux simulations sans scène.
## Seul le catalogue est partagé. Chaque session crée son propre profil.

const LEVELS := "res://content/levels"
const REINFORCEMENTS := [
	preload("res://content/species/renforts/pepin.tres"),
	preload("res://content/species/renforts/ouvrier.tres"),
	preload("res://content/species/renforts/wagon.tres"),
	preload("res://content/species/renforts/bourgeon.tres"),
]
static var _campaign: CampaignData

static func new_session() -> GameSession:
	return GameSession.new(campaign(), Time.get_unix_time_from_system, MenuNavigation.new())

static func campaign() -> CampaignData:
	if not _campaign:
		_campaign = _load_campaign()
	return _campaign

static func _load_campaign() -> CampaignData:
	var data := CampaignData.new()
	var levels: Array[LevelDefinition] = []
	for file in ResourceLoader.list_directory(LEVELS):
		if file.get_extension() == "tres":
			var level := load(LEVELS.path_join(file)) as LevelDefinition
			if level:
				levels.append(level)
	levels.sort_custom(func(a, b): return a.number < b.number)
	for level in levels:
		data.level_ids[level.number] = level.id
		if level.roster:
			for unit in level.roster.units:
				data.species[unit.id] = unit
	for unit in REINFORCEMENTS:
		data.species[unit.id] = unit
	data.luciole = preload("res://content/towers/luciole.tres")
	for island in preload("res://ville/archipel/archipel.tres").plan.iles:
		data.islands.append(_island_rules(island))
	data.level_ids.make_read_only()
	data.species.make_read_only()
	data.islands.make_read_only()
	return data

## Ni les SVG ni les coordonnées des bâtiments ne font partie des règles.
static func _island_rules(island: Dictionary) -> Dictionary:
	var sites: Array[Dictionary] = []
	for site in island.sites:
		var rules := {"id": site.id, "name": site.name, "role": site.get("role", ""),
			"coutOr": int(site.coutOr), "bonheur": int(site.bonheur), "orParVague": int(site.orParVague)}
		rules.make_read_only()
		sites.append(rules)
	sites.make_read_only()
	var needs: Array = island.needs.duplicate()
	needs.make_read_only()
	var result := {"id": island.id, "name": island.name, "needs": needs,
		"bonusBonheur": int(island.bonusBonheur), "sites": sites}
	result.make_read_only()
	return result
