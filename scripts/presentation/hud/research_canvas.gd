extends HudCanvas
## Habillage de l’atelier et découpes des deux planches d’illustrations.

const TECH_ART := preload("res://assets/recherche/Technologies.png")
const GOLD := Color("ffe486")
const HONEY := Color("652a11")
const PLUM := Color("231039")
const VIOLET := Color("bf8ae8")
const TURQUOISE := Color("78ffcf")
const CREAM := Color("fff7db")
const BOXES := {
	"tab": [Color("814ab4"), Color("482278"), Color("bb8ce9"), Color("281044")],
	"gold": [Color("fff595"), Color("ff9a24"), Color("fff9ae"), Color("9b4416")],
	"green": [Color("a7f048"), Color("209608"), Color("d4ff97"), Color("20500f")],
	"acquired": [Color("27617b"), Color("173550"), Color("48e5b3"), Color("152036")],
	"violet": [Color("64378e"), Color("31184f"), Color("ae79d5"), PLUM],
	"panel": [Color("6b409b"), Color("331b58"), Color("c291ea"), PLUM],
	"dim": [Color("58416f"), Color("301c50"), Color("9780b9"), PLUM],
}

func _box(rect: Rect2, radius: int, scheme := "tab", lit := false, depth := 6) -> void:
	var palette: Array = BOXES[scheme]
	var top: Color = palette[0]
	var bottom: Color = palette[1]
	var edge: Color = palette[2]
	if lit:
		top = top.lightened(0.13)
		bottom = bottom.lightened(0.10)
		edge = CREAM
	if depth:
		_rounded(Rect2(rect.position + Vector2(0, depth + 3), rect.size).grow(2), radius + 2, Color("15092695"))
		_rounded(Rect2(rect.position + Vector2(0, depth), rect.size), radius, palette[3])
	var points := _contour(rect, radius)
	var colors := PackedColorArray()
	for point in points:
		colors.append(top.lerp(bottom, (point.y - rect.position.y) / rect.size.y))
	draw_polygon(points, colors)
	_rounded(rect, radius, edge, 4 if lit else 3)
	_rounded(rect.grow(-6), radius - 6, Color("ffffff22"), 2)

func _panel(rect: Rect2) -> void:
	_box(rect, 47, "panel", false, 10)
	_rounded(rect.grow(-12), 36, Color("edcaff55"), 2)
	for x in [rect.position.x + 37, rect.end.x - 37]:
		_box(Rect2(x - 9, rect.position.y + 27, 18, 18), 9, "gold", false, 0)

func _title(value: String, p: Vector2, px: int, limit: float) -> void:
	_label(value, p.x, p.y + 4, px, Color("351238"), false, limit)
	_label(value, p.x, p.y, px, CREAM, false, limit)

func _art(index: int, center: Vector2, span: float, sheet := TECH_ART) -> void:
	if sheet == TECH_ART and index < 4:
		center.y -= span * 0.05
	_sheet_icon(index, center, span, sheet)

func _diamond(p: Vector2, r: float) -> void:
	draw_set_transform(p, PI * 0.25)
	_box(Rect2(-r, -r, 2 * r, 2 * r), 7, "gold", false, 0)
	draw_set_transform(Vector2.ZERO)

func _arrow_right(p: Vector2) -> void:
	for direction in [-1, 1]:
		_line(p + Vector2(-4, direction * 8), p + Vector2(4, 0), PALE, 4)

func _shine(p: Vector2, span: float) -> void:
	for i in 4:
		draw_circle(p, span * (0.85 - i * 0.16), Color("ffbb4117"), true, -1, true)
	_image(skin.images.etoile, p.x, p.y, span)

func _burst(p: Vector2) -> void:
	for i in 28:
		var a := i * TAU / 28
		var sz := Vector2(222, 101)
		var points := PackedVector2Array([p, p + Vector2.from_angle(a) * sz, p + Vector2.from_angle(a + 0.12) * sz])
		draw_polygon(points, PackedColorArray([Color("ffc34a6a"), Color("ffc34a00"), Color("ffc34a00")]))
	for sign_x in [-1, 1]:
		_shine(p + Vector2(119 * sign_x, -8 - sign_x * 15), 29)
		_shine(p + Vector2(90 * sign_x, 37 - sign_x * 14), 17)

func _badge(p: Vector2, status: String, radius := 25.0) -> void:
	var tint: Color = {"done": Color("06a563"), "open": Color("8952cc"), "lock": Color("796890")}[status]
	draw_circle(p + Vector2(0, 3), radius + 3, Color("1a092fa3"), true, -1, true)
	var rect := Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2)
	var pts := _contour(rect, int(radius))
	var colors := PackedColorArray()
	for pt in pts:
		colors.append(tint.lightened(0.42).lerp(tint.darkened(0.26), (pt.y - rect.position.y) / rect.size.y))
	draw_polygon(pts, colors)
	draw_arc(p, radius - 1.0, 0, TAU, 56, CREAM, 2.5, true)
	var k := radius / 25.0
	if status == "lock":
		_glyph("lock", p, k)
		return
	draw_set_transform(p, 0, Vector2.ONE * k)
	if status == "done":
		_line(Vector2(-13, 0), Vector2(-3, 10), Color.WHITE, 7)
		_line(Vector2(-3, 10), Vector2(13, -10), Color.WHITE, 7)
	else:
		_line(Vector2(-7, -14), Vector2(7, -14), Color.WHITE, 4)
		var vial := PackedVector2Array([Vector2(-5, -14), Vector2(-5, -5), Vector2(-14, 10),
				Vector2(-12, 13), Vector2(12, 13), Vector2(14, 10), Vector2(5, -5), Vector2(5, -14)])
		draw_polyline(vial, Color.WHITE, 3.5, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-9, 2), Vector2(8, 2), Vector2(14, 12), Vector2(-14, 12)]), Color.WHITE)
	draw_set_transform(Vector2.ZERO)
