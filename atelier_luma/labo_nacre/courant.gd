extends Node2D
## La surface et les rives sont précalculées. Seuls les filets du courant,
## l'écume et les rides passent par le dessin animé de Godot.
const BLANC := Color("fbffff")
const EAU := Color("b0ffff")
var en_pause := false
var secondes := 0.


func placer(temps: float) -> void:
	secondes = temps
	queue_redraw()


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)


func _filet(a: Vector2, b: Vector2, c: Vector2, d: Vector2, phase: float, largeur: float) -> void:
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()
	var t := fposmod(secondes * .33 + phase, 1.)
	for i in 25:
		var u := float(i) / 24.
		points.append(a.bezier_interpolate(b, c, d, u))
		var poids := smoothstep(.49, 0., absf(wrapf(u - t, -.5, .5)))
		couleurs.append(Color(EAU, sin(u * PI) * (.15 + poids * .51)))
	draw_polyline_colors(points, couleurs, largeur, true)


func _ride(x: float, y: float, a: float, b: float, debut: float, fin: float, phase: float) -> void:
	var t := sin(phase + 2. * secondes)
	var points := PackedVector2Array()
	for i in 17:
		var angle := lerpf(debut, fin, i / 16.)
		points.append(Vector2(x + (a + t * 3.) * cos(angle), y + (b + t * .83) * sin(angle)))
	var teinte := Color(BLANC, .91 + .09 * t)
	draw_polyline(points, teinte, 3.6, true)
	draw_circle(points[0], 1.8, teinte, true, -1., true)
	draw_circle(points[-1], 1.8, teinte, true, -1., true)


func _draw() -> void:
	# La chaussée passe au-dessus du courant. Il continue à couler quand
	# on masque la piste pour examiner le lit de la rivière.
	_filet(Vector2(792,158), Vector2(854,161), Vector2(895,174), Vector2(860,189), .28, 2.4)
	_filet(Vector2(860,189), Vector2(834,199), Vector2(798,212), Vector2(834,233), .48, 3.)
	_filet(Vector2(901,326), Vector2(959,345), Vector2(1006,365), Vector2(923,403), .39, 2.6)
	_filet(Vector2(904,409), Vector2(877,418), Vector2(790,469), Vector2(832,501), .69, 5.)
	_filet(Vector2(852,431), Vector2(815,454), Vector2(793,474), Vector2(814,496), .14, 3.)
	_filet(Vector2(845,507), Vector2(873,521), Vector2(883,542), Vector2(872,567), .69, 4.)
	# Le courant accélère en quittant la lèvre, puis disparaît dans l'écume.
	for i in 4:
		var t := fposmod(secondes * 1.14 + i * .29, 1.)
		var y := 665. + 76. * t * t
		var x := 784. + i * 19.5
		var intensite := .62 * sin(t * PI)
		draw_line(Vector2(x, y), Vector2(x, minf(y + 5. + 14. * t, 747.)), Color(EAU, intensite), 2.6, true)
	for i in 6:
		var t := fposmod(secondes * 1.42 + i * .63, 1.)
		draw_circle(Vector2(780. + 14.5 * i, 746. - sin(t * PI) * 4.), 5.7 + 1.7 * t, BLANC, true, -1., true)
	_ride(824, 757, 78., 17., 1.6, 3.14, 1.4)
	_ride(997, 751, 104., 15., 1.76, 3.19, 3.)
	_ride(711, 780, 82., 15., 1.73, 3.99, 2.8)
	_ride(744, 787, 65., 12., 1.2, 1.8, 1.9)
	_ride(853, 805, 47., 8., 1.87, 3.18, 5.)
