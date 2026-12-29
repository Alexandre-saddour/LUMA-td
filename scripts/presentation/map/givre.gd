extends Node2D
## La glace se dessine sur le terrain. Seuls l’éclat de la tour et la neige
## passent devant les créatures. Le temps de jeu pilote les deux plans.

const DUREE := 0.80
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")
const Blizzard := preload("res://scripts/presentation/vfx/rank_five/blizzard.gd")
const Lot := Plans.Lot
const PARTICULE := Plans.PARTICULE
const AZUR := Color("6befff")

class Souffle:
	var debut: float
	var centre: Vector2
	var sommet: Vector2
	var rayon: float
	var angle: float
	var variation: float
	var teinte: Color
	var force: float
	var ultime: bool
	var opacite := 1.0

	func _init(tour: TowerState, style: TowerSkin, temps: float) -> void:
		debut = temps
		centre = tour.position
		sommet = centre + style.shot_origin(tour.level, tour.aim)
		rayon = tour.radius
		angle = tour.aim.angle()
		variation = fposmod(tour.slot * 0.618 + temps * 0.47, 1.0)
		teinte = style.color
		force = 1.0 + 0.085 * tour.level
		ultime = not tour.specialization.is_empty()

var souffles: Array[Souffle] = []
var vent: Blizzard
var _tempetes: Array[TowerState] = []
var _temps := 0.0
var _projection := Vector2.ONE
var _halo: Texture2D
var _sol: Node2D
var _aurores: Lot
var _cristaux: Lot
var _flocons: Lot
var _skin: GameSkin

func installer(portee: Node2D, halo: Texture2D) -> void:
	_halo = halo
	show_behind_parent = true
	vent = Blizzard.new(portee, self)
	_sol = Node2D.new()
	_sol.show_behind_parent = true
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://scripts/presentation/map/givre.gdshader")
	_sol.material = surface
	_sol.draw.connect(_dessiner_sol)
	portee.add_child(_sol)
	_aurores = Lot.new(_sol, Plans.SOL_V)
	_cristaux = Lot.new(_sol, PARTICULE)
	_flocons = Lot.new(self, PARTICULE)

func reinitialiser(jeu: Simulation, style: GameSkin) -> void:
	souffles.clear()
	_tempetes.clear()
	vent.vider()
	_temps = jeu.time
	_projection = Vector2(1.0, jeu.board.route.y_scale)
	_skin = style
	_actualiser_vent(jeu)
	_redessiner()

func lancer(tour: TowerState, temps: float, point := Vector2.INF, rayon := 0.0) -> void:
	var souffle := Souffle.new(tour, _skin.towers[tour.definition.id], temps)
	if point.is_finite():
		souffle.centre = point
		souffle.sommet = point
		souffle.rayon = rayon
	souffles.append(souffle)

func _actualiser_vent(jeu: Simulation) -> void:
	var nombre := _tempetes.size()
	_tempetes.clear()
	for tour in jeu.towers:
		if tour and tour.specialization == TowerRank.BLIZZARD:
			_tempetes.append(tour)
	if _tempetes.size() == nombre and (_tempetes.is_empty() or jeu.time == _temps):
		return
	vent.vider()
	for tour in _tempetes:
		var cumul := 0.0
		for autre in _tempetes:
			if autre != tour:
				var d := jeu.board.route.distance(tour.position, autre.position)
				cumul += 1.0 - smoothstep(.1, .84, d / (tour.radius + autre.radius))
		vent.dessiner(tour, _projection, jeu.time, maxf(.36, 1.0 / sqrt(1 + cumul)))

func actualiser(jeu: Simulation, effets: Array) -> void:
	_actualiser_vent(jeu)
	var temps := jeu.time
	if souffles.is_empty() or temps == _temps:
		_temps = temps
		return
	_temps = temps
	while not souffles.is_empty() and _temps - souffles.front().debut >= DUREE:
		souffles.pop_front()
	# Limiter la lumière cumulée uniquement lorsque deux vagues se superposent.
	for souffle in souffles:
		var cumul := 0.0
		for autre in souffles:
			if souffle == autre:
				continue
			var age := (_temps - autre.debut) / DUREE
			var ecart := ((autre.centre - souffle.centre) / _projection).length()
			var couverture := 1.0 - smoothstep(0.3, 1.0, ecart / (souffle.rayon + autre.rayon))
			cumul += couverture * smoothstep(0.0, 0.21, age) * (1.0 - smoothstep(0.4, 0.8, age))
		if souffle.ultime:
			for onde: Dictionary in effets:
				if onde.nom == "impulsion":
					cumul += Plans.couverture(onde.centre - souffle.centre, onde.rayon + souffle.rayon,
							_projection, (_temps - onde.debut) / onde.vie)
		souffle.opacite = maxf(0.35 if souffle.ultime else 0.48, 1.0 / (1.0 + 0.45 * cumul))
	_redessiner()

