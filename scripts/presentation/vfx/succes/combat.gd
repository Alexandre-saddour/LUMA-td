extends "insignia.gd"


func paint(id: String) -> bool:
	match id:
		"sans_faute":
			piece("serre", 0, 9, 123.)
			piece("coeur", -26, -21. - 17. * pop(), 50. + 4. * sin(6. * t), -.24)
			star(43, 16, 20. * pop(.4), t)
		"sur_le_fil":
			_last_heart()
		"sans_vente":
			piece("recu", -11, 0, 110., -.28)
			piece("canon", 15, 20. - 48. * (1. - phase(0., .52)), 92., .3 * lift)
			piece("bouclier", -33, 25, 45. * pop(.32))
		"quatre_horizons":
			_portals()
		"eliminations_100":
			piece("pom", -6, 9, 113., .31 * sin(TAU * progress))
			star(36, -21. - 40. * lift, 47. * pop(), progress * PI)
		"eliminations_1000":
			piece("filou", -23, -25. - lift * 13., 83., -.28)
			piece("carapace", 17, 26., 98., .5 * (1. - phase(.15, .74)))
			star(39, -33., 29. * pop(.46), t)
		"eliminations_5000":
			piece("meduse", 13, -16. + sin(t * 3.) * 4., 95., .17 * sin(t * 3.))
			piece("rempart", 0, 40. - 16. * pop(.04), 87.)
			piece("vifollet", -33, -5. - 32. * phase(.18, .86), 59., -.27)
		"vagues_50":
			piece("vigie", 0, 7, 132., -.1 * lift)
			star(35, -23, 23. + 7. * sin(5. * t), t)
		"vagues_200":
			piece("lune", -22., -19., 90., -.13 * sin(t * 3.))
			piece("nuit", 9., 20., 119.)
			for i in 3:
				star(1. + 23. * i, -49. + i * 8., (21. - i * 3.) * pop(.12 * i), .3 * t + i)
		"en_plein_vol":
			var jump := phase(0., .82)
			piece("sautille", -22. + 25. * jump, -12. - 21. * sin(PI * jump), 107., -.3 + .8 * (1. - jump))
			for i in 3:
				var p := Vector2(-45 + 17 * i, 28 + i * 7)
				line(p, p + Vector2(-12, 14) * pop(.1 * i), 5., MINT)
		"rends_lor":
			piece("butin", -6, -7, 108., -.34 * lift)
			for i in 2:
				var k := phase(i * .15, .68 + i * .15)
				coin(-10. + (54. - 23. * i) * k, 19. + 26. * i * k - 49. * sin(PI * k), 34. * k, TAU * k)
		"garde_tresor":
			piece("renard", -11, -23. - 8. * lift, 94., -.13)
			piece("coffre", 0, 28., 103.)
			piece("bouclier", 34., 23., 58. * pop(.19), .21)
			star(44, -13, 19. * pop(.54), t)
		"avant_eclosion":
			piece("figue", 0, 5., 121., .19 * sin(3. * PI * progress) * (1. - progress))
			piece("bourgeon", -35, -30., 49. * pop(.15), -.45 * pop(.3))
		"sans_enfouissement":
			piece("roche", -12, 14., 108.)
			piece("sablot", 9, 29. - 33. * pop(.06), 104., -.5 * lift)
			flecks(GOLD, 8, .18)
		"deraillement":
			var k := phase(.12, .68)
			piece("wagon", -24. * k, -20. - 15. * lift, 83., -.44 * k - lift)
			piece("fourgon", 23. * k, 21. + 6. * lift, 89., .4 * k)
			flecks(GOLD, 8, .23)
		"taille_printemps":
			for i in 3:
				var k := pop(.12 * i)
				piece("bourgeon", (i - 1) * 34. * k, abs(i - 1) * 19. - 20., (77. - 23. * abs(i - 1)) * k, (i - 1) * k * .65)
			piece("pousse", 0, 32, 63., .11 * sin(5. * t))
		"juste_a_temps":
			piece("lagon", -9, -11, 109.)
			piece("surpris", 26., 27. - lift * 30., 70., .3 + lift)
			star(-28., 20., 31. * pop(.34), t)
		"brise_floraison":
			piece("moussu", -3, 10., 114., .08 * sin(t * 4.))
			piece("abeille", 35. - 62. * (1. - phase(0., .86)), -30. - lift * 15., 55., -.18)
		"brise_gres":
			piece("galeo", -5., 3., 122., .38 * lift)
			piece("eclat", 21. + 18. * pop(.18), -31., 50., progress * PI - .5)
			flecks(GOLD, 8, .28)
		"brise_vent":
			piece("boreole", -24. + 23. * pop(.1), 0., 128., -.25 + .16 * sin(3. * t))
			for i in 2:
				var p := Vector2(-49, 39 + i * 10)
				line(p, p + Vector2(32 - i * 12, -9), 4., MINT)
		"brise_deferlante":
			_breakwater()
		_:
			return false
	return true


func _last_heart() -> void:
	var p := Vector2(sin(4. * t) * 6., 34. + lift * 16.)
	for side: float in [-1., 1.]:
		line(Vector2(side * 57., 15.), p, 4., MINT)
		dots(Vector2(side * 57., 15.), 7., LIGHT)
	piece("vie", p.x, p.y - 40., 106. + 9. * pow(sin(4. * t), 8.), -.13 * sin(4. * t))
	piece("bulle", 39., -31. + 19. * lift, 21.)


func _portals() -> void:
	# La navette traverse les quatre ouvertures avant de rentrer au centre.
	var turn := phase(.14, .88)
	for i in 4:
		var k := pop(.08 * i, .34)
		var d := Vector2.from_angle(PI * .5 * i + (1. - turn) * PI * .5)
		var p := d * 43.
		piece("portail", p.x, p.y, k * 53., d.angle() + PI, Vector2.ONE,
			[Color("ffc3ec"), Color("baccff"), Color("ffffaa"), Color.WHITE][i])
		var amplitude := 1. - smoothstep(.0, .22, absf(turn - i * .25))
		glow(p.x, p.y, 37. * amplitude, MINT)
	var point := Vector2.from_angle(TAU * turn) * 42. * (1. - phase(.58, .92))
	piece("navette", point.x, point.y, 81., -.27 + .48 * lift)
	star(17., -13., 22. * pop(.65, .34), t)


func _breakwater() -> void:
	piece("rempart", 0, -9. - 13. * pop(), 89.)
	for side: float in [-1., 1.]:
		var k := phase(.07 + .09 * side, .57 + .09 * side)
		piece("vague", side * (52. - 24. * k), 35. - 27. * k, 88., side * .11 * sin(t * 4.), Vector2(-side, 1.))
		for j in 3:
			var u := phase(.28 + j * .08, .74 + j * .08)
			piece("bulle", side * (18. + u * (32. - j * 10.)), 7. - 43. * sin(PI * u) - j * 17., (18. - j * 3.) * u)
	piece("coeur", 0, 26., 66. * pop(.47, .44))
	star(20, 12, 21. * pop(.65, .33), t)

