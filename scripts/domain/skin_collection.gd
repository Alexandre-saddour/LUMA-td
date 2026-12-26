class_name SkinCollection
extends RefCounted
## Une seule apparence active par tour, par bâtiment, pour le pilote, la serre.

signal tower_skins_changed

const BUILDING_PRICE := 160
const PILOT_PRICE := 240
const DEFAULT_FAMILY := "D"
const FAMILIES: Dictionary[String, String] = {
	"D": "Les petits pilotes",
	"A": "Les veilleurs du port",
	"E": "Les tisseurs de ciel",
	"I": "Les plis du vent",
	"C": "Le jardin des sentinelles",
	"J": "Les îlots vivants",
	"H": "La fanfare du port",
}
const TOWER_PRICES: Dictionary[String, int] = {
	"luciole": 20, "givre": 30, "comete": 40, "canon": 20, "sniper": 20,
	"railgun": 30, "artillerie": 30, "iem": 30, "inhibitrice": 30,
}
# L’identifiant du pilote correspond à sa tenue classique, toujours incluse.
const PILOTS: Dictionary[String, String] = {
	"pilote": "Guide", "pilote_zelie": "Zélie", "pilote_tao": "Tao",
	"pilote_alba": "Alba", "pilote_nils": "Nils", "pilote_mei": "Mei",
}
const CITY_REWARD_HAPPINESS := 100
const CITY_REWARDS := [
	"pilote_emerveillement", "pilote_zelie_emerveillement", "pilote_tao_emerveillement",
	"pilote_alba_emerveillement", "pilote_nils_emerveillement", "pilote_mei_emerveillement",
]
const OTHER_PRICES: Dictionary[String, int] = {
	"pilote_lunaire": PILOT_PRICE, "pilote_amanite": PILOT_PRICE,
	"pilote_zelie_lunaire": PILOT_PRICE, "pilote_zelie_amanite": PILOT_PRICE,
	"pilote_tao_lunaire": PILOT_PRICE, "pilote_tao_amanite": PILOT_PRICE,
	"pilote_alba_lunaire": PILOT_PRICE, "pilote_alba_amanite": PILOT_PRICE,
	"pilote_nils_lunaire": PILOT_PRICE, "pilote_nils_amanite": PILOT_PRICE,
	"pilote_mei_lunaire": PILOT_PRICE, "pilote_mei_amanite": PILOT_PRICE,
	"pilote_printemps_eternel": PILOT_PRICE, "pilote_zelie_printemps_eternel": PILOT_PRICE,
	"pilote_tao_printemps_eternel": PILOT_PRICE, "pilote_alba_printemps_eternel": PILOT_PRICE,
	"pilote_nils_printemps_eternel": PILOT_PRICE, "pilote_mei_printemps_eternel": PILOT_PRICE,
	"serre_lagon": BUILDING_PRICE, "serre_canopee": BUILDING_PRICE, "serre_eclipse": BUILDING_PRICE,
	"phare_lagon": BUILDING_PRICE, "phare_canopee": BUILDING_PRICE, "phare_eclipse": BUILDING_PRICE,
	"marche_lagon": BUILDING_PRICE, "marche_canopee": BUILDING_PRICE, "marche_eclipse": BUILDING_PRICE,
	"technologie_lagon": BUILDING_PRICE, "technologie_canopee": BUILDING_PRICE, "technologie_eclipse": BUILDING_PRICE,
	"usine_lagon": BUILDING_PRICE, "usine_canopee": BUILDING_PRICE, "usine_eclipse": BUILDING_PRICE,
	"genetique_lagon": BUILDING_PRICE, "genetique_canopee": BUILDING_PRICE, "genetique_eclipse": BUILDING_PRICE,
	"atelier_lagon": BUILDING_PRICE, "atelier_canopee": BUILDING_PRICE, "atelier_eclipse": BUILDING_PRICE,
}
const VARIANTS := {
	"pilote": ["pilote_lunaire", "pilote_amanite", "pilote_printemps_eternel", "pilote_emerveillement"],
	"serre": ["serre_lagon", "serre_canopee", "serre_eclipse"],
	"phare": ["phare_lagon", "phare_canopee", "phare_eclipse"],
	"marche": ["marche_lagon", "marche_canopee", "marche_eclipse"],
	"technologie": ["technologie_lagon", "technologie_canopee", "technologie_eclipse"],
	"usine": ["usine_lagon", "usine_canopee", "usine_eclipse"],
	"genetique": ["genetique_lagon", "genetique_canopee", "genetique_eclipse"],
	"atelier": ["atelier_lagon", "atelier_canopee", "atelier_eclipse"],
}

static var PRICES: Dictionary[String, int] = _prices()

