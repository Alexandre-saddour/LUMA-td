class_name CityState
extends RefCounted
## Les bâtiments et leurs achats sont communs à toutes les cartes.

const LIGHTHOUSE := "port-1"
const SKIN_SHOP := "port-6"
# Les réparations utilisent les clés du plan, y compris pour les bâtiments sans skins.
const STRATEGIC: Dictionary[String, String] = {
	"technologie": "port-13", "usine": "port-10", "genetique": "port-14", "atelier": "port-8",
}
const LEGACY_TECHNOLOGIES: Dictionary[String, String] = {"explosif": "comete", "givre": "givre"}
# Garder l’ordre des colonnes de la planche et les identifiants des anciennes sauvegardes.
const ALL_TOWERS := [
	"luciole", "givre", "comete", "canon", "sniper", "railgun", "artillerie", "acide", "iem", "inhibitrice",
]
const HIDDEN_TOWERS := ["acide"]
static var PLAYABLE_TOWERS := visible_towers(ALL_TOWERS)
static var FACTORY_TOWERS := PLAYABLE_TOWERS
const MODEL_COST: Dictionary[String, int] = {
	"givre": 360, "comete": 485, "canon": 180, "sniper": 210, "railgun": 270,
	"artillerie": 250, "acide": 185, "iem": 205, "inhibitrice": 225,
}
const UPGRADE_COST := {
	"range": [135, 320, 535], "speed": [120, 310, 520], "cap": [385, 750],
}
const UPGRADE_LIMITS: Dictionary[String, int] = {"range": 3, "speed": 3, "cap": 2}
const BONUS_PERCENT := {"range": 6, "speed": 10, "cap": 12}
const BASE_CAP := 3
const HAPPINESS_THRESHOLDS := [25, 50, 75, 100]
const GOLD_PER_THRESHOLD := 25

var built := PackedStringArray()
var islands: Array[Dictionary] = []
var sites: Dictionary[String, Dictionary] = {}
var happiness := {}
var site_income := 0
var happiness_income := 0
var income_per_wave: int:
	get:
		return site_income + happiness_income
var research: Research
var _islands: Array[Dictionary]
var _luciole: TowerDefinition
var targeting_unlocked: bool:
	get:
		return STRATEGIC.technologie in built and Research.TARGETING in research.learned

# Une entrée par modèle acheté, avec ses paliers. Luciole est disponible d’office.
var factory: Dictionary[String, Dictionary] = {}

static func visible_towers(models: Array) -> Array:
	var visible := models.filter(func(id): return id not in HIDDEN_TOWERS)
	visible.make_read_only()
	return visible

func _init(campaign: CampaignData) -> void:
	_islands = campaign.islands
	_luciole = campaign.luciole
	research = Research.new(campaign.species)
	for island in _islands:
		for site in island.sites:
			sites[site.id] = site
	_rebuild(PackedStringArray())

# Les îles sont dans l’ordre du voyage. Une condition ne peut être satisfaite
# que par un lieu réparé sur une île déjà accessible, même au rechargement.
func _rebuild(repairs: PackedStringArray) -> void:
	built = PackedStringArray()
	islands.clear()
	site_income = 0
	var points := 0
	var bonus := 0
	var progress := {}
	for island in _islands:
		if not island.needs.all(func(id): return id in built):
			continue
		islands.append(island)
		var count := 0
		var contribution := 0
		for site in island.sites:
			if site.id in repairs:
				built.append(site.id)
				count += 1
				contribution += int(site.bonheur)
				site_income += int(site.orParVague)
		var complete: bool = count == island.sites.size()
		var extra := int(island.bonusBonheur) if complete else 0
		points += contribution
		bonus += extra
		progress[island.id] = {"name": island.name, "capacity": island.sites.size(),
			"count": count, "points": contribution, "bonus": extra}
	var total := points + bonus
	# Les seuils de revenu sont indépendants des expressions de la planète.
	happiness_income = 0
	for threshold in HAPPINESS_THRESHOLDS:
		if total >= threshold:
			happiness_income += GOLD_PER_THRESHOLD
	happiness = {"total": total, "points": points, "bonus": bonus, "islands": progress}
	research.update_city_reward(total >= Research.HARMONY_HAPPINESS)

func next_repair() -> String:
	if islands.size() < _islands.size():
		var next: Dictionary = _islands[islands.size()]
		for id in next.needs:
			if id not in built:
				return id
	for id in sites:
		if repair_locked(id) and STRATEGIC.technologie not in built:
			return STRATEGIC.technologie
		if id not in built:
			return id
	return ""

func restore(saved: Variant, legacy_tech: Variant = null,
		saved_factory: Variant = null, saved_research: Variant = null) -> void:
	var repairs := PackedStringArray()
	if saved is PackedStringArray:
		for id in saved:
			repairs.append(STRATEGIC.get(id, id))
	_rebuild(repairs)
	_restore_research(saved_research, legacy_tech)
	factory.clear()
	if STRATEGIC.usine in built and saved_factory is Dictionary:
		for tower in ALL_TOWERS:
			if not saved_factory.get(tower) is Dictionary:
				continue
			if tower != "luciole" and STRATEGIC.technologie not in built:
				continue
			# Seuls les anciens profils exigeaient une technologie achetée à part.
			if legacy_tech is PackedStringArray and not research.missing_for(tower).is_empty():
				continue
			factory[tower] = {}
			for stat in UPGRADE_LIMITS:
				var value: Variant = saved_factory[tower].get(stat)
				if value is int and value > 0:
					factory[tower][stat] = mini(value, UPGRADE_LIMITS[stat])

