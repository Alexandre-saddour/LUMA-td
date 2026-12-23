extends Node2D
## Le départ du panache est solidaire de la tasse.
var secondes := 0.


func placer(t: float) -> void:
	secondes = t
	queue_redraw()


func _draw() -> void:
	var filet := PackedVector2Array()
	var couleurs := PackedColorArray()
	for i in 39:
		var u := float(i) / 38.
		var x := 3. + 6. * sin(u * 7.6 - 1.55 * secondes) + 2.7 * cos(u * 10. + secondes)
		filet.append(Vector2(lerpf(0., x, minf(u * 5., 1.)), -46. * u))
		couleurs.append(Color(1., .99, .95, .96 * pow(maxf(0., sin(u * PI)), .52)))
	draw_polyline_colors(filet,couleurs,6.2,true)
