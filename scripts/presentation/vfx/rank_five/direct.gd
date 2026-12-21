extends RefCounted
## Canon lourd et Railgun. Les temps de traversée coïncident avec la pointe du shader.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const Rail := preload("res://scripts/presentation/vfx/rank_five/rail.gd")
const MIEL := Color("ffcd27")
const CORAIL := Color("ff3922")
const BLEU := Color("28ecff")
const MAUVE := Color("cb47ff")

static func charger(plan: Plans, p: Vector2, but: Vector2, f: float) -> void:
	var a := p.angle_to_point(but)
	var alpha := smoothstep(0.0, 0.41, f)
	var centre := p + Vector2.from_angle(a) * (54 - f * 42)
	plan.signature(Plans.PORTE, centre, Vector2(26, 69) * (1.36 - 0.48 * f), f, 0, alpha, a)

static func dessiner(plan: Plans, tir: Dictionary, p: Vector2, t: float) -> void:
	var but: Vector2 = tir.valeur
	var phase: float = tir.phase
	var f: float = t / tir.vie
	match tir.id:
		"canon": _canon(plan, p, but, t, phase)
		"railgun":
			if tir.specialisation == TowerRank.WALL_BOUNCE:
				Rail.rebond(plan, p, but, tir.trace, t, phase)
			elif tir.specialisation == TowerRank.GUIDED_SHOT:
				Rail.guidage(plan, p, tir.trace, t, phase)
			else:
				_rail(plan, p, but, tir.fin, t, f, phase)

static func _rayon(plan: Plans, k: int, p: Vector2, fin: Vector2, largeur: float, t: float, phase: float) -> void:
	var r := minf(largeur, 19.0 + p.distance_to(fin) * 0.29)
	plan.jets.segment(p, fin, r, Color(t, k / 3.0, phase, plan.fond.intensite), 1)

static func _canon(plan: Plans, p: Vector2, but: Vector2, t: float, phase: float) -> void:
	var a := p.angle_to_point(but)
	var axe := Vector2.from_angle(a)
	if t < 0.234:
		_rayon(plan, 1, p, but, 68, t, phase)
		var f := t / 0.234
		var pointe := p.lerp(but, minf(1, t / 0.094))
		plan.flash(Plans.CANON, p, 136, f, phase, 1 - f)
		plan.grains.quad(pointe, Vector2(36, 16) * (1 - f), MIEL, a, Lot.OBUS)
		plan.flash(Plans.LAVE, pointe + axe * 14, 33, f, phase, 1 - f)
		for j in 3:
			var u := (t - 0.029 * j) / 0.17
			if u < 0 or u >= 1:
				continue
			var centre := p.lerp(but, (0.18 + j * 0.24) * (0.73 + 0.55 * sqrt(u)))
			plan.anneau(centre, 18 + 57 * sqrt(u), Color(CORAIL if j != 1 else MIEL, 1 - u), 0.29, a + PI * 0.5)
	plan.gerbe(p, t / 0.29, phase, MIEL, 12, 96, 42, a, 2.19, 1.38)
	var f := (t - 0.088) / 0.532
	if f < 0:
		return
	var alpha := 1 - smoothstep(0.12, 0.60, f)
	var rayon := 33 + 103 * (1 - pow(1 - f, 5))
	plan.signature(Plans.RUPTURE, but, Vector2.ONE * rayon, f, phase, alpha, a)
	plan.flash(Plans.CANON, but, 151, f, phase, alpha * 0.88)
	plan.grains.quad(but, Vector2(58, 122) * alpha, MIEL, a, Lot.ETOILE)
	plan.gerbe(but, f, phase, CORAIL, 24, 153, 69, a, 4.65, 1.68)
	# Les éclats passent du jaune au métal sombre et prennent de la vitesse en retombant.
	for i in 10:
		var s := fposmod(phase + 0.618 * i, 1)
		var u := minf(1, f / (0.73 + 0.27 * s))
		var direction := Vector2.from_angle(a + i * TAU / 10 + 0.23 * s)
		var delta := direction * (69 + 57 * s) + axe * 29 - Vector2(0, 41)
		var pos := but + delta * (1 - pow(1 - u, 3)) + Vector2.DOWN * 98 * u * u
		var couleur := CORAIL.lerp(Color("5a243b"), smoothstep(0.09, 0.51, u))
		var echelle := (1.18 - u * u) * (0.61 + 0.58 * s)
		plan.grains.quad(pos, Vector2(16, 8) * echelle, Color(couleur, 1 - u * u), a + i + u * 7, Lot.PRISME)
		plan.fond.quad(but + delta * 0.68 * sqrt(f), Vector2.ONE * (28 + 29 * s) * sqrt(u), Color(couleur, 0.62 * (1 - u)), 0, Lot.BRUME)

static func _rail(plan: Plans, p: Vector2, but: Vector2, fin: Vector2, t: float, f: float, phase: float) -> void:
	var a := p.angle_to_point(fin)
	var alpha := 1 - smoothstep(0.14, 0.61, f)
	var taille := minf(1, 0.38 + p.distance_to(fin) / 400)
	if t < 0.39:
		_rayon(plan, 3, p, fin, 85, t, phase)
		plan.flash(Plans.RAIL, p, 130, f, phase, alpha)
		plan.flash(Plans.RAIL, fin, 97, f, phase, 0.61 * alpha, a)
		plan.flash(Plans.RAIL, but, 87, f, phase, 0.78 * alpha, -a)
	# La poussée se propage jusqu'à l'extrémité du rail, même après la première cible.
	for i in 4:
		var u := (f - i * 0.075) / 0.72
		if u < 0 or u >= 1:
			continue
		var centre := p.lerp(fin, 0.052 + 0.224 * i + u * 0.23)
		var r := (26 + 75 * (1 - pow(1 - u, 4))) * taille
		plan.signature(Plans.PORTE, centre, Vector2(0.33, 1.0) * r, u, fposmod(phase + 0.25 * i, 1), 1 - u * u, a)
		plan.anneau(centre, r * 0.62, Color(BLEU, 1 - u), 0.36, a + PI * 0.5)
	for i in 26:
		var s := fposmod(phase + 0.618 * i, 1)
		var u := (f - 0.17 * s) / (0.51 + 0.31 * s)
		if u < 0 or u >= 1:
			continue
		var pos := p.lerp(fin, i / 34.0 + sqrt(u) * 0.25)
		pos += Vector2.from_angle(a).orthogonal() * (21 + 76 * sqrt(u) * s) * (-1 if i % 2 else 1)
		plan.grains.quad(pos, Vector2(25, 4) * (1 - u), BLEU if i % 2 else MAUVE, a, Lot.TRAIT)
	plan.gerbe(but, f, phase, BLEU, 14, 118, 0, a, 5.2, 1.4)
