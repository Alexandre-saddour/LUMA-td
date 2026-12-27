extends Node2D
## Les traînées restent entre la lèvre et l'écume. Les oscillations
## de la lumière ne déplacent ni la ligne de rive ni les glaçons.
var secondes := 0.
var carte: Dictionary


func installer(plan: Dictionary, _ile: Node2D) -> void:
	carte = plan


func placer(t: float) -> void:
	secondes = t
	queue_redraw()


func _draw() -> void:
	var j := 0
	for p in carte.get("reflets", []):
		var phase := secondes * 2.2 + j * 2.65
		var couleur := Color("fbffff") if carte.has("chutes") or carte.titre == "L’œil" else Color("fff3a6")
		couleur.a = .57 + .39 * sin(phase)
		var a := Vector2(p[0] + 4. * sin(phase),p[1])
		var demi := Vector2(p[2] * (.6+.28*cos(phase)),0)
		draw_line(a-demi, a+demi,couleur,1.35,true)
		draw_line(a-demi*.35-Vector2(3,3), a+demi*.35-Vector2(3,3),couleur,.8,true)
		j += 1
	for p in carte.get("chutes", []):
		for i in (21 if p[3] > 30 else 11):
			var t := fposmod(secondes * (.56 + .09 * (i%5)) + i * .398, 1.)
			var x: float = p[0] + p[3] * .4 * sin(13.71*i)
			var pos := Vector2(x,lerpf(p[1],p[2],t*t))
			draw_line(pos,pos+Vector2(0,minf(p[2]-pos.y,3.+16.*t)),
					Color(1.,1.,1.,.86*sin(t*PI)),1.6,true)
	for p in carte.get("neige", []):
		for i in 12:
			var t := fposmod(secondes*(.16+.017*(i%4))+.271*i,1.)
			var pos := Vector2(p[0] + 27.*sin(i*8.15)+5.*sin(t*5.),p[1] + 58.*(t-.5))
			draw_circle(pos,.62+.35*(i%3), Color(1.,1.,1.,.9*sin(PI*t)),true,-1.,true)
