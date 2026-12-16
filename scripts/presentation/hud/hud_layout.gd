@tool
class_name HudLayout
extends RefCounted
## Le dessin et les entrées utilisent exactement les mêmes rectangles.

const TOWER_ROW := Rect2(522, 894, 852, 160)
const TOWER_ARROWS := {
	"tower_prev": Rect2(448, 941, 62, 62), "tower_next": Rect2(1386, 941, 62, 62),
}
const VISIBLE_TOWERS := 3
const TOWER_STRIDE := TOWER_ROW.size.x / VISIBLE_TOWERS
const FACTORY_ROW := Rect2(396, 255, 1128, 592)
const FACTORY_VISIBLE := 2
const FACTORY_STRIDE := FACTORY_ROW.size.x / FACTORY_VISIBLE
const FACTORY_PREV := Rect2(277, 508, 88, 88)
const FACTORY_NEXT := Rect2(1555, 508, 88, 88)
const FACTORY_SCROLLBAR := Rect2(714, 848, 492, 32)
const PILOT_PORTRAIT := Rect2(14, 869, 170, 196)
const PILOT_COLUMNS := 3
const SKIN_TABS := ["tours", "pilote", "serre", "ville"]
const CITY_TABS := ["technologie", "usine", "socle", "banque", "genetique"]
const CITY_TAB_WIDTHS := [286, 198, 198, 198, 286]
const ZOOM := {
	"zoom_in": Rect2(1814, 127, 74, 70), "overview": Rect2(1814, 201, 74, 70),
	"zoom_out": Rect2(1814, 275, 74, 70),
}
const HEADER := {
	"city": Rect2(1145, 19, 205, 76), "skins": Rect2(1368, 19, 179, 76),
	"sound": Rect2(1572, 19, 76, 76), "speed": Rect2(1687, 19, 76, 76),
	"pause": Rect2(1802, 19, 76, 76),
}
const MANAGE := {
	"upgrade": Rect2(834, 921, 265, 100), "sell": Rect2(1119, 921, 198, 100),
	"cancel": Rect2(1342, 935, 70, 70),
}
const START := Rect2(1469, 902, 418, 140)
const END := {
	"restart": Rect2(712, 746, 496, 89),
	"skins": Rect2(928, 652, 194, 64), "city": Rect2(1142, 652, 206, 64),
	"atlas": Rect2(572, 854, 406, 70), "new_game": Rect2(998, 854, 350, 70),
}
const MENUS := {
	"pause": {
		"resume": Rect2(641, 495, 638, 90),
		"atlas": Rect2(641, 611, 338, 72), "skins": Rect2(999, 611, 280, 72),
		"sound": Rect2(641, 707, 338, 72), "music": Rect2(999, 707, 280, 72),
		"full": Rect2(641, 803, 338, 72), "new_game": Rect2(999, 803, 280, 72),
	},
	"atlas": {},
	"pilots": {"close": Rect2(1396, 126, 76, 76)},
	"bank": {"back": Rect2(560, 686, 222, 90), "buy_shop": Rect2(805, 686, 555, 90)},
	"tech": {"back": Rect2(46, 31, 86, 81)},
	"factory": {"back": Rect2(278, 879, 330, 76)},
	"lab": {"back": Rect2(782, 686, 356, 84)},
	"new_game": {"back": Rect2(579, 652, 365, 86), "erase_progress": Rect2(976, 652, 365, 86)},
	"reset_error": {"back": Rect2(762, 582, 396, 88)},
	"switch": {"back": Rect2(612, 581, 325, 91), "change": Rect2(981, 581, 325, 91)},
	"skins": {"close": Rect2(1510, 131, 76, 76)},
	"purchase": {"back": Rect2(601, 690, 275, 88), "confirm_skin": Rect2(900, 690, 419, 88)},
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
	_menus.skins = MENUS.skins.duplicate()
	for i in SKIN_TABS.size():
		_menus.skins["tab_%d" % i] = Rect2(341 + 315 * i, 229, 293, 64)
	var category: String = SKIN_TABS[skin_tab]
	if shows_buildings:
		category = CITY_TABS[building_tab]
		var left := 341
		for i in CITY_TABS.size():
			_menus.skins["building_%d" % i] = Rect2(left, 314, CITY_TAB_WIDTHS[i], 59)
			left += CITY_TAB_WIDTHS[i] + 18
		var variants: Array = [category] + SkinCollection.VARIANTS[category]
		for i in variants.size():
			var id: String = variants[i]
			offers[id] = Rect2(341 + 315 * i, 397, 293, 417)
			_menus.skins["skin_" + id] = Rect2(361 + 315 * i, 705, 253, 76)
		return
	if shows_towers:
		var collections := skin.tower_collections()
		tower_tabs.assign(collections.keys())
		var step := 1260.0 / tower_tabs.size()
		for i in tower_tabs.size():
			_menus.skins["collection_%d" % i] = Rect2(343 + step * i, 314, step - 26, 59)
		var variants := collections[tower_tabs[tower_tab]]
		for id in variants:
			if level.tower(id.get_slice("_", 0)) and id in SkinCollection.PRICES:
				offers[id] = Rect2()
	elif shows_pilots:
		var pilots := SkinCollection.PILOTS.keys()
		var step := 1260.0 / pilots.size()
		for i in pilots.size():
			_menus.skins["pilot_%d" % i] = Rect2(339 + step * i, 314, step - 18, 59)
		var pilot: String = pilots[pilot_tab]
		offers[pilot] = Rect2()
		for id in SkinCollection.VARIANTS.pilote:
			offers[pilot + id.trim_prefix("pilote")] = Rect2()
	elif skin.outfits.has(category):
		offers[category] = Rect2()
		for id in SkinCollection.VARIANTS[category]:
			if skin.outfits.has(id):
				offers[id] = Rect2()
	var x := 960 - 210 * offers.size()
	var compact := shows_towers or shows_pilots
	for id in offers:
		offers[id] = Rect2(x + 13, 397, 394, 417) if compact else Rect2(x + 13, 322, 394, 487)
		_menus.skins["skin_" + id] = Rect2(x + 46, 705, 328, 76) if compact else Rect2(x + 46, 695, 328, 82)
		x += 420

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
		var rect := Rect2(left + (slot - tower_offset) * TOWER_STRIDE + 8, 902, TOWER_STRIDE - 16, 140)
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
