extends Node2D
var secondes := 0.
var carte: Dictionary
var mobiles: Array[Node2D] = []
var roue: Node2D
var eclats: Node2D


func installer(plan: Dictionary, ile: Node2D) -> void:
	carte = plan
	if plan.has("lumieres"):
		eclats = Node2D.new()
		eclats.draw.connect(_lumiere)
		ile.get_node("Details").add_child(eclats)
	if plan.has("roue"):
		var ancre: Array = plan.roue
		var support := Node2D.new()
		add_child(support)
		support.position = Vector2(ancre[0],ancre[1])
		support.scale = Vector2(.84,1.) * (ancre[2]/57.)
		roue = Node2D.new()
		support.add_child(roue)
		ile._calque(roue, "roue")
	for p in plan.get("carillons", plan.get("lampions", [])):
		var n := Node2D.new()
		add_child(n)
		n.scale = Vector2.ONE * float(p[2])
		var carillon := plan.has("carillons")
		n.position = Vector2(p[0],p[1] - (47*p[2] if carillon else 0))
		var toile: Sprite2D = ile._calque(n, "carillon" if carillon else "lampion")
		if carillon:
			n.z_index = 1
			toile.position.y += 47.
		mobiles.append(n)


func placer(t: float) -> void:
	secondes = t
	if eclats:
		eclats.queue_redraw()
	if roue:
		roue.rotation = t * .32
	for i in mobiles.size():
		var a := t * 1.24 + i * 1.9
		if carte.has("lampions"):
			var p: Array = carte.lampions[i]
			mobiles[i].position = Vector2(p[0]+3.*sin(a),p[1]-6.*sin(a*.55))
			mobiles[i].rotation = sin(a)*.09
		else:
			mobiles[i].rotation = sin(t*1.77 + i*.59)*.1
	queue_redraw()


func _draw() -> void:
	for p in carte.get("reflets", []):
		var a: float = secondes*2.2+p[0]
		var point := Vector2(p[0]+sin(a)*6.,p[1])
		var barre := Vector2(9.+cos(a)*6.,0)
		draw_line(point-barre,point+barre, Color(1.,.92,.58,.7+.27*sin(a)),1.6,true)
	for p in carte.get("petales", []):
		var a: float = secondes*.87+p[0]
		var point := Vector2(p[0]+sin(a)*8.,p[1]+cos(a)*5.)
		draw_set_transform(point,.6*sin(a*1.4),Vector2(1.7,.76))
		draw_circle(Vector2.ZERO,3.,Color("ffb0ac"),true,-1.,true)
	draw_set_transform(Vector2.ZERO)
	for p in carte.get("chutes", []):
		for i in (27 if p[3] > 45 else 4):
			var t := fposmod(secondes * (.77 + .08 * (i%5)) + i * .398, 1.)
			var pos := Vector2(p[0]+p[3]*.4*sin(i*3.35),lerpf(p[1],p[2],t*t))
			draw_line(pos,pos+Vector2(0,minf(p[2]-pos.y,4.+10.*t)),Color(1.,1.,1.,.68*sin(t*PI)),1.5,true)
	for p in carte.get("carpes", []):
		for j in 2:
			var a := secondes*.56+j*PI+.54
			var centre := Vector2(p[0]+p[2]*cos(a),p[1]+p[3]*sin(a))
			draw_set_transform(centre,Vector2(-p[2]*sin(a),p[3]*cos(a)).angle())
			_carpe(a, j)
	draw_set_transform(Vector2.ZERO)


func _carpe(phase: float, variante: int) -> void:
	var ivoire := Color("fff0da")
	var corail := Color("fc684e")
	var nage := sin(secondes * 5.2 + phase)
	var queue := Vector2(-11, 3 + nage * 2)
	var bout := queue + Vector2(-10, 4 + nage * 3)
	draw_colored_polygon(PackedVector2Array([queue, bout + Vector2(3, 5),
			bout + Vector2(3, 0), bout - Vector2(0, 3)]), ivoire)
	for sens in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([Vector2(6, 0),
				Vector2(-4 + nage, 9 * sens), Vector2(-3, 0)]), Color("ffcdad"))
	var dos := PackedVector2Array([queue, Vector2(-4, -3), Vector2(3, -6),
			Vector2(9, -5), Vector2(13, -2), Vector2(14, 2), Vector2(9, 5),
			Vector2(3, 5), Vector2(-6, 4)])
	draw_colored_polygon(dos, ivoire)
	draw_circle(Vector2(7, 0), 3.7, corail, true, -1, true)
	draw_circle(Vector2(0, variante * 2 - 1), 2.8, corail, true, -1, true)
	draw_circle(Vector2(-5, 1), 1.7, corail, true, -1, true)
	draw_circle(Vector2(11, -1.7), 1., Color("102447"), true, -1, true)


func _lumiere() -> void:
	for p in carte.lumieres:
		for i in range(14,0,-1):
			var alpha := .048+.027*cos(secondes*2.4+i*.06)
			eclats.draw_circle(Vector2(p[0],p[1]),p[2]*i*.113,Color(1.,.83,.32,alpha),true,-1.,true)
