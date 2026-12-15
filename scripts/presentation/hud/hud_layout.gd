@tool
class_name HudLayout
extends RefCounted
## Le dessin et les entrées utilisent exactement les mêmes rectangles.

const PAGE_SIZE := 3
const NEXT_PAGE := Rect2(1312, 925, 126, 92)
const HELP_PAGE := Rect2(1210, 853, 215, 73)
const HEADER := {
	"help": Rect2(1502, 19, 76, 76), "sound": Rect2(1602, 19, 76, 76),
	"speed": Rect2(1702, 19, 76, 76), "pause": Rect2(1802, 19, 76, 76),
}
const MANAGE := {
	"upgrade": Rect2(834, 921, 265, 100), "sell": Rect2(1119, 921, 198, 100),
	"cancel": Rect2(1342, 935, 70, 70),
}
const START := Rect2(1469, 902, 418, 140)
const END := {"restart": Rect2(712, 746, 496, 89)}
const MENUS := {
	"pause": {
		"resume": Rect2(641, 451, 638, 90), "sound": Rect2(641, 567, 309, 72),
		"music": Rect2(970, 567, 309, 72), "help": Rect2(641, 663, 309, 72),
		"full": Rect2(970, 663, 309, 72), "retry": Rect2(747, 758, 426, 63),
	},
	"retry": {"back": Rect2(612, 581, 325, 91), "restart": Rect2(981, 581, 325, 91)},
	"help": {"back": Rect2(736, 853, 448, 73), "close": Rect2(1428, 135, 69, 69)},
	"lost": END,
	"won": END,
}


var cards: Dictionary[int, Rect2] = {}
var page := 0
var pages := 1

func arrange(count: int, index := 0) -> void:
	pages = maxi(1, ceili(float(count) / PAGE_SIZE))
	page = posmod(index, pages)
	cards.clear()
	var start := page * PAGE_SIZE
	var visible := mini(count - start, PAGE_SIZE)
	var width := 270.0 if pages > 1 else 315.0
	var gap := 14.0 if pages > 1 else 22.0
	var left := 454.0 + (PAGE_SIZE - visible) * (width + gap) * 0.5
	for i in visible:
		cards[start + i] = Rect2(left + i * (width + gap), 902, width, 140)

func hit(p: Vector2, modal: String, ready: bool, selected: bool) -> String:
	if modal != "":
		if modal == "help" and pages > 1 and HELP_PAGE.has_point(p):
			return "page"
		return _find_action(p, MENUS.get(modal, {}))
	if p.y < 120.0:
		return _find_action(p, HEADER)
	if p.y < 890.0:
		return ""
	if ready and START.grow(4).has_point(p):
		return "start"
	if not selected and pages > 1 and NEXT_PAGE.has_point(p):
		return "page"
	if selected:
		return _find_action(p, MANAGE)
	for index in cards:
		if cards[index].grow(4).has_point(p):
			return "buy%d" % index
	return ""

func _find_action(point: Vector2, boxes: Dictionary) -> String:
	for action in boxes:
		var area: Rect2 = boxes[action]
		if area.grow(4).has_point(point):
			return "back" if action == "close" else action
	return ""
