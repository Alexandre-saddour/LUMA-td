class_name SkinCollection
extends RefCounted
## Une seule apparence active par tour, par bâtiment, pour le pilote, la serre et le socle.

const BUILDING_PRICE := 120
const PILOT_PRICE := 240
# L’identifiant du pilote correspond à sa tenue classique, toujours incluse.
const PILOTS: Dictionary[String, String] = {
	"pilote": "Guide", "pilote_zelie": "Zélie", "pilote_tao": "Tao",
	"pilote_alba": "Alba", "pilote_nils": "Nils", "pilote_mei": "Mei",
}
const PRICES: Dictionary[String, int] = {
	"luciole": 120, "givre": 180, "comete": 240,
	"luciole_minuit": 120, "givre_minuit": 180, "comete_minuit": 240,
	"luciole_recif": 120, "givre_recif": 180, "comete_recif": 240,
	"pilote_lunaire": PILOT_PRICE, "pilote_amanite": PILOT_PRICE,
	"pilote_zelie_lunaire": PILOT_PRICE, "pilote_zelie_amanite": PILOT_PRICE,
	"pilote_tao_lunaire": PILOT_PRICE, "pilote_tao_amanite": PILOT_PRICE,
	"pilote_alba_lunaire": PILOT_PRICE, "pilote_alba_amanite": PILOT_PRICE,
	"pilote_nils_lunaire": PILOT_PRICE, "pilote_nils_amanite": PILOT_PRICE,
	"pilote_mei_lunaire": PILOT_PRICE, "pilote_mei_amanite": PILOT_PRICE,
	"serre_lunaire": 360, "serre_amanite": 360,
	"technologie_lagon": BUILDING_PRICE, "technologie_canopee": BUILDING_PRICE, "technologie_eclipse": BUILDING_PRICE,
	"usine_lagon": BUILDING_PRICE, "usine_canopee": BUILDING_PRICE, "usine_eclipse": BUILDING_PRICE,
	"banque_lagon": BUILDING_PRICE, "banque_canopee": BUILDING_PRICE, "banque_eclipse": BUILDING_PRICE,
	"genetique_lagon": BUILDING_PRICE, "genetique_canopee": BUILDING_PRICE, "genetique_eclipse": BUILDING_PRICE,
	"socle_lagon": BUILDING_PRICE, "socle_canopee": BUILDING_PRICE, "socle_eclipse": BUILDING_PRICE,
}
const VARIANTS := {
	"pilote": ["pilote_lunaire", "pilote_amanite"],
	"serre": ["serre_lunaire", "serre_amanite"],
	"technologie": ["technologie_lagon", "technologie_canopee", "technologie_eclipse"],
	"usine": ["usine_lagon", "usine_canopee", "usine_eclipse"],
	"banque": ["banque_lagon", "banque_canopee", "banque_eclipse"],
	"genetique": ["genetique_lagon", "genetique_canopee", "genetique_eclipse"],
	"socle": ["socle_lagon", "socle_canopee", "socle_eclipse"],
}

var owned := PackedStringArray()
var equipped := PackedStringArray()
var pilot_outfits: Dictionary[String, String] = {}

static func pilot_id(outfit: String) -> String:
	return outfit if outfit in PILOTS else outfit.rsplit("_", true, 1)[0]

static func is_classic(id: String) -> bool:
	return id in VARIANTS or id in PILOTS

func restore(purchases: Variant, active: Variant, outfits: Variant = null) -> void:
	owned.clear()
	equipped.clear()
	pilot_outfits.clear()
	for id in PRICES:
		if purchases is PackedStringArray and id in purchases:
			owned.append(id)
	if outfits is Dictionary:
		for pilot in PILOTS:
			var outfit: Variant = outfits.get(pilot)
			if outfit is String and outfit in owned and pilot_id(outfit) == pilot:
				pilot_outfits[pilot] = outfit
	if active is PackedStringArray:
		for id in active:
			if id in owned or id in PILOTS:
				_equip(id)

func pilot_outfit(pilot: String) -> String:
	return pilot_outfits.get(pilot, pilot)

func current(category: String) -> String:
	# Les skins du bois gardent les identifiants historiques des tours.
	# Pour les tours, une chaîne vide désigne le modèle classique.
	for id in equipped:
		if id.get_slice("_", 0) == category:
			return id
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
	if id not in VARIANTS:
		equipped.append(id)

func can_buy(id: String, wallet: GoldWallet) -> bool:
	return PRICES.has(id) and id not in owned and wallet.balance >= PRICES[id]

func purchase(id: String, wallet: GoldWallet) -> bool:
	if not can_buy(id, wallet) or not wallet.spend(PRICES[id]):
		return false
	owned.append(id)
	_equip(id)
	return true

func toggle(id: String) -> bool:
	if id not in owned and not is_classic(id):
		return false
	if id in equipped and id.get_slice("_", 0) not in VARIANTS:
		equipped.remove_at(equipped.find(id))
	else:
		_equip(id)
	return true
