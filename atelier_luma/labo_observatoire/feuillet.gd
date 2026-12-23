extends Node2D
## La page est attachée à la reliure, entre les deux mains du lecteur.
const PERIODE := 7.6
const DUREE := 1.2
var progression := 0.


func placer(t: float) -> void:
	var p := clampf((fposmod(t, PERIODE) - 3.) / DUREE, 0., 1.)
	visible = p > 0. and p < 1.
	if visible:
		progression = smoothstep(0., 1., p)
		queue_redraw()


func _draw() -> void:
	var angle := progression * PI
	var racine := Vector2(-16., -35.)
	var ouverture := cos(angle)
	var levee := sin(angle)
	var largeur := 18. + ouverture * 3.
	var couleur := Color("fff3c9").lerp(Color("ffd394"), .42 * (1. - ouverture))
	# Les deux bords changent de pente quand le papier repasse à gauche.
	var bord := Vector2(largeur * ouverture, -5. - levee * 11.)
	var milieu := racine + bord * .5 - Vector2(0., 2.1)
	var haut := PackedVector2Array([racine, milieu, racine + bord])
	var epaisseur := Vector2(0., 7. * levee)
	if absf(ouverture) > .012 and levee > .02:
		var points := haut.duplicate()
		for i in [2, 1, 0]:
			points.append(haut[i] + epaisseur)
		draw_colored_polygon(points, couleur)
	draw_polyline(haut, Color(Color("fffce8"), levee), 1.45, true)
