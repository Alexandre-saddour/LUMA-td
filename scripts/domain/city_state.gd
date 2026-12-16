class_name CityState
extends RefCounted
## Les bâtiments et leurs achats sont communs à toutes les cartes.

const IDS := ["technologie", "usine", "banque", "genetique"]
const COST := 10
const SHOP_COST := 10
const INCOME_PER_SHOP := 1
const LEGACY_TECHNOLOGIES: Dictionary[String, String] = {"explosif": "comete", "givre": "givre"}
const PLAYABLE_TOWERS := ["luciole", "givre", "comete"]
const FACTORY_TOWERS := PLAYABLE_TOWERS + [
	"canon", "sniper", "railgun", "artillerie", "acide", "iem", "inhibitrice",
]
const MODEL_COST := 10
const UPGRADE_COST := 10
const UPGRADE_LIMITS: Dictionary[String, int] = {"range": 3, "speed": 3, "cap": 2}
const BONUS_PERCENT := 10
const BASE_CAP := 3

var built := PackedStringArray()
var shop_count := 0
var research := Research.new()
# Une entrée par modèle acheté, avec ses paliers. Luciole est disponible d’office.
var factory: Dictionary[String, Dictionary] = {}
var income_per_wave: int:
	get:
		return shop_count * INCOME_PER_SHOP if "banque" in built else 0

func restore(saved: Variant, saved_shops: Variant = 0, legacy_tech: Variant = null,
		saved_factory: Variant = null, saved_research: Variant = null) -> void:
	built.clear()
	if saved is PackedStringArray:
		for id in IDS:
			if id in saved:
				built.append(id)
	shop_count = maxi(0, saved_shops) if saved_shops is int and "banque" in built else 0
	_restore_research(saved_research, legacy_tech)
	factory.clear()
	if "usine" in built and saved_factory is Dictionary:
		for tower in FACTORY_TOWERS:
			if not saved_factory.get(tower) is Dictionary:
				continue
			if tower != "luciole" and "technologie" not in built:
				continue
			# Seuls les anciens profils exigeaient une technologie achetée à part.
			if legacy_tech is PackedStringArray and needs_research(tower):
				continue
			factory[tower] = {}
			if tower not in PLAYABLE_TOWERS:
				continue
			for stat in UPGRADE_LIMITS:
				var value: Variant = saved_factory[tower].get(stat)
				if value is int and value > 0:
					factory[tower][stat] = mini(value, UPGRADE_LIMITS[stat])

func _restore_research(saved: Variant, legacy_tech: Variant) -> void:
	# Conserver aussi les études des anciens profils qui n’avaient que le laboratoire.
	if "technologie" not in built and "genetique" not in built:
		research.restore()
		return
	if "technologie" in built and legacy_tech is PackedStringArray:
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

func build(id: String, wallet: GoldWallet) -> bool:
	if id not in IDS or id in built or not wallet.spend(COST):
		return false
	built.append(id)
	return true

func buy_shop(wallet: GoldWallet) -> bool:
	if "banque" not in built or not wallet.spend(SHOP_COST):
		return false
	shop_count += 1
	return true

func owns_model(tower: String) -> bool:
	return tower == "luciole" or (tower in factory and "usine" in built)

func needs_research(tower: String) -> bool:
	if tower not in FACTORY_TOWERS or owns_model(tower):
		return false
	return "technologie" not in built or not research.missing_for(tower).is_empty()

func can_build_tower(tower: String) -> bool:
	# Les tours propres à une carte personnalisée restent indépendantes du catalogue.
	return tower not in Research.TOWERS or (tower in PLAYABLE_TOWERS and owns_model(tower))

func buy_model(tower: String, wallet: GoldWallet) -> bool:
	if "usine" not in built or tower not in FACTORY_TOWERS or owns_model(tower):
		return false
	if needs_research(tower) or not wallet.spend(MODEL_COST):
		return false
	factory[tower] = {}
	return true

func upgrade_level(tower: String, stat: String) -> int:
	return factory[tower].get(stat, 0) if tower in factory else 0

func upgrade_model(tower: String, stat: String, wallet: GoldWallet) -> bool:
	if "usine" not in built or tower not in PLAYABLE_TOWERS or not owns_model(tower):
		return false
	var current := upgrade_level(tower, stat)
	if current >= UPGRADE_LIMITS.get(stat, 0) or not wallet.spend(UPGRADE_COST):
		return false
	if tower not in factory:
		factory[tower] = {}
	factory[tower][stat] = current + 1
	return true

func bonus_percent(tower: String, stat: String) -> int:
	return upgrade_level(tower, stat) * BONUS_PERCENT

func tower_radius(definition: TowerDefinition, level: int) -> float:
	return definition.ranks[level].radius * (1.0 + bonus_percent(definition.id, "range") / 100.0)

func firing_period(definition: TowerDefinition, level: int) -> float:
	# La vitesse est une fréquence. Une cadence doublée divise le délai par deux.
	return definition.ranks[level].period / (1.0 + bonus_percent(definition.id, "speed") / 100.0)

func level_cap(definition: TowerDefinition) -> int:
	if definition.id not in PLAYABLE_TOWERS:
		return definition.ranks.size()
	return mini(definition.ranks.size(), BASE_CAP + upgrade_level(definition.id, "cap"))
