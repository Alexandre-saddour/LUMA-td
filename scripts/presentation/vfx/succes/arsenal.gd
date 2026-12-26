extends "insignia.gd"

const POM := preload("res://assets/succes/pom.svg")


func paint(id: String) -> bool:
	match id:
		"premier_modele":
			piece("couvercle", -20., -13. - 19. * pop(), 88., -.52 * pop())
			piece("comete", 6., 12. - 32. * pop(.05), 94., -.19)
			piece("coffre", 0., 25., 109.)
			star(36., -33., 26. * pop(.34), t)
		"arsenal_complet":
			for i in 3:
				var k := pop(.13 * i)
				var dx := [-1., 1., 0.][i] as float
				piece(["artillerie", "givre", "railgun"][i], dx * 33. * k, -13. + 33. * (i / 2), k * (74. + 10. * (i / 2)), dx * .22)
			star(0, -49, 25. * pop(.46), t)
		"tour_elite":
			piece("railgun", 0., 10., 118., -.16 * lift)
			for i in 3:
				var k := pop(i * .15)
				star((i - 1) * 29., -44. + 6. * abs(i - 1), k * (38. if i == 1 else 24.), -.14 + i * .14)
		"usine_maximale":
			_factory()
		"premiere_spec":
			piece("artillerie", 0, 7, 111.)
			piece("energie", 28., 26., 48. * pop(.24), -.33 * lift)
			star(38., -36., 30. * pop(.08), t)
		"toutes_specs":
			_tactician()
		"ligne_de_mire":
			piece("viseur", 0., 0., 133. - 18. * pop(.14), (1. - phase(0., .67)) * PI)
			piece("filou", (1. - phase(0., .45)) * -38., 0, 72.)
			glow(0, 0, 26. * lift, MINT)
		"tout_luciole":
			var power := 1. + .16 * sin(7. * t)
			glow(0., 0., 78. * power, Color("a6ff60a0"))
			piece("luciole", -6., 5., 121.)
			for i in 3:
				var p := Vector2(32., -4.) + Vector2.from_angle(1.7 * i + t * 1.6) * Vector2(21., 38.)
				star(p.x, p.y, (24. - 4. * i) * pop(.14 * i), .3 * t)
		"orchestre_defense":
			piece("trompette", -9, 14, 109., -.22 + .08 * sin(8. * t))
			for i in 2:
				var k := phase(i * .19, .62 + i * .19)
				piece("note", 14. + (i * 34. - 17.) * k, -9. - (37. - 10. * i) * k + 4. * sin(5. * t + i), 45. * k, -.26 + .67 * i)
		"plateau_complet":
			for i in 4:
				var k := pop(.15 * i, .39)
				var x := 28. * (2 * (i % 2) - 1)
				var y := 27. * (2 * (i / 2) - 1)
				piece(["givre", "iem", "comete", "canon"][i], x, y - 14. * (1. - k), 64. * k)
			star(0., 0., 25. * pop(.62, .35), t)
		"chasseur_tetes":
			piece("viseur", 19., -13., 94., .44 * lift)
			piece("sniper", -5. - 9. * lift, 15., 128., -.25)
			star(46., -6., 26. * pop(.32), t)
		"retour_envoyeur":
			piece("inhibitrice", -12., 6., 114.)
			piece("inversion", 27., -18., 74., -TAU * phase(0., .83) - .16 * sin(t * 3.))
			glow(24., -15., 32. * lift, MINT)
		"cage_de_glace":
			_freeze()
		"puissance_empalement":
			piece("canon", -11., 13., 112., -.16 - lift * .3)
			piece("fusees", -6. + 27. * pop(.15), -5. - 24. * pop(.15), 77. * pop(), .24)
			flecks(GOLD, 7, .2)
		_:
			return false
	return true


func _factory() -> void:
	# La roue entraîne celle de l'usine. Le dernier modèle sort du portail.
	piece("rouage", -26., -22., 77., t * .84 + phase(0., .7) * PI)
	piece("usine", -4., 15. - 9. * pop(), 116.)
	var k := phase(.09, .78)
	for i in 3:
		var p := Vector2(-30. + i * 19., -8. - 32. * phase(.18 * i, .45 + .18 * i))
		dots(p, k * (8. - i), Color(LIGHT, .75))
	piece("rouage", 32., -9., 53., -t * 1.2 - k * TAU)
	glow(-6., 29., 39. * k)
	piece("luciole", -21. * k, 29., 73. * pop(.44, .48))
	flecks(GOLD, 8, .26)


func _tactician() -> void:
	# Le petit robot choisit entre deux branches et coiffe sa casquette.
	var lead := phase(.02, .66)
	for side: float in [-1., 1.]:
		var p := Vector2(side * 40., 29.) * lead
		line(Vector2(0, 10), p, 5., MINT)
		piece("bouclier" if side < 0. else "energie", p.x, p.y, 52. * lead, side * .24)
	piece("robot", 0., 8., 92., .14 * sin(PI * 2. * progress))
	piece("casquette", -8., -54. + 24. * pop(.34, .48), 79. * pop(.1), -.15 - .39 * lift)
	star(18., -35., 24. * pop(.61, .38), t)


func _freeze() -> void:
	# Les pupilles de Pom restent mobiles derrière la glace.
	var shiver := sin(progress * 34.) * (1. - progress) * 4.
	place(Vector2(shiver, 0.))
	canvas.draw_texture_rect(POM, Rect2(-57, -57, 114, 114), false)
	var blink := 1. - .94 * pow(maxf(0., cos(t * 5. - 4.)), 16.)
	for side: float in [-1., 1.]:
		place(Vector2(shiver + side * 15., -1.), 0., Vector2(1., blink))
		canvas.draw_circle(Vector2.ZERO, 9.5, Color("301a4c"), true, -1., true)
		canvas.draw_circle(Vector2(-3, -4), 3., Color.WHITE, true, -1., true)
	piece("glacon", 0, 0, 126. * pop(.06, .55))
	star(41., -41., 31. * pop(.38), t)