func _restore_research(saved: Variant, legacy_tech: Variant) -> void:
	# Conserver aussi les études des anciens profils qui n’avaient que le laboratoire.
	if STRATEGIC.technologie not in built and STRATEGIC.genetique not in built:
		research.restore()
		return
	if STRATEGIC.technologie in built and legacy_tech is PackedStringArray:
		# La mécanique d’armement était fournie avec l’ancien Centre.
		var merged := PackedStringArray(["ARM_01"])
		if saved is PackedStringArray:
			merged.append_array(saved)
		for id in LEGACY_TECHNOLOGIES:
			if id in legacy_tech:
				var tower := LEGACY_TECHNOLOGIES[id]
				merged.append_array(PackedStringArray(Research.TOWERS[tower].req))
		saved = merged
	research.restore(saved)

func unlock_all() -> void:
	_rebuild(PackedStringArray(sites.keys()))
	research.unlock_all()
	for tower in FACTORY_TOWERS:
		factory[tower] = UPGRADE_LIMITS.duplicate()

func repair_locked(id: String) -> bool:
	return id == STRATEGIC.usine and id not in built and (
		STRATEGIC.technologie not in built or not research.owns(Research.FACTORY_UNLOCK))

func build(id: String, wallet: GoldWallet, free_lighthouse := false) -> bool:
	id = STRATEGIC.get(id, id)
	if not sites.has(id) or id in built or repair_locked(id):
		return false
	var site := sites[id]
	if not islands.any(func(island): return site in island.sites):
		return false
	var cost := 0 if free_lighthouse and id == LIGHTHOUSE else int(site.coutOr)
	if not wallet.spend(cost):
		return false
	var repairs := built.duplicate()
	repairs.append(id)
	_rebuild(repairs)
	return true

func owns_model(tower: String) -> bool:
	return tower == "luciole" or (tower in factory and STRATEGIC.usine in built)

func needs_research(tower: String) -> bool:
	if tower not in FACTORY_TOWERS or owns_model(tower):
		return false
	return STRATEGIC.technologie not in built or not research.missing_for(tower).is_empty()

func can_build_tower(tower: String) -> bool:
	# Les tours propres à une carte personnalisée restent indépendantes du catalogue.
	return tower not in Research.TOWERS or (tower in PLAYABLE_TOWERS and owns_model(tower))

func buy_model(tower: String, wallet: GoldWallet) -> bool:
	if STRATEGIC.usine not in built or tower not in FACTORY_TOWERS or owns_model(tower):
		return false
	if needs_research(tower) or not wallet.spend(MODEL_COST[tower]):
		return false
	factory[tower] = {}
	return true

func upgrade_level(tower: String, stat: String) -> int:
	return factory[tower].get(stat, 0) if tower in factory else 0

func upgrade_price(tower: String, stat: String) -> int:
	var current := upgrade_level(tower, stat)
	return UPGRADE_COST[stat][current] if current < UPGRADE_LIMITS.get(stat, 0) else 0

func upgrade_model(tower: String, stat: String, wallet: GoldWallet) -> bool:
	if STRATEGIC.usine not in built or tower not in FACTORY_TOWERS or not owns_model(tower):
		return false
	var current := upgrade_level(tower, stat)
	if current >= UPGRADE_LIMITS.get(stat, 0) or not wallet.spend(upgrade_price(tower, stat)):
		return false
	if tower not in factory:
		factory[tower] = {}
	factory[tower][stat] = current + 1
	return true

func bonus_percent(tower: String, stat: String) -> int:
	return upgrade_level(tower, stat) * BONUS_PERCENT.get(stat, 0)

func damage(definition: TowerDefinition, level: int) -> int:
	return roundi(definition.ranks[level].damage * (1.0 + bonus_percent(definition.id, "cap") / 100.0))

## Le Détonateur prend Luciole au même rang comme référence, même sur un canon.
func detonator_damage(level: int) -> int:
	return roundi(damage(_luciole, level) * .60)

func tower_radius(definition: TowerDefinition, level: int, custom := PackedStringArray()) -> float:
	var radius := definition.ranks[level].radius * (1.0 + bonus_percent(definition.id, "range") / 100.0)
	# Cœur dense concentre l'impulsion de Givre. Pour Comète, seul le souffle est réduit.
	if not definition.attack.uses_target() and "M032" in (custom if custom else research.loadout(definition.id)):
		return radius * .90
	return radius

func firing_period(definition: TowerDefinition, level: int) -> float:
	# La vitesse est une fréquence. Une cadence doublée divise le délai par deux.
	return definition.ranks[level].period / (1.0 + bonus_percent(definition.id, "speed") / 100.0)

func level_cap(definition: TowerDefinition) -> int:
	if definition.id not in ALL_TOWERS:
		return definition.ranks.size()
	return mini(definition.ranks.size(), BASE_CAP + upgrade_level(definition.id, "cap"))
