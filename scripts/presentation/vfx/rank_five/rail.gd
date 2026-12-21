extends RefCounted
## Les deux spécialisations conservent la double hélice au départ du canon.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const FX := preload("res://scripts/presentation/vfx/specialization.gd")
const OR := FX.BOUNCE
const CYAN := FX.GUIDE
const INDIGO := Color("7554ff")
const CHOC := .13
const ENTREE := .065

static func _trait(plan: Plans, a: Vector2, b: Vector2, t: float, phase: float, motif: int, vol: float, encre: Color) -> void:
	if t < 0 or t > .39:
		return
	var angle := a.angle_to_point(b)
	var largeur := minf(54, 15 + a.distance_to(b) * .12)
	plan.jets.segment(a, b, largeur, Color(t, 1, phase, plan.fond.intensite), motif)
	var f := minf(1, t / vol)
	var front := a.lerp(b, f)
	var alpha := 1 - smoothstep(vol, vol + .085, t)
	plan.grains.quad(front, Vector2(49, 18) * alpha, encre, angle, Lot.ETOILE)
	plan.flash(Plans.RAIL, front, 70, f, phase, .8 * alpha, angle)
	for i in 3:
		var u := (t - vol * (.13 + .33 * i)) / .22
		if u < 0 or u >= 1:
			continue
		var point := a.lerp(b, .13 + .33 * i + .16 * u)
		var taille := (23 + 43 * sqrt(u)) * minf(1, largeur / 40)
		plan.signature(Plans.PORTE, point, Vector2(.31, 1) * taille, u, phase, .7 * (1 - u), angle)
		plan.anneau(point, taille * .72, Color(encre, 1 - u), .36, angle + PI * .5)

static func rebond(plan: Plans, canon: Vector2, cible: Vector2, trace: PackedVector2Array, t: float, phase: float) -> void:
	var mur := trace[1]
	var fin := trace[2]
	_trait(plan, canon, mur, t, phase, 2, CHOC, CYAN)
	_trait(plan, mur, fin, t - CHOC, phase, 3, .17, OR)
	plan.flash(Plans.RAIL, canon, 110, t, phase, 1 - smoothstep(.02, .17, t))
	var impact := CHOC * canon.distance_to(cible) / maxf(1, canon.distance_to(mur))
	plan.gerbe(cible, (t - impact) / .32, phase, CYAN, 9, 75, 0, canon.angle_to_point(mur), 4.3)
	if t < CHOC:
		return
	# Une facette s'allume au contact et se fragmente vers l'intérieur.
	var f := (t - CHOC) / (.55 - CHOC)
	var alpha := 1 - smoothstep(.18, .98, f)
	var normale := (mur.direction_to(trace[0]) + mur.direction_to(fin)).normalized()
	var face := normale.orthogonal()
	var centre := mur + normale * 6
	var portee := 39 + 96 * sqrt(f)
	plan.fond.segment(centre - face * portee, centre + face * portee, 26, Color(OR, .75 * alpha), Lot.FIL)
	plan.grains.segment(centre - face * portee, centre + face * portee, 5, Color(FX.LIGHT, alpha), Lot.FIL)
	plan.anneau(centre, portee * .91, Color(OR, alpha), .34, face.angle())
	plan.etoile(centre, 82 * alpha, FX.LIGHT, face.angle())
	plan.flash(Plans.CANON, centre, 144, f, phase, alpha)
	plan.gerbe(centre, f, phase, OR, 18, 168, 29, normale.angle(), 2.85, 1.35)
	for i in range(-2, 3):
		var pos := centre + face * (i * portee * .31) + normale * (10 + 48 * f * absi(i))
		plan.grains.quad(pos, Vector2(20, 7) * alpha, OR, face.angle() + i * f, Lot.PRISME)

static func guidage(plan: Plans, canon: Vector2, trace: PackedVector2Array, t: float, phase: float) -> void:
	var cible := trace[1]
	_trait(plan, canon, cible, t, phase, 4, ENTREE, CYAN)
	plan.flash(Plans.RAIL, canon, 86, t, phase, 1 - smoothstep(.02, .16, t))
	if t < ENTREE:
		return
	var f := (t - ENTREE) / (.55 - ENTREE)
	plan.gerbe(cible, f, phase, CYAN, 12, 104, 0, canon.angle_to_point(cible), 5.2)
	if trace.size() == 2:
		return
	# Les points sont régulièrement espacés en distance au sol. Interpoler
	# la pointe puis reconstituer les filaments permet aussi le rembobinage.
	var avance := minf(1, f / .55) * (trace.size() - 2)
	var index := mini(1 + floori(avance), trace.size() - 2)
	var pointe := trace[index].lerp(trace[index + 1], 1 + avance - index)
	var angle := trace[index].angle_to_point(trace[index + 1])
	var alpha := 1 - smoothstep(.53, 1, f)
	var fil := PackedVector2Array([pointe])
	var gauche := PackedVector2Array([pointe])
	var droite := PackedVector2Array([pointe])
	for i in range(index, 0, -1):
		var p := trace[i]
		var axe := trace[maxi(i - 1, 1)].direction_to(trace[i + 1])
		var decalage := axe.orthogonal() * sin(i * .49 - 22 * f + TAU * phase) * 15 * minf(1, (avance + 1 - i) * .28)
		fil.append(p)
		gauche.append(p + decalage)
		droite.append(p - decalage)
		if i % 8 == 3:
			var u := (f - .55 * (i - 1) / (trace.size() - 2)) * 2.45
			if u >= 0 and u < 1:
				plan.anneau(p, 21 + 24 * sqrt(u), Color(CYAN, (1 - u) * alpha), .35, axe.angle() + PI * .5)
				plan.etoile(p + decalage, 11 * alpha, FX.LIGHT, u)
	var pas := .62 / fil.size()
	plan.fond.ruban(fil, 31, Color(INDIGO, alpha * .69), pas)
	plan.fond.ruban(fil, 14, Color(CYAN, alpha * .86), pas)
	plan.grains.ruban(gauche, 3.8, Color(CYAN, alpha), pas)
	plan.grains.ruban(droite, 3.8, Color(CYAN, alpha), pas)
	plan.grains.ruban(fil, 5, Color(Color.WHITE, alpha), pas)
	plan.flash(Plans.RAIL, pointe, 94, f, phase, .87 * alpha, angle)
	plan.grains.quad(pointe, Vector2(40, 13) * alpha, CYAN, angle, Lot.PRISME)
	plan.etoile(pointe, 30 * alpha, FX.LIGHT, angle)
	plan.gerbe(trace[-1], (f - .55) / .45, phase, CYAN, 11, 72, 0, angle, 4.9)
