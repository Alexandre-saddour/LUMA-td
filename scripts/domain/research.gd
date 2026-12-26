class_name Research
extends RefCounted
## Le Centre technologique partage ses prérequis avec le catalogue et l’usine.

signal equipment_restored

const SLOTS := 2
const EMPTY := ["", ""]
const FACTORY_UNLOCK := "ARM_01"
const WORKSHOP_UNLOCK := "ARM_07"
const TARGETING := "ARM_05"
const HARMONY := "M103"
const HARMONY_HAPPINESS := 100
const LIVING := "M104"
const FAMILY := "M105"
const MASTERY := "M106"
const THREAD := "M107"
const CONSTELLATIONS := {LIVING: 5, FAMILY: 15, MASTERY: 25, THREAD: 35}

const Definitions := preload("definitions/research_catalog.gd")
const DOMAINS := Definitions.DOMAINS
const TECH := Definitions.TECH
const GEN := Definitions.GEN
const MODULES := Definitions.MODULES
const TOWERS := Definitions.TOWERS
const INITIAL_TECH := [
	"ARM_01", "ARM_02", "ARM_03", "ARM_04", "ARM_05", WORKSHOP_UNLOCK,
	"CHI_01", "CHI_02", "CHI_04", "ENE_01", "ENE_02",
]

# Le catalogue garde son ordre par catégorie.
static var CATALOG := TOWERS.keys()
var learned := PackedStringArray()
# Chaque clé ouvre une fiche du bestiaire. Seule l’étude payée progresse.
var kills := {}
var active_study := ""
var studies := PackedStringArray()
var modules := PackedStringArray()
var _city_completed := false
var equipment: Dictionary[String, PackedStringArray] = {}
var _species: Dictionary[String, Species]
var _skins: SkinCollection

func _init(species: Dictionary[String, Species], skins := SkinCollection.new()) -> void:
	_species = species
	_skins = skins

func restore(saved: Variant = null) -> void:
	# Une sauvegarde ou un point de départ contient déjà le solde après achat.
	learned = PackedStringArray()
	if saved is PackedStringArray:
		for id in TECH:
			if id in saved and can_learn(id):
				learned.append(id)

func unlock_all() -> void:
	learned = PackedStringArray(TECH.keys())
	studies = PackedStringArray(GEN.keys())
	modules = PackedStringArray(MODULES.keys())
	update_city_reward(_city_completed)
	active_study = ""
	# Une étude validée doit conserver ses objectifs atteints à la sauvegarde.
	for info in GEN.values():
		kills[info.mob_id] = maxi(kills.get(info.mob_id, 0), info.kills)

func can_learn(id: String) -> bool:
	if owns(id) or id == HARMONY:
		return false
	if id in GEN:
		return active_study.is_empty() and discovered(id)
	if id in MODULES:
		return discovered(id) and missing(MODULES[id].req).is_empty()
	return id in TECH and missing(TECH[id].req).is_empty()

func learn(id: String, wallet: GoldWallet) -> bool:
	if not can_learn(id) or not wallet.spend(entry(id).gold):
		return false
	if id in GEN:
		active_study = id
		kills[GEN[id].mob_id] = 0
	elif id in MODULES:
		modules.append(id)
	else:
		learned.append(id)
	return true

func missing(requirements: Array) -> Array[String]:
	var result: Array[String] = []
	for id in requirements:
		if not owns(id):
			result.append(id)
	return result

func missing_for(tower: String) -> Array[String]:
	return missing(TOWERS[tower].req)

func progress(domain: String, ids: Array = TECH.keys()) -> Dictionary:
	var count := 0
	var total := 0
	for id in ids:
		if id.begins_with(domain):
			total += 1
			count += int(id in learned)
	return {"count": count, "total": total}

func associated(id: String) -> Array[String]:
	var result: Array[String] = []
	for tower in CATALOG:
		if id in TOWERS[tower].req:
			result.append(tower)
	return result

