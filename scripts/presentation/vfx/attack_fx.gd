extends RefCounted
## Chorégraphies pilotées par les événements réels du combat.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const Comete := preload("res://scripts/presentation/map/comete.gd")
const Gel := preload("res://scripts/presentation/map/givre.gd")
const Projectiles := preload("res://scripts/presentation/vfx/projectile_fx.gd")
const TirV := preload("res://scripts/presentation/vfx/rank_five/direct.gd")
const OndeV := preload("res://scripts/presentation/vfx/rank_five/pulse.gd")
const Feu := preload("res://scripts/presentation/vfx/rank_five/fire.gd")
const DUREES := {
	"luciole": 0.39, "canon": 0.62, "sniper": 0.47, "railgun": 0.55,
	"iem": 0.72, "inhibitrice": 0.91,
}
const MENTHE := Color("87ffe0")
const OR := Color("ffcd20")
const CORAIL := Color("ff512b")
const CYAN := Color("34eeff")
const MAUVE := Color("ae70ff")
const ROSE := Color("ff578b")
const ROUGE := Color("ff1827")
const ROUGE_CLAIR := Color("ff5142")

var plan: Plans
var _temps := -INF
var _centres := PackedVector2Array()
var _axes := PackedVector2Array()
var _normales := PackedVector2Array()
static var _courbure := PackedFloat64Array()
static var _phases := PackedFloat64Array()

static func _static_init() -> void:
	for i in range(1, 13):
		_courbure.append(sin(PI * (i / 12.0)))
	for i in 39:
		_phases.append(.11 * sin(i * 5.7))

func _init(parent: Node2D, portee: Node2D) -> void:
	plan = Plans.new(parent, portee)

func reinitialiser(projection: float) -> void:
	invalider()
	plan.couronnes.clear()
	plan.terrain = Vector2(1, projection)
	plan.vider()

func invalider() -> void:
	# Achat ou vente pendant la pause, sans changement de l'horloge.
	_temps = -INF

func actualiser(jeu: Simulation, skin: GameSkin, effets: Array, projectiles: Comete, givre: Gel) -> void:
	var temps := jeu.time
	if _temps == temps:
		return
	_temps = temps
	plan.vider()
	Feu.cercles(plan, jeu)
	plan.exposition(1.0)
	for zone in jeu.ground_zones:
		if zone.get("fire", false):
			Feu.brasier(plan, zone, temps)
	for fx: Dictionary in effets:
		if fx.nom == "gel":
			plan.exposition(1.0)
			_gel(fx, (temps - fx.debut) / fx.vie)
			continue
		if fx.nom not in ["rayon", "impulsion"]:
			continue
		plan.exposition(_intensite(fx, effets, givre))
		var age: float = temps - fx.debut
		if fx.nom == "rayon":
			var canon: Vector2 = fx.p + fx.recul * maxf(0, TowerSkin.FLASH_TIME - age)
			if fx.ultime:
				TirV.dessiner(plan, fx, canon, age)
				continue
			match fx.id:
				"canon": _canon(fx, canon, age)
				"sniper": _sniper(fx, canon, age)
				"railgun": _rail(fx, canon, age)
				"luciole":
					_luciole(fx, canon, age)
					if fx.has("seconde"):
						_luciole(fx, canon, age, true)
		elif fx.nom == "impulsion":
			if fx.id == "iem":
				_iem(fx, age / fx.vie)
			else:
				_fleur(fx, age / fx.vie)
			if fx.ultime:
				OndeV.dessiner(plan, fx, age / fx.vie)
	plan.exposition(1.0)
	if jeu.state == "wave":
		for tour in jeu.towers:
			if tour and tour.target and tour.target.hp > 0 and tour.cooldown > 0 and tour.cooldown < 0.26:
				_charge(tour, skin)
	for vol: Comete.Vol in projectiles.vols.values():
		Projectiles.voler(plan, vol)
	for vol in projectiles.impacts:
		var cumul := 0.0
		for autre in projectiles.impacts:
			if vol != autre:
				var distance := vol.sol.distance_to(autre.sol) / (vol.rayon + autre.rayon)
				cumul += (1 - smoothstep(0.1, 0.8, distance)) * (1 - smoothstep(0.2, Comete.PERSISTANCE, temps - autre.impact))
		plan.exposition(maxf(0.43, 1.0 / sqrt(1 + cumul)))
		Projectiles.impact(plan, vol, temps - vol.impact)

