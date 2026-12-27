@tool
class_name HudLayout
extends RefCounted
## Le dessin et les entrées utilisent exactement les mêmes rectangles.

const REFERENCE_SIZE := Vector2(1920, 1080)
const SIDE_MENUS := ["pause", "pilots", "won", "lost"]
const NAV_RADIUS := 20
const CARD_RADIUS := 24
const SMALL_PILL_RADIUS := 17
const DOCK_HEIGHT := 240.0
const TOWER_ROW := Rect2(411, 925, 1098, 146)
const TOWER_ARROWS := {
	"tower_prev": Rect2(376, 968, 31, 54), "tower_next": Rect2(1513, 968, 31, 54),
}
const VISIBLE_TOWERS := 9
const TOWER_STRIDE := TOWER_ROW.size.x / VISIBLE_TOWERS
const PILOT_PORTRAIT := Rect2(26, 939, 338, 122)
const PILOT_COLUMNS := 2
const SKIN_TABS := ["tours", "pilote", "ville"]
const CITY_TABS := ["serre", "phare", "marche", "technologie", "usine", "genetique", "atelier"]
const STUDY := Rect2(460, 24, 276, 72)
const HEADER := {
	"city": Rect2(1476, 24, 176, 66),
	"sound": Rect2(1670, 24, 66, 66), "speed": Rect2(1740, 24, 66, 66),
	"pause": Rect2(1818, 24, 66, 66),
}
const MANAGE := {
	"targeting": Rect2(748, 932, 220, 104), "upgrade": Rect2(980, 932, 220, 104),
	"sell": Rect2(1212, 932, 197, 104), "cancel": Rect2(1422, 951, 66, 66),
}
const MANAGE_BROKEN := {
	"repair": Rect2(1140, 932, 268, 104), "cancel": Rect2(1422, 951, 66, 66),
}
const PRIORITY_NAMES := {
	TowerState.FIRST: "Plus avancé", TowerState.NEAREST: "Plus proche",
	TowerState.LEAST_HP: "Moins de PV", TowerState.MOST_HP: "Plus de PV",
}
const SPECIALIZATION_ACTIONS := ["specialize_a", "specialize_b"]
const SETTINGS_SLIDERS := ["sound", "music"]
const SETTINGS_SLIDER_KNOB := 16.0
# Sous le disque, le nuage bleu nuit occupe en moyenne les 142 dernières unités de nuages.svg.
const START_CLOUD_HEIGHT := roundf(DOCK_HEIGHT * 142.0 / 304.0)
const START := Rect2(1553, REFERENCE_SIZE.y - START_CLOUD_HEIGHT, 334, START_CLOUD_HEIGHT)
const SIDE_PANEL := Rect2(1306, 0, 614, 1080)
const PANEL_CLOSE := Rect2(1818, 24, 66, 66)
const PANEL_PRIMARY := Rect2(1342, 966, 542, 78)
const DIALOGS := {
	"settings": Rect2(560, 118, 800, 844),
	"admin": Rect2(592, 226, 736, 628),
	"targeting": Rect2(430, 125, 1060, 800),
	"specialization": Rect2(410, 250, 1100, 580),
	"new_game": Rect2(494, 245, 932, 554),
	"switch": Rect2(542, 301.5, 836, 441),
	"reset_error": Rect2(542, 301.5, 836, 441),
}
const RESULT_CITY := Rect2(1342, 874, 542, 78)
const RESULT_LEFT := Rect2(1342, 966, 264, 78)
const RESULT_RIGHT := Rect2(1620, 966, 264, 78)
const MENUS := {
	"pause": {
		"close": PANEL_CLOSE,
		"settings": Rect2(1342, 520, 264, 60),
		"admin": Rect2(1620, 520, 264, 60),
		"restart": Rect2(1342, 592, 542, 60),
		"full": Rect2(1342, 664, 542, 60),
		"atlas": Rect2(1342, 736, 542, 60),
		"achievements": Rect2(1342, 808, 542, 60),
		"new_game": Rect2(1342, 880, 542, 60),
		"resume": PANEL_PRIMARY,
	},
	"settings": {
		"close": Rect2(1246, 153, 70, 70),
		"sound": Rect2(604, 256, 712, 122),
		"music": Rect2(604, 394, 712, 122),
		"background": Rect2(604, 532, 712, 100),
		"mute_background": Rect2(604, 648, 712, 100),
		"frame_rate": Rect2(604, 764, 712, 156),
	},
	"admin": {
		"close": Rect2(1214, 261, 70, 70),
		"free_purchases": Rect2(636, 364, 648, 100),
		"skip_story": Rect2(636, 480, 648, 100),
		"auto_victory": Rect2(636, 596, 648, 100),
		"unlock_all": Rect2(636, 712, 648, 100),
	},
	"atlas": {},
	"achievements": {},
	"specialization": {
		"specialize_a": Rect2(454, 404, 494, 330),
		"specialize_b": Rect2(972, 404, 494, 330),
		"close": Rect2(1392, 290, 74, 74),
	},
	"targeting": {
		TowerState.FIRST: Rect2(474, 289, 475, 119), TowerState.NEAREST: Rect2(971, 289, 475, 119),
		TowerState.LEAST_HP: Rect2(474, 428, 475, 119), TowerState.MOST_HP: Rect2(971, 428, 475, 119),
		"target_strategic": Rect2(474, 567, 972, 111),
		"target_all": Rect2(474, 767, 972, 113),
		"close": Rect2(1372, 166, 74, 74),
	},
	"pilots": {"close": PANEL_CLOSE, "apply_pilot": PANEL_PRIMARY},
	"tech": {},
	"factory": {},
	"lab": {},
	"workshop": {},
	"new_game": {"back": Rect2(579, 652, 365, 86), "erase_progress": Rect2(976, 652, 365, 86)},
	"reset_error": {"back": Rect2(762, 582, 396, 88)},
	"switch": {"back": Rect2(612, 581, 325, 91), "change": Rect2(981, 581, 325, 91)},
	"skins": {}, "purchase": {},
	"lost": {
		"city": RESULT_LEFT, "restart": RESULT_RIGHT,
	},
	"won": {
		"city": RESULT_CITY,
		"restart": PANEL_PRIMARY,
	},
}

