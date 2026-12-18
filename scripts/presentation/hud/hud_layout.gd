@tool
class_name HudLayout
extends RefCounted
## Le dessin et les entrées utilisent exactement les mêmes rectangles.

const TOWER_ROW := Rect2(469.5, 894, 981, 174)
const TOWER_ARROWS := {
	"tower_prev": Rect2(418, 954, 48, 54), "tower_next": Rect2(1448, 954, 42, 54),
}
const VISIBLE_TOWERS := 3
const TOWER_STRIDE := TOWER_ROW.size.x / VISIBLE_TOWERS
const FACTORY_ROW := Rect2(396, 255, 1128, 592)
const FACTORY_VISIBLE := 2
const FACTORY_STRIDE := FACTORY_ROW.size.x / FACTORY_VISIBLE
const FACTORY_PREV := Rect2(277, 508, 88, 88)
const FACTORY_NEXT := Rect2(1555, 508, 88, 88)
const FACTORY_SCROLLBAR := Rect2(714, 848, 492, 32)
const PILOT_PORTRAIT := Rect2(19, 888, 174, 174)
const PILOT_COLUMNS := 3
const SKIN_TABS := ["tours", "pilote", "serre", "ville"]
const CITY_TABS := ["technologie", "usine", "genetique", "atelier"]
const ZOOM := {
	"zoom_in": Rect2(1814, 112, 74, 56), "overview": Rect2(1814, 172, 74, 56),
	"zoom_out": Rect2(1814, 232, 74, 56),
}
const HEADER := {
	"city": Rect2(1332, 17, 173, 62), "skins": Rect2(1517, 17, 143, 62),
	"sound": Rect2(1679, 17, 62, 62), "speed": Rect2(1752, 17, 66, 62),
	"pause": Rect2(1829, 17, 62, 62),
}
const MANAGE := {
	"targeting": Rect2(747, 926, 222, 107), "upgrade": Rect2(982, 926, 195, 107),
	"sell": Rect2(1190, 926, 168, 107), "cancel": Rect2(1372, 945, 70, 70),
}
const PRIORITY_NAMES := {
	TowerState.FIRST: "Plus avancé", TowerState.NEAREST: "Plus proche",
	TowerState.LEAST_HP: "Moins de PV", TowerState.MOST_HP: "Plus de PV",
}
const START := Rect2(1494, 902, 395, 160)
const END := {
	"restart": Rect2(712, 746, 496, 89),
	"skins": Rect2(928, 652, 194, 64), "city": Rect2(1142, 652, 206, 64),
	"atlas": Rect2(572, 854, 406, 70), "new_game": Rect2(998, 854, 350, 70),
}
const MENUS := {
	"pause": {
		"resume": Rect2(641, 365, 638, 82),
		"restart": Rect2(641, 469, 638, 82),
		"close": Rect2(1230, 211, 56, 56),
		"atlas": Rect2(641, 611, 338, 72), "skins": Rect2(999, 611, 280, 72),
		"sound": Rect2(641, 707, 338, 72), "music": Rect2(999, 707, 280, 72),
		"full": Rect2(641, 803, 338, 72), "new_game": Rect2(999, 803, 280, 72),
	},
	"atlas": {},
	"targeting": {
		TowerState.FIRST: Rect2(474, 289, 475, 119), TowerState.NEAREST: Rect2(971, 289, 475, 119),
		TowerState.LEAST_HP: Rect2(474, 428, 475, 119), TowerState.MOST_HP: Rect2(971, 428, 475, 119),
		"target_strategic": Rect2(474, 567, 972, 111),
		"target_all": Rect2(474, 767, 972, 113),
		"close": Rect2(1372, 166, 74, 74),
	},
	"pilots": {"close": Rect2(1396, 126, 76, 76)},
	"tech": {
		"tech_previous": Rect2(34, 18, 64, 64),
		"tech_catalog": Rect2(1549, 18, 258, 64), "back": Rect2(1822, 18, 64, 64),
	},
	"factory": {"back": Rect2(278, 879, 330, 76)},
	"lab": {},
	"workshop": {},
	"new_game": {"back": Rect2(579, 652, 365, 86), "erase_progress": Rect2(976, 652, 365, 86)},
	"reset_error": {"back": Rect2(762, 582, 396, 88)},
	"switch": {"back": Rect2(612, 581, 325, 91), "change": Rect2(981, 581, 325, 91)},
	"skins": {}, "purchase": {},
	"lost": END,
	"won": END,
}

var destinations: Array[int] = []
var pending_level := 0
var _menus := MENUS.duplicate(true)
var skin_tab := 0
var tower_tabs: Array[String] = []
var tower_tab := 0
var pilot_tab := 0
var building_tab := 0
var shows_towers: bool:
	get:
		return SKIN_TABS[skin_tab] == "tours"
var shows_pilots: bool:
	get:
		return SKIN_TABS[skin_tab] == "pilote"
var shows_buildings: bool:
	get:
		return SKIN_TABS[skin_tab] == "ville"
var offers: Dictionary[String, Rect2] = {}
var factory_cards: Dictionary[String, Rect2] = {}
var cards: Dictionary[int, Rect2] = {}
var tower_count := 0
var tower_offset := 0.0
var last_tower_offset: int:
	get:
		return maxi(0, tower_count - VISIBLE_TOWERS)
var scrollable: bool:
	get:
		return last_tower_offset > 0
var can_scroll_left: bool:
	get:
		return tower_offset > 0.0
var can_scroll_right: bool:
	get:
		return tower_offset < last_tower_offset

