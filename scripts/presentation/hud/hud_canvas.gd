@tool
class_name HudCanvas
extends Control
## Primitives de dessin communes à l’interface du jeu et aux menus.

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


func _pill(rect: Rect2, r: int, mode := "dark", lit := false) -> void:
	var palette := skin.palette[mode]
	_rounded(Rect2(rect.position + Vector2(0, 7), rect.size), r, palette[3])
	# Un contour légèrement rentré évite deux sommets identiques sur les ronds.
	var radius := minf(r, minf(rect.size.x, rect.size.y) * 0.5 - 0.1)
	var inside := rect.grow(-radius)
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var centers := [
		inside.position, Vector2(inside.end.x, inside.position.y),
		inside.end, Vector2(inside.position.x, inside.end.y),
	]
	var top: Color = palette[0]
	var bottom: Color = palette[1]
	if lit:
		top = top.lightened(0.08)
		bottom = bottom.lightened(0.08)
	for corner in 4:
		for j in 13:
			var a := PI * (1.0 + (corner + j / 12.0) * 0.5)
			var point: Vector2 = centers[corner] + Vector2.from_angle(a) * radius
			points.append(point)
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


func _glyph(symbol: String, center: Vector2, scale_factor := 1.0) -> void:
	draw_set_transform(center, 0.0, Vector2.ONE * scale_factor)
	match symbol:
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
		_label(symbol, center.x, center.y + 1, 44 if symbol == "?" else 34)
