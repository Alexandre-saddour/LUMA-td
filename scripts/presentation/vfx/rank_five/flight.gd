extends RefCounted
## Satellites, visée et retombées suivent le même vol que le projectile de combat.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const Vol := preload("res://scripts/presentation/map/comete.gd").Vol
const SOUFRE := Color("e6ff4b")
const JADE := Color("27ff90")
const AMBRE := Color("ff9f18")
const OR := Color("ffea7c")

static func voler(plan: Plans, vol: Vol, p: Vector2, angle: float, f: float) -> void:
	if vol.id == "artillerie":
		_verrouiller(plan, vol, p, angle, f)
	else:
		_satellites(plan, vol, 0)
		if vol.id == "comete":
			var r := 62 * smoothstep(0.0, 0.19, f)
			plan.signature(Plans.SOLEIL, p, Vector2.ONE * r, f, vol.variation, 0.91)
			plan.flash(Plans.LAVE, p, 43, f, vol.variation, 0.71)
		else:
			plan.anneau(p, 30, Color(JADE, 0.84), 0.52, angle + f * 5)

# Deux noyaux sur des hélices opposées. Chaque échantillon reste attaché à
# sa date dans la trajectoire, y compris si la cible fait un virage serré.
static func _satellites(plan: Plans, vol: Vol, apres: float) -> void:
	var feu := vol.id == "comete"
	var vie := 0.16 if feu else 0.107
	if apres >= vie:
		return
	var n := 24 if feu else 18
	var normale := vol.normale
	var fil_a := PackedVector2Array()
	var fil_b := PackedVector2Array()
	var c1 := OR if feu else SOUFRE
	var c2 := Color("ff5433") if feu else JADE
	var reste := 1.0 - apres / vie
	for i in range(n + 1):
		var retard := vie * i / n
		var instant := maxf(0, vol.age - retard)
		var f := instant / vol.duree
		var a := f * (7.5 if feu else 9.5) + 0.34 + vol.variation
		var ecart := sin(PI * f) * (67 if feu else 42)
		var delta := (normale * cos(a) + normale.orthogonal() * sin(a) * 0.40) * ecart
		var centre := vol.point(instant)
		var droite := centre + delta
		var gauche := centre - delta
		fil_a.append(droite)
		fil_b.append(gauche)
		if i == 0:
			var taille := (13 if feu else 11) * sin(PI * f)
			for cote in [droite, gauche]:
				var teinte := c1 if cote == droite else c2
				plan.grains.quad(cote, Vector2.ONE * taille, teinte, 0, Lot.PERLE)
				plan.flash(Plans.LAVE if feu else Plans.ACIDE, cote, 2.45 * taille, f, vol.variation, 0.92)
		if instant == 0 or retard + apres >= vie:
			break
	var pas := 1.0 / (n * reste)
	plan.fond.ruban(fil_a, 9.0 * reste, Color(c1, reste), pas)
	plan.fond.ruban(fil_b, 9.0 * reste, Color(c2, reste), pas)

static func _verrouiller(plan: Plans, vol: Vol, p: Vector2, angle: float, f: float) -> void:
	var r := vol.rayon
	var alpha := smoothstep(0.04, 0.33, f)
	# Repères d'impact en approche, sur la trajectoire réelle de la cible.
	for i in 4:
		var a := i * PI * 0.5 + 0.34 * (1 - f) + 0.46
		var dir := Vector2.from_angle(a) * plan.terrain
		var pos := vol.sol + dir * (r + 43 * (1 - f))
		var sens := dir.angle()
		for j in [-1, 1]:
			var pointe := pos + Vector2.from_angle(sens + j * 0.52) * (22 + 15 * (1 - f))
			plan.fond.segment(pos, pointe, 5, Color(AMBRE, alpha), Lot.FIL)
		plan.etoile(pos, 13 * alpha, OR, a)
	var jet := Vector2.from_angle(angle)
	plan.fond.quad(p - jet * 42, Vector2(63, 16), OR, angle, Lot.TRAIT)
	for j: int in [-1, 1]:
		var cote := p + jet.orthogonal() * (16 * j) - jet * 21
		plan.grains.quad(cote, Vector2(16, 5), AMBRE, angle - j * 0.28, Lot.PRISME)
	plan.flash(Plans.CANON, p - jet * 25, 55, f, vol.variation, 0.8)
	var descente := smoothstep(0.56, 1, f)
	var axe := vol.sol + Vector2.UP * 147
	plan.signature(Plans.COLONNE, axe, Vector2(7 + 29 * descente, 157), f, vol.variation, 0.54 * descente)

static func impact(plan: Plans, vol: Vol, age: float) -> void:
	if vol.id != "artillerie":
		_satellites(plan, vol, age)
	match vol.id:
		"comete": _supernova(plan, vol, age / 0.78)
		"artillerie": _mortier(plan, vol, age / 0.78)
		"acide": _acide(plan, vol, age)

