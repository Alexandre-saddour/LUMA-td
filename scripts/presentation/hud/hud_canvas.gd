@tool
class_name HudCanvas
extends Control
## Primitives de dessin communes à l’interface du jeu et aux menus.

const TOWER_ART := preload("res://assets/recherche/Tours.png")
const CATALOG_SKINS := {"acide": preload("res://content/styles/acide.tres")}
const PALE := Color("eedeff")

var skin: GameSkin
var hover := ""
var _styles := {}

func _image(tex: Texture2D, x: float, y: float, w: float, alpha := 1.0) -> void:
	var extent := Vector2(w, w * tex.get_height() / tex.get_width())
	draw_texture_rect(tex, Rect2(Vector2(x, y) - extent * 0.5, extent), false, Color(1, 1, 1, alpha))


func _label(value, x: float, y: float, px: int, ink = null, left := false, limit := 0.0) -> void:
	if ink == null:
		ink = skin.white
	var s := str(value)
	var width := skin.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if limit > 0.0 and width > limit:
		px = maxi(1, floori(px * limit / width))
		width = skin.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var baseline := y + (skin.font.get_ascent(px) - skin.font.get_descent(px)) * 0.5
	var at := Vector2(x if left else x - width * 0.5, baseline).round()
	if px >= 27:
		draw_string_outline(skin.font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 2 if px >= 50 else 1, ink)
	draw_string(skin.font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)


func _paragraph(value: String, p: Vector2, width: float, px := 24) -> void:
	var lines := PackedStringArray()
	var line := ""
	var total := skin.font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var target := total * 0.5 if total > width else width
	for word in value.split(" "):
		var next := word if line.is_empty() else line + " " + word
		var before := skin.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var after := skin.font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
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

func _pill(rect: Rect2, r: int, mode := "dark", lit := false) -> void:
	var palette := skin.palette[mode]
	_rounded(Rect2(rect.position + Vector2(0, 7), rect.size), r, palette[3])
	var points := _contour(rect, r)
	var colors := PackedColorArray()
	var top: Color = palette[0]
	var bottom: Color = palette[1]
	if lit:
		top = top.lightened(0.08)
		bottom = bottom.lightened(0.08)
	for point in points:
		colors.append(top.lerp(bottom, (point.y - rect.position.y) / rect.size.y))
	draw_polygon(points, colors)
	_rounded(rect.grow(2), r + 2, Color("#fff5bf") if lit else palette[2], 5 if lit else 4)
	_rounded(rect.grow(-4), r - 4, Color("#ffffff14"), 2)


func _line(a: Vector2, b: Vector2, ink = null, width := 5.0) -> void:
	if ink == null:
		ink = skin.white
	draw_line(a, b, ink, width, true)
	draw_circle(a, width * 0.5, ink, true, -1, true)
	draw_circle(b, width * 0.5, ink, true, -1, true)

func _coin(center: Vector2, diameter: float) -> void:
	GoldCoin.draw(self, center, diameter)

func _arrow(rect: Rect2, id: String, direction: int, enabled := true) -> void:
	_pill(rect, roundi(rect.size.x * 0.5), "card" if enabled else "dim", enabled and hover == id)
	var ink := skin.mint if enabled else Color(skin.light, 0.4)
	var span := roundf(rect.size.x * 0.195)
	var tip := rect.get_center() + Vector2(direction * span * 0.5, 0)
	for dy in [-span, span]:
		_line(tip, tip + Vector2(-direction * span, dy), ink, span * 0.5)

func _gold_balance(origin: Vector2, amount: int) -> void:
	_pill(Rect2(origin, Vector2(282, 76)), 38)
	_coin(origin + Vector2(49, 37), 52)
	_label("%d or" % amount, origin.x + 169, origin.y + 40, 40, Color("#ffdf77"), false, 174)

func _skins_button(rect: Rect2) -> void:
	_pill(rect, 34, "card", hover == "skins")
	var center := rect.get_center()
	_glyph("shirt", center - Vector2(44, 0))
	_label("Skins", center.x + 23, center.y, 31)

