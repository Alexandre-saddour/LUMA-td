extends Node2D
## Les coordonnées et les phases sont déterministes pour le comparateur.
const ECLAT := preload("calques/eclat.png")
const HALO := preload("calques/poussiere.png")
const PIERRE := preload("calques/pierre.png")
const SOLEIL := Color("ffe97b")
const CREME := Color("fff7cf")
var secondes := 0.
var carte: Dictionary
var fleurs: Array[Node2D] = []


func installer(plan: Dictionary) -> void:
	carte = plan


func placer(t: float) -> void:
	secondes = t
	for i in fleurs.size():
		var a: float = carte.fleurs[i][2]
		fleurs[i].rotation = a + .055*sin(1.48*t+i) + .018*sin(3.14*t+i)
	queue_redraw()


func _draw() -> void:
	for p in carte.get("sable", []):
		_sable(p[0], p[1], p[2], p[3])
	for p in carte.get("vent", []):
		_vent(p[0], p[1], p[2], p[3])
	for p in carte.get("pierres", []):
		var centre := Vector2(p[0], p[1] + 4.2*sin(1.13*secondes + p[0]))
		var k: float = p[2]
		draw_texture_rect(PIERRE, Rect2(centre-Vector2(17,16)*k, Vector2(34,37)*k), false)
	for p in carte.get("filets", []):
		_filet(p[0], p[1], p[2], p[3])
	var i := 0
	for p in carte.get("eclats", []):
		var dore: bool = p[1] < 620.
		var t := 1.91*secondes + 1.27*i
		var taille := Vector2(p[2]*(.91+.1*sin(t)),clampf(p[2]*.084,2.,10.))
		var centre := Vector2(p[0]+4.2*sin(t*.71),p[1]+.84*sin(t))
		var teinte := SOLEIL if dore else CREME
		if dore:
			var rayon := Vector2(taille.x*.97,16.)
			draw_texture_rect(HALO, Rect2(centre-rayon,2.*rayon),false,Color(Color.WHITE,.28))
		draw_texture_rect(ECLAT, Rect2(centre-taille*.5,taille),false,Color(teinte,.89+.11*cos(t)))
		i += 1


func _sable(x: float, y: float, bas: float, l: float) -> void:
	# La vitesse verticale augmente entre la lèvre et le nuage de sable.
	for i in 37:
		var u := fposmod(secondes * (.75+.07*sin(i))+.618*i,1.)
		var dx := .415*l*sin(45.33*i)
		var point := Vector2(x+dx,lerpf(y,bas,.37*u+.63*u*u))
		var long := (7.+5.*cos(i*13.8))*(.7+u)
		draw_line(point,point+Vector2(0,long),Color(CREME,.48*sin(PI*u)),1.6,true)
	for i in 21:
		var u := fposmod(secondes*.81+.472*i,1.)
		var point := Vector2(x+l*(.44+u*.88)*sin(i*35.),bas-18.-u*(56.+17.*cos(i)))
		draw_circle(point,1.+1.68*sin(PI*u),Color(SOLEIL,.9*sin(PI*u)),true,-1.,true)


func _vent(x: float, y: float, l: float, phase: float) -> void:
	for j in 3:
		var ligne := PackedVector2Array()
		var tons := PackedColorArray()
		for i in 43:
			var u := i / 42.
			var dy := _souffle(u,phase,j)
			ligne.append(Vector2(x+u*l,y+dy))
			tons.append(Color(Color("ffad63"),.54*sin(PI*u)/(1.+j)))
		draw_polyline_colors(ligne,tons,5.-j,true)
	for i in 25:
		var u := fposmod(secondes*.34+phase+i*.391,1.)
		var point := Vector2(x+l*u,y+_souffle(u,phase,1)+5.*sin(4.1*i))
		draw_circle(point,.9+.87*sin(i*.88),Color(SOLEIL,.88*sin(PI*u)),true,-1.,true)


func _souffle(u: float, phase: float, j: int) -> float:
	var a := 16.*u+j*.52+phase-2.56*secondes
	return -27.*sin(2.33*u)+u*(5.*sin(a)-4.*j+3.*cos(a*.58))


func _filet(x: float, y: float, bas: float, l: float) -> void:
	# La lame se resserre en quittant le bord et se fond dans l’eau du dessous.
	var points := PackedVector2Array()
	var tons := PackedColorArray()
	for i in 13:
		var u := i/12.
		var d := .5*l*(.66+1.93*exp(-16.*u))
		points.append(Vector2(x-d,lerpf(y,bas,u)))
		points.insert(0,Vector2(x+d,lerpf(y,bas,u)))
		var couleur := CREME.lerp(Color("51edda"),u)
		tons.append(couleur)
		tons.insert(0,couleur)
	draw_polygon(points,tons)
	for i in 4:
		var u := fposmod(secondes*1.67+i*.269,1.)
		var point := Vector2(x+sin(i*1.84)*2.,lerpf(y+2.,bas-10.,u*u))
		draw_line(point,point+Vector2(0,10.),Color(Color.WHITE,.89*sin(PI*u)),1.8,true)
	var r := fposmod(secondes*1.37,1.)
	draw_texture_rect(ECLAT,Rect2(x-8.-14.*r,bas-2.,16.+28.*r,4.),false,Color(CREME,1.-r))
	draw_texture_rect(HALO,Rect2(x-11.,bas,22.,32.),false,Color("3efaff7a"))
