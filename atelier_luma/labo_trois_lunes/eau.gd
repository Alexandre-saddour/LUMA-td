extends Node2D
## Les filets du courant et les rides passent sous les sujets et la piste.
var rides := []
var chutes := []
var secondes := 0.
const ECUME := Color("fbffff")


func installer(carte: Dictionary) -> void:
	for r in carte.reflets:
		var points := PackedVector2Array()
		for sens in [1., -1.]:
			for i in 11:
				var a := PI * (i / 10. - .5)
				var x: float = r[2] * .5 - r[3] + r[3] * cos(a)
				points.push_back(Vector2(x, .5 * r[3] * sin(a)) * sens)
		rides.append([Vector2(r[0],r[1]), points, Color(r[4])])
	chutes = carte.get("chutes", [])


func placer(t: float) -> void:
	secondes = t
	queue_redraw()


func _draw() -> void:
	for i in rides.size():
		var r: Array = rides[i]
		var phase := i * 1.65 + secondes * 1.42
		var taille := 1. + .17 * sin(phase)
		var centre: Vector2 = r[0] + Vector2(4.7 * sin(phase * .76), .48 * sin(phase))
		draw_set_transform(centre, 0., Vector2(taille, 1.))
		draw_colored_polygon(r[1], Color(r[2], .88 + .12 * cos(phase)))
	draw_set_transform(Vector2.ZERO)
	for chute in chutes:
		_couler(chute[0],chute[1],chute[2],chute[3])


func _couler(x: float, y: float, largeur: float, pied: float) -> void:
	for i in 5:
		var t := fposmod(secondes * 1.5 + .37 * i, 1.)
		var u := x + largeur * (.12 + i * .193)
		var haut := lerpf(y, pied - 4., t * t)
		draw_line(Vector2(u, haut), Vector2(u, minf(haut + 7. + t * 14., pied)),
				Color(ECUME, .82 * sin(t * PI)), 2.4, true)
	var ecart := largeur * .5
	var centre := x + ecart
	for i in 7:
		var p := secondes * 5.2 + i * 1.45
		var a := Vector2(centre + (i - 3.) * largeur * .176, pied - 1.7 * sin(p))
		draw_circle(a, 6.2 + 1.35 * cos(p), ECUME, true, -1., true)
	for i in 4:
		var t := fposmod(.333 * i + secondes * 1.38, 1.)
		var a := Vector2(centre + (i - 1.5) * (.44 + .65 * t) * ecart, pied - 21. * sin(t * PI))
		draw_circle(a, 3.8 * sin(t * PI), ECUME, true, -1., true)
	var onde := fposmod(secondes * .75, 1.)
	draw_set_transform(Vector2(centre, pied + 4.), 0., Vector2(1., .18))
	draw_arc(Vector2.ZERO, largeur * (.6 + .6 * onde), .25, 2.92, 24,
			Color(ECUME, .69 * sin(onde * PI)), 3.8, true)
	draw_set_transform(Vector2.ZERO)
