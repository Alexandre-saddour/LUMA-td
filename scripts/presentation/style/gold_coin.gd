@tool
class_name GoldCoin
extends RefCounted
## La même pièce pour le butin sur la carte, le solde et tous les prix.

static func draw(canvas: CanvasItem, center: Vector2, diameter: float, alpha := 1.0) -> void:
	canvas.draw_set_transform(center, 0.0, Vector2.ONE * (diameter / 52.0))
	canvas.draw_circle(Vector2(0, 2), 25, Color("9b4829", alpha), true, -1, true)
	canvas.draw_circle(Vector2(0, -1), 24, Color("ffb32e", alpha), true, -1, true)
	canvas.draw_arc(Vector2(0, -1), 22, -3.32, -0.25, 30, Color("fff5a2", alpha), 4, true)
	canvas.draw_circle(Vector2(0, -1), 18, Color("da7923", alpha), true, -1, true)
	canvas.draw_circle(Vector2(0, 0.5), 16, Color("ffca3c", alpha), true, -1, true)
	var star := PackedVector2Array()
	for i in 10:
		star.append(Vector2.UP.rotated(i * PI / 5.0) * (13 if i % 2 == 0 else 6.6))
	canvas.draw_colored_polygon(star, Color("fff9be", alpha))
	canvas.draw_set_transform(Vector2.ZERO)
