extends HudCanvas
## Habillage de l’atelier et découpes des deux planches d’illustrations.

const TECH_ART := preload("res://assets/recherche/Technologies.png")

func _title(value: String, p: Vector2, px: int, limit: float) -> void:
	_label(value, p.x, p.y, px, PAPER, false, limit)

func _art(index: int, center: Vector2, span: float, sheet := TECH_ART) -> void:
	if sheet == TECH_ART and index < 4:
		center.y -= span * 0.05
	_sheet_icon(index, center, span, sheet)

func _diamond(p: Vector2, r: float) -> void:
	draw_set_transform(p, PI * 0.25)
	_rounded(Rect2(-r, -r, 2 * r, 2 * r), 4, YELLOW)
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
	var tint: Color = {"done": Color("067275"), "open": Color("125586"), "lock": NAVY}[status]
	draw_circle(p, radius, tint, true, -1, true)
	draw_arc(p, radius - 1.0, 0, TAU, 56, CYAN if status == "done" else PALE, 2.5, true)
	var k := radius / 25.0
	if status == "lock":
		_glyph("lock", p, k)
		return
	draw_set_transform(p, 0, Vector2.ONE * k)
	if status == "done":
		_line(Vector2(-13, 0), Vector2(-3, 10), PAPER, 7)
		_line(Vector2(-3, 10), Vector2(13, -10), PAPER, 7)
	else:
		_line(Vector2(-7, -14), Vector2(7, -14), PAPER, 4)
		var vial := PackedVector2Array([Vector2(-5, -14), Vector2(-5, -5), Vector2(-14, 10),
				Vector2(-12, 13), Vector2(12, 13), Vector2(14, 10), Vector2(5, -5), Vector2(5, -14)])
		draw_polyline(vial, PAPER, 3.5, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-9, 2), Vector2(8, 2), Vector2(14, 12), Vector2(-14, 12)]), PAPER)
	draw_set_transform(Vector2.ZERO)
