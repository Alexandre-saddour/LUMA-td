extends RefCounted
## Le point de chute est celui du projectile, même si sa cible disparaît.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const Vol := preload("res://scripts/presentation/map/comete.gd").Vol
const VolV := preload("res://scripts/presentation/vfx/rank_five/flight.gd")
const CITRON := Color("bdff28")
const AMBRE := Color("ffa126")
const DORE := Color("ffdb54")

static func voler(plan: Plans, vol: Vol) -> void:
	var f := vol.age / vol.duree
	var p := vol.point(vol.age)
	var angle := vol.point(vol.age - 0.018).angle_to_point(p)
	var flash := 1.0 - smoothstep(0.0, 0.19, vol.age)
	if vol.ultime:
		VolV.voler(plan, vol, p, angle, f)
	match vol.id:
		"acide":
			plan.flash(Plans.ACIDE, vol.depart, 40, f, vol.variation, flash)
			_sillage(plan, vol, 0)
			plan.grains.quad(p, Vector2(17, 14) * vol.taille, Color("7ed809"), angle, Lot.PERLE)
			plan.flash(Plans.ACIDE, p, 31 * vol.taille, f, vol.variation, 0.64)
		"artillerie":
			plan.champ(Plans.VISEUR, vol.sol, vol.rayon, f, vol.variation, smoothstep(0, 0.21, f))
			plan.flash(Plans.CANON, vol.depart, 88, f, vol.variation, flash)
			if vol.age < 0.32:
				var u := vol.age / 0.32
				var axe := vol.depart.direction_to(vol.point(0.06))
				var centre := vol.depart + axe * sqrt(u) * 52
				plan.anneau(centre, 12 + 37 * sqrt(u), Color(DORE, 1 - u), 0.5, axe.angle() + PI * 0.5)
				plan.gerbe(vol.depart, u, vol.variation, AMBRE, 11, 92, 40, axe.angle(), 1.75)
			_sillage(plan, vol, 0)
			plan.grains.quad(p, Vector2(20, 13) * vol.taille, DORE, angle, Lot.OBUS)
			plan.flash(Plans.LAVE, p - Vector2.from_angle(angle) * 17, 22, f, vol.variation, 0.86)

static func _sillage(plan: Plans, vol: Vol, apres: float) -> void:
	var acide := vol.id == "acide"
	var vie := 0.18 if acide else 0.35
	if apres >= vie:
		return
	var nombre := 16 if acide else 23
	for i in nombre:
		var retard := i * vie / nombre
		if retard > vol.age:
			break
		var u := (retard + apres) / vie
		if u >= 1:
			break
		var s := fposmod(vol.variation + i * 0.618, 1)
		var sommet := vol.point(vol.age - retard)
		var avant := vol.point(vol.age - retard - vie / nombre)
		var r := (1 - u) * vol.taille
		if acide:
			var vague := sin(4.0 * i + vol.variation) * 27.0 * u
			var goutte := sommet + Vector2(vague, 48 * u * u)
			plan.fond.segment(avant.lerp(sommet, -0.29), sommet.lerp(avant, -0.29), 11 * r, Color("80dd0d", r), Lot.FIL)
			plan.grains.quad(goutte, Vector2(12, 9) * r * (0.8 + s), Color(CITRON, 1 - u), avant.angle_to_point(sommet), Lot.PERLE)
		else:
			var pos := sommet + Vector2((s - 0.5) * 18 * u, -26 * u)
			var fumee := Color("fff3b2").lerp(Color("77657e"), smoothstep(0.03, 0.42, u))
			plan.fond.quad(pos, Vector2.ONE * (12 + 19 * u) * vol.taille, Color(fumee, 0.76 * (1 - u)), 0, Lot.BRUME)
			plan.fond.segment(avant, sommet, 6 * r, Color(AMBRE, r * r), Lot.FIL)
			plan.etoile(pos + Vector2(0, 34 * u * s), 8 * r, Color(DORE, r), s)

