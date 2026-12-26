extends "insignia.gd"


func paint(id: String) -> bool:
	match id:
		"premiere_recherche":
			piece("fiole", -5., 8., 116., .2 + .24 * lift)
			for i in 3:
				var k := phase(i * .15, .55 + i * .15)
				piece("bulle", 8. + 16. * i * k, -18. - k * (37. - 12. * i) + 3. * sin(t * 3. + i), (15. + i * 6.) * k)
		"branche_complete":
			piece("livre", -10, 0., 112., -.22 + .2 * lift)
			piece("pousse", 20., -27., 69. * pop(.05), .48)
			piece("energie", 28., 18., 66. * pop(.29), .12 * sin(t * 5.))
		"savant_citadelle":
			_scientist()
		"premiere_etude":
			var k := phase(.12, .66)
			piece("spore", -9., -8., 22. + 47. * k, .4 * sin(t * 3.))
			piece("loupe", 21. - 22. * k, 0, 124., .42 * (1. - k))
		"toutes_etudes":
			_specimen()
		"premier_module":
			piece("module", 0., 10., 125.)
			piece("rouage", -2., -22. - 19. * (1. - phase(.15, .71)), 81., t * .74 + PI * progress)
			glow(-3., 0., 29. * lift, MINT)
		"vingt_modules":
			for i in 3:
				piece(["inversion", "prisme", "soin"][i], (i - 1) * 29., -16. + i * 19., 79. * pop(i * .16), .46 * (i - 1))
		"tous_modules":
			_workshop()
		"sur_mesure":
			piece("rouage", -9., -4., 115., t * .46)
			piece("cle", 8., 4., 111., -.43 + .85 * lift)
			star(43., -27., 27. * pop(.33), t)
		"bestiaire_complet":
			for i in 3:
				var k := pop(.12 * i)
				piece(["frisson", "abeille", "carapace"][i], 33. * (i - 1), 8. - k * (47. if i == 1 else 23.), 59. * k, (i - 1) * .28)
			piece("pages", 0., 22., 106., .03 * sin(t * 4.))
			star(-19., 20., 21. * pop(.52), t)
		_:
			return false
	return true


func _scientist() -> void:
	# La fiole déborde. Deux bulles se posent sur les yeux du robot.
	piece("robot", -10., -4., 111., -.08 * lift)
	piece("fiole", 29., 19., 73., .19 + lift * .39)
	for i in 2:
		var k := phase(.04 + i * .15, .61 + i * .15)
		var x := lerpf(30., -14. + i * 23., k)
		var y := 2. - (15. + i * 6.) * k - 30. * sin(k * PI)
		glow(x, y, 16. * k, Color("4fffe3bf"))
		dots(Vector2(x, y), 12. * k, Color("12359999"))
		sweep(Vector2(x, y), Vector2.ONE * 12. * k, 0., TAU, 3. * k, GOLD)
		star(x + 2., y, 14. * k, t * .7)
	for i in 3:
		piece("bulle", 41. + i * 7., -18. - 14. * i + 3. * sin(t * 4. + i), (22. - 4. * i) * pop(.12 * i))


func _specimen() -> void:
	# Les brins se torsadent de chaque côté du bocal. Une cellule devient un Pom.
	var k := phase(.19, .62)
	piece("cloche", 0., -1., 127.)
	glow(0., 8., 43. * k, Color("46fcda"))
	piece("cellule", 0., 7., 64. * (1. - k), PI * k)
	piece("pom", 0., 6., 65. * pop(.35, .48), .12 * sin(t * 4.))
	for side: float in [-1., 1.]:
		var first := PackedVector2Array()
		var second := PackedVector2Array()
		for i in 25:
			var a := i * PI / 9. - t * 2.1
			var r := 10. * cos(a)
			var y := (i - 12) * 3.2
			first.append(Vector2(side * (46. + r), y))
			second.append(Vector2(side * (46. - r), y))
			if i % 4 == 0 and absf(r) > 3.:
				line(first[i], second[i], 2.5, LIGHT)
		place()
		canvas.draw_polyline(first, MINT, 4., true)
		canvas.draw_polyline(second, PINK, 4., true)
	piece("pousse", 4., -38., 47. * pop(.58, .38), .12)
	star(23., 28., 20. * pop(.59, .38), t)


func _workshop() -> void:
	# Le cœur d'Harmonie se forme entre les bras de l'Atelier.
	piece("atelier", 0., 23., 104.)
	for i in 6:
		var u := phase(.046 * i, .57 + .046 * i)
		var a := i * PI / 3. + (1. - u) * 1.7 + .13 * sin(t * 2.)
		var d := Vector2.from_angle(a)
		var p := d * (67. - 22. * u) - Vector2(0, 11)
		piece("eclat", p.x, p.y, 30. * u, a + .77)
	var k := pop(.37, .49)
	glow(0., -14., 54. * k, Color("68fff1"))
	piece("harmonie", 0., -14., 88. * k, (1. - k) * PI)
	star(24., -34., 23. * pop(.55, .4), t)

