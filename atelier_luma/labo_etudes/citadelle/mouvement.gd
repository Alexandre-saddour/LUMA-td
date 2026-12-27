extends Node2D
const Rouages := preload("res://atelier_luma/commun/rouages.gd")
var secondes := 0.
var carte: Dictionary
var acier: Rouages


func installer(plan: Dictionary, ile: Node2D) -> void:
	carte = plan
	if plan.has("engrenages"):
		acier = Rouages.new()
		acier.en_pause = true
		add_child(acier)
		var disque: Texture2D = load(ile._dossier + "disque.png")
		for p in plan.engrenages:
			var devant: bool = p[2] > 100.
			var centre := Vector2(p[0],p[1])
			var cadre: Sprite2D = ile._calque(acier, "froid" if devant else "chaud")
			if devant:
				cadre.z_index = 1
			var rayon: float = p[2]
			cadre.scale *= rayon/64.
			cadre.position = centre - Vector2.ONE * (rayon*68./64.)
			acier.ajouter(cadre,disque,rayon*2.046875,centre,1.,2.,Color("ffd371"),23.,p[3]*60./TAU)


func placer(t: float) -> void:
	secondes = t
	if acier:
		acier.placer(t)
	queue_redraw()


func _draw() -> void:
	for p in carte.get("lave", []):
		for i in 12:
			var a := fposmod(secondes * (.71 + .07 * (i%5)) + i * .394, 1.)
			var pos := Vector2(p[0]+p[3]*.4*sin(i*3.35),lerpf(p[1],p[2],a*a))
			draw_line(pos,pos+Vector2(0,minf(p[2]-pos.y,4.+10.*a)),Color(1.,.96,.28,.7*sin(a*PI)),1.6,true)
	for p in carte.get("braises", []):
		for i in 28:
			var a := fposmod(secondes*(.24+.052*(i%4))+.271*i,1.)
			var pos := Vector2(p[0] + p[2]*sin(i*8.15)+3.*sin(a*5.),p[1]+p[3]*(.5-a))
			draw_circle(pos, .71+i%3*.38,Color(1.,.72,.16,.9*sin(PI*a)),true,-1.,true)
			draw_circle(pos, 4.,Color(1.,.48,.06,.12*sin(PI*a)),true,-1.,true)
	for p in carte.get("gouttes", []):
		var pos := Vector2(p[0],p[1])
		for i in 10:
			draw_circle(pos,p[2]*(.7+i*.2),Color(1.,.58,.1,.036+.024*sin(secondes*2.8+pos.x)))
	for p in carte.get("flammes", []):
		var pos := Vector2(p[0],p[1]-5.)
		for i in 3:
			var a := i*1.1 + secondes*3.8
			var r: float = (1.-.24*i)*p[2]
			draw_set_transform(pos,0.,Vector2(r,r))
			var flamme := PackedVector2Array()
			for j in 35:
				var t := j*TAU/35.
				var z := (1.-cos(t))*.5
				flamme.append(Vector2(sin(t)*(1.-.71*z)+.27*sin(a+z*6.)*z,-z*(2.2+.49*cos(a*1.5))))
			draw_colored_polygon(flamme,Color("ff7c00").lerp(Color("fff970"),.5*i))
	draw_set_transform(Vector2.ZERO)
	if carte.has("sable"):
		var p: Array = carte.sable
		var point := Vector2(p[0],p[1])
		draw_line(point,Vector2(p[0],p[2]),Color("ffcb36"),1.2,true)
		for i in 12:
			var a := fposmod(i*.163 + secondes*1.3,1.)
			draw_circle(point+Vector2(.6*sin(i),a*a*(p[2]-p[1])),1.,Color("fff57a"))
	if carte.has("helice"):
		var p: Array = carte.helice
		var centre := Vector2(p[0],p[1])
		var axe := Vector2(cos(secondes*3.4)*4.,sin(secondes*3.4)*14.)
		draw_line(centre-axe,centre+axe,Color("ffac2d"),5.,true)
		draw_circle(centre,4.,Color("932f2b"),true,-1.,true)