static func impact(plan: Plans, vol: Vol, age: float) -> void:
	if age < 0:
		return
	if vol.ultime:
		VolV.impact(plan, vol, age)
	if vol.id == "acide":
		_sillage(plan, vol, age)
		_flaque(plan, vol, age)
		return
	var mortier := vol.id == "artillerie"
	var f := age / 0.78
	if mortier:
		_sillage(plan, vol, age)
		plan.champ(Plans.CHOC, vol.sol, vol.rayon, f, vol.variation, 1 - smoothstep(0.45, 1, f))
		plan.gerbe(vol.cible, f, vol.variation, AMBRE, 24, 1.29 * vol.rayon, 146, 0, TAU, 1.7)
		# La poussée soulève de petits nuages de poussière tout autour du cratère.
		for i in 12:
			var s := fposmod(i * 0.618 + vol.variation, 1)
			var dir := Vector2.from_angle(i * TAU / 12 + vol.variation)
			var pos := vol.sol + dir * plan.terrain * vol.rayon * (1 - pow(1 - f, 4))
			pos.y -= 12 + 44 * f * s
			var couleur := DORE.lerp(Color("715574"), smoothstep(0.12, 0.55, f))
			plan.fond.quad(pos, Vector2(1, 0.81) * (22 + s * 31) * sqrt(f), Color(couleur, 0.82 * (1 - f)), 0, Lot.BRUME)
			var u := minf(1, f / (0.61 + 0.39 * s))
			var debris := vol.sol + dir * plan.terrain * vol.rayon * (0.64 + 0.55 * s) * (1 - (1 - u) * (1 - u))
			var saut := u / 0.73 if u <= 0.73 else (u - 0.73) / 0.27
			var h := (54.0 + 74.0 * s) * (1.0 if u <= 0.73 else 0.15)
			debris.y -= 4.0 * saut * (1.0 - saut) * h
			var roche := AMBRE.lerp(Color("683341"), smoothstep(0.10, 0.48, u))
			plan.grains.quad(debris, Vector2(10, 5) * (1 - u * u), roche, u * 6 + i, Lot.PRISME)
	if age < 0.48:
		var u := age / 0.48
		var rayon := vol.rayon * (0.27 + 0.65 * (1 - pow(1 - minf(1, u * 2.8), 3)))
		var p := vol.cible - Vector2(0, rayon * 0.16 + 46 * u)
		var alpha := 1.0 - smoothstep(0.34, 1.0, u)
		var taille := Vector2(1.08, 1.42) if mortier else Vector2.ONE
		plan.flammes.quad(p, taille * rayon, Color(u, float(mortier), vol.variation, alpha))
		plan.flash(Plans.FEU if mortier else Plans.FOURNAISE, p, rayon * 1.35, u, vol.variation, alpha * 0.8)
		if mortier:
			plan.grains.quad(vol.cible, Vector2(124, 54) * alpha, Color(DORE, alpha), 0, Lot.ETOILE)

static func _flaque(plan: Plans, vol: Vol, age: float) -> void:
	var f := age / 2.0
	var phase := vol.variation
	var alpha := 1 - smoothstep(0.83, 1, f)
	plan.champ(Plans.FLAQUE, vol.sol, vol.rayon, f, phase, alpha)
	plan.flash(Plans.ACIDE, vol.cible, 73 * vol.taille, f, phase, 1 - smoothstep(0, 0.22, f))
	# Les gouttes jaillissent, retombent, puis les bulles éclatent à chaque tic.
	for i in 18:
		var s := fposmod(phase + 0.75488 * i, 1)
		var dir := Vector2.from_angle(i * 2.4 + phase * TAU) * plan.terrain
		var pos := vol.sol + dir * vol.rayon * (0.37 + 0.46 * s)
		var u := age / (0.32 + s * 0.24)
		if u < 1:
			var bulle := vol.cible.lerp(pos, u) - Vector2(0, sin(PI * u) * (32 + 46 * s))
			plan.grains.quad(bulle, Vector2.ONE * (6 + s * 6) * vol.taille, Color(CITRON, 1 - u * u), 0, Lot.PERLE)
		var cycle := fposmod(2 * age + 0.76 * fposmod(i * 0.33 + s, 1.0), 1.0)
		var r := vol.taille * (6 + 5.5 * s) * smoothstep(0, 0.6, cycle)
		var a := alpha * smoothstep(0.05, 0.31, age) * (1 - smoothstep(0.75, 1, cycle))
		pos.y -= 19 * cycle * cycle
		if cycle < 0.78:
			plan.grains.quad(pos, Vector2.ONE * r, Color(CITRON, 0.80 * a), 0, Lot.PERLE)
		else:
			plan.anneau(pos, r * (1 + (cycle - 0.78) * 3), Color(CITRON, a))