## Deux canons visent le même point ou plusieurs champs se recouvrent.
## Ne pas assombrir les tirs indépendants, même sur une carte pleine.
func _intensite(tir: Dictionary, effets: Array, givre: Gel) -> float:
	var cumul := 0.0
	var zone: bool = tir.nom == "impulsion"
	if zone and tir.ultime:
		for souffle in givre.souffles:
			cumul += Plans.couverture(souffle.centre - tir.centre, souffle.rayon + tir.rayon,
					plan.terrain, (_temps - souffle.debut) / Gel.DUREE)
	for autre: Dictionary in effets:
		if autre.nom != tir.nom or is_same(autre, tir):
			continue
		var distance: float
		if zone:
			distance = ((tir.centre - autre.centre) / plan.terrain).length() / (tir.rayon + autre.rayon)
		else:
			distance = tir.valeur.distance_to(autre.valeur) / 135.0
		var age: float = (_temps - autre.debut) / autre.vie
		cumul += (1 - smoothstep(0.16, 0.89, distance)) * (1 - smoothstep(0.18, 0.77, age))
	return maxf(0.40, 1.0 / sqrt(1.0 + cumul))

## L'anticipation ne s'affiche qu'en fin de recharge, si une cible est
## encore à portée. Le premier tir et les dégâts gardent leur instant réel.
func _charge(tour: TowerState, skin: GameSkin) -> void:
	var id := tour.definition.id
	if id != "sniper" and id != "railgun":
		return
	var f := 1.0 - tour.cooldown / 0.26
	var alpha := smoothstep(0.0, 0.39, f)
	var p := tour.position + skin.towers[id].shot_origin(tour.level, tour.aim)
	var cible := tour.target
	var but := cible.position - Vector2(0, skin.creatures[cible.species.id].hit_height + cible.jump_height)
	var angle := p.angle_to_point(but)
	if id == "sniper":
		plan.fond.segment(p, but, 2.8, Color(CYAN, 0.6 * alpha), Lot.FIL)
		plan.flash(Plans.LENTILLE, p, 26 + 32 * f, f, 0, f * 0.69, angle)
		for j in 4:
			var a := j * PI * 0.5 + 0.62 - (1 - f) * 0.74
			var pos := but + Vector2.from_angle(a) * (53 + 28 * (1 - f))
			plan.grains.quad(pos, Vector2(13, 4) * alpha, Color(CYAN, 0.84 * alpha), a, Lot.PRISME)
	else:
		if not tour.specialization.is_empty():
			TirV.charger(plan, p, but, f)
		plan.flash(Plans.RAIL, p, 64 * f, f, 0, alpha, angle)
		for i in 12:
			var u := clampf(1.27 * f - 0.09 * (i % 4), 0.0, 1.0)
			var a := TAU * i / 12.0 + u * 1.42
			var dir := Vector2.from_angle(a) * Vector2(0.52, 1.0)
			var pos := p + dir.rotated(angle) * (1.0 - u) * 66
			plan.grains.quad(pos, Vector2(12, 3) * sin(PI * u), MAUVE if i % 2 else CYAN, pos.angle_to_point(p), Lot.TRAIT)

func _faisceau(k: int, p: Vector2, fin: Vector2, largeur: float, t: float, tir: Dictionary) -> void:
	plan.jets.segment(p, fin, largeur * tir.force, Color(t, k / 3.0, tir.phase), Plans.TIR_ROUGE if tir.rouge else 0)

func _gel(tir: Dictionary, f: float) -> void:
	var p: Vector2 = tir.p
	var cible: Vector2 = tir.valeur
	var axe := p.direction_to(cible)
	var bleu := Color("78dfff")
	var alpha := 1.0 - smoothstep(.18, .67, f)
	if alpha > 0:
		var pointe := p.lerp(cible, minf(1, f * 5 + .18))
		plan.fond.segment(p, pointe, 11, Color("429bff", alpha * .65), Lot.FIL)
		plan.grains.segment(p, pointe, 3.8, Color(bleu, alpha), Lot.FIL)
		plan.etoile(p, 32 * alpha, bleu, f * 2)
		for i in 10:
			var u := fposmod(f * 2.4 + i * .1, 1)
			var q := p.lerp(pointe, u) + axe.orthogonal() * sin(u * TAU + f * 5) * 14
			plan.grains.quad(q, Vector2(15, 5) * sin(PI * u), Color(bleu, alpha), axe.angle(), Lot.PRISME)
	for i in 11:
		var a := i * 2.4 + .44 * f
		var pos := cible + Vector2.from_angle(a) * sqrt(f) * (57 + i % 4 * 13)
		var k := 1.0 - smoothstep(.25, 1.0, f)
		plan.grains.quad(pos, Vector2.ONE * (10 + i % 3 * 3) * k, Color(bleu, k), a, Lot.ETOILE if i % 2 else Lot.FLOCON)

