extends Node2D
## Les éclats horizontaux restent dans les anses, sous les ponts et les socles.
const RIDES := [
	[438., 433., 36.], [764., 347., 41.], [754., 354., 33.],
	[937., 352., 56.], [959., 358., 41.], [669., 500., 62.],
	[629., 519., 96.], [638., 530., 72.], [874., 530., 61.],
	[1133., 505., 29.], [435., 698., 55.], [349., 752., 75.],
	[806., 814., 76.]
]
const MOUSSE := Color("fbffff")
var secondes := 0.
var profils: Array[PackedVector2Array] = []


func _ready() -> void:
	# Une forme pleine par ride. Les extrémités translucides ne se superposent pas.
	for ride in RIDES:
		var points := PackedVector2Array()
		for sens in [1., -1.]:
			for i in 11:
				var a := PI * (i / 10. - .5)
				var x: float = ride[2] * .5 - 8. + 8. * cos(a)
				points.push_back(Vector2(x, 4.85 * sin(a)) * sens)
		profils.append(points)


func placer(t: float) -> void:
	secondes = t
	queue_redraw()


func _draw() -> void:
	for i in RIDES.size():
		var ride: Array = RIDES[i]
		var phase := i * 1.37 + secondes * 1.65
		var taille := 1. + .085 * sin(phase)
		var eclat := Color("61fff2") if i < 10 else Color("94ffff")
		eclat.a = .81 + .15 * cos(phase + .3)
		var centre := Vector2(ride[0], ride[1])
		centre.x += 3.2 * (sin(phase * .68) - sin(i * 1.37 * .68))
		draw_set_transform(centre, 0., Vector2(taille, 1.))
		draw_colored_polygon(profils[i], eclat)
	draw_set_transform(Vector2.ZERO)
	# Accélérer les rubans en passant le bord, les perdre dans l'écume.
	for i in 5:
		var t := fposmod(secondes * 1.05 + .37 * i, 1.)
		var x := 835. + i * 11.84
		var y := 665. + 102. * t * t
		var clarte := sin(t * PI)
		draw_line(Vector2(x, y), Vector2(x, minf(y + 7. + t * 21., 773.)),
				Color(MOUSSE, .61 * clarte), 2.5, true)
	for i in 6:
		var x := 826. + i * 12.6
		var t := secondes * 5.13 + i * 1.97
		var y := 779. - sin(t) * 2.9
		draw_circle(Vector2(x, y), 10.1 + 1.85 * cos(t), MOUSSE, true, -1., true)
	for i in 3:
		var t := fposmod(i * .331 + secondes * 1.38, 1.)
		var p := Vector2(829. + 27. * i + t * (i - 1) * 12., 777. - 16. * sin(t * PI))
		draw_circle(p, 2.8 * sin(t * PI), MOUSSE, true, -1., true)
