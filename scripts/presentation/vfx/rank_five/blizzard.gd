extends RefCounted
## Chaque rafale est un trait de vent qui s'enroule en bout de course.
## La neige et la poudreuse suivent le même courant, même entre deux tirs.
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Lot := Plans.Lot
const GIVRE := Color("71eaff")
const NEIGE := Color("f5ffff")
const CIEL := Color("399cff")
const PROGRAMME := preload("res://scripts/presentation/vfx/rank_five/blizzard.gdshader")

var sol: Lot
var fond: Lot
var avant: Lot

func _init(terrain: Node2D, air: Node2D) -> void:
	sol = Lot.new(terrain, PROGRAMME, true)
	fond = Lot.new(terrain, Plans.PARTICULE, true)
	avant = Lot.new(air, Plans.PARTICULE)

func vider() -> void:
	sol.vider()
	fond.vider()
	avant.vider()

func dessiner(tour: TowerState, projection: Vector2, temps: float, alpha: float) -> void:
	var origine := tour.position
	var rayon := tour.radius
	var taille := rayon * projection
	var t := temps + tour.slot * 1.729
	var phase := fposmod(t / 12.0, 1.0) * 255.0
	var sursaut := 1.0 - smoothstep(0.0, .35, temps - tour.last_shot)
	sol.quad(origine, taille * 1.02, Color(floor(phase) / 255.0, fposmod(phase, 1.0), sursaut, alpha))
	# Les boucles basses passent devant la tour. Les hautes restent derrière.
	for i in 6:
		var y := (i - 2.5) * .287 + .061 * sin(t * 2.2 + i * 1.4)
		var u := fposmod(t * (.60 + .074 * (i % 3)) + .382 * i, 1.0)
		var limite := sqrt(1.0 - y * y)
		var x := lerpf(-.72, .82, u) * limite
		var p := origine + (Vector2(x, y - x * .14) * taille)
		var plan := avant if i >= 4 else fond
		var force := alpha * smoothstep(0.0, .21, u) * (1.0 - smoothstep(.71, 1.0, u))
		var echelle := rayon * (.092 + .023 * (i % 3))
		var longueur := minf((x + limite) * rayon * .93, rayon * (.56 + .48 * u))
		_rafale(plan, p, echelle, longueur, u, i, force)
	_neige(origine, taille, t, alpha, sursaut)

func _rafale(plan: Lot, p: Vector2, r: float, longueur: float, u: float, i: int, alpha: float) -> void:
	if alpha < .02:
		return
	var angle := -.12 + .10 * sin(TAU * u + 2.7 * i)
	var axe := Vector2.from_angle(angle)
	var haut := axe.orthogonal() * (-1.0 if i == 0 or i == 3 else 1.0)
	var courbe := smoothstep(.16, .79, u)
	var arc := courbe * PI * 1.84
	var ligne := PackedVector2Array()
	# Les points sont ordonnés de la pointe au sillage pour effiler le trait.
	for j in 17:
		var a := arc * (1.0 - j / 17.0)
		var v := axe * sin(a) - haut * cos(a)
		ligne.append(p + (haut + v * (1.0 - a * .10)) * r)
	for j in 15:
		var f := j / 14.0
		ligne.append(p - axe * longueur * f + haut * r * f * (sin(f * 4.8 + i + u * PI) * .73 - .14))
	var largeur := r * .171
	var pas := .86 / (ligne.size() - 1)
	plan.ruban(ligne, largeur * 3.1, Color(CIEL, .50 * alpha), pas)
	plan.ruban(ligne, largeur, Color(GIVRE, .98 * alpha), pas)
	# Filet parallèle qui se détache du courant principal.
	var filet := PackedVector2Array()
	for j in 14:
		filet.append(ligne[j + 17] - haut * r * (.22 + .24 * sin(j * .31 + u * 3)) - axe * r * .52)
	plan.ruban(filet, largeur * .72, Color(NEIGE, alpha * .85), .84 / 13)
	plan.quad(ligne[0], Vector2.ONE * largeur * 1.25, Color(NEIGE, alpha), 0, Lot.BRUME)

func _neige(origine: Vector2, taille: Vector2, t: float, alpha: float, sursaut: float) -> void:
	for i in 78:
		var graine := fposmod(.75488 * i + .59, 1.0)
		var y := (graine - .5) * 1.83
		var limite := sqrt(1.0 - y * y)
		var u := fposmod(t * (.68 + .41 * fposmod(.435 * i, 1.0)) + .56984 * i, 1.0)
		var x := (u * 2.0 - 1.0) * limite
		var phase := u * TAU + 1.8 * i
		var p := origine + Vector2(x, y - x * .14 + .056 * sin(phase)) * taille
		var a := alpha * smoothstep(.0, .2, u) * (1 - smoothstep(.76, 1.0, u))
		var angle := -.12 + .17 * cos(phase)
		var r := 1.0 + .57 * sin(7.21 * i) + .25 * sursaut
		if i % 9 == 0:
			avant.quad(p, Vector2.ONE * 17 * r, Color(CIEL, .52 * a), 0, Lot.BRUME)
			avant.quad(p, Vector2.ONE * 11 * r, Color(GIVRE, a), phase, Lot.FLOCON)
		elif i % 3 == 0:
			avant.quad(p, Vector2(26 * r, 1.8), Color(NEIGE, .74 * a), angle, Lot.TRAIT)
		else:
			var plan := fond if i % 2 else avant
			plan.quad(p, Vector2(6.6, 2.8) * r, Color(NEIGE, a), angle, Lot.BRUME)
			if i % 5 == 0:
				plan.quad(p, Vector2.ONE * r * 9, Color(GIVRE, a), phase, Lot.ETOILE)