func completed() -> Array[String]:
	var result: Array[String] = []
	for tower in CATALOG:
		if missing_for(tower).is_empty():
			result.append(tower)
	return result

func update_city_reward(completed: bool) -> void:
	_city_completed = completed
	if completed and HARMONY not in modules:
		modules.append(HARMONY)
	elif not completed and HARMONY in modules:
		modules.remove_at(modules.find(HARMONY))

func can_fit(tower: String, id: String) -> bool:
	return id in modules and tower in MODULES[id].towers and (id not in CONSTELLATIONS or discovered(id))

func loadout(tower: String) -> PackedStringArray:
	return equipment[tower] if tower in equipment else PackedStringArray(EMPTY)

func assigned_model(id: String) -> String:
	for model in equipment:
		if id in equipment[model]:
			return model
	return ""

func restore_equipment(saved: Variant, slots_for := Callable()) -> void:
	equipment.clear()
	if saved is Dictionary:
		for tower in saved:
			if tower not in TOWERS or not saved[tower] is PackedStringArray:
				continue
			var limit := mini(SLOTS, int(slots_for.call(tower))) if slots_for.is_valid() else SLOTS
			if limit <= 0:
				continue
			var pair := PackedStringArray(EMPTY)
			for i in mini(limit, saved[tower].size()):
				var id: String = saved[tower][i]
				if id in CONSTELLATIONS and assigned_model(id):
					continue
				if can_fit(tower, id) and id not in pair:
					pair[i] = id
			equipment[tower] = pair
	equipment_restored.emit()

func observe(species: String, eliminated := false) -> void:
	if species not in _species:
		return
	if species not in kills:
		kills[species] = 0
	if eliminated and active_study and GEN[active_study].mob_id == species:
		kills[species] = mini(GEN[active_study].kills, kills[species] + 1)

func can_validate(id: String) -> bool:
	return id in GEN and id == active_study and kills[GEN[id].mob_id] >= GEN[id].kills

func validate_study(id: String) -> bool:
	if not can_validate(id):
		return false
	studies.append(id)
	active_study = ""
	return true

func restore_collection(counts: Variant, genetics: Variant, purchases: Variant, active: Variant = "") -> void:
	kills = {}
	active_study = ""
	equipment.clear()
	studies.clear()
	modules.clear()
	# Les anciens profils comptaient aussi les éliminations avant l’achat.
	# Elles révèlent l’espèce sans avancer la prochaine étude.
	if counts is Dictionary:
		for species in _species:
			var count: Variant = counts.get(species)
			if count is int and count >= 0:
				kills[species] = 0
	for id in GEN:
		var info: Dictionary = GEN[id]
		if not discovered(id):
			continue
		var count: int = counts[info.mob_id]
		if genetics is PackedStringArray and id in genetics and count >= info.kills:
			studies.append(id)
			kills[info.mob_id] = info.kills
		elif active is String and id == active:
			active_study = id
			kills[info.mob_id] = mini(count, info.kills)
	# Une réinitialisation technique ne supprime pas les achats de l’atelier.
	if purchases is PackedStringArray:
		for id in MODULES:
			if id != HARMONY and id in purchases and (id not in CONSTELLATIONS or discovered(id)):
				modules.append(id)
	update_city_reward(_city_completed)

func discovered(id: String) -> bool:
	if id in CONSTELLATIONS:
		return _skins.tower_count() >= CONSTELLATIONS[id]
	if id in GEN:
		return GEN[id].mob_id in kills
	if id in _species:
		return id in kills
	if id in MODULES:
		for req in MODULES[id].req:
			if req in GEN and not discovered(req):
				return false
	return true

func next_constellation() -> int:
	var count := _skins.tower_count()
	for threshold in CONSTELLATIONS.values():
		if count < threshold:
			return threshold
	return 0

func owns(id: String) -> bool:
	return id in learned or id in studies or id in modules

static func entry(id: String) -> Dictionary:
	if id in TECH:
		return TECH[id]
	if id in GEN:
		return GEN[id]
	return MODULES[id]
