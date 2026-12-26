extends RefCounted
## Les retours des commandes dépendent du panneau qui reçoit le geste.

const AMBIENCE := preload("res://assets/audio/menus/city_ambience.wav")
const SKIN_PURCHASES := {
	"tours": preload("res://assets/audio/rewards/purchase.wav"),
	"pilote": preload("res://assets/audio/rewards/purchase_pilote.wav"),
	"serre": preload("res://assets/audio/rewards/purchase_serre.wav"),
	"technologie": preload("res://assets/audio/rewards/purchase_technologie.wav"),
	"usine": preload("res://assets/audio/rewards/purchase_usine.wav"),
	"genetique": preload("res://assets/audio/rewards/purchase_genetique.wav"),
	"atelier": preload("res://assets/audio/rewards/purchase_atelier.wav"),
}
const OPENING := {
	"city": "city_open", "skins": "shop_open", "atlas": "atlas", "achievements": "achievements",
	"pause": "pause", "settings": "menu_open", "admin": "menu_open", "new_game": "menu_open",
	"pilots": "menu_open", "targeting": "tactical", "specialization": "tactical",
}
const CLIPS := {
	"ui": preload("res://assets/audio/menus/ui.wav"),
	"focus": preload("res://assets/audio/menus/focus.wav"),
	"back": preload("res://assets/audio/menus/back.wav"),
	"page": preload("res://assets/audio/menus/page.wav"),
	"menu_open": preload("res://assets/audio/menus/menu_open.wav"),
	"confirm": preload("res://assets/audio/menus/confirm.wav"),
	"toggle_on": preload("res://assets/audio/menus/toggle_on.wav"),
	"toggle_off": preload("res://assets/audio/menus/toggle_off.wav"),
	"pause": preload("res://assets/audio/menus/pause.wav"),
	"resume": preload("res://assets/audio/menus/resume.wav"),
	"tactical": preload("res://assets/audio/menus/tactical.wav"),
	"atlas": preload("res://assets/audio/menus/atlas.wav"),
	"travel": preload("res://assets/audio/menus/travel.wav"),
	"achievements": preload("res://assets/audio/menus/achievements.wav"),
	"replay": preload("res://assets/audio/menus/replay.wav"),
	"city_open": preload("res://assets/audio/menus/city_open.wav"),
	"city_select": preload("res://assets/audio/menus/city_select.wav"),
	"city_panel": preload("res://assets/audio/menus/city_panel.wav"),
	"city_report": preload("res://assets/audio/menus/city_report.wav"),
	"city_travel": preload("res://assets/audio/menus/city_travel.wav"),
	"city_zoom": preload("res://assets/audio/menus/city_zoom.wav"),
	"shop_open": preload("res://assets/audio/menus/shop_open.wav"),
	"shop_tab": preload("res://assets/audio/menus/shop_tab.wav"),
	"shop_select": preload("res://assets/audio/menus/shop_select.wav"),
	"shop_preview": preload("res://assets/audio/menus/shop_preview.wav"),
	"shop_bag": preload("res://assets/audio/menus/shop_bag.wav"),
	"shop_wallet": preload("res://assets/audio/menus/shop_wallet.wav"),
	"shop_confirm": preload("res://assets/audio/menus/shop_confirm.wav"),
	"shop_equip": preload("res://assets/audio/menus/shop_equip.wav"),
	"denied": preload("res://assets/audio/batiments/denied.wav"),
}

static func skin_purchase(id: String) -> AudioStreamWAV:
	var slot := id.get_slice("_", 0)
	return SKIN_PURCHASES.tours if slot in SkinCollection.TOWER_PRICES else SKIN_PURCHASES.get(slot, SKIN_PURCHASES.tours)

static func cue(menu: String, kind: String) -> String:
	if menu.is_empty():
		return kind
	match kind:
		"ui":
			if menu == "purchase":
				return "shop_confirm"
			if menu == "switch":
				return "menu_open"
		"select":
			if menu == "skins":
				return "shop_equip"
			return "confirm" if menu == "pilots" else "focus"
		"invalid": return "denied"
	return kind
