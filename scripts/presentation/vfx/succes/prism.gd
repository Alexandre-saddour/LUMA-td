extends "gold_light.gd"
## Prisme solaire. Une taille à six pans tourne autour de son axe, se
## fracture, puis ses éclats se rangent sur les deux bords du bandeau.
const AMBER := Color("ff7c08")
const ORCHID := Color("ab4bec")
const CYAN := Color("13cdff")
# Trois pans, chacun composé de deux pointes et d'un milieu taillé en deux.
# La triangulation reste fixe même quand un pan passe exactement de profil.
static var _faces := PackedInt32Array([
	0, 1, 2,   3, 4, 5,   3, 5, 6,   7, 8, 9,
	10, 11, 12, 13, 14, 15, 13, 15, 16, 17, 18, 19,
	20, 21, 22, 23, 24, 25, 23, 25, 26, 27, 28, 29
])
static var _beam := PackedInt32Array([0, 1, 2, 1, 4, 2, 0, 2, 3, 2, 4, 3])


static func _crystal(
	c: CanvasItem, p: Vector2, r: Vector2, spin: float, lean: float, hue: Color
) -> void:
	if r.y < 1.:
		return
	var axis := Vector2.from_angle(lean + PI * .5)
	var top := p - axis * r.y
	var foot := p + axis * r.y
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	# Les trois pans visibles se succèdent dans le même ordre que sur le volume.
	var shift := fposmod(spin, PI / 3.) - PI / 6.
	for i in 4:
		var a := shift + (i - 1.5) * PI / 3.
		var edge := p + axis.orthogonal() * sin(a) * r.x
		upper.append(edge - axis * .20 * r.y)
		lower.append(edge + axis * .15 * r.y)
	for i in 3:
		var facing := shift + (i - 1.) * PI / 3.
		var spec := pow(maxf(0., cos(facing + .47)), 12.)
		var plane := hue.lerp(SUN, .24 + .18 * cos(spin * 3. + facing)).lerp(MILK, .92 * spec)
		var low := hue.lerp(Color("481478"), .17 + .53 * spec)
		var shine := hue.lerp(MILK, .45 + .43 * cos(facing * 3. - .31))
		var a := upper[i]
		var b := upper[i + 1]
		var d := lower[i]
		var e := lower[i + 1]
		points.append_array(PackedVector2Array([top, a, b, a, b, e, d, foot, d, e]))
		colors.append_array(PackedColorArray([MILK, plane, shine, shine, SUN, low, plane, shine, low, plane]))
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), _faces, points, colors)
	if r.y > 44.:
		for i in 3:
			c.draw_line(top, upper[i], Color(MILK, .72), 1.5, true)
			c.draw_line(foot, lower[i + 1], Color(SUN, .67), 1.5, true)
			c.draw_line(upper[i], lower[i + 1], Color(MILK, .77), 1.5, true)
	var outline := PackedVector2Array([top, upper[3], lower[3], foot, lower[0], upper[0], top])
	c.draw_polyline(outline, Color(MILK, .88), minf(2.4, r.y * .095), true)


## Éclats seuls, synchronisés avec le flash de chaque mise en scène.
static func fragments(c: CanvasItem, t: float) -> void:
	if t <= .424 or t >= 1.82:
		return
	for i in 26:
		_fragment(c, i, t)


static func _fragment(c: CanvasItem, i: int, t: float) -> void:
	var delay := (i * 13 % 11) * .007
	var burst := FX.phase(t, .424 + delay, .47)
	var back := smoothstep(1.09 + delay, 1.74 + delay, t)
	if burst <= 0. or back >= 1.:
		return
	var side := -1. if i % 2 == 0 else 1.
	# Deux éventails décalés en profondeur laissent la silhouette centrale dégagée.
	var rank := floori(i * .5)
	var outer := rank < 7
	var angle := (rank - 3. if outer else rank - 9.5) * .44
	var arc := Vector2(265., 105.) if outer else Vector2(132., 68.)
	var d := Vector2(side * (124. + arc.x * cos(angle)), arc.y * sin(angle))
	var dest := CENTER + d + Vector2(9. * sin(i + t * 5.), 6. * cos(t * 3.1 + i))
	var p := CENTER.lerp(dest, 1. - (1. - burst) ** 4)
	var target := Vector2(-328. + (i * 173 % 656), 58. if i % 4 < 2 else -58.)
	# Les éclats du haut rentrent sous le bord pour dégager la jauge de vague.
	var approach := target + Vector2(0, 18. if target.y < 0. else 42.)
	p = p.bezier_interpolate(p + d * Vector2(.28, .12), approach, target, back)
	var w := sin(PI * burst)
	var hue: Color = [AMBER, HONEY, ORCHID, HONEY, CYAN, AMBER, HONEY][i % 7]
	var r := (19. + 17. * absf(cos(i * 51.))) * smoothstep(0., .18, burst) * (1. - back ** 3)
	if not outer:
		r *= .64
	FX.glow(c, p, Vector2.ONE * r * 2.1, Color(hue, .38))
	var spin := angle + t * (2. + i % 4) + burst * PI + back * 4.
	var axis := d.angle() - PI * .5 + angle * side * .24 + w * .42 + back * PI
	_crystal(c, p, Vector2(r * (.31 + .17 * sin(i)), r), spin, axis, hue)
	if i % 3 == 0:
		FX.star(c, p - Vector2.DOWN.rotated(axis) * r, r * .34 * maxf(0., cos(spin)), hue, axis)


