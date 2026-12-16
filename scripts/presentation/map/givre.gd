extends Node2D
## La glace se dessine sur le terrain. Seuls l’éclat de la tour et la neige
## passent devant les créatures. Le temps de jeu pilote les deux plans.

const DUREE := 0.80
const PLANCHE := preload("res://assets/recherche/Technologies.png")
const CRISTAUX := Rect2(941, 314, 313, 313)
const BLANC := Color("f6ffff")
const AZUR := Color("6befff")
const FACETTE_BLEUE := [Vector2.RIGHT, Vector2(0, -0.38), Vector2(-0.75, 0)]
const FACETTE_CLAIRE := [Vector2.RIGHT, Vector2(0, 0.38), Vector2(-0.75, 0)]

class Souffle:
	var debut: float
	var centre: Vector2
	var sommet: Vector2
	var rayon: float
	var angle: float
	var variation: float
	var teinte: Color
	var force: float
	var opacite := 1.0

	func _init(tour: TowerState, style: TowerSkin, temps: float) -> void:
		debut = temps
		centre = tour.position
		var dessin := style.base_rect(tour.level)
		sommet = centre + Vector2.DOWN * (dessin.position.y + dessin.size.y * 0.21)
		rayon = tour.radius
		angle = tour.aim.angle()
		variation = fposmod(tour.slot * 0.618 + temps * 0.47, 1.0)
		teinte = style.color
		force = 1.0 + 0.085 * tour.level

var souffles: Array[Souffle] = []
var _temps := 0.0
var _projection := Vector2.ONE
var _halo: Texture2D
var _sol: Node2D
var _cristaux: Node2D
var _skin: GameSkin

func installer(portee: Node2D, halo: Texture2D) -> void:
	_halo = halo
	show_behind_parent = true
	_sol = Node2D.new()
	_sol.show_behind_parent = true
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://scripts/presentation/map/givre.gdshader")
	_sol.material = surface
	_sol.draw.connect(_dessiner_sol)
	portee.add_child(_sol)
	_cristaux = Node2D.new()
	_cristaux.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cristaux.draw.connect(_dessiner_cristaux)
	_sol.add_child(_cristaux)

func reinitialiser(jeu: Simulation, style: GameSkin) -> void:
	souffles.clear()
	_temps = jeu.time
	_projection = Vector2(1.0, jeu.board.route.y_scale)
	_skin = style
	_redessiner()

func lancer(tour: TowerState, temps: float) -> void:
	souffles.append(Souffle.new(tour, _skin.towers[tour.definition.id], temps))

func actualiser(temps: float) -> void:
	if souffles.is_empty() or temps == _temps:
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
		souffle.opacite = maxf(0.48, 1.0 / (1.0 + 0.45 * cumul))
	_redessiner()

func _redessiner() -> void:
	_sol.queue_redraw()
	_cristaux.queue_redraw()
	queue_redraw()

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

func _lueur(plan: Node2D, p: Vector2, taille: Vector2, couleur: Color) -> void:
	plan.draw_texture_rect(_halo, Rect2(p - taille, taille * 2.0), false, couleur)

func _reflet(plan: Node2D, p: Vector2, taille: float, alpha: float) -> void:
	var r := Vector2(0.88, 1.12) * taille
	plan.draw_texture_rect(_skin.images.etoile, Rect2(p - r, r * 2.0), false, Color(0.86, 1.32, 2.6, alpha))

func _dessiner_cristaux() -> void:
	for souffle in souffles:
		var f := (_temps - souffle.debut) / DUREE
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
			_lueur(_cristaux, pied, Vector2(1.04, 0.36) * largeur, Color(AZUR, alpha * 0.88))
			var rect := Rect2(Vector2(-largeur * 0.5, -h * 0.90), Vector2(largeur, h))
			_cristaux.draw_set_transform(pied, 0.26 * dir.x * jaillir)
			_cristaux.draw_texture_rect_region(PLANCHE, rect, CRISTAUX, Color(1.05, 1.14, 1.20, alpha))
			var reflet := sin(PI * clampf((u - 0.12) * 2.4, 0.0, 1.0))
			if reflet > 0.0:
				_reflet(_cristaux, Vector2(0, -h * 0.78), 13.0 * reflet, reflet * alpha)
			_cristaux.draw_set_transform(Vector2.ZERO)

func _eclat(p: Vector2, angle: float, taille: float, alpha: float) -> void:
	draw_set_transform(p, angle, Vector2.ONE * taille)
	draw_colored_polygon(FACETTE_BLEUE, Color("57cdff", alpha))
	draw_colored_polygon(FACETTE_CLAIRE, Color(BLANC, alpha))
	draw_set_transform(Vector2.ZERO)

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
			draw_set_transform(p, angle + 1.6 * u)
			draw_texture_rect(_skin.images.flocon, Rect2(Vector2.ONE * -cote * 0.5, Vector2.ONE * cote), false, Color(1.28, 1.12, 1.16, alpha))
			draw_set_transform(Vector2.ZERO)
		elif i % 6 == 1:
			_eclat(p, angle + 3.2 * u, r * 3.9 * alpha, alpha)
		elif i % 3 == 0:
			var eclat := sin(PI * u) * (0.7 + 0.3 * cos(15.0 * u + i))
			_lueur(self, p, Vector2.ONE * 17 * eclat, Color(AZUR, alpha))
			_reflet(self, p, r * 4.2 * eclat, alpha)
		else:
			_lueur(self, p, Vector2.ONE * r * 4.0, Color(AZUR, alpha * 0.8))
			draw_circle(p, r * alpha, Color(BLANC, alpha), true, -1, true)

func _draw() -> void:
	for souffle in souffles:
		var f := (_temps - souffle.debut) / DUREE
		if f < 0.34:
			var flash := 1.0 - smoothstep(0.0, 0.34, f)
			_lueur(self, souffle.sommet, Vector2(95, 78) * souffle.force, Color(AZUR, flash * 0.76))
			_reflet(self, souffle.sommet, 35 * flash * souffle.force, flash)
		_neige(souffle, f)