func _init() -> void:
	var pilots := SkinCollection.PILOTS.keys()
	for i in pilots.size():
		var col := i % PILOT_COLUMNS
		var row := floori(float(i) / PILOT_COLUMNS)
		_menus.pilots[pilots[i]] = Rect2(448 + col * 352, 239 + row * 348, 320, 316)

func set_destinations(numbers: Array[int]) -> void:
	destinations = numbers
	if numbers.is_empty():
		return
	_menus.won.restart = Rect2(572, 746, 284, 89)
	_menus.lost = _menus.won
	var result_step := 492.0 / numbers.size()
	for i in numbers.size():
		var id := "level%d" % numbers[i]
		_menus.won[id] = Rect2(876 + result_step * i, 746, result_step - 20, 89)

func arrange_skins(level: LevelDefinition, skin: GameSkin) -> void:
	offers.clear()
	var category: String = SKIN_TABS[skin_tab]
	if shows_towers:
		var collections := skin.tower_collections()
		tower_tabs.assign(collections.keys())
		for id in collections[tower_tabs[tower_tab]]:
			if level.tower(id.get_slice("_", 0)) and id in SkinCollection.PRICES:
				offers[id] = Rect2()
	elif shows_pilots:
		var pilot: String = SkinCollection.PILOTS.keys()[pilot_tab]
		offers[pilot] = Rect2()
		for id in SkinCollection.VARIANTS.pilote:
			offers[pilot + id.trim_prefix("pilote")] = Rect2()
	else:
		if shows_buildings:
			category = CITY_TABS[building_tab]
		if shows_buildings or skin.outfits.has(category):
			offers[category] = Rect2()
			for id in SkinCollection.VARIANTS[category]:
				if shows_buildings or skin.outfits.has(id):
					offers[id] = Rect2()

func arrange_factory(city: CityState, offset: float) -> void:
	var buttons := {}
	var count := CityState.FACTORY_TOWERS.size()
	var x := FACTORY_ROW.position.x + (maxi(0, FACTORY_VISIBLE - count) * 0.5 - offset) * FACTORY_STRIDE
	for id in CityState.FACTORY_TOWERS:
		factory_cards[id] = Rect2(x + 16, 267, FACTORY_STRIDE - 32, 570)
		x += FACTORY_STRIDE
		# Une fiche coupée peut être glissée, mais aucun de ses boutons ne s'active.
		if not FACTORY_ROW.encloses(factory_cards[id]):
			continue
		if city.can_build_tower(id):
			for stat in CityState.UPGRADE_LIMITS:
				if city.upgrade_level(id, stat) < CityState.UPGRADE_LIMITS[stat]:
					buttons["improve_%s_%s" % [id, stat]] = upgrade_rect(id, stat)
		elif not city.owns_model(id) and not city.needs_research(id):
			buttons["model_" + id] = model_rect(id)
	buttons.back = MENUS.factory.back
	if count > FACTORY_VISIBLE:
		buttons.factory_scroll = FACTORY_SCROLLBAR
		if offset > 0.0:
			buttons.factory_prev = FACTORY_PREV
		if offset < count - FACTORY_VISIBLE:
			buttons.factory_next = FACTORY_NEXT
	_menus.factory = buttons

func factory_actions() -> Array:
	return _menus.factory.keys().filter(func(id: String): return not id.begins_with("factory_"))

func model_rect(id: String) -> Rect2:
	return Rect2(factory_cards[id].get_center().x - 167, 692, 334, 84)

func upgrade_rect(id: String, stat: String) -> Rect2:
	var row := CityState.UPGRADE_LIMITS.keys().find(stat)
	return Rect2(factory_cards[id].end.x - 201, 527 + 102 * row, 162, 68)

func arrange(count: int, offset := 0.0) -> void:
	tower_count = count
	tower_offset = clampf(offset, 0.0, last_tower_offset)
	cards.clear()
	var left := TOWER_ROW.position.x + maxf(0, VISIBLE_TOWERS - count) * TOWER_STRIDE * 0.5
	for slot in range(floori(tower_offset), mini(count, ceili(tower_offset) + VISIBLE_TOWERS)):
		var rect := Rect2(left + (slot - tower_offset) * TOWER_STRIDE + 8.5, 905, TOWER_STRIDE - 17, 151)
		if rect.intersects(TOWER_ROW):
			cards[slot] = rect

func menu_buttons(modal: String) -> Dictionary:
	return _menus.get(modal, {})

func tower_arrow_at(point: Vector2) -> String:
	return _find_action(point, TOWER_ARROWS) if scrollable else ""

func hit(p: Vector2, modal: String, ready: bool, selected: bool) -> String:
	if modal != "":
		return _find_action(p, menu_buttons(modal))
	if p.y < 120.0:
		return _find_action(p, HEADER)
	if PILOT_PORTRAIT.has_point(p):
		return "pilots"
	if p.y < 890.0:
		return ""
	if ready and START.grow(4).has_point(p):
		return "start"
	if selected:
		return _find_action(p, MANAGE)
	var arrow := tower_arrow_at(p)
	if (arrow == "tower_prev" and can_scroll_left) or (arrow == "tower_next" and can_scroll_right):
		return arrow
	if TOWER_ROW.has_point(p):
		for slot in cards:
			if cards[slot].grow(4).has_point(p):
				return "buy%d" % slot
	return ""

func _find_action(point: Vector2, boxes: Dictionary) -> String:
	for action in boxes:
		var area: Rect2 = boxes[action]
		if area.grow(4).has_point(point):
			return "back" if action == "close" else action
	return ""