static func reveal(c: HudCanvas, t: float) -> void:
	if t >= 1.82:
		return
	var start := smoothstep(.0, .23, t)
	var life := start * (1. - smoothstep(1.09, 1.69, t))
	backdrop(c, life, Color("522584"))
	# Des rais de lumière réfractés s'étirent dans l'axe des éclats.
	var spread := smoothstep(.36, .69, t)
	for i in 20:
		var angle := i * 2.4 + t * .07
		var d := Vector2.from_angle(angle) * Vector2(424., 121.)
		var end := CENTER + d * (.12 + spread * (.55 + .45 * absf(sin(i * 32.))))
		var hue := HONEY if i % 4 else CYAN
		var side := d.orthogonal().normalized() * (3. + (i % 4) * 6.) * life
		if side.length() > .2:
			var middle := CENTER.lerp(end, .55)
			var clear := Color(hue, 0.)
			RenderingServer.canvas_item_add_triangle_array(
				c.get_canvas_item(), _beam,
				PackedVector2Array([CENTER, middle - side, middle, middle + side, end]),
				PackedColorArray([Color(hue, life * .68), clear, Color(hue, life * .34), clear, clear])
			)
	if t < .52:
		var u := FX.phase(t, 0., .52)
		var spin := 3.5 * (1. - (1. - u) ** 3)
		var k := start * (1. + .17 * sin(start * PI) - .21 * smoothstep(.26, .41, t))
		k *= 1. - smoothstep(.422, .52, t)
		var pos := CENTER + Vector2(0., 33. * (1. - start))
		FX.glow(c, pos, Vector2.ONE * 163. * k, HONEY)
		_crystal(c, pos, Vector2(69., 111.) * k, spin, -.41 * (1. - start) + .13 * sin(PI * u), AMBER)
		FX.star(c, pos + Vector2(-37., -46.) * k, 21. * sin(PI * u), SUN, .4)
		for s: float in [-1., 1.]:
			var q := pos + Vector2(-106. * s, 38. * s) * k
			_crystal(c, q, Vector2(13., 34.) * k, -spin, s * .37, CYAN)
	fragments(c, t)
	for i in 37:
		var u := FX.phase(t, .437 + (i % 7) * .018, .75 + (i % 4) * .066)
		if u > 0. and u < 1.:
			var p := CENTER + Vector2.from_angle(i * 2.4) * Vector2(436, 133) * (1. - (1. - u) ** 3)
			twinkle(c, p, sin(PI * u) * (4. + i % 7), SUN, t + i)


static func deliver(c: HudCanvas, id: String, t: float) -> void:
	var arrive := smoothstep(.424, .68, t)
	var dock := smoothstep(1.207, 1.585, t)
	var p := CENTER.lerp(Banner.SEAT, dock) + Vector2(0, 7. * sin(PI * dock))
	var k := FX.phase(t, 1.02, .24)
	var radius := 85. + 8. * sin(t * 4.) - 9. * sin(PI * k)
	var r := lerpf(radius * (arrive + .4 * sin(PI * arrive)), 44., dock)
	hero(c, id, p, r, t, .19 * sin(PI * dock), dock)
	flare(c, CENTER, 464., sin(PI * FX.phase(t, .337, .234)))
	var polish := FX.phase(t, 1.64, .48)
	for side: float in [-1., 1.]:
		var x := lerpf(-317., 326., polish)
		FX.glow(c, Vector2(x, 56. * side), Vector2(121., 14.) * sin(PI * polish), HONEY)

