extends RefCounted
## Chaque temps est relatif au déblocage, en secondes d'interface.
const FX := preload("sparkle.gd")
const Medal := preload("medal.gd")
const Banner := preload("banner.gd")
const Gold := preload("coronation.gd")
const SILVER := Vector2(0, 30)
const ICE := Color("61eaff")
const COPPER := Color("ff842e")
const VIOLET := Color("b762ff")
const SECRET_TIME := .44
const SEAT := Banner.SEAT

const START := {"bronze": .24, "argent": .68, "or": 1.37}


static func start_time(info: Dictionary) -> float:
	return START.get(info.tier, START.bronze) + (SECRET_TIME if info.hidden else 0.)


static func draw(c: HudCanvas, id: String, elapsed: float, remaining: float, count: String, replay: bool) -> void:
	var info: Dictionary = Achievements.CATALOG[id]
	var t := elapsed
	var age := elapsed - start_time(info)
	if info.hidden:
		_secret(c, t)
		t -= SECRET_TIME
		if t <= 0.:
			return
	match info.tier:
		"or":
			Gold.draw(c, id, t, age, remaining, count, replay)
		"argent":
			if t < 1.49:
				_constellation(c, t)
			Banner.draw(c, info, age, remaining, count, replay)
			_silver(c, id, t)
		_:
			Banner.draw(c, info, age, remaining, count, replay)
			_bronze(c, id, t, info.hidden)


static func _bronze(c: HudCanvas, id: String, t: float, secret: bool) -> void:
	var u := FX.phase(t, 0., .345)
	var path := PackedVector2Array(
		[Vector2(0, 26) if secret else Vector2(-553, 32), Vector2(-495, -74), Vector2(-351, -39), SEAT]
	)
	var p := path[0].bezier_interpolate(path[1], path[2], path[3], u * u)
	var impact := FX.phase(t, .32, .36)
	p.y -= 19. * sin(PI * impact) * (1. - impact)
	var k := smoothstep(0., .174, t)
	var r := k * (44. + 17. * sin(PI * u) - 5. * sin(TAU * impact) * (1. - impact))
	FX.comet(c, u * u, path, 25., COPPER)
	FX.glow(c, p, Vector2.ONE * 97. * k, Color(COPPER, .59))
	FX.burst(c, SEAT + Medal.INSET, FX.phase(t, .31, .52), 105., COPPER, 19)
	Medal.draw(c, id, p, r, t, cos(u * TAU), -.61 * (1. - u), true, u)
	FX.star(c, SEAT + Medal.INSET + Vector2(0, 32), 22. * sin(PI * FX.phase(t, .31, .24)), COPPER)


static func _constellation(c: HudCanvas, t: float) -> void:
	var life := smoothstep(0., .23, t) * (1. - smoothstep(.59, 1.035, t))
	var p := SILVER
	if life > .01:
		FX.glow(c, p, Vector2(364, 140), Color("123787", life * .94))
		for s: float in [-1., 1.]:
			var pts := PackedVector2Array(
				[
					p + Vector2(359. * s, 8.),
					p + Vector2(240. * s, -46.),
					p + Vector2(173. * s, 40.),
					p + Vector2(115. * s, -13.),
					p
				]
			)
			for i in 4:
				var u := FX.phase(t, .067 * i, .15)
				if u <= 0.:
					continue
				c.draw_line(pts[i], pts[i].lerp(pts[i + 1], u), Color(ICE, .88 * life), 2.7, true)
				FX.star(c, pts[i], u * life * (10. + 6. * sin(i + t * 11.)), ICE)
			var path := PackedVector2Array([pts[0], p + Vector2(168. * s, -204. * s), p + Vector2(72. * s, 154. * s), p])
			FX.comet(c, FX.phase(t, 0., .433), path, 18., ICE)
	for i in 18:
		var u := FX.phase(t, .358 + .016 * i, .78)
		if u <= 0. or u >= 1.:
			continue
		var d := Vector2.from_angle(i * 2.39)
		var q := p + d * Vector2(308., 95.) * (1. - (1. - u) ** 2)
		FX.gem(c, q, d.rotated(t * 2.) * sin(PI * u) * (10. + i % 3 * 3.), ICE)


static func _orbit(c: CanvasItem, p: Vector2, r: float, t: float, front: bool) -> void:
	if r < .6:
		return
	var pts := PackedVector2Array()
	for i in 37:
		var a := PI * i / 36. + (0. if front else PI)
		pts.append(p + Vector2(cos(a), sin(a) * .47).rotated(-.39 + .19 * sin(5. * t)) * r)
	# Alléger la moitié avant pour dégager les visages une fois dans le bandeau.
	var opacity := 1. - .82 * smoothstep(.83, 1.16, t) if front else 1.
	c.draw_polyline(pts, Color(ICE, .38 * opacity), 6., true)
	c.draw_polyline(pts, Color("dffcff", opacity), 2., true)
	var b := fposmod(t * 7.9, TAU)
	if (b < PI) == front:
		FX.star(c, pts[roundi(fposmod(b, PI) / PI * 36.)], r * .116, ICE, t)


static func _silver(c: HudCanvas, id: String, t: float) -> void:
	var arrive := smoothstep(.235, .51, t)
	var dock := smoothstep(.567, .956, t)
	var p := SILVER.lerp(SEAT, dock) + Vector2(0., -33. * sin(PI * dock))
	var r := (67. - 23. * dock + 8. * sin(PI * arrive)) * arrive
	FX.glow(c, p, Vector2.ONE * r * 2., Color(ICE, .53))
	var orbit := r * (1.73 - .4 * dock)
	var center := p + Medal.INSET * dock
	_orbit(c, center, orbit, t, false)
	Medal.draw(c, id, p, r, t, cos(TAU * smoothstep(.22, .602, t)), -.34 * sin(PI * dock), true, dock)
	_orbit(c, center, orbit, t, true)
	FX.burst(c, SEAT + Medal.INSET, FX.phase(t, .865, .57), 109., ICE, 14)


static func _secret(c: HudCanvas, t: float) -> void:
	if t > .84:
		return
	var p := Vector2(0, 26)
	var k := smoothstep(0., .133, t) * (1. - smoothstep(.374, .54, t))
	var open := smoothstep(.184, .349, t)
	if k > .01:
		FX.glow(c, p, Vector2(204., 142.) * k, Color("451368"))
		FX.glow(c, p, Vector2.ONE * 117. * k, VIOLET)
		c.local_draw_transform(p, -.13 * sin(PI * open), Vector2.ONE * k)
		var bolt := Vector2(0, -12. - 25. * open)
		c.draw_arc(bolt, 21., -PI, 0., 24, Color("efe2ff"), 9., true)
		for s: float in [-1., 1.]:
			var end := bolt + Vector2(21. * s, 0.)
			c.draw_line(end, end + Vector2(0, 22. + (25. * open if s < 0. else 0.)), Color("efe2ff"), 9., true)
		c.draw_rounded(Rect2(-38, -6, 76, 58), 14, Color("461973"))
		c.draw_rounded(Rect2(-38, -6, 76, 58), 14, Color("efceff"), 4)
		c.draw_label("?", 0, 22, 44, Color.WHITE)
		c.local_draw_transform(Vector2.ZERO)
		FX.star(c, p + Vector2(23, -22), 19. * sin(PI * open), VIOLET)
	FX.burst(c, p, FX.phase(t, .302, .526), 160., VIOLET, 24)