func _luciole(tir: Dictionary, p: Vector2, t: float, seconde := false) -> void:
	var but: Vector2 = tir.seconde if seconde else tir.valeur
	var phase: float = tir.phase
	var force: float = tir.force
	var pollen := ROUGE if tir.rouge else OR
	var reflet := ROUGE_CLAIR if tir.rouge else MENTHE
	if t < 0.19:
		_faisceau(0, p, but, 25, t, tir)
		var pointe := p.lerp(but, minf(t / 0.1, 1))
		if not seconde:
			plan.flash(Plans.POLLEN, p, 51 * force, t, phase, 1.0 - smoothstep(0.0, 0.14, t), 0, tir.rouge)
		plan.flash(Plans.POLLEN, pointe, 47 * force, t, phase, 1.0 - smoothstep(0.09, 0.18, t), t * 9.0, tir.rouge)
		plan.etoile(pointe, 24 * force, Color(pollen, 1.0 - smoothstep(0.1, 0.18, t)), t * 9.0)
	# De petites lucioles restent suspendues derrière la pointe.
	var normale := p.direction_to(but).orthogonal()
	for i in 7:
		var x := (i + 1.0) / 8.0
		var u := (t - x * 0.10) / 0.255
		if u < 0 or u >= 1:
			continue
		var signe := -1.0 if i % 2 else 1.0
		var pos := p.lerp(but, x) + normale * signe * (6 + 17 * u) * sin(PI * x) - Vector2(0, 25 * u * u)
		var r := force * (1.0 - u) * (9 + 3 * sin(18 * u + i + phase * TAU))
		plan.etoile(pos, r, pollen if i % 2 else reflet, 0.5 * u)
	var f := (t - 0.092) / 0.292
	if f >= 0:
		plan.gerbe(but, f, phase, pollen, 9, 48, -12, phase * TAU, TAU, force)
		plan.anneau(but, 38 * sqrt(f) * force, Color(reflet, 0.86 * (1.0 - smoothstep(0.08, 0.68, f))))

func _canon(tir: Dictionary, p: Vector2, t: float) -> void:
	var but: Vector2 = tir.valeur
	var a := p.angle_to_point(but)
	var phase: float = tir.phase
	var force: float = tir.force
	if t < 0.20:
		_faisceau(1, p, but, 34, t, tir)
		var f := t / 0.20
		plan.flash(Plans.CANON, p, 87 * force, f, phase, 1 - f)
		plan.anneau(p + Vector2.from_angle(a) * f * 43, (9 + 34 * sqrt(f)) * force, Color(CORAIL, 1 - f), 0.36, a + PI * 0.5)
		plan.flash(Plans.LAVE, p.lerp(but, minf(1, t / 0.084)), 27 * force, f, phase, 1 - f)
	plan.gerbe(p, t / 0.25, phase, OR, 8, 70, 23, a, 1.6, force)
	var u := (t - 0.075) / 0.54
	if u < 0:
		return
	var alpha := 1.0 - smoothstep(0.04, 0.42, u)
	plan.anneau(but, (10 + 64 * sqrt(u)) * force, Color(CORAIL, alpha))
	plan.etoile(but, (28 + 54 * sqrt(u)) * force, Color(OR, alpha), a)
	plan.flash(Plans.CANON, but, 115 * force, u, phase, alpha)
	plan.gerbe(but, u, phase, CORAIL, 17, 100, 54, a, 4.7, force * 1.23)
	for i in 6:
		var s := fposmod(phase + i * 0.414, 1.0)
		var pos := but + Vector2.from_angle(i * 2.4) * sqrt(u) * 47 + Vector2.UP * u * 61 * s
		var couleur := CORAIL.lerp(Color("694159"), smoothstep(0.0, 0.56, u))
		plan.fond.quad(pos, Vector2.ONE * (19 + s * 25) * sqrt(u) * force, Color(couleur, 0.68 * (1 - u)), 0, Lot.BRUME)

