extends RefCounted
## Le boîtier se déplie à partir du logement de la médaille. Son bord
## inférieur reste au-dessus des avis de combat, qui commencent à 224.
const FX := preload("sparkle.gd")
const SEAT := Vector2(-310, 0)
const LEFT := -362.
const RIGHT := 374.
const TEXT_X := -223.
const TEXT_WIDTH := RIGHT - 24. - TEXT_X
const TINT := {"bronze": Color("552440"), "argent": Color("194695"), "or": Color("481d71")}


static func draw(c: HudCanvas, info: Dictionary, age: float, remaining: float, count: String, replay: bool) -> void:
	if age <= 0.:
		return
	var tier: String = info.tier
	var accent := AchievementBadge.tier_accent(tier)
	var rim: Color = AchievementBadge.style_for(tier).rim
	var k := 1. - (1. - FX.phase(age, 0., .49)) ** 4
	var h := 57. * smoothstep(0., .15, age)
	if h < 2.:
		return
	var rect := Rect2(LEFT, -h, 105. + (RIGHT - LEFT - 105.) * k, 2. * h)
	var size := mini(26, floori(h))
	c.draw_rounded(Rect2(rect.position + Vector2(0, 7), rect.size), size, Color("02082688"), 0, false)
	c.draw_rounded(rect.grow(3.), size + 3, Color(accent, .24), 0, false)
	var points := c.rounded_contour(rect, size)
	var tones := PackedColorArray()
	var tint: Color = TINT.get(tier, TINT.bronze)
	for p in points:
		var u := (p.x - LEFT) / rect.size.x
		var amount := .10 + .68 * pow(2. * absf(u - .48), 2.)
		tones.append(Color("071735").lerp(tint, amount).lightened(.068 * smoothstep(0., h, -p.y)))
	c.draw_polygon(points, tones)
	c.draw_rounded(rect, size, Color(accent, .96), 2, false)
	if age < .49:
		FX.star(c, Vector2(rect.end.x, -h * .48), 13. * sin(PI * age / .49), accent)
	if age < .19:
		return
	# La lumière longe les deux bords puis passe derrière le texte.
	var shine := FX.phase(age, .17, .81)
	var sx := lerpf(LEFT + 82., rect.end.x - 76., shine)
	for s: float in [-1., 1.]:
		var p := Vector2(sx, s * h)
		FX.glow(c, p, Vector2(94., 12.), Color(rim, .66 * sin(PI * shine)))
		c.draw_polyline_colors(
			PackedVector2Array([p - Vector2(56, 0), p, p + Vector2(56, 0)]),
			PackedColorArray([Color(rim, 0.), Color(rim, .85), Color(rim, 0.)]),
			2.6,
			true
		)
	if shine > 0. and shine < 1.:
		var band := Vector2(sx, 0.)
		c.draw_colored_polygon(
			PackedVector2Array(
				[band + Vector2(-13, -55), band + Vector2(59, -55), band + Vector2(6, 55), band + Vector2(-66, 55)]
			),
			Color(rim, .106 * sin(PI * shine))
		)
	for i in 16:
		var p := Vector2(rect.end.x - 24. - i * 11., sin(i * 79.) * 41.)
		c.draw_circle(p, 1. + i % 2, Color(accent, .12 + .095 * sin(age * 4. + i * 2.)), true, -1., true)
	var start := Vector2(LEFT + 34., h - 2.)
	var end := Vector2(lerpf(start.x, rect.end.x - 34., remaining), h - 2.)
	c.draw_line(start, end, accent, 2.4, true)
	FX.star(c, end, 4. + sin(age * 4.), accent)
	_labels(c, info, age, accent, rim, count, replay)


static func _labels(
	c: HudCanvas, info: Dictionary, age: float, accent: Color, rim: Color, count: String, replay: bool
) -> void:
	var title := smoothstep(.19, .336, age)
	var details := smoothstep(.266, .477, age)
	var is_secret: bool = info.hidden
	var heading := "SUCCÈS SECRET DÉBLOQUÉ" if is_secret else "SUCCÈS DÉBLOQUÉ"
	if replay:
		heading = "SUCCÈS SECRET" if is_secret else "SUCCÈS"
	var w := 56. if info.tier == "or" else 96.
	var label := Rect2(TEXT_X, -46, w, 23.)
	c._draw_alpha = title
	c.draw_rounded(label, 11, accent)
	c.draw_label(AchievementBadge.tier_label(info.tier), label.get_center().x, label.get_center().y, 15, Color("0a1435"))
	c.draw_label(heading, label.end.x + 14., -34., 16, Color("e5c4ff") if is_secret else rim, true)
	var desc: String = info.desc
	var width := HudCanvas.HUD_FONT.get_string_size(desc, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	var wrap := width > TEXT_WIDTH * 1.11
	var y := (-9. if wrap else -5.) + (1. - title) * 9.
	c.draw_label(info.name, TEXT_X, y, 27 if wrap else 30, HudCanvas.HUD_INK, true, TEXT_WIDTH)
	c._draw_alpha = details
	c.draw_label(count, RIGHT - 66., -34., 17, HudCanvas.HUD_INK, false, 82.)
	if details > .01:
		AchievementBadge.draw_trophy_glyph(c, Vector2(RIGHT - 120., -34.), .56, Color(accent, details))
		y = (15. if wrap else 29.) + (1. - details) * 7.
		var lines := c._paragraph_lines(desc, TEXT_WIDTH, 18) if wrap else PackedStringArray([desc])
		for line in lines:
			c.draw_label(line, TEXT_X, y, 18 if wrap else 20, Color("dcf0ff"), true, TEXT_WIDTH)
			y += 21.
	c._draw_alpha = 1.
