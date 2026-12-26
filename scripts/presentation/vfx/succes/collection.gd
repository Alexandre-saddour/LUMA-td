extends "insignia.gd"


func paint(id: String) -> bool:
	match id:
		"premier_skin":
			piece("tee", 0, 0, 112., -.2 + .3 * lift)
			piece("pousse", 31., 18., 52. * pop(.18), .27)
			star(-28., -35., 23. * pop(.43), t)
		"garde_robe":
			# Les silhouettes s'ouvrent en éventail autour de la pilote.
			var k := phase(0., .62)
			piece("lune", -31. * k, -19., 71., -.39 * k)
			piece("corail", 32. * k, -12., 70., .25 * k)
			piece("astronaute", 0., 9. - 12. * lift, 108.)
			star(22., -32., 25. * pop(.34), t)
		"famille_complete":
			piece("origami_canon", -28. * pop(), 18., 76., -.14)
			piece("origami_givre", 27. * pop(.1), 20., 76., .1)
			var k := phase(.18, .77)
			piece("colibri", -29. + 34. * k, -20. - 18. * sin(k * PI) + 3. * sin(7. * t), 91. * k, -.26 + .09 * sin(t * 6.))
		"nouveau_pilote":
			piece("guide", -27., -18., 92., -.25)
			piece("mei", 23. + 14. * (1. - pop(.14)), 14., 97. * pop(.08), .08)
			star(30., -29., 27. * pop(.33), t)
		"tresorier":
			piece("or", -10., 4., 114., .07 * sin(t * 5.))
			coin(24., 21. - 39. * lift, 72., TAU * progress)
			star(-29., -28., 20. * pop(.44), t)
		"tresor_archipel":
			var k := phase(.04, .58)
			chest(k)
			for i in 3:
				var u := phase(.11 + i * .14, .59 + .14 * i)
				coin((i - 1.) * 44. * u, -15. - (34. - abs(i - 1) * 15.) * u - 14. * sin(PI * u), 36. * u, TAU * u)
			star(43., 19., 24. * pop(.54), t)
		"a_credit":
			piece("recu", 0., 1., 111., .19 * sin(6. * t))
			coin(30., -21. - 25. * lift, 65. * pop(), PI * progress)
			piece("tourelle", -30., 22., 68. * pop(.23), -.14)
		_:
			return false
	return true