func _redessiner() -> void:
	_sol.queue_redraw()
	_aurores.vider()
	_cristaux.vider()
	_flocons.vider()
	_dessiner_cristaux()
	_dessiner_neige()

func _dessiner_sol() -> void:
	for souffle in souffles:
		var f := (_temps - souffle.debut) / DUREE
		# Orienter une branche vers la cible avant la projection du terrain.
		var pose := Transform2D(souffle.angle, Vector2.ZERO).scaled(_projection)
		pose.origin = souffle.centre
		_sol.draw_set_transform_matrix(pose)
		var r := Vector2.ONE * souffle.rayon * 1.06
		var parametres := Color(souffle.teinte.r, souffle.teinte.g, f, souffle.opacite)
		_sol.draw_texture_rect(_halo, Rect2(-r, r * 2.0), false, parametres)

func _dessiner_cristaux() -> void:
	for souffle in souffles:
		var f := (_temps - souffle.debut) / DUREE
		if souffle.ultime:
			_banquise(souffle, f)
		for i in 6:
			var variante := fposmod(souffle.variation + i * 0.618, 1.0)
			var u := (f - 0.21 - variante * 0.10) / 0.63
			if u <= 0.0 or u >= 1.0:
				continue
			var dir := Vector2.from_angle(souffle.angle + i * TAU / 6.0)
			var pied := souffle.centre + dir * _projection * (souffle.rayon * 0.91)
			var echelle := (37.0 + variante * 28.0) * souffle.force
			var jaillir := 1.0 - pow(1.0 - minf(1.0, u * 4.0), 3)
			var fonte := smoothstep(0.38, 0.95, u)
			var alpha := (1.0 - fonte) * souffle.opacite
			var h := echelle * jaillir * (1.0 + 0.10 * sin(11 * u) - 0.38 * fonte)
			var largeur := echelle * (0.52 + 0.37 * jaillir)
			_cristaux.quad(pied, Vector2(1.04, 0.36) * largeur, Color(AZUR, alpha * 0.88), 0, Lot.BRUME)
			# Bouquet de prismes aux angles et hauteurs décalés.
			for j in [-1, 1, 0]:
				var angle: float = -PI * 0.5 + (0.26 * dir.x + j * 0.59) * jaillir
				var longueur: float = h * (0.51 if j == 0 else 0.31 + 0.05 * j)
				var teinte := AZUR if j == 0 else Color("4caaff")
				var coeur := pied + Vector2.from_angle(angle) * longueur * 0.87
				_cristaux.quad(coeur, Vector2(longueur, largeur * 0.21), Color(teinte, alpha), angle, Lot.PRISME)
			var reflet := sin(PI * clampf((u - 0.12) * 2.4, 0.0, 1.0))
			var pointe := pied + Vector2.UP.rotated(0.26 * dir.x * jaillir) * h * 0.86
			_cristaux.quad(pointe, Vector2.ONE * 18 * reflet, Color(AZUR, reflet * alpha), 0, Lot.ETOILE)

