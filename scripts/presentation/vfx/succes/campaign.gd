extends "insignia.gd"


func paint(id: String) -> bool:
	match id:
		"premiere_victoire":
			piece("fanion", 15, -12. - 12. * pop(), 88., .16 + .07 * sin(5. * t))
			piece("luciole", -9, 15. - 10. * lift, 102.)
			star(-45, -29., 21. * pop(.38), t)
		"boss_roi":
			# Le Roi Pom dégringole et perd ses pièces.
			var u := phase(.04, .81)
			piece("roi", -8., -18. + 27. * pop(), 113., -.28 * u - .71 * lift)
			coin(45., -8. - 35. * lift, 31. * pop(.11), TAU * u)
			star(34., -37., 26. * pop(.43), t)
		"boss_mycelios":
			piece("mycelios", 6. - 18. * (1. - phase(0., .45)), 3., 124., .12 * sin(TAU * progress))
			for i in 3:
				var p := Vector2(-51 + i * 12, 27 + i * 11)
				var u := phase(i * .09, .65 + i * .09)
				dots(p + Vector2.UP * sin(PI * u) * 23., 6. - i, Color("a6ffcb"))
		"boss_sirocco":
			piece("sirocco", 7. * sin(TAU * progress), -4, 119., -.23 * lift)
			# Deux volutes de sable se déposent sous les roues.
			for i in 2:
				var a := .26 + (1. - progress) * TAU + i * .36
				sweep(Vector2(0, 27 + i * 10), Vector2(59 - i * 11, 12), a, a + 2.55, 5. - i, GOLD, -.2)
				dots(Vector2(-48, 10 - 17 * i), 4. + lift * 2., LIGHT)
		"boss_floe":
			piece("floe", 0., -10. + 6. * sin(t * 3.), 115., .15 * sin(7. * t) * lift)
			for i in 3:
				var k := phase(i * .13, .52 + i * .13)
				piece("eclat", (i - 1) * (15. + k * 26.), 26. + k * 11., 39., (i - 1.) * k)
			star(-41, -25, 18. * pop(.46), t)
		"boss_azalee":
			piece("azalee", 0, 1, 114., .4 * (1. - phase(0., .6)))
			for i in 6:
				var u := phase(.052 * i, .64 + .052 * i)
				var p := Vector2.from_angle(1.7 + i * 2.4 + (1. - u) * 2.) * (26. + 29. * u)
				piece("bourgeon", p.x, p.y, (19. + i % 2 * 6.) * u, 2. * u + i)
		"tous_les_boss":
			_sovereigns()
		"biome_parfait":
			_constellation()
		"campagne_terminee":
			_citadel()
		"etoiles_30":
			piece("nacre", 0, 22., 121.)
			star(0, -6. - 20. * pop(), 70., (1. - progress) * .8)
			glow(0, 0, 32. * lift)
		"etoiles_60":
			piece("observatoire", -5, 20, 128.)
			for i in 2:
				var k := phase(.23 * i, .62 + .23 * i)
				star(-38. + 45. * i + (1. - k) * 34., -25. - 13. * i - sin(k * PI) * 13., (35. + 15. * i) * k, -.26 + .39 * i)
		_:
			return false
	return true


func _sovereigns() -> void:
	# Les six souverains rejoignent leur couronne dans l'ordre de la campagne.
	var bosses := ["roi", "mycelios", "sirocco", "floe", "azalee", "umbro"]
	for i in 6:
		var k := phase(i * .082, .32 + i * .082)
		var d := Vector2.from_angle(i * TAU / 6. - PI * .5 + (1. - k) * 1.8)
		var pos := d * (42. + 28. * (1. - k))
		piece(bosses[i], pos.x, pos.y, 48. * k, .1 * sin(5. * t + i))
	var crown := pop(.51, .47)
	glow(0, 0, 42. * crown)
	piece("couronne", 0, 0, 62. * crown, -.12 + .25 * lift)
	star(17, -10, 19. * crown, t)


func _constellation() -> void:
	var last := Vector2.ZERO
	for i in 5:
		var k := phase(i * .13, .37 + i * .13)
		var p := Vector2.from_angle(2.94 + i * .88) * 52.
		if i > 0 and k > 0.:
			line(last, last.lerp(p, k), 3., MINT)
		star(p.x, p.y, k * 24., t * .3)
		last = p
	piece("bois_astre", 0, 17, 114., .14 * sin(3. * t))


func _citadel() -> void:
	piece("citadelle", 0, 9. - 34. * pop(.08), 134., .14 * sin(t * 3.))
	for side: float in [-1., 1.]:
		piece("fanion", side * 38., 8. - 16. * pop(.38), 49., side * .24, Vector2(side, 1.))
	piece("rempart", 0, 33. - 14. * pop(), 85.)
	var k := phase(.48, .85)
	glow(0, 39, 20. * k)
	star(0, 41, 22. * k, t * .4)
	flecks(GOLD, 12, .36)