func _city_button(rect: Rect2, available: bool) -> void:
	_pill(rect, 34, "card" if available else "dim", available and hover == "city")
	var center := rect.get_center()
	if available:
		_image(preload("res://assets/serre.webp"), center.x - 56, center.y - 2, 60)
	else:
		_glyph("lock", center - Vector2(57, 0))
	_label("Ma ville", center.x + 29, center.y, 29, skin.white if available else skin.light)

func _glyph(symbol: String, center: Vector2, scale_factor := 1.0) -> void:
	draw_set_transform(center, 0.0, Vector2.ONE * scale_factor)
	match symbol:
		"lock":
			draw_arc(Vector2(0, -5), 10, PI, TAU, 18, skin.light, 5, true)
			_rounded(Rect2(-15, -6, 30, 22), 5, skin.light)
			draw_circle(Vector2(0, 4), 3.5, skin.plum, true, -1, true)
		"check":
			_line(Vector2(-14, 0), Vector2(-4, 10), skin.mint, 6)
			_line(Vector2(-4, 10), Vector2(14, -11), skin.mint, 6)
		"shirt":
			draw_colored_polygon(PackedVector2Array([
				Vector2(-21, -10), Vector2(-7, -18), Vector2(-4, -13), Vector2(4, -13),
				Vector2(7, -18), Vector2(21, -10), Vector2(17, 0), Vector2(12, -2),
				Vector2(12, 17), Vector2(-12, 17), Vector2(-12, -2), Vector2(-17, 0)
			]), skin.mint)
			_image(skin.images.etoile, 0, 1, 18)
		"pause":
			_rounded(Rect2(-15, -18, 11, 36), 5, skin.white)
			_rounded(Rect2(4, -18, 11, 36), 5, skin.white)
		"play":
			var tri := PackedVector2Array([Vector2(-11, -18), Vector2(17, 0), Vector2(-11, 18)])
			draw_colored_polygon(tri, skin.plum)
			for i in 3:
				_line(tri[i], tri[(i + 1) % 3], skin.plum)
		"audio", "mute":
			draw_colored_polygon(PackedVector2Array([
				Vector2(-20, -7), Vector2(-12, -7), Vector2(1, -18),
				Vector2(1, 18), Vector2(-12, 7), Vector2(-20, 7),
			]), skin.white)
			if symbol == "audio":
				for radius in [12, 20]:
					draw_arc(Vector2(-1, 0), radius, -0.75, 0.75, 18, skin.white, 5, true)
			else:
				_line(Vector2(9, -6), Vector2(21, 6))
				_line(Vector2(9, 6), Vector2(21, -6))
		"x":
			_line(Vector2(-12, -12), Vector2(12, 12))
			_line(Vector2(12, -12), Vector2(-12, 12))
	draw_set_transform(Vector2.ZERO)




func _round_button(rect: Rect2, action: String, symbol: String) -> void:
	_pill(rect, roundi(rect.size.x * 0.5), "dark", hover == action)
	var center := rect.get_center()
	if symbol in ["x", "pause", "audio", "mute"]:
		_glyph(symbol, center, rect.size.x / 76.0)
	else:
		_label(symbol, center.x, center.y + 1, 34)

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
		var bounds := look.base_rect(0)
		if look.heads:
			bounds = bounds.merge(look.head_rect(0, 1))
		var factor := 0.86 * span / maxf(bounds.size.x, bounds.size.y)
		_preview_tower(look, p - bounds.get_center() * factor, factor)
	else:
		_sheet_icon(Research.TOWERS[id].icon, p, span, TOWER_ART)

func _preview_tower(style: TowerSkin, foot: Vector2, factor: float) -> void:
	draw_set_transform(foot, 0, Vector2.ONE * factor)
	draw_texture_rect(skin.images.ombre, Rect2(-83, -23, 166, 58), false)
	draw_texture_rect(style.base(0), style.base_rect(0), false)
	if not style.heads.is_empty():
		draw_texture_rect(style.heads[1], style.head_rect(0, 1), false)
	draw_set_transform(Vector2.ZERO)