static func _supernova(plan: Plans, vol: Vol, f: float) -> void:
	var phase := vol.variation
	var alpha := 1 - smoothstep(0.42, 0.92, f)
	var r := vol.rayon * (0.18 + 1.07 * (1 - pow(1 - minf(1, f * 2.75), 3)))
	var p := vol.cible + Vector2.UP * (10 + 35 * f)
	var angle := -0.24 - 0.16 * phase + 0.19 * f
	plan.signature(Plans.SOLEIL, p, Vector2.ONE * r, f, phase, alpha * 0.96)
	# La ceinture d'éjectas s'aplatit en traversant la sphère de feu.
	var largeur := r * (1.02 + 0.40 * sqrt(f))
	plan.signature(Plans.ORBITE, p, Vector2(1.0, 0.41 - 0.25 * f) * largeur, f, phase, alpha, angle)
	plan.grains.quad(p, Vector2(1.02, 0.15) * r * alpha, OR, angle, Lot.ETOILE)
	for i in 22:
		var s := fposmod(phase + 0.618 * i, 1)
		var u := clampf((f - 0.091 * s) / (0.6 + 0.30 * s), 0, 1)
		var a := i * TAU / 22 + u * (1.21 + s)
		var dir := Vector2.from_angle(a) * Vector2(1.0, 0.71)
		var pos := p + dir * r * (0.62 + 0.51 * u + 0.22 * s)
		var tangent := dir.orthogonal().rotated(0.62)
		var taille := (0.73 + s * 0.47) * sin(PI * u)
		plan.grains.quad(pos, Vector2(23, 4) * taille, AMBRE, tangent.angle(), Lot.TRAIT)
		if i % 3 == 0:
			plan.etoile(pos, 21 * taille, OR, a)
			plan.flash(Plans.LAVE, pos, 20 * taille, f, s, 0.66 * alpha)

static func _mortier(plan: Plans, vol: Vol, f: float) -> void:
	var r := vol.rayon
	var phase := vol.variation
	plan.surface(Plans.MAGMA, vol.sol, r, f, phase, 1 - smoothstep(0.61, 1, f))
	var alpha := 1 - smoothstep(0.14, 0.60, f)
	var largeur := (48 + 99 * (1 - pow(1 - f, 5))) * alpha
	plan.signature(Plans.COLONNE, vol.sol + Vector2.UP * 179, Vector2(largeur, 189), f, phase, alpha)
	for i in 3:
		var u := (f - i * 0.059) / 0.47
		if u <= 0 or u >= 1:
			continue
		var pos := vol.sol - Vector2(0, 29 + i * 34 + u * (47 + 81 * i))
		plan.anneau(pos, (1.36 - i * 0.27) * r * sqrt(u), Color(OR if i == 1 else AMBRE, 1 - u), 0.22)
	# Jets de scories sur des paraboles décalées. La queue suit la tangente.
	for i in 18:
		var s := fposmod(phase + 0.618 * i, 1)
		var u := clampf((f - 0.059 * (i % 3)) / (0.53 + 0.35 * s), 0.0, 1.0)
		var delta := Vector2.from_angle(i * TAU / 18 + phase) * plan.terrain * r * (0.87 + s * 0.84)
		var h := 101 + 138 * s
		var pointe := vol.sol + delta * u - Vector2(0, h * 4 * u * (1 - u))
		var v := delta - Vector2(0, h * 4 * (1 - 2 * u))
		var queue := pointe - v * 0.112 * sin(PI * u)
		plan.fond.segment(queue, pointe, 6 * (1 - u), Color(AMBRE, 1 - u), Lot.TRAIT)
		plan.etoile(pointe, 17 * sin(PI * u), OR, u * 3)

static func _acide(plan: Plans, vol: Vol, age: float) -> void:
	var r := vol.rayon
	var phase := vol.variation
	plan.surface(Plans.REMOUS, vol.sol, r, age * 0.5, phase, 1)
	# Au premier contact la couronne monte et se replie. Le liquide repart
	# du bord à chaque tic pendant les deux secondes de corrosion.
	if age < 0.53:
		var f := age / 0.53
		var h := r * 0.61 * sin(PI * pow(f, 0.65))
		var taille := Vector2(r * (0.45 + 0.78 * (1 - pow(1 - f, 4))), h)
		var p := vol.sol + Vector2.UP * (0.82 * h + 8)
		plan.signature(Plans.ECLABOUSSURE, p, taille, f, phase, 1 - smoothstep(0.53, 1.0, f))
		for i in 12:
			var s := fposmod(phase + 0.618 * i, 1)
			var dir := Vector2.from_angle(i * TAU / 12 + phase) * plan.terrain
			var pos := vol.sol + dir * r * (0.28 + 0.81 * sqrt(f))
			pos.y -= 4 * f * (1 - f) * (67 + 85 * s)
			var rayon := (6 + s * 9) * sin(PI * f)
			plan.grains.quad(pos, Vector2(0.86, 1.26) * rayon, JADE if i % 2 else SOUFRE, dir.x * 0.51, Lot.PERLE)
	var u := fposmod(age * 2.0, 1)
	var n := floori(age * 2.0)
	for i in 6:
		var a := i * TAU / 6 + n * 2.4 + phase
		var dir := Vector2.from_angle(a) * plan.terrain
		var pos := vol.sol + dir * (0.87 - u * 0.42) * r - Vector2(0, 58 * u * u)
		var rayon := (12 + 6 * sin(i * 5 + phase)) * sin(PI * u)
		if u < 0.7:
			plan.grains.quad(pos, Vector2.ONE * rayon, JADE, 0, Lot.PERLE)
		else:
			var v := (u - 0.7) / 0.30
			plan.anneau(pos, 14 + 14 * v, Color(SOUFRE, 1 - v))
			plan.gerbe(pos, v, phase, SOUFRE, 4, 33)