static func _prices() -> Dictionary[String, int]:
	var prices: Dictionary[String, int] = {}
	for family in FAMILIES:
		if family != DEFAULT_FAMILY:
			for tower in TOWER_PRICES:
				prices[tower + "_" + family] = TOWER_PRICES[tower]
	prices.merge(OTHER_PRICES)
	prices.make_read_only()
	return prices

var owned := PackedStringArray()
var equipped := PackedStringArray()
var pilot_outfits: Dictionary[String, String] = {}

## Les classiques, les tenues offertes et les achats des autres rayons ne comptent pas.
func tower_count(model := "") -> int:
	var total := 0
	for id in owned:
		var tower := id.get_slice("_", 0)
		if tower in TOWER_PRICES and id in PRICES and (not model or model == tower):
			total += 1
	return total

func worn_tower_skin(model: String) -> String:
	var id := current(model)
	return id if model in TOWER_PRICES and id in PRICES and id in owned else ""

static func pilot_id(outfit: String) -> String:
	if outfit in PILOTS:
		return outfit
	for variant in VARIANTS.pilote:
		var suffix: String = variant.trim_prefix("pilote")
		if outfit.ends_with(suffix):
			return outfit.trim_suffix(suffix)
	return outfit.rsplit("_", true, 1)[0]

static func is_classic(id: String) -> bool:
	var slot := id.get_slice("_", 0)
	return id in VARIANTS or id in PILOTS or (slot in TOWER_PRICES and id == slot + "_" + DEFAULT_FAMILY)

## Les trois anciennes collections conservent leur place parmi les achats.
static func _saved_id(id: String) -> String:
	var tower := id.get_slice("_", 0)
	if tower in ["luciole", "givre", "comete"]:
		if id == tower:
			return tower + "_A"
		if id == tower + "_minuit":
			return tower + "_E"
		if id == tower + "_recif":
			return tower + "_I"
	return id

func restore(purchases: Variant, active: Variant, outfits: Variant = null, happiness := 0) -> void:
	owned.clear()
	equipped.clear()
	pilot_outfits.clear()
	if purchases is PackedStringArray:
		for saved in purchases:
			var id := _saved_id(saved)
			if id in PRICES and id not in owned:
				owned.append(id)
	unlock_city_rewards(happiness)
	if outfits is Dictionary:
		for pilot in PILOTS:
			var outfit: Variant = outfits.get(pilot)
			if outfit is String and outfit in owned and pilot_id(outfit) == pilot:
				pilot_outfits[pilot] = outfit
	if active is PackedStringArray:
		for saved in active:
			var id := _saved_id(saved)
			if id in owned or id in PILOTS:
				_equip(id)
	tower_skins_changed.emit()

func pilot_outfit(pilot: String) -> String:
	return pilot_outfits.get(pilot, pilot)

func current(category: String) -> String:
	for id in equipped:
		if id.get_slice("_", 0) == category:
			return id
	if category in TOWER_PRICES:
		return category + "_" + DEFAULT_FAMILY
	return category if category in VARIANTS else ""

func _equip(id: String) -> void:
	# Seule la tenue du pilote actif occupe l’emplacement partagé.
	if id in PILOTS:
		pilot_outfits.erase(id)
	elif id.begins_with("pilote_"):
		pilot_outfits[pilot_id(id)] = id
	var active := current(id.get_slice("_", 0))
	if active in equipped:
		equipped.remove_at(equipped.find(active))
	if not is_classic(id) or (id in PILOTS and id != "pilote"):
		equipped.append(id)

func can_buy(id: String, wallet: GoldWallet) -> bool:
	return PRICES.has(id) and id not in owned and wallet.can_afford(PRICES[id])

func purchase(id: String, wallet: GoldWallet) -> bool:
	if not can_buy(id, wallet) or not wallet.spend(PRICES[id]):
		return false
	owned.append(id)
	_equip(id)
	if id.get_slice("_", 0) in TOWER_PRICES:
		tower_skins_changed.emit()
	return true

func unlock_all() -> void:
	for id in PRICES:
		if id not in owned:
			owned.append(id)
	tower_skins_changed.emit()

func unlock_city_rewards(happiness: int) -> void:
	if happiness >= CITY_REWARD_HAPPINESS:
		for id in CITY_REWARDS:
			if id not in owned:
				owned.append(id)

func toggle(id: String) -> bool:
	if id not in owned and not is_classic(id):
		return false
	if id in equipped and id.get_slice("_", 0) not in VARIANTS:
		equipped.remove_at(equipped.find(id))
	else:
		_equip(id)
	if id.get_slice("_", 0) in TOWER_PRICES:
		tower_skins_changed.emit()
	return true
