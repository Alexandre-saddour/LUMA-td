extends RefCounted
## Le point de chute est celui du projectile, même si sa cible disparaît.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const Vol := preload("res://scripts/presentation/map/comete.gd").Vol
const VolV := preload("res://scripts/presentation/vfx/rank_five/flight.gd")
const AMBRE := Color("ffa126")
const DORE := Color("ffdb54")
const POUSSIERE := Color("715574")
const ROCHE := Color("683341")

const Fumee := preload("fumee.gd")
const SILLAGE := Fumee.DUREE

static func voler(plan: Plans, vol: Vol) -> void:
	var f := vol.age / vol.duree
	var p := vol.point(vol.age)
	var angle := vol.point(vol.age - 0.018).angle_to_point(p)
	var flash := 1.0 - smoothstep(0.0, 0.19, vol.age)
	if vol.ultime:
		VolV.voler(plan, vol, p, angle, f)
	if vol.id == "artillerie":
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
	if apres >= SILLAGE:
		return
	if apres == 0.0 and plan.fond.intensite == 1.0 and plan.grains.intensite == 1.0:
		_en_vol(plan, vol)
	else:
		_dissipation(plan, vol, apres)

static func _dissipation(plan: Plans, vol: Vol, apres: float) -> void:
	var sommet := vol.points[-1]
	for i in Fumee.NOMBRE:
		var retard := Fumee.retards[i]
		if retard > vol.age:
			break
		var u := (retard + apres) / SILLAGE
		if u >= 1:
			break
		var s := fposmod(vol.variation + i * 0.618, 1)
		# Le bas de ce tronçon est aussi le sommet du suivant.
		var avant := vol.point(vol.age - Fumee.retards[i + 1])
		var r := (1 - u) * vol.taille
		var pos := sommet + Vector2((s - 0.5) * 18 * u, -26 * u)
		var fumee := Fumee.CLAIRE.lerp(Fumee.SOMBRE, smoothstep(0.03, 0.42, u))
		plan.fond.quad(pos, Vector2.ONE * (12 + 19 * u) * vol.taille, Color(fumee, 0.76 * (1 - u)), 0, Lot.BRUME)
		plan.fond.segment(avant, sommet, 6 * r, Color(AMBRE, r * r), Lot.FIL)
		plan.etoile(pos + Vector2(0, 34 * u * s), 8 * r, Color(DORE, r), s)
		sommet = avant

# La brume et les étoiles gardent leurs décalages tant que l’obus vole.
# Les tronçons suivent toujours la cible, y compris au premier virage.
static func _en_vol(plan: Plans, vol: Vol) -> void:
	if not vol.fumee:
		vol.fumee = Fumee.new(vol.variation, vol.taille, DORE)
	var modele := vol.fumee
	var sommet := vol.points[-1]
	var etoiles := PackedVector2Array()
	for i in Fumee.NOMBRE:
		if Fumee.retards[i] > vol.age:
			break
		var avant := vol.point(vol.age - Fumee.retards[i + 1])
		var pose := Transform2D(0, sommet)
		plan.fond.ajouter(pose * modele.nuages[i], Fumee.uv_brume, Fumee.couleurs[i])
		var r := modele.rayons[i]
		plan.fond.segment(avant, sommet, 6 * r, Color(AMBRE, r * r), Lot.FIL)
		etoiles.append_array(pose * modele.etoiles[i])
		sommet = avant
	plan.grains.ajouter(etoiles, Fumee.uv_etoiles.slice(0, etoiles.size()), modele.reflets.slice(0, etoiles.size()))

static func impact(plan: Plans, vol: Vol, age: float) -> void:
	if age < 0:
		return
	if vol.ultime:
		VolV.impact(plan, vol, age)
	var mortier := vol.id == "artillerie"
	var f := age / 0.78
	if mortier:
		_sillage(plan, vol, age)
		plan.champ(Plans.CHOC, vol.sol, vol.rayon, f, vol.variation, 1 - smoothstep(0.45, 1, f))
		plan.gerbe(vol.cible, f, vol.variation, AMBRE, 24, 1.29 * vol.rayon, 146, 0, TAU, 1.7)
		# La poussée soulève de petits nuages de poussière tout autour du cratère.
		var couleur := DORE.lerp(POUSSIERE, smoothstep(0.12, 0.55, f))
		for i in 12:
			var s := fposmod(i * 0.618 + vol.variation, 1)
			var dir := Vector2.from_angle(i * TAU / 12 + vol.variation)
			var pos := vol.sol + dir * plan.terrain * vol.rayon * (1 - pow(1 - f, 4))
			pos.y -= 12 + 44 * f * s
			plan.fond.quad(pos, Vector2(1, 0.81) * (22 + s * 31) * sqrt(f), Color(couleur, 0.82 * (1 - f)), 0, Lot.BRUME)
			var u := minf(1, f / (0.61 + 0.39 * s))
			var debris := vol.sol + dir * plan.terrain * vol.rayon * (0.64 + 0.55 * s) * (1 - (1 - u) * (1 - u))
			var saut := u / 0.73 if u <= 0.73 else (u - 0.73) / 0.27
			var h := (54.0 + 74.0 * s) * (1.0 if u <= 0.73 else 0.15)
			debris.y -= 4.0 * saut * (1.0 - saut) * h
			var roche := AMBRE.lerp(ROCHE, smoothstep(0.10, 0.48, u))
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