## Conserver le bouton dans son repère d’origine. Une fenêtre redimensionnée
## pendant la visite déplace aussi le point d’arrivée au retour.
class ButtonShape:
	var rect: Rect2
	var radius: float
	var anchor: Vector2

	func _init(box: Rect2, corner: float, pin := Vector2.ZERO) -> void:
		rect = box
		radius = corner
		anchor = pin

	func bounds(margin: Vector2) -> Rect2:
		return Rect2(rect.position + anchor * margin, rect.size)

# Le repère 1920 × 1080 reste centré dans le viewport étendu.
var margin := Vector2.ZERO
var visible_area: Rect2:
	get:
		return Rect2(-margin, REFERENCE_SIZE + margin * 2.0)

static func margins(viewport_size: Vector2) -> Vector2:
	return ((viewport_size - REFERENCE_SIZE) * 0.5).max(Vector2.ZERO)

static func settings_mute_rect(action: String) -> Rect2:
	var rect: Rect2 = MENUS.settings[action]
	return Rect2(rect.position.x + 20.0, rect.get_center().y - 34.0, 68.0, 68.0)

static func settings_slider_track(action: String) -> Rect2:
	var rect: Rect2 = MENUS.settings[action]
	return Rect2(rect.position.x + 100.0, rect.position.y + 77.0, rect.size.x - 126.0, 16.0)

static func settings_slider_x(action: String, value: float) -> float:
	var track := settings_slider_track(action)
	var pad := SETTINGS_SLIDER_KNOB
	return lerpf(track.position.x + pad, track.end.x - pad, clampf(value, 0.0, 1.0))

static func settings_slider_value(action: String, x: float) -> float:
	var track := settings_slider_track(action)
	var pad := SETTINGS_SLIDER_KNOB
	var ratio := clampf((x - (track.position.x + pad)) / maxf(1.0, track.size.x - pad * 2.0), 0.0, 1.0)
	return roundf(ratio * 100.0) / 100.0

var services_unlocked := true
var game_fps_cap := 60
var _menus := MENUS.duplicate(true)
var skin_tab := 0
var tower_tabs: Array[String] = []
var tower_tab := 0
var pilot_tab := 0
var pilot_choice := ""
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
		_menus.pilots[pilots[i]] = Rect2(1342 + col * 278, 118 + row * 277, 264, 260)

func set_next_level(following: int) -> void:
	_menus.won = MENUS.won.duplicate()
	if following > 0:
		_menus.won.restart = RESULT_LEFT
		_menus.won["continue"] = RESULT_RIGHT

