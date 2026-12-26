extends RefCounted
## Illustrations des trois exploits. Le dessin occupe 128 unités centrées sur
## l'origine. Les pièces pivotent dans le repère du portrait pendant son vol.
const FX := preload("sparkle.gd")
const PLANET := preload("res://assets/succes/luma.svg")
const SPROUT := preload("res://assets/succes/pousse.svg")
const STAR := preload("res://assets/succes/etoile.svg")
const POM := preload("res://assets/succes/pom.svg")
const SPIRAL := preload("res://assets/succes/spirale.svg")
const UMBRO := preload("res://assets/succes/umbro.svg")
const WING := preload("res://assets/succes/aile.svg")
const FACE := Rect2(-64, -64, 128, 128)


static func draw(c: HudCanvas, id: String, frame: Transform2D, t: float, progress: float) -> bool:
	match id:
		"etoiles_90":
			_orbit(c, frame, t, progress)
		"eliminations_15000":
			_dizzy(c, frame, t, progress)
		"boss_umbro":
			_eclipse(c, frame, t, progress)
		_:
			return false
	c.local_draw_transform(Vector2.ZERO)
	return true


static func _place(c: HudCanvas, frame: Transform2D) -> void:
	c.local_draw_transform(frame.origin, frame.get_rotation(), frame.get_scale())


static func _star(c: HudCanvas, frame: Transform2D, pos: Vector2, r: float, angle: float) -> void:
	if r < .5:
		return
	_place(c, frame.translated_local(pos).rotated_local(angle))
	FX.glow(c, Vector2.ZERO, Vector2.ONE * r * 1.65, Color("ffaf24ad"))
	c.draw_image(STAR, 0, 0, 2. * r)


static func _orbit(c: HudCanvas, frame: Transform2D, t: float, progress: float) -> void:
	var turn := smoothstep(0., .84, progress)
	var angle := .71 + TAU * (turn - 1.) + .06 * sin(t * 3.)
	var orbit := Vector2(59. * cos(angle), 14. * sin(angle)).rotated(-.345) + Vector2(0, 10)
	var spin := PI * (turn - 1.) + .12 * sin(t * 4.)
	var radius := 13. + 4. * sin(angle)
	# Le passage derrière la planète masque naturellement l'étoile lointaine.
	if sin(angle) < 0.:
		_star(c, frame, orbit, radius, spin)
	_place(c, frame)
	c.draw_texture_rect(PLANET, FACE, false)
	var grow := smoothstep(.07, .53, progress)
	if grow > .01:
		var scale := grow + .34 * sin(PI * grow)
		var stem := frame.translated_local(Vector2(-4, -26)).rotated_local(.06 * sin(4. * t))
		_place(c, stem.scaled_local(Vector2.ONE * scale))
		c.draw_texture_rect(SPROUT, Rect2(-28, -37, 60, 40), false)
	if sin(angle) >= 0.:
		_star(c, frame, orbit, radius, spin)
	for i in 2:
		var k := smoothstep(.43 + .19 * i, .75 + .19 * i, progress)
		var pos := Vector2(-48, -22) if i == 0 else Vector2(36, -42)
		var r := (9. + i * 2. + sin(t * 4. + i * 2.)) * (k + .42 * sin(PI * k))
		_star(c, frame, pos, r, .18 - .36 * i)


static func _dizzy(c: HudCanvas, frame: Transform2D, t: float, progress: float) -> void:
	var u := 1. - (1. - progress) ** 3
	var wobble := .5 * sin(progress * TAU * 1.75) * (1. - progress)
	var head := frame.rotated_local(-.26 + wobble + .05 * sin(5. * t))
	_place(c, head)
	c.draw_texture_rect(POM, FACE, false)
	# Des spirales contraires, solidaires des yeux même quand Pom bascule.
	for side: float in [-1., 1.]:
		var eye := head.translated_local(Vector2(side * 18, -2))
		_place(c, eye.rotated_local(side * (u * TAU * 1.8 + t * 2.2)))
		c.draw_image(SPIRAL, 0., 0., 27.)
	# Une paire d'étoiles file au-dessus de ses antennes et ralentit avec lui.
	for i in 2:
		var k := smoothstep(.07 + .08 * i, .34 + .08 * i, progress)
		if k <= .01:
			continue
		var a := PI * i + .18 + TAU * (u - 1.) + .09 * sin(t * 4.)
		var pts := PackedVector2Array()
		var inks := PackedColorArray()
		for j in 17:
			var q := j / 16.
			var d := Vector2.from_angle(a - 1.45 * (1. - q))
			pts.append(Vector2(1, -40) + (d * Vector2(63, 11)).rotated(.23))
			inks.append(Color(FX.GOLD, k * q))
		_place(c, frame)
		c.draw_polyline_colors(pts, inks, 2.5 * k, true)
		_star(c, frame, pts[-1], k * (12. + 1.5 * sin(t * 4. + i)), a)


static func _eclipse(c: HudCanvas, frame: Transform2D, t: float, progress: float) -> void:
	var u := smoothstep(.03, .69, progress)
	_place(c, frame)
	# Le soleil se cache derrière Umbro. Son dernier rayon reste sur le bord.
	var sun := Vector2(0, -5)
	FX.glow(c, sun, Vector2.ONE * 81., Color("ff9142"))
	c.draw_circle(sun, 51., Color("ff9c42"), true, -1., true)
	c.draw_circle(sun, 48.5, Color("fff3ac"), true, -1., true)
	c.draw_circle(sun + Vector2(-17. + 15. * u, 5.), 29. + 16. * u, Color("25123e"), true, -1., true)
	var spread := smoothstep(.02, .66, progress)
	for side: float in [-1., 1.]:
		var wing := frame.translated_local(Vector2(side * 30., 14.))
		wing = wing.rotated_local(side * (.92 * (1. - spread) + .09 * sin(t * 6.)))
		_place(c, wing.scaled_local(Vector2(-side, 1.) * (.56 + .44 * spread)))
		c.draw_texture_rect(WING, Rect2(-42, -38, 48, 60), false)
	_place(c, frame.translated_local(Vector2(0, 6. - 10. * sin(PI * u))))
	c.draw_texture_rect(UMBRO, FACE, false)
	_place(c, frame)
	var point := sun + Vector2.from_angle(-2.86 + 1.76 * u) * 47.
	FX.star(c, point, 9. + 6. * sin(PI * u) + 1.2 * sin(5. * t), FX.GOLD, .37)
