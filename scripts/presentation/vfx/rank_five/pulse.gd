extends RefCounted
## Les impulsions partagent la projection et les cibles du tir d'origine.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const OR := Color("ffcb5b")
const ROSE := Color("ff519f")
const CYAN := Color("49f6ff")

static func dessiner(plan: Plans, tir: Dictionary, f: float) -> void:
	if tir.id == "iem":
		_orage(plan, tir, f)
	else:
		_lotus(plan, tir, f)

static func _orage(plan: Plans, tir: Dictionary, f: float) -> void:
	var centre: Vector2 = tir.centre
	var phase: float = tir.phase
	var rayon: float = tir.rayon
	var alpha := 1 - smoothstep(0.39, 0.91, f)
	plan.surface(Plans.DOME, centre, rayon, f, phase, alpha)
	# Le courant monte au centre, puis redescend sur chaque ennemi.
	_foudre(plan, tir.p, 258, f / 0.59, phase)
	for i in range(tir.cibles.size()):
		var u := (f - 0.09 - 0.037 * i) / 0.54
		if u < 0 or u >= 1:
			continue
		var but: Vector2 = tir.cibles[i]
		var s := fposmod(phase + 0.618 * i, 1)
		var hauteur := (151 + s * 82) * smoothstep(-1.04, -0.02, (but.y - centre.y) / rayon)
		_foudre(plan, but, maxf(76, hauteur), u, s)
		plan.gerbe(but, u, s, CYAN, 9, 77, 29, -PI * 0.5, 3.8, 1.15)
	# Six condensateurs se déchargent de proche en proche sur le pourtour.
	for i in 6:
		var u := (f - 0.11 - i * 0.031) / 0.67
		if u <= 0 or u >= 1:
			continue
		var a := i * TAU / 6 + 0.13 + phase + 0.34 * u
		var dir := Vector2.from_angle(a) * plan.terrain
		var pos := centre + dir * rayon * (0.50 + 0.46 * (1 - pow(1 - minf(1, u * 3), 3)))
		var hauteur := (35 + 68 * sin(PI * u)) * (1 - u)
		var pointe := pos + Vector2.UP * hauteur
		plan.fond.segment(pos, pointe, 11 * (1 - u), Color("913bff", 0.85 * (1 - u)), Lot.FIL)
		plan.etoile(pointe, 26 * (1 - u), CYAN, a + u)
		plan.anneau(pos, 21 * (1 - u), Color(CYAN, 1 - u), 0.53)
		plan.flash(Plans.FOUDRE, pointe, 64, u, phase, 1 - u)

static func _foudre(plan: Plans, p: Vector2, h: float, u: float, phase: float) -> void:
	if u >= 1:
		return
	var alpha := 1 - smoothstep(0.25, 1.0, u)
	var rayon := Vector2(63 * (1.0 - 0.45 * u), h * 0.5)
	plan.signature(Plans.ECLAIR, p - Vector2(0, rayon.y), rayon, u, phase, alpha)
	plan.flash(Plans.FOUDRE, p, 74, u, phase, alpha * 0.46)

static func _lotus(plan: Plans, tir: Dictionary, f: float) -> void:
	var phase: float = tir.phase
	var centre: Vector2 = tir.centre
	var sommet: Vector2 = tir.p
	var rayon: float = tir.rayon
	var alpha := 1.0 - smoothstep(0.55, 1.0, f)
	var transfert: bool = tir.specialisation == TowerRank.TRANSFER
	plan.surface(Plans.LOTUS_VERT if transfert else Plans.LOTUS, centre, rayon, f, phase, alpha * 0.94)
	# Les étamines s'inclinent, puis se replient vers le bouton de la tour.
	for i in 10:
		var u := clampf((f - 0.105 - (i % 2) * 0.084) / 0.8, 0, 1)
		if u <= 0 or u >= 1:
			continue
		var a := i * TAU / 10 - phase * TAU + 0.31 * f + 0.39 - 0.17 * u
		var dir := Vector2.from_angle(a)
		var r := rayon * (0.91 - 0.68 * smoothstep(0.42, 1.0, u)) * (1 - pow(1 - u, 5))
		var pos := centre + dir * plan.terrain * r
		var lift := sin(PI * u)
		pos.y -= 12 + lift * (51 + 24 * (i % 2))
		var teinte := OR.lerp(CYAN if transfert else ROSE, 0.39 * cos(a + 5.2 * u) + 0.45)
		plan.flash(Plans.ROSE, pos, 74 * lift, u, phase, lift * 0.61)
		plan.etoile(pos, 24 * lift, OR, u + a)
		for j in 3:
			var angle := a + (j - 1) * 0.93
			var p := pos + Vector2.from_angle(angle) * 22 * lift
			plan.grains.quad(p, Vector2(24, 13) * lift, Color(teinte, alpha), angle, Lot.PETALE)
	# Retour de la lumière le long de trois spirales.
	for i in 24:
		var u := (f - 0.32 - (i % 8) * 0.032) / 0.46
		if u < 0 or u >= 1:
			continue
		var a := TAU * floori(i / 8.0) / 3.0 + phase * TAU + 3.31 * u
		var radial := Vector2.from_angle(a) * plan.terrain * rayon * (1 - u) * 0.89
		var p := centre.lerp(sommet, u) + radial + Vector2.UP * 84 * sin(u * PI)
		plan.etoile(p, sin(PI * u) * (18 - i % 8), OR, a)
	plan.flash(Plans.ROSE, sommet, 108, f, phase, 0.62 * smoothstep(0.57, 0.86, f) * (1 - smoothstep(0.86, 1, f)))
