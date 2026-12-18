@tool
class_name HudCanvas
extends Control
## Primitives de dessin communes à l’interface du jeu et aux menus.

const TOWER_ART := preload("res://assets/recherche/Tours.png")
const CATALOG_SKINS := {"acide": preload("res://content/styles/acide.tres")}
const HUD_FONT: Font = preload("res://assets/Nunito.ttf")
const NAVY := Color("051b42")
const PAPER := Color("f7fbff")
const PALE := Color("b8d9fa")
const CYAN := Color("6af2fc")
const YELLOW := Color("ffe348")
const EDGE := Color("25568a")
const SHADE := Color("000e32b5")
const SYMBOLS := {
	"astro": preload("res://assets/hud/astro.svg"),
	"bas": preload("res://assets/hud/bas.svg"),
	"bonus": preload("res://assets/hud/bonus.svg"),
	"cadrer": preload("res://assets/hud/cadrer.svg"),
	"changer": preload("res://assets/hud/changer.svg"),
	"chevron": preload("res://assets/hud/chevron.svg"),
	"chevronDroit": preload("res://assets/hud/chevronDroit.svg"),
	"depart": preload("res://assets/hud/depart.svg"),
	"drapeau": preload("res://assets/hud/drapeau.svg"),
	"enTete": preload("res://assets/hud/enTete.svg"),
	"fermer": preload("res://assets/hud/fermer.svg"),
	"fleche": preload("res://assets/hud/fleche.svg"),
	"flot": preload("res://assets/hud/flot.svg"),
	"fond0": preload("res://assets/hud/fond0.svg"),
	"fond1": preload("res://assets/hud/fond1.svg"),
	"fond2": preload("res://assets/hud/fond2.svg"),
	"haut": preload("res://assets/hud/haut.svg"),
	"lancer": preload("res://assets/hud/lancer.svg"),
	"moins": preload("res://assets/hud/moins.svg"),
	"muet": preload("res://assets/hud/muet.svg"),
	"or": preload("res://assets/hud/or.svg"),
	"oui": preload("res://assets/hud/oui.svg"),
	"pause": preload("res://assets/hud/pause.svg"),
	"plus": preload("res://assets/hud/plus.svg"),
	"portRond": preload("res://assets/hud/portRond.svg"),
	"relancer": preload("res://assets/hud/relancer.svg"),
	"repere": preload("res://assets/hud/repere.svg"),
	"retour": preload("res://assets/hud/retour.svg"),
	"son": preload("res://assets/hud/son.svg"),
	"tee": preload("res://assets/hud/tee.svg"),
	"unplus": preload("res://assets/hud/unplus.svg"),
	"vie": preload("res://assets/hud/vie.svg"),
	"ville": preload("res://assets/hud/ville.svg"),
}
const PANELS := {
	"dark": [NAVY, Color("275b90")],
	"card": [Color("103563"), EDGE],
	"selected": [Color("125586"), CYAN],
	"dim": [Color("0b2854"), Color("224c79")],
	"primary": [YELLOW, Color("ffed83")],
	"red": [Color("933451"), Color("ff8ba1")],
}

var skin: GameSkin
var hover := ""
var _styles := {}

func _image(tex: Texture2D, x: float, y: float, w: float, alpha := 1.0) -> void:
	var extent := Vector2(w, w * tex.get_height() / tex.get_width())
	draw_texture_rect(tex, Rect2(Vector2(x, y) - extent * 0.5, extent), false, Color(1, 1, 1, alpha))

func _symbol(key: String, x: float, y: float, w: float, h := 0.0, alpha := 1.0) -> void:
	var box := Rect2(x, y, w, h if h > 0 else w)
	draw_texture_rect(SYMBOLS[key], box, false, Color(1, 1, 1, alpha))