func arrange_skins(level: LevelDefinition, skin: GameSkin) -> void:
	offers.clear()
	var category: String = SKIN_TABS[skin_tab]
	if shows_towers:
		tower_tabs.assign(SkinCollection.FAMILIES.keys())
		for tower: String in CityState.PLAYABLE_TOWERS:
			if level.tower(tower):
				offers[tower + "_" + tower_tabs[tower_tab]] = Rect2()
	elif shows_pilots:
		var pilot: String = SkinCollection.PILOTS.keys()[pilot_tab]
		offers[pilot] = Rect2()
		for id in SkinCollection.VARIANTS.pilote:
			offers[pilot + id.trim_prefix("pilote")] = Rect2()
	else:
		category = CITY_TABS[building_tab]
		var is_serre := category == "serre"
		if not is_serre or skin.outfits.has(category):
			offers[category] = Rect2()
			for id in SkinCollection.VARIANTS[category]:
				if not is_serre or skin.outfits.has(id):
					offers[id] = Rect2()

func arrange_factory(stage_width: float, models: Array) -> void:
	factory_cards.clear()
	var gap := 12.0
	var step := (stage_width - 72.0 + gap) / models.size()
	for i in models.size():
		var id: String = models[i]
		factory_cards[id] = Rect2(36 + i * step, 930, step - gap, 114)

func arrange(count: int, offset := 0.0) -> void:
	tower_count = count
	tower_offset = clampf(offset, 0.0, last_tower_offset)
	cards.clear()
	var left := TOWER_ROW.position.x + maxf(0, VISIBLE_TOWERS - count) * TOWER_STRIDE * 0.5
	for slot in range(floori(tower_offset), mini(count, ceili(tower_offset) + VISIBLE_TOWERS)):
		var rect := Rect2(left + (slot - tower_offset) * TOWER_STRIDE + 6, TOWER_ROW.position.y, TOWER_STRIDE - 12, TOWER_ROW.size.y)
		if rect.intersects(TOWER_ROW):
			cards[slot] = rect

func menu_buttons(modal: String) -> Dictionary:
	var buttons: Dictionary = _menus.get(modal, {})
	if services_unlocked or modal not in ["won", "lost"]:
		return buttons
	if modal == "lost":
		return {"restart": PANEL_PRIMARY}
	var available := buttons.duplicate()
	available.erase("city")
	return available

func menu_shape(modal: String, action: String) -> ButtonShape:
	var buttons := HEADER if modal.is_empty() else menu_buttons(modal)
	if not buttons.has(action):
		return null
	var rect: Rect2 = buttons[action]
	if modal.is_empty():
		return ButtonShape.new(rect, NAV_RADIUS, Vector2(1, -1))
	if modal in SIDE_MENUS:
		var radius: float = rect.size.x * 0.5 if action == "close" else NAV_RADIUS
		return ButtonShape.new(rect, radius, Vector2.RIGHT)
	return ButtonShape.new(rect, SMALL_PILL_RADIUS)

func tower_row_area() -> Rect2:
	return Rect2(TOWER_ROW.position + Vector2(0, margin.y), TOWER_ROW.size)

func tower_arrow_at(point: Vector2) -> String:
	return _find_action(point - Vector2(0, margin.y), TOWER_ARROWS) if scrollable else ""

func hit(p: Vector2, modal: String, ready: bool, selected: bool, broken := false) -> String:
	if modal != "":
		var point := p - Vector2(margin.x, 0) if modal in SIDE_MENUS else p
		if modal == "settings":
			for id in SETTINGS_SLIDERS:
				var rect: Rect2 = MENUS.settings[id]
				if Rect2(rect.position.x, rect.position.y, 92.0, rect.size.y).grow(2).has_point(point):
					return id + "_mute"
		var action := _find_action(point, menu_buttons(modal))
		return action
	if p.y + margin.y < 120.0:
		return _find_action(p - Vector2(margin.x, -margin.y), HEADER)
	if PILOT_PORTRAIT.has_point(p - Vector2(-margin.x, margin.y)):
		return "pilots"
	var dock_point := p - Vector2(0, margin.y)
	if dock_point.y < TOWER_ROW.position.y - 12:
		return ""
	if START.has_point(p - margin):
		return "start" if ready else "pause_wave"
	if selected:
		return _find_action(dock_point, MANAGE)
	if broken:
		return _find_action(dock_point, MANAGE_BROKEN)
	var arrow := tower_arrow_at(p)
	if (arrow == "tower_prev" and can_scroll_left) or (arrow == "tower_next" and can_scroll_right):
		return arrow
	if TOWER_ROW.has_point(dock_point):
		for slot in cards:
			if cards[slot].grow(4).has_point(dock_point):
				return "buy%d" % slot
	return ""

func _find_action(point: Vector2, boxes: Dictionary) -> String:
	for action in boxes:
		var area: Rect2 = boxes[action]
		if area.grow(4).has_point(point):
			return "back" if action == "close" else action
	return ""
