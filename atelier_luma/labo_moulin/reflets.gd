extends Node2D
## Arcs de lumière sur l'eau calme. Le ponton passe devant le reflet.
const EAU := Color("a0f4ff")
var secondes := 0.


func placer(t: float) -> void:
	secondes = t
	queue_redraw()


func _ride(centre: Vector2, rayon: Vector2, debut: float, fin: float, phase: float, force: float) -> void:
	var onde := sin(secondes * 1.65 + phase)
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()
	for i in 41:
		var u := float(i) / 40.
		var a := lerpf(debut, fin, u)
		var r := rayon + Vector2(5., 1.65) * onde
		points.append(centre + Vector2(r.x * cos(a), r.y * sin(a)))
		var alpha := (1. - smoothstep(.49, 1., u)) * (.82 + .18 * onde)
		couleurs.append(Color(EAU, alpha * force))
	draw_polyline_colors(points, couleurs, 4.5 + 1.15 * onde, true)


func _draw() -> void:
	_ride(Vector2(1242, 681), Vector2(103, 33), 4.74, 1.17, .03, .61)
	_ride(Vector2(1248, 684), Vector2(62, 18), 4.36, 2.24, 1.55, .54)
	_ride(Vector2(1259, 683), Vector2(121, 34), 5.12, 5.62, .68, .47)
