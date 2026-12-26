extends "insignia.gd"


func paint(id: String) -> bool:
	match id:
		"phare_allume":
			piece("ile", 0, 29., 80.)
			piece("phare", 0, -10., 111.)
			_beacon(Vector2(0, -38), 60., phase(.04, .63))
		"coeur_battant":
			for i in 4:
				var p := Vector2.from_angle(PI * .5 * i) * 40.
				piece(["atelier", "usine", "labo", "centre"][i], p.x, p.y, 52. * pop(.13 * i))
			piece("coeur", 0., 0., 57. * pop(.36) * (1. + .14 * sin(7. * t)))
		"nouveaux_horizons":
			piece("nacre", -11., 18., 113.)
			var u := phase(.0, .8)
			piece("navette_bleue", -40. + 59. * u, -12. - 19. * u - 16. * lift, 95., -.23 + .1 * sin(t * 3.))
			piece("corail", 32., 24., 58. * pop(.18))
		"explorateur_archipel":
			var turn := phase(.09, .89)
			for i in 5:
				var p := Vector2.from_angle(i * TAU / 5. + turn * TAU - PI / 2.) * 47.
				piece("ile", p.x, p.y, 38. * pop(.09 * i), .14 * sin(t * 3. + i))
			piece("ballon", 0., 35. - turn * 38. + 4. * sin(t * 3.), 89., -.19 + lift * .3)
		"iles_souriantes":
			piece("couchant", 0., -7. + 6. * sin(3. * t), 137.)
			piece("fleur", -29., 27., 51. * pop(.13), .7 * lift)
			piece("coeur", 32., 25., 49. * pop(.38), .25)
		"archipel_emerveille":
			_festival()
		_:
			return false
	return true


func _beacon(p: Vector2, width: float, k: float) -> void:
	var direction := sin(t * 3.7 - 2.) * width * k
	if absf(direction) > 1.:
		place(p)
		canvas.draw_polygon(
			PackedVector2Array([Vector2.ZERO, Vector2(direction, -19), Vector2(direction, 19)]),
			PackedColorArray([LIGHT, Color(GOLD, .08), Color(GOLD, .08)])
		)
	glow(p.x, p.y, 30. * k)
	star(p.x, p.y, (22. + 6. * sin(t * 5.)) * k, .14)


func _festival() -> void:
	# La ville se relève, le phare éclaire les quais puis la navette passe devant.
	var build := phase(.03, .57)
	piece("ile", 0., 23., 110.)
	piece("moulin", 27., 12. - 21. * build, 64. * pop(.12))
	piece("phare", -18., 4. - 24. * build, 96. * pop(.0))
	piece("fanions", 4., -12., 71. * pop(.21), .18)
	_beacon(Vector2(-18., -45.), 67., phase(.32, .66))
	var trip := phase(.29, .91)
	piece("navette", -65. + 84. * trip, 24. - 20. * sin(trip * TAU) + 2. * sin(5. * t), 88. * trip, -.13 - .18 * lift)
	piece("coeur", 27., -41., 37. * pop(.53, .42), .21)
	flecks(MINT, 9, .34)

