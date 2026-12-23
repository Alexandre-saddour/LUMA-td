extends Node2D
## L'eau conserve son lit précalculé. Seuls les reflets, les filets et l'écume
## sont tracés à chaque image, dans le même repère que les berges.
const ECUME := Color("efffff")
const OR := Color("ffe13b")
const HALO := preload("calques/halo.png")
var chutes: Array
var reflets: Array
var ondes: Array
var miroitements: Array
var secondes := 0.
var sous_lucioles := true


func installer(plan: Dictionary) -> void:
	chutes = plan.get("chutes", [])
	reflets = plan.get("reflets", [])
	miroitements = plan.get("miroitements", [])
	ondes = plan.get("ondes", [])


func placer(t: float) -> void:
	secondes = t
	if not (chutes.is_empty() and reflets.is_empty() and ondes.is_empty() and miroitements.is_empty()):
		queue_redraw()


func _draw() -> void:
	for r in reflets:
		_reflet(r[0],r[1],r[2],r[3])
	if sous_lucioles:
		for r in miroitements:
			_reflet(r[0],r[1],r[2],r[3])
	for o in ondes if sous_lucioles else []:
		var x: float = o[0]
		var y: float = o[1]
		var phase := secondes * .49 + x*.046
		draw_texture_rect(HALO,Rect2(x-30,y-5,60,44),false,Color(ECUME,.28))
		draw_set_transform(Vector2(x,y),0.,Vector2(1.,.207))
		for i in 2:
			var u := fposmod(phase+i*.5,1.)
			var rayon: float = o[2]*(.19+.93*u)
			draw_arc(Vector2.ZERO,rayon,0.,TAU,55,Color(OR,.89*sin(u*PI)),3.9,true)
		draw_set_transform(Vector2.ZERO)
		draw_circle(Vector2(x,y+17),.82,OR)
		draw_set_transform(Vector2(x,y+18),0.,Vector2(o[2]*.34,1.44))
		draw_circle(Vector2.ZERO,1.,OR)
		draw_set_transform(Vector2.ZERO)
	for c in chutes:
		_couler(c[0],c[1],c[2],c[3])


func _reflet(x: float, y: float, largeur: float, hauteur: float) -> void:
	var n := maxi(2,roundi(hauteur/7.))
	for i in n:
		var u := i/float(n)
		var a := i*1.78 + x
		var t := secondes*2.35 + a
		var centre := Vector2(x+largeur*(.15*cos(a)+.045*sin(t)),y+u*hauteur+sin(t*.72))
		var e := largeur*(1.-u*.73)*(.41+.12*cos(t))
		draw_set_transform(centre,0.,Vector2(e,1.53+.42*sin(t))*.05)
		draw_circle(Vector2.ZERO,20.,Color(OR,.9+.09*cos(t)))
	draw_set_transform(Vector2.ZERO)


func _couler(x: float, haut: float, pied: float, largeur: float) -> void:
	var k := clampf(largeur/45.,.38,1.2)
	# L'écoulement reste visible au déversoir quand le trait a atteint le bassin.
	for j in 2:
		var phase := secondes*5.79+x+j*2.7
		var sommet := Vector2(x+largeur*(.21 if j==0 else -.26),haut-7.)
		draw_line(sommet,sommet+Vector2(0.,11.+5.*cos(phase)),Color(ECUME,.51+.38*sin(phase)),1.6,true)
	for i in (5 if largeur>12. else 1):
		var t := fposmod(.37*i + secondes*1.32,1.)
		var u := x+largeur*(.19*i-.38)
		var y := lerpf(haut-6.,pied-3.,t*t)
		draw_line(Vector2(u,y),Vector2(u,minf(y+4.+t*22.,pied)),Color(ECUME,sin(PI*t)*.78),k*2.4,true)
	for j in 2:
		var indice := fposmod(.8*secondes+j*.5,1.)
		draw_set_transform(Vector2(x,pied+4.*k),0.,Vector2(1.,.145))
		draw_arc(Vector2.ZERO,largeur*(.71+.62*indice),.18,2.95,39,
				Color(ECUME,.68*sin(PI*indice)),6.*k,true)
	draw_set_transform(Vector2(x,pied+1.),0.,Vector2(42.*k,5.6*k))
	draw_circle(Vector2.ZERO,1.,ECUME)
	draw_set_transform(Vector2.ZERO)
	for i in 7:
		var phase := secondes*4.85+i*1.79
		var point := Vector2(x+(i-3.)*10.*k,pied-(2.5+2.6*sin(phase))*k)
		draw_circle(point,(8.8+1.6*cos(phase))*k,Color("d8fbff"),true,-1.,true)
		draw_circle(point+Vector2(0.,2.2)*k,(7.7+1.4*cos(phase))*k,ECUME,true,-1.,true)
	for i in 5:
		var u := fposmod(.61*i + 1.21*secondes,1.)
		var position_goutte := Vector2(x+(i-2.)*(12.+10.*u)*k,pied-k*89.*u*(1.-u))
		draw_circle(position_goutte,2.75*k*sin(PI*u),ECUME,true,-1.,true)