## L'aurore est derrière les six flèches. Leur reflet balaie la couronne
## avant qu'elles se brisent et que les fragments soient emportés.
func _banquise(souffle: Souffle, f: float) -> void:
	var phase := souffle.variation
	var alpha := souffle.opacite * smoothstep(0.06, 0.29, f) * (1 - smoothstep(0.60, 0.94, f))
	var rayon := souffle.rayon * (1 - pow(1 - minf(1, f * 2.8), 3))
	_aurores.quad(souffle.centre, _projection * rayon * 1.05, Color(f, phase, 0, alpha), 0, Plans.AURORE)
	for i in 6:
		var u := clampf((f - 0.13 - 0.032 * i) / 0.70, 0.0, 1.0)
		if u <= 0 or u >= 1:
			continue
		var a := souffle.angle + (i + 0.5) * TAU / 6
		var dir := Vector2.from_angle(a)
		var pied := souffle.centre + dir * _projection * souffle.rayon * 0.80
		var hauteur := (119 + 35 * sin(a) + 32 * absf(dir.x)) * (1 - pow(1 - minf(1, u * 3.8), 4))
		var fonte := smoothstep(0.45, 0.93, u)
		var reflet := maxf(0, 1 - absf(u - 0.35) * 5.3)
		var angle := -PI * 0.5 + dir.x * 0.40 * (1 + 0.32 * fonte)
		var axe := Vector2.from_angle(angle)
		var longueur := hauteur * (1 - 0.49 * fonte)
		var sommet := pied + axe * longueur
		var eclat := Color("327eff").lerp(AZUR, reflet)
		var opacite := (1 - fonte) * souffle.opacite
		_cristaux.quad(pied, Vector2(57, 27), Color(AZUR, opacite * 0.91), 0, Lot.BRUME)
		_cristaux.quad(pied.lerp(sommet, 0.47), Vector2(longueur * 0.57, 26), Color(eclat, opacite), angle, Lot.PRISME)
		_cristaux.quad(sommet, Vector2.ONE * 54 * reflet, Color(AZUR, opacite * 0.7), 0, Lot.BRUME)
		_flocons.quad(sommet, Vector2(32, 46) * reflet, Color(AZUR, opacite), angle, Lot.ETOILE)
		for j in 4:
			var v := (u - 0.47 - j * 0.036) / 0.42
			if v <= 0 or v >= 1:
				continue
			var vitesse := Vector2.from_angle(a + j * 2.4) * 53 + Vector2.UP * 66
			var p := pied + axe * hauteur * (0.53 + 0.13 * j) + vitesse * v + Vector2.DOWN * 137 * v * v
			var teinte := Color(AZUR if j % 2 else Color("878cff"), souffle.opacite * (1.0 - v))
			_flocons.quad(p, Vector2(18, 7) * (1 - v), teinte, angle + v * (5.0 + j), Lot.PRISME)

func _neige(souffle: Souffle, f: float) -> void:
	# La poussée initiale éparpille les éclats. Ils retombent en tournoyant.
	for i in 48:
		var graine := fposmod(0.75488 * i + souffle.variation, 1.0)
		var u := (f - 0.13 * graine) / (0.63 + 0.055 * (i % 5))
		if u <= 0.0 or u >= 1.0:
			continue
		var angle := i * 2.4 + souffle.variation * TAU + 0.62 * u
		var distance := souffle.rayon * lerpf(0.56, 1.03, graine) * (1.0 - pow(1.0 - u, 3.2))
		var p := souffle.centre + Vector2.from_angle(angle) * _projection * distance
		p.y -= (1.0 - u) * (28.0 + u * (94 + (i % 5) * 34))
		var alpha := smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.48, 1.0, u)) * souffle.opacite
		if alpha < 0.03:
			continue
		var r := (1.5 + graine * 1.65) * souffle.force
		if i % 6 == 0:
			var cote := (13.0 + 8.0 * graine) * souffle.force * sin(PI * u)
			_flocons.quad(p, Vector2.ONE * cote * 0.63, Color(AZUR, alpha), angle + 1.6 * u, Lot.FLOCON)
		elif i % 6 == 1:
			_flocons.quad(p, Vector2(3.9, 1.6) * r * alpha, Color(AZUR, alpha), angle + 3.2 * u, Lot.PRISME)
		elif i % 3 == 0:
			var eclat := sin(PI * u) * (0.7 + 0.3 * cos(15.0 * u + i))
			_flocons.quad(p, Vector2.ONE * 17 * eclat, Color(AZUR, alpha), 0, Lot.BRUME)
			_flocons.quad(p, Vector2.ONE * r * 5 * eclat, Color(AZUR, alpha), 0, Lot.ETOILE)
		else:
			_flocons.quad(p, Vector2.ONE * r * 4.0, Color(AZUR, alpha * 0.8), 0, Lot.BRUME)
			_flocons.quad(p, Vector2.ONE * r * 2 * alpha, Color("f6ffff", alpha), 0, Lot.BRUME)

func _dessiner_neige() -> void:
	for souffle in souffles:
		var f := (_temps - souffle.debut) / DUREE
		if f < 0.34:
			var flash := 1.0 - smoothstep(0.0, 0.34, f)
			_flocons.quad(souffle.sommet, Vector2(95, 78) * souffle.force, Color(AZUR, flash * 0.76), 0, Lot.BRUME)
			_flocons.quad(souffle.sommet, Vector2.ONE * 42 * flash * souffle.force, Color(AZUR, flash), 0, Lot.ETOILE)
		_neige(souffle, f)
