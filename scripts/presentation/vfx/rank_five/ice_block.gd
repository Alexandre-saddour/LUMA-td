extends Node2D
## Le corps de la créature reste visible derrière la face transparente.
## Tout est exprimé dans un cadre de 100 × 100, pieds à l'origine.
const NEIGE := Color("efffff")
const GIVRE := Color("89f7ff")
const BLEU := Color("3899fa")
const OMBRE := Color("275bcc")
const BRIS := .24

var _age := 0.0
var _reste := 0.0
var _alpha := 0.0

func afficher(temps: float, marques: Dictionary, taille: Vector2, saut: float) -> void:
	_reste = marques.get("ice_until", -INF) - temps
	visible = _reste > -BRIS
	if not visible:
		return
	_age = temps - marques.ice_start
	position = Vector2(0, -saut)
	scale = taille / 100.0
	queue_redraw()

func _face(points: PackedVector2Array, couleur: Color, force: float) -> void:
	draw_colored_polygon(points, Color(couleur, force * _alpha))

func _reflet(p: Vector2, r: float) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + Vector2.from_angle(PI * .25 * i) * (r * .26 if i % 2 else r))
	_face(points, NEIGE, 1.0)

func _draw() -> void:
	_alpha = 1.0
	var ouverture := clampf(1.0 - _age / .105, 0.0, 1.0)
	var fin := 1 - smoothstep(0.0, .13, _reste)
	if _reste > 0.0:
		# La glace monte depuis le sol, puis se fissure avant de céder.
		draw_set_transform(Vector2.ZERO, 0, Vector2(1 + .09 * ouverture, 1 - .78 * ouverture * ouverture))
		_alpha = 1.0 - .38 * fin
		_bloc()
		draw_set_transform(Vector2.ZERO)
	if _reste < .075:
		_eclats(clampf((.075 - _reste) / (.075 + BRIS), 0.0, 1.0))

func _bloc() -> void:
	var a := Vector2(-48, -78)
	var b := Vector2(-20, -94)
	var c := Vector2(42, -89)
	var d := Vector2(50, -81)
	var e := Vector2(48, -9)
	var f := Vector2(19, 9)
	var g := Vector2(-40, 4)
	var h := Vector2(-47, -3)
	var i := Vector2(21, -71)
	var contour := PackedVector2Array([a, b, c, d, e, f, g, h, a])
	draw_polyline(contour, Color(OMBRE, _alpha * .75), 6.0, true)
	_face([a, i, f, g, h], Color("64ccff"), .30)
	_face([i, d, e, f], Color("3884ed"), .58)
	_face([a, b, c, d, i], Color("80eaff"), .86)
	# Biseaux et facettes du fond.
	_face([a, b, c, i], NEIGE, .34)
	_face([a, Vector2(-40, -70), Vector2(-41, -10), h], GIVRE, .67)
	_face([h, Vector2(-35, -13), Vector2(12, -9), f, g], BLEU, .68)
	_face([g, Vector2(-18, -5), f], GIVRE, .63)
	_face([e, f, Vector2(23, -10), Vector2(44, -33)], BLEU, .81)
	_face([d, e, Vector2(41, -29)], GIVRE, .73)
	_face([i, Vector2(42, -66), Vector2(23, -22)], NEIGE, .37)
	_face([a, i, Vector2(11, -63), Vector2(-38, -70)], GIVRE, .37)
	# Deux reflets obliques passent de la face avant à la face droite.
	_face([Vector2(-45, -49), Vector2(-23, -73), Vector2(-12, -72), Vector2(-45, -35)], NEIGE, .46)
	_face([Vector2(-45, -29), Vector2(-7, -71), Vector2(-3, -71), Vector2(-45, -23)], NEIGE, .48)
	_face([Vector2(-13, 0), Vector2(18, -33), Vector2(18, -21), Vector2(-3, 1)], NEIGE, .24)
	_face([Vector2(23, -52), Vector2(47, -76), Vector2(46, -61), Vector2(23, -39)], GIVRE, .54)
	draw_polyline(contour, Color(GIVRE, _alpha), 2.8, true)
	draw_polyline(PackedVector2Array([a, i, d]), Color(NEIGE, _alpha), 3.5, true)
	draw_line(i, f, Color(GIVRE, .93 * _alpha), 2.7, true)
	# Givre accumulé sur le bord supérieur et fins glaçons.
	_face([a, b, c, Vector2(20, -84), Vector2(-22, -86), Vector2(-34, -76)], NEIGE, .9)
	_face([a, Vector2(-21, -76), Vector2(-27, -72), Vector2(-30, -61),
			Vector2(-33, -72), Vector2(-38, -70), Vector2(-41, -58), Vector2(-44, -72)], NEIGE, .94)
	for p in [Vector2(-36, -21), Vector2(-30, -17), Vector2(31, -23), Vector2(37, -56)]:
		draw_circle(p, 1.7, Color(NEIGE, .81 * _alpha), true, -1, true)
	_reflet(Vector2(39, -87), 8 + 5 * sin(_age * 15))
	_reflet(Vector2(-45, -9), 6 - 4 * sin(_age * 15))
	_reflet(Vector2(21, -45), 4 + 3 * cos(_age * 12))
	if _reste < .18:
		var encre := Color(NEIGE, 1.0 - _reste / .18)
		draw_polyline(PackedVector2Array([a, Vector2(-21, -48), Vector2(-25, -40), Vector2(-8, -24)]), encre, 2, true)
		draw_polyline(PackedVector2Array([e, Vector2(24, -23), Vector2(15, -20), Vector2(10, -34)]), encre, 2, true)

func _eclats(u: float) -> void:
	_alpha = 1.0 - smoothstep(.3, 1.0, u)
	for i in 11:
		var dir := Vector2.from_angle(i * 2.4)
		var p := Vector2(0, -39) + dir * (32 + (31 + i * 4) * u) + Vector2.DOWN * u * (94 * u - 53)
		var r := (1.0 - u * .76) * minf(u * 7.0, 1.0) * (8.0 + i % 3 * 3)
		var x := dir.rotated(u * (i % 5 + 2)) * r
		var y := x.orthogonal() * .5
		_face([p + x, p - y, p - x, p + y], BLEU, 1.0)
		_face([p + x, p + y, p - x], GIVRE, 1.0)
		_reflet(p + x, r * .34)