func _sniper(tir: Dictionary, p: Vector2, t: float) -> void:
	var but: Vector2 = tir.valeur
	var angle := p.angle_to_point(but)
	var f: float = t / tir.vie
	var alpha := 1.0 - smoothstep(0.06, 0.69, f)
	var force: float = tir.force
	if alpha > 0.0:
		_faisceau(2, p, but, 19, t, tir)
		plan.flash(Plans.LENTILLE, p, 85 * force, f, tir.phase, alpha, angle, tir.rouge)
		plan.flash(Plans.LENTILLE, but, 123 * force, f, tir.phase, alpha, angle, tir.rouge)
		plan.grains.quad(but, Vector2(89, 39) * force * alpha, ROUGE if tir.rouge else Color("7cfffc"), angle + PI * 0.5, Lot.ETOILE)
	# Les quatre repères se ferment, puis éclatent en éclats de verre.
	for i in 4:
		var a := i * PI * 0.5 + 0.62 - 0.48 * smoothstep(0.0, 0.27, f)
		var r := 19.0 + 34.0 * (1 - smoothstep(0, 0.27, f)) + 60.0 * f * f
		var pos := but + Vector2.from_angle(a) * r
		plan.grains.quad(pos, Vector2(13, 4) * force, Color(ROUGE if tir.rouge else CYAN, 1 - f), a, Lot.PRISME)
	plan.gerbe(but, f, tir.phase, ROUGE_CLAIR if tir.rouge else MENTHE, 10, 87, 0, angle, 1.4, force)

func _rail(tir: Dictionary, p: Vector2, t: float) -> void:
	var fin: Vector2 = tir.fin
	var a := p.angle_to_point(fin)
	var phase: float = tir.phase
	var force: float = tir.force
	var f: float = t / tir.vie
	var alpha := 1 - smoothstep(0.06, 0.54, f)
	if t < 0.37:
		_faisceau(3, p, fin, 41, t, tir)
		plan.flash(Plans.RAIL, p, 97 * force, f, phase, alpha)
		plan.flash(Plans.RAIL, fin, 63 * force, f, phase, 0.69 * alpha, a)
		plan.flash(Plans.RAIL, tir.valeur, 80 * force, f, phase, alpha, -a)
	# Des anneaux d'accélération se propagent vers le bout du rail.
	for i in 5:
		var u := (f - i * 0.054) / 0.61
		if u < 0 or u >= 1:
			continue
		var pos := p.lerp(fin, 0.09 + i * 0.17 + u * 0.153)
		var r := (12 + sqrt(u) * 33) * force
		plan.anneau(pos, r, Color(CYAN, 1 - u), 0.31, a + PI * 0.5)
	for i in 21:
		var s := fposmod(phase + i * 0.618, 1.0)
		var u := (f - 0.13 * s) / (0.54 + 0.32 * s)
		if u < 0 or u >= 1:
			continue
		var pos := p.lerp(fin, i / 27.0 + sqrt(u) * 0.23)
		pos += Vector2.from_angle(a).orthogonal() * (9 + s * 46 * sqrt(u)) * (-1 if i % 2 else 1)
		plan.grains.quad(pos, Vector2(13, 2.4) * force * (1 - u), Color(CYAN if i % 2 else MAUVE, 1 - u), a, Lot.TRAIT)
	plan.gerbe(tir.valeur, f, phase, CYAN, 9, 69, 0, a, TAU, force)

func _arc(p: Vector2, q: Vector2, phase: float, f: float, alpha: float) -> void:
	var normale := p.direction_to(q).orthogonal()
	var avant := p
	_centres.clear()
	_axes.clear()
	_normales.clear()
	for i in range(1, 13):
		var x := i / 12.0
		var bruit := sin(i * 7.3 + phase + f * 24) + 0.55 * sin(i * 2.16 - 40 * f)
		var apres := p.lerp(q, x) + normale * _courbure[i - 1] * bruit * 16
		var marge := (apres - avant) * 0.21
		var a := avant - marge
		var b := apres + marge
		var demi := a.distance_to(b) * .5
		if demi > .03:
			var axe := Vector2.from_angle(a.angle_to_point(b))
			_centres.append((a + b) * .5)
			_axes.append(axe * demi)
			_normales.append(-axe.orthogonal())
		avant = apres
	plan.fond.filaments(_centres, _axes, _normales, 10, Color("7634ff", .8 * alpha))
	plan.grains.filaments(_centres, _axes, _normales, 4.1, Color("a6dbff", alpha))

