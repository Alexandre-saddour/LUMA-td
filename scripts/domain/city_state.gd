class_name CityState
extends RefCounted
## Les bâtiments et leurs achats sont communs à toutes les cartes.

signal range_changed

const LIGHTHOUSE := "port-1"
const SKIN_SHOP := "port-6"
const WORKSHOP_UNLOCK_MAP := 3
const SKIN_SHOP_UNLOCK_MAP := 3
# Les réparations utilisent les clés du plan, y compris pour les bâtiments sans skins.
const STRATEGIC: Dictionary[String, String] = {
	"technologie": "port-13", "usine": "port-10", "genetique": "port-14", "atelier": "port-8",
}
const BUILDING_SKINS: Dictionary[String, String] = {
	"phare": LIGHTHOUSE, "marche": SKIN_SHOP,
	"technologie": "port-13", "usine": "port-10", "genetique": "port-14", "atelier": "port-8",
}
const REPAIR_TECH: Dictionary[String, String] = {
	STRATEGIC.usine: Research.FACTORY_UNLOCK,
	STRATEGIC.atelier: Research.WORKSHOP_UNLOCK,
	STRATEGIC.genetique: Research.WORKSHOP_UNLOCK,
}
const LEGACY_TECHNOLOGIES: Dictionary[String, String] = {"explosif": "comete", "givre": "givre"}
const ALL_TOWERS := [
	"luciole", "givre", "comete", "canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice",
]
const PLAYABLE_TOWERS := ALL_TOWERS
const FACTORY_TOWERS := ALL_TOWERS
const MODEL_COST: Dictionary[String, int] = {
	"givre": 360, "comete": 485, "canon": 180, "sniper": 210, "railgun": 270,
	"artillerie": 250, "iem": 205, "inhibitrice": 225,
}
const UPGRADE_COST := {
	"range": [135, 320, 535], "speed": [120, 310, 520], "specialization": [385], "modules": [180, 360],
}
const UPGRADE_LIMITS: Dictionary[String, int] = {"range": 3, "speed": 3, "specialization": 1, "modules": 2}
const BONUS_PERCENT := {"range": 6, "speed": 10}
const HAPPINESS_THRESHOLDS := [25, 50, 75, 100]
const GOLD_PER_THRESHOLD := 25

var built := PackedStringArray()
var modules_revealed: bool
var assembly_unlocked: bool
var skin_shop_promoted: bool
var chemistry_pending := false
var islands: Array[Dictionary] = []
var sites: Dictionary[String, Dictionary] = {}
var happiness := {}
var site_income := 0
var happiness_income := 0
var income_per_wave: int:
	get:
		return site_income + happiness_income
var research: Research
var skins := SkinCollection.new()
var _islands: Array[Dictionary]
var _luciole: TowerDefinition
var targeting_unlocked: bool:
	get:
		return STRATEGIC.technologie in built and Research.TARGETING in research.learned

# Une entrée par modèle acheté, avec ses paliers. Luciole est disponible d’office.
var factory: Dictionary[String, Dictionary] = {}

func _init(campaign: CampaignData, reveal_modules := true) -> void:
	modules_revealed = reveal_modules
	assembly_unlocked = reveal_modules
	skin_shop_promoted = reveal_modules
	_islands = campaign.islands
	_luciole = campaign.luciole
	research = Research.new(campaign.species, skins)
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

func tech_visible(id: String) -> bool:
	if id in Research.INITIAL_TECH:
		return true
	if id.begins_with("CHI_"):
		return STRATEGIC.genetique in built
	return modules_revealed

func tech_locked(id: String) -> bool:
	return id == Research.WORKSHOP_UNLOCK and not assembly_unlocked and not modules_revealed and not research.owns(id)

func site_visible(id: String) -> bool:
	if REPAIR_TECH.get(id) == Research.WORKSHOP_UNLOCK:
		# Un bâtiment déjà réparé reste accessible sur les anciens profils.
		return modules_revealed or id in built or research.owns(Research.WORKSHOP_UNLOCK)
	return true

func visible_services() -> Array:
	return STRATEGIC.keys().filter(func(service): return site_visible(STRATEGIC[service]))

func visible_building_skins() -> Array:
	return ["serre"] + BUILDING_SKINS.keys().filter(func(slot): return site_visible(BUILDING_SKINS[slot]))

func next_repair() -> String:
	for id in [STRATEGIC.technologie, STRATEGIC.usine]:
		if id not in built and site_visible(id) and islands.any(func(island): return sites.get(id) in island.sites):
			return id
	for island in islands:
		for site in island.sites:
			var id: String = site.id
			if id not in built and site_visible(id):
				var required := repair_requirement(id)
				return required if required in sites else id
	return ""

