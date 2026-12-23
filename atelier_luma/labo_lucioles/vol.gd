extends Node2D
## Le déplacement reste à l'intérieur d'une petite zone de vol libre.
## Les ailes pivotent à la base sans déplacer la tête et l'abdomen.
const HALO := preload("calques/halo.png")
const BLANC := Color("fbfff6")
const OR := Color("ffdf16")
var lucioles: Array
var spores: Array
var secondes := 0.


func installer(plan: Dictionary) -> void:
	lucioles = plan.lucioles
	spores = plan.get("sporulation", [])


func placer(t: float) -> void:
	secondes = t
	queue_redraw()


func _draw() -> void:
	for i in lucioles.size():
		var p: Array = lucioles[i]
		var phase := i * 2.372
		var t := secondes * (1. + .17*cos(phase))
		var delta := Vector2(4.2*sin(1.43*t+phase)+2.*cos(t*.81),
				2.3*cos(2.6*t+phase)+1.4*sin(1.2*t))
		_luciole(Vector2(p[0],p[1])+delta, p[2], t, phase)
	for i in spores.size():
		var p: Array = spores[i]
		var u := fposmod(secondes * (.21 + .07*sin(i*1.52)) + .74*i, 1.)
		var point := Vector2(p[0]+4.*sin(4.7*u+i),p[1]+13.-u*28.)
		var r := (3.4 if i < 4 else 1.65) * sin(PI*u)
		if r < .05:
			continue
		draw_set_transform(point,0.,Vector2.ONE*r)
		draw_texture_rect(HALO,Rect2(-6,-6,12,12),false)
		draw_circle(Vector2.ZERO,1.,Color("ffea7a"),true,-1.,true)
	draw_set_transform(Vector2.ZERO)


func _luciole(point: Vector2, taille: float, t: float, phase: float) -> void:
	var direction := signf(taille)
	var e := absf(taille)
	var intensite := .5 + .5*sin(3.21*t + phase)
	var angle := .12*sin(t*2.85+phase)
	var k := .62 + .25*intensite
	draw_set_transform(point, 0., Vector2.ONE * (e*k))
	draw_texture_rect(HALO,Rect2(-30,-30,60,60),false,Color(BLANC,.85))
	draw_texture_rect(HALO,Rect2(-14,-14,28,28),false)
	var corps := Transform2D(angle*direction,Vector2(taille,e),0.,point)
	var pivot := corps*Vector2(-2.2,-4.7)
	var battement := sin(t*31.4+phase)
	for j in 2:
		var ouverture := (.18 + .21*battement) if j == 0 else (1.02 - .29*battement)
		var a := direction * (angle + ouverture)
		var centre := pivot+Vector2.UP.rotated(a)*(6.6*e)
		draw_set_transform(centre,a,Vector2(3.45+.47*battement,7.54)*e*.08)
		draw_circle(Vector2.ZERO,12.5,Color("9bfff2e4") if j == 0 else Color("dbfff9eb"),true,-1.,true)
		draw_arc(Vector2.ZERO,10.5,3.8,5.3,9,Color(BLANC,.78),1.37,true)
	draw_set_transform_matrix(corps)
	draw_circle(Vector2.ZERO,5.7,OR,true,-1.,true)
	draw_circle(Vector2(.7,-.48),2.6+1.4*intensite,Color("ffffbc"),true,-1.,true)
	draw_circle(Vector2(-4.9,-5.7),4.15,Color("0a196a"),true,-1.,true)
	draw_circle(Vector2(-6.3,-6.5),1.51,BLANC,true,-1.,true)
	draw_circle(Vector2(-2.84,-5.6),.85,BLANC,true,-1.,true)
	draw_set_transform(Vector2.ZERO)