func _iem(tir: Dictionary, f: float) -> void:
	var phase: float = tir.phase
	var rayon: float = tir.rayon
	var alpha := 1.0 - smoothstep(0.36, 1.0, f)
	plan.champ(Plans.IEM, tir.centre, rayon, f, phase, alpha)
	plan.flash(Plans.FOUDRE, tir.p, 118 * tir.force, f, phase, 1 - smoothstep(0.07, 0.53, f))
	for i in range(tir.cibles.size()):
		var cible: Vector2 = tir.cibles[i]
		var u := (f - 0.023 * i) / 0.48
		if u < 0 or u >= 1:
			continue
		var a := (1 - smoothstep(0.42, 1.0, u)) * plan.sol.intensite
		_arc(tir.p, cible, phase * TAU + i, u, a)
		plan.flash(Plans.FOUDRE, cible, 58, u, phase, 0.81 * a)
		plan.anneau(cible, 43 * sqrt(u), Color(MAUVE, a))
	for i in 36:
		var s := fposmod(phase + 0.618 * i, 1.0)
		var u := (f - 0.11 * s) / (0.48 + 0.39 * s)
		if u <= 0 or u >= 1:
			continue
		var dir := Vector2.from_angle(i * TAU / 36.0 + phase)
		var r := rayon * (0.63 + 0.37 * s) * (1.0 - pow(1.0 - minf(1, 3 * u), 3))
		var pos: Vector2 = tir.centre + dir * plan.terrain * r - Vector2(0, u * (58 + 28 * s))
		var dim := Vector2(7 + s * 12, 3.8) * sin(PI * u)
		plan.grains.quad(pos, dim * tir.force, CYAN if i % 3 == 0 else MAUVE, -PI * 0.5, Lot.PRISME)

func _fleur(tir: Dictionary, f: float) -> void:
	var phase: float = tir.phase
	var alpha := 1 - smoothstep(0.39, 1.0, f)
	plan.champ(Plans.FLEUR, tir.centre, tir.rayon, f, phase, alpha)
	plan.flash(Plans.ROSE, tir.p, 122 * tir.force, f, phase, 1 - smoothstep(0.05, 0.55, f))
	# L'impulsion s'ouvre en corolle. Les pétales se replient en spirale.
	for i in 39:
		var s := fposmod(phase + 0.75488 * i + _phases[i], 1.0)
		var u := (f - 0.12 * s) / (0.67 + 0.21 * s)
		if u <= 0 or u >= 1:
			continue
		var angle := i * 2.4 + phase * TAU + u * (1.0 + s)
		var dir := Vector2.from_angle(angle)
		var rayon: float = tir.rayon * (0.55 + 0.45 * s) * (1 - pow(1 - minf(1, u * 2.3), 3)) * (1 - 0.55 * u * u)
		var pos: Vector2 = tir.centre + dir * plan.terrain * rayon
		var ouverture := sin(PI * u)
		pos.y -= 30 * (1 - u) + ouverture * (28 + 60 * s)
		var taille: float = ouverture * tir.force * (8.5 + 9.5 * s)
		if i % 4:
			var teinte := ROSE.lerp(Color("ffb580"), 0.58 * s)
			var largeur := 0.28 + absf(cos(7 * u + s)) * 0.47
			plan.grains.quad(pos, Vector2(1, largeur) * taille, teinte, angle + 1.9 * u, Lot.PETALE)
		else:
			plan.etoile(pos, taille, Color("ffe6a2"), angle)
	for cible: Vector2 in tir.cibles:
		plan.flash(Plans.ROSE, cible, 57, f, phase, 0.62 * alpha)
		for j in 3:
			var a := j * TAU / 3 + f * 4
			var pos := cible + Vector2.from_angle(a) * Vector2(1, 0.62) * (46 - 27 * f)
			plan.grains.quad(pos, Vector2(13, 9) * alpha, ROSE, a + PI * 0.5, Lot.PETALE)