func restore(saved: Variant, legacy_tech: Variant = null,
		saved_factory: Variant = null, saved_research: Variant = null) -> void:
	var repairs := PackedStringArray()
	if saved is PackedStringArray:
		for id in saved:
			repairs.append(STRATEGIC.get(id, id))
	_rebuild(repairs)
	# Une défaite peut annuler la réparation, mais ne rejoue pas une découverte déjà vue.
	if STRATEGIC.genetique not in built:
		chemistry_pending = false
	_restore_research(saved_research, legacy_tech)
	if research.owns(Research.WORKSHOP_UNLOCK) or STRATEGIC.atelier in built or STRATEGIC.genetique in built:
		assembly_unlocked = true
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
				# Un ancien palier de niveau maximal ouvre les deux branches du modèle.
				if stat == "specialization" and value == null:
					value = saved_factory[tower].get("cap")
				if value is int and value > 0:
					factory[tower][stat] = mini(value, UPGRADE_LIMITS[stat])
	range_changed.emit()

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
	modules_revealed = true
	assembly_unlocked = true
	skin_shop_promoted = true
	chemistry_pending = false
	_rebuild(PackedStringArray(sites.keys()))
	research.unlock_all()
	for tower in FACTORY_TOWERS:
		factory[tower] = UPGRADE_LIMITS.duplicate()
	range_changed.emit()

## Identifiant du bâtiment à réparer ou de la recherche à acheter en premier.
func repair_requirement(id: String) -> String:
	id = STRATEGIC.get(id, id)
	if id in built:
		return ""
	if id in REPAIR_TECH:
		if STRATEGIC.technologie not in built:
			return STRATEGIC.technologie
		if not research.owns(REPAIR_TECH[id]):
			return REPAIR_TECH[id]
	return ""

func repair_locked(id: String) -> bool:
	return not site_visible(STRATEGIC.get(id, id)) or not repair_requirement(id).is_empty()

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
	if id == STRATEGIC.genetique:
		chemistry_pending = true
	return true

func model_visible(tower: String) -> bool:
	return Research.TOWERS[tower].req.all(tech_visible)

func owns_model(tower: String) -> bool:
	return tower == "luciole" or (tower in factory and STRATEGIC.usine in built)

func needs_research(tower: String) -> bool:
	if tower not in FACTORY_TOWERS or owns_model(tower):
		return false
	return STRATEGIC.technologie not in built or not research.missing_for(tower).is_empty()

func can_build_tower(tower: String) -> bool:
	# Les tours propres à une carte personnalisée restent indépendantes du catalogue.
	return tower not in Research.TOWERS or owns_model(tower)

func buy_model(tower: String, wallet: GoldWallet) -> bool:
	if STRATEGIC.usine not in built or tower not in FACTORY_TOWERS or owns_model(tower):
		return false
	if not model_visible(tower) or needs_research(tower) or not wallet.spend(MODEL_COST[tower]):
		return false
	factory[tower] = {}
	return true

func upgrade_level(tower: String, stat: String) -> int:
	return factory[tower].get(stat, 0) if tower in factory else 0

func upgrade_price(tower: String, stat: String) -> int:
	var current := upgrade_level(tower, stat)
	return UPGRADE_COST[stat][current] if current < UPGRADE_LIMITS.get(stat, 0) else 0

func upgrade_locked(stat: String) -> bool:
	return stat == "modules" and (not modules_revealed or STRATEGIC.atelier not in built or research.modules.is_empty())

func upgrade_model(tower: String, stat: String, wallet: GoldWallet) -> bool:
	if STRATEGIC.usine not in built or tower not in FACTORY_TOWERS or not owns_model(tower) or upgrade_locked(stat):
		return false
	var current := upgrade_level(tower, stat)
	if current >= UPGRADE_LIMITS.get(stat, 0) or not wallet.spend(upgrade_price(tower, stat)):
		return false
	if tower not in factory:
		factory[tower] = {}
	factory[tower][stat] = current + 1
	if stat == "range":
		range_changed.emit()
	return true

func bonus_percent(tower: String, stat: String) -> int:
	return upgrade_level(tower, stat) * BONUS_PERCENT.get(stat, 0)

func damage(definition: TowerDefinition, level: int) -> int:
	return definition.ranks[level].damage

## Le Détonateur prend Luciole au même rang comme référence, même sur un canon.
func detonator_damage(level: int) -> int:
	return roundi(damage(_luciole, level) * .60)

func tower_radius(definition: TowerDefinition, level: int) -> float:
	return definition.ranks[level].radius * (1.0 + bonus_percent(definition.id, "range") / 100.0)

func firing_period(definition: TowerDefinition, level: int) -> float:
	# La vitesse est une fréquence. Une cadence doublée divise le délai par deux.
	return definition.ranks[level].period / (1.0 + bonus_percent(definition.id, "speed") / 100.0)

func level_cap(definition: TowerDefinition) -> int:
	return mini(definition.ranks.size(), TowerDefinition.MAX_LEVEL)

func specializations_unlocked(tower: String) -> bool:
	return upgrade_level(tower, "specialization") > 0

func module_slots(tower: String) -> int:
	if tower not in FACTORY_TOWERS:
		return Research.SLOTS
	return upgrade_level(tower, "modules")