# Dans la maquette les textes sont placés par leur ligne de base.
func _text_at(value, x: float, y: float, px: int, ink := PAPER, limit := 0.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var text := str(value)
	if text.is_empty():
		return
	var width := HUD_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if limit > 0 and width > limit:
		px = maxi(1, floori(px * limit / width))
		width = HUD_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		x -= width * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= width
	draw_string(HUD_FONT, Vector2(x, y).round(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)

func _label(value, x: float, y: float, px: int, ink = null, left := false, limit := 0.0) -> void:
	_text_at(value, x, y + px * 0.34, px, PAPER if ink == null else ink, limit,
			HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER)

func _money(amount: int) -> String:
	var result := str(amount)
	for i in range(result.length() - 3, 0, -3):
		result = result.insert(i, " ")
	return result

func _top(amount: int) -> void:
	_symbol("haut", 0, 0, 1920, 120)
	_symbol("or", 35, 21, 54)
	_text_at(_money(amount), 103, 62, 40, YELLOW, 114)
	var end := 115 + HUD_FONT.get_string_size(_money(amount), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
	_text_at("or", minf(223, end), 61, 28, YELLOW, 32)
	draw_rect(Rect2(288, 26, 2, 44), Color("305a8c"))

func _meter(box: Rect2, ratio: float, color := CYAN, track := Color("041938")) -> void:
	var height := box.size.y
	_rounded(box, roundi(height * 0.5), track)
	box.size.x *= clampf(ratio, 0.0, 1.0)
	if box.size.x > 0:
		_rounded(box, roundi(minf(box.size.x, height) * 0.5), color)

func _paragraph(value: String, p: Vector2, width: float, px := 24) -> void:
	var lines := PackedStringArray()
	var line := ""
	var total := HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var target := total * 0.5 if total > width else width
	for word in value.split(" "):
		var next := word if line.is_empty() else line + " " + word
		var before := HUD_FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var after := HUD_FONT.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		# Équilibrer les deux lignes, même si le dernier mot tient seul.
		var split := lines.is_empty() and total - before <= width and absf(after - target) > absf(before - target)
		if after > width or split:
			lines.append(line)
			line = word
		else:
			line = next
	lines.append(line)
	for i in lines.size():
		var y := p.y + (i - (lines.size() - 1) * 0.5) * (px + 5)
		_label(lines[i], p.x, y, px, PALE, false, width)

func _rounded(rect: Rect2, radius: int, color: Color, stroke := 0, cache := true) -> void:
	var key := [radius, color, stroke]
	if cache and _styles.has(key):
		draw_style_box(_styles[key], rect)
		return
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(radius)
	style.corner_detail = 12
	if stroke > 0:
		style.draw_center = false
		style.border_color = color
		style.set_border_width_all(stroke)
	else:
		style.bg_color = color
	if cache:
		_styles[key] = style
	draw_style_box(style, rect)

func _contour(rect: Rect2, r: int) -> PackedVector2Array:
	# Un contour légèrement rentré évite deux sommets identiques sur les ronds.
	var radius := minf(r, minf(rect.size.x, rect.size.y) * 0.5 - 0.1)
	var inside := rect.grow(-radius)
	var points := PackedVector2Array()
	var centers := [
		inside.position, Vector2(inside.end.x, inside.position.y),
		inside.end, Vector2(inside.position.x, inside.end.y),
	]
	for corner in 4:
		for j in 13:
			var a := PI * (1.0 + (corner + j / 12.0) * 0.5)
			points.append(centers[corner] + Vector2.from_angle(a) * radius)
	return points

func _frame(rect: Rect2, radius: int, fill: Color, edge: Color, width := 2) -> void:
	_rounded(rect, radius, fill)
	if width > 0:
		_rounded(rect.grow(width * 0.5), radius + 1, edge, width)

func _surface(rect: Rect2, radius := 28) -> void:
	_rounded(Rect2(rect.position + Vector2(0, 8), rect.size), radius, Color("02153665"))
	_frame(rect, radius, NAVY, Color("275b90"))

func _pill(rect: Rect2, r: int, mode := "dark", lit := false) -> void:
	var colors: Array = PANELS[mode]
	var radius := mini(r, 24 if rect.size.y > 140 else 17)
	var fill: Color = colors[0]
	_frame(rect, radius, fill.lightened(0.08) if lit else fill, CYAN if lit else colors[1],
			3 if mode == "selected" else 2)

func _highlight(box: Rect2, action: String, r := 16) -> void:
	if hover == action:
		_frame(box, r, Color("d7ffff12"), Color("81eaff"))

func _close_button(rect: Rect2, action := "back") -> void:
	_pill(rect, 18, "card", hover == action)
	var c := rect.get_center()
	_symbol("fermer", c.x - 20, c.y - 20, 40)

func _line(a: Vector2, b: Vector2, ink = null, width := 5.0) -> void:
	if ink == null:
		ink = PAPER
	draw_line(a, b, ink, width, true)
	draw_circle(a, width * 0.5, ink, true, -1, true)
	draw_circle(b, width * 0.5, ink, true, -1, true)

func _coin(center: Vector2, diameter: float) -> void:
	_symbol("or", center.x - diameter * 0.5, center.y - diameter * 0.5, diameter)

func _arrow(rect: Rect2, id: String, direction: int, enabled := true) -> void:
	_pill(rect, roundi(rect.size.x * 0.5), "card" if enabled else "dim", enabled and hover == id)
	var ink := CYAN if enabled else Color(PALE, 0.4)
	var span := roundf(rect.size.x * 0.195)
	var tip := rect.get_center() + Vector2(direction * span * 0.5, 0)
	for dy in [-span, span]:
		_line(tip, tip + Vector2(-direction * span, dy), ink, span * 0.5)

func _gold_balance(origin: Vector2, amount: int) -> void:
	_pill(Rect2(origin, Vector2(282, 76)), 18)
	_coin(origin + Vector2(49, 37), 49)
	_label(_money(amount) + " or", origin.x + 169, origin.y + 39, 38, YELLOW, false, 174)

func _skins_button(rect: Rect2) -> void:
	_pill(rect, 16, "card", hover == "skins")
	var x := rect.get_center().x
	_symbol("tee", x - 58, rect.get_center().y - 20, 40)
	_text_at("Skins", x - 10, rect.get_center().y + 10, 27, PAPER, 70)

func _city_button(rect: Rect2, available: bool) -> void:
	_pill(rect, 16, "card" if available else "dim", available and hover == "city")
	var c := rect.get_center()
	if available:
		_symbol("ville", c.x - 74, c.y - 21, 45, 40)
	else:
		_glyph("lock", c - Vector2(51, 0), 0.85)
	_text_at("Ma ville", c.x - 21, c.y + 10, 26, PAPER if available else PALE, 100)

func _zoom_strip(box: Rect2, actions: Dictionary, zoom: float, maximum: float) -> void:
	_surface(box, 23)
	var i := 0
	for key in actions:
		var rect: Rect2 = actions[key]
		var c := rect.get_center()
		var enabled := zoom < maximum if i == 0 else zoom > 1
		if i:
			draw_rect(Rect2(c.x - 24.5, rect.position.y - 4, 49, 2), EDGE)
		_symbol(["plus", "cadrer", "moins"][i], c.x - 19.5, c.y - 19.5, 39, 39, 1.0 if enabled else 0.68)
		if enabled:
			_highlight(rect, key)
		i += 1

func _priority_icon(mode: String, center: Vector2, scale_factor := 1.0) -> void:
	draw_circle(center, 37 * scale_factor, NAVY, true, -1, true)
	draw_set_transform(center, 0.0, Vector2.ONE * scale_factor)
	match mode:
		TowerState.FIRST:
			_symbol("drapeau", -24, -24, 48)
		TowerState.NEAREST:
			draw_arc(Vector2.ZERO, 17, 0, TAU, 48, CYAN, 4, true)
			for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				_line(dir * 13, dir * 23, CYAN, 4)
			draw_circle(Vector2.ZERO, 4.5, YELLOW, true, -1, true)
		TowerState.LEAST_HP, TowerState.MOST_HP:
			_symbol("vie", -29, -18, 38)
			var sign_y := 1 if mode == TowerState.LEAST_HP else -1
			var tip := Vector2(17, 12 * sign_y)
			_line(tip, tip - Vector2(0, 24 * sign_y), CYAN, 4)
			for dx in [-8, 8]:
				_line(tip, tip + Vector2(dx, -9 * sign_y), CYAN, 4)
	draw_set_transform(Vector2.ZERO)

func _strategic_icon(center: Vector2, scale_factor := 1.0) -> void:
	draw_set_transform(center, 0.0, Vector2.ONE * scale_factor)
	draw_circle(Vector2.ZERO, 37, NAVY, true, -1, true)
	var shield := PackedVector2Array([
		Vector2(0, -23), Vector2(11, -18), Vector2(21, -16), Vector2(20, 0),
		Vector2(17, 9), Vector2(11, 17), Vector2(0, 24), Vector2(-11, 17),
		Vector2(-17, 9), Vector2(-20, 0), Vector2(-21, -16), Vector2(-11, -18),
	])
	draw_colored_polygon(shield, Color("135486"))
	shield.append(shield[0])
	draw_polyline(shield, CYAN, 4, true)
	_symbol("bonus", -12, -14, 24)
	draw_set_transform(Vector2.ZERO)

func _glyph(symbol: String, center: Vector2, scale_factor := 1.0) -> void:
	draw_set_transform(center, 0.0, Vector2.ONE * scale_factor)
	match symbol:
		"lock":
			draw_arc(Vector2(0, -5), 10, PI, TAU, 18, PALE, 5, true)
			_rounded(Rect2(-15, -6, 30, 22), 5, PALE)
			draw_circle(Vector2(0, 4), 3.5, NAVY, true, -1, true)
		"check":
			_line(Vector2(-14, 0), Vector2(-4, 10), CYAN, 6)
			_line(Vector2(-4, 10), Vector2(14, -11), CYAN, 6)
		"play": _symbol("lancer", -22, -22, 44)
		"x": _symbol("fermer", -22, -22, 44)
	draw_set_transform(Vector2.ZERO)

func _round_button(rect: Rect2, action: String, symbol: String) -> void:
	_pill(rect, 16, "card", hover == action)
	var center := rect.get_center()
	if symbol in SYMBOLS:
		_symbol(symbol, center.x - 18, center.y - 18, 36)
	elif symbol == "x":
		_glyph("x", center)
	else:
		_label(symbol, center.x, center.y + 1, 27, PAPER, false, rect.size.x - 9)

func _sheet_icon(index: int, center: Vector2, span: float, sheet: Texture2D) -> void:
	var cell := sheet.get_width() / 4.0
	var from := Vector2(index % 4, floori(index / 4.0)) * cell
	var dest := Rect2(center - Vector2.ONE * span * 0.5, Vector2.ONE * span)
	draw_texture_rect_region(sheet, dest, Rect2(from, Vector2.ONE * cell))

func _tower_skin(id: String) -> TowerSkin:
	return skin.towers.get(id, CATALOG_SKINS.get(id))

func _tower_portrait(id: String, p: Vector2, span: float) -> void:
	var look := _tower_skin(id)
	if look:
		var bounds := look.preview_rect()
		var factor := 0.86 * span / maxf(bounds.size.x, bounds.size.y)
		_preview_tower(look, p - bounds.get_center() * factor, factor)
	else:
		_sheet_icon(Research.TOWERS[id].icon, p, span, TOWER_ART)

func _preview_tower(style: TowerSkin, foot: Vector2, factor: float) -> void:
	draw_set_transform(foot, 0, Vector2.ONE * factor)
	draw_texture_rect(skin.images.ombre, Rect2(-83, -23, 166, 58), false)
	style.draw_preview(self)
	draw_set_transform(Vector2.ZERO)
