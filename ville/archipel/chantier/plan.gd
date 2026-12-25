extends "res://ville/archipel/chantier/finales.gd"

const PROJECTION := preload("res://ville/archipel/chantier/projection.gdshader")
var schema: Image


func preparer() -> void:
	schema = Image.new()
	schema.load_svg_from_string(PACK.svg[cle], 640. / PACK.plan.assets[cle].width)
	schema.fix_alpha_edges()


func installer(planete: Texture2D) -> void:
	super.installer(planete)
	ambiance = Color("020732")
	filtre.shader = PROJECTION
	filtre.set_shader_parameter("plan", ImageTexture.create_from_image(schema))
	filtre.set_shader_parameter("haut", limites.position.y)
	schema = null


func assembler() -> void:
	var t := temps
	temps = minf(t, (t - .275) * 1.40)
	super.assembler()
	temps = t


func derriere() -> void:
	_lueur(
		limites.get_center(), 145, Color("1aa9ff", .52 * smoothstep(0, .23, temps) * (1. - smoothstep(.61, 1.17, temps)))
	)
	_cotes(temps)


func acteurs() -> void:
	_plan(temps)


func _cotes(t: float):
	var a := smoothstep(.02, .18, t) * (1. - smoothstep(.68, .90, t))
	if a <= 0:
		return
	var zone := limites.grow(8 + 12 * (1. - a))
	var c := Color(CIEL, .90 * a)
	for i in 4:
		var b := zone.get_center() + Vector2(-1 if i % 2 else 1, -1 if i / 2 else 1) * zone.size * .5
		for n in [Vector2.RIGHT, Vector2.DOWN]:
			var sens: float = sign((zone.get_center() - b).dot(n))
			_canvas.draw_line(b - n * 7., b + n * 7., c, 1.30, true)
			for j in 7:
				var p: Vector2 = b + n * sens * (10. + 10. * j)
				_canvas.draw_line(p, p + n * sens * 5., Color(c, c.a * .65), .62, true)


func _plan(t: float):
	var u := smoothstep(.0, .208, t)
	if t < .34:
		var y := lerpf(205., limites.position.y - 10., u)
		var a := smoothstep(0., .04, t) * (1. - smoothstep(.20, .29, t))
		var l := Vector2(limites.position.x - 12, y)
		var d := Vector2(limites.end.x + 12, y)
		_canvas.draw_line(l, d, Color(CIEL, .26 * a), 6., true)
		_canvas.draw_line(l, d, Color(CIEL, a), 2.1, true)
		_canvas.draw_line(l, d, Color(Color.WHITE, a), .75, true)
		for p in [l, d]:
			_eclat(p, 9. * a, CIEL)
	for j in 3:
		var phase := clampf((t - .97 - j * .103) / .39, 0., 1.)
		var p: Vector2 = limites.position + limites.size * [Vector2(.08, .57), Vector2(.45, .17), Vector2(.90, .37)][j]
		p.x += variation * 6.
		_eclat(p, (10. + (j % 2) * 5.) * sin(PI * phase), OR, phase * .6)
