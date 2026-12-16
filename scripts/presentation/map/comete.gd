extends Node2D
## Les traînées, les braises et les ondes suivent l’horloge de la simulation.

const PLANCHE := preload("res://assets/recherche/Technologies.png")
const EXPLOSION := Rect2(0, 314, 313, 313)
const PERSISTANCE := 0.78
const SILLAGE := 0.16

class Vol:
	var depart: Vector2
	var cible_initiale: Vector2
	var cible: Vector2
	var hauteur: float
	var duree: float
	var age: float
	var taille: float
	var variation: float
	var rayon: float
	var impact: float

	func _init(boule: Projectile, skin: GameSkin, projection: float) -> void:
		var tour := boule.source
		var style := skin.towers[tour.definition.id]
		depart = tour.position + style.shot_origin(tour.level, boule.aim)
		hauteur = skin.creatures[boule.target.species.id].projectile_height
		cible_initiale = tour.position + boule.aim * Vector2(1, projection) - Vector2(0, hauteur)
		duree = boule.duration
		rayon = boule.radius
		taille = clampf(1.0 + (rayon - 112.0) / 230.0, 0.9, 1.3)
		variation = fposmod(tour.slot * 0.618 + boule.target.id * 0.37 + tour.last_shot, 1.0)

	func suivre(boule: Projectile) -> void:
		age = minf(boule.elapsed, duree)
		cible = boule.position - Vector2(0, hauteur)

	# Reconstituer la courbe à un instant donné garde une traînée continue même à ×5.
	func point(temps: float) -> Vector2:
		var f := clampf(temps / duree, 0.0, 1.0)
		var but := cible_initiale.lerp(cible, clampf(temps / maxf(age, 0.00001), 0.0, 1.0))
		return depart.lerp(but, f) + Vector2.UP * sin(f * PI) * 46.0

var vols: Dictionary[Projectile, Vol] = {}
var impacts: Array[Vol] = []
var _temps := 0.0
var _projection := 1.0
var _skin: GameSkin
var _halo: Texture2D
var _flammes: Node2D

func _ready() -> void:
	show_behind_parent = true
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://scripts/presentation/map/comete.gdshader")
	_flammes = Node2D.new()
	_flammes.material = surface
	_flammes.draw.connect(_boules)
	add_child(_flammes)

func reinitialiser(jeu: Simulation, style: GameSkin, lueur: Texture2D) -> void:
	vols.clear()
	impacts.clear()
	_temps = jeu.time
	_projection = jeu.board.route.y_scale
	_skin = style
	_halo = lueur
	queue_redraw()
	_flammes.queue_redraw()

func exploser(boule: Projectile, temps: float) -> void:
	var vol := vols.get(boule) as Vol
	if not vol:
		vol = Vol.new(boule, _skin, _projection)
	vol.suivre(boule)
	vol.impact = temps
	impacts.append(vol)
	vols.erase(boule)
	_flammes.queue_redraw()

func actualiser(jeu: Simulation) -> void:
	if jeu.time == _temps:
		return
	_temps = jeu.time
	if vols.is_empty() and impacts.is_empty() and jeu.projectiles.is_empty():
		return
	for boule in vols.keys():
		if boule not in jeu.projectiles:
			vols.erase(boule)
	for boule in jeu.projectiles:
		if _skin.towers[boule.source.definition.id].effect != "comet":
			continue
		if not vols.has(boule):
			vols[boule] = Vol.new(boule, _skin, _projection)
		vols[boule].suivre(boule)
	while not impacts.is_empty() and _temps - impacts.front().impact >= PERSISTANCE:
		impacts.pop_front()
	queue_redraw()
	_flammes.queue_redraw()

func _boules() -> void:
	for vol in vols.values():
		var pointe: Vector2 = vol.point(vol.age)
		var vitesse: Vector2 = pointe - vol.point(vol.age - 0.043)
		var longueur := clampf(pointe.distance_to(vol.depart) / 116.0, 0.0, 1.0)
		var taille: float = vol.taille * lerpf(0.65, 1.0, smoothstep(0.0, 0.08, vol.age))
		_flammes.draw_set_transform(pointe, vitesse.angle(), Vector2.ONE * taille)
		var phase: float = vol.age * 1.65 + vol.variation * 0.16
		_flammes.draw_texture_rect(_halo, Rect2(-126, -51, 180, 102), false, Color(longueur, phase, 1.0))
	_flammes.draw_set_transform(Vector2.ZERO)

func _lueur(p: Vector2, r: float, couleur: Color) -> void:
	draw_texture_rect(_halo, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, couleur)

func _etoile(p: Vector2, r: float, alpha: float) -> void:
	draw_texture_rect(_skin.images.etoile, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(1.3, 1.25, 1.35, alpha))

func _etincelle(p: Vector2, queue: Vector2, r: float, alpha: float, etoile: bool) -> void:
	if r < 0.06:
		return
	var cote := queue.orthogonal().normalized() * 4.3 * r
	_lueur(p, 14.0 * r, Color("ff540b", alpha * 0.85))
	draw_colored_polygon(PackedVector2Array([p - queue, p + cote, p - cote]), Color("ff6921", alpha))
	draw_circle(p, 4.3 * r, Color("ff9c15", alpha), true, -1, true)
	if etoile:
		_etoile(p, 12.5 * r, alpha)
	else:
		draw_circle(p, 3.2 * r, Color("fffac8", alpha), true, -1, true)

func _sillage(vol: Vol, apres: float) -> void:
	if apres >= SILLAGE:
		return
	var t := vol.age + apres
	var force := 1.0 - apres / SILLAGE
	if t < 0.15:
		var flash := 1.0 - t / 0.15
		_lueur(vol.depart, 67, Color("ff9c18", flash))
		_etoile(vol.depart, 38.0 * flash, flash)
	# Espacer les particules dans le temps, indépendamment du nombre d’images.
	var derniere := floori(vol.age * 120)
	for i in range(maxi(0, derniere - 19), derniere + 1):
		var naissance := i / 120.0
		var f := (t - naissance) / SILLAGE
		if f >= 1.0:
			continue
		var p := vol.point(naissance)
		var angle := i * 2.4 + vol.variation * TAU
		var vitesse := Vector2.from_angle(angle) * (29.0 + i % 5 * 7.0)
		var r := (1.0 - f) * vol.taille
		_lueur(p, 31.0 * r, Color("ff4d1e", 0.48 * r))
		p += vitesse * sqrt(f) + Vector2.DOWN * 16.0 * f * f
		var alpha := minf(1.0, 2.1 * r) * force
		_etincelle(p, vitesse * 0.33 * r, r, alpha, i % 4 == 0)

func _onde(p: Vector2, rayon: float, age: float, angle: float) -> void:
	var f := clampf(age / 0.45, 0.0, 1.0)
	if f >= 1.0:
		return
	var r := rayon * (1.0 - pow(1.0 - f, 3))
	var u := 1.0 - f
	draw_set_transform(p, 0.0, Vector2(1, _projection))
	draw_circle(Vector2.ZERO, r, Color("ff7a28", 0.26 * u))
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color("ff4f32", u * 0.88), u * 14 + 1, true)
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color("fff49b", u), u * 6 + 1, true)
	for i in 6:
		var debut := angle + i * TAU / 6 + f * 0.8
		draw_arc(Vector2.ZERO, r * 0.90, debut, debut + 0.66 * u, 14, Color("fffcd5", u), 3.6 * u, true)
	draw_set_transform(Vector2.ZERO)

func _deflagration(vol: Vol, age: float) -> void:
	var p := vol.cible
	var angle := vol.variation * TAU
	_onde(p + Vector2(0, vol.hauteur), vol.rayon, age, angle)
	var f := age / PERSISTANCE
	var eclat := 1.0 - smoothstep(0.04, 0.31, age)
	_lueur(p, vol.rayon * 1.18, Color("ff8d16", 0.84 * eclat))
	# Les fragments s’éloignent du point d’impact et retombent en s’éteignant.
	for i in 27:
		var a := angle + i * 2.4 + 0.12 * sin(i * 5.1)
		var u := age / (0.44 + (i % 7) * 0.055)
		if u >= 1.0:
			continue
		var direction := Vector2.from_angle(a) * Vector2(1.0, _projection)
		var distance := vol.rayon * (0.72 + 0.56 * fposmod(i * 0.59, 1.0))
		var v := direction * distance + Vector2.UP * (i % 4) * 15.0
		var pos := p + v * (1.0 - pow(1.0 - u, 3)) + Vector2.DOWN * (82.0 * u * u)
		var queue := (v * 0.29 * (1.0 - u) + Vector2.DOWN * 16.0 * u) * (1.0 - u)
		var alpha := 1.0 - smoothstep(0.45, 1.0, u)
		var r := (1.0 - u) * vol.taille
		_etincelle(pos, queue, r, alpha, i % 5 == 0)
	# Le cœur se déploie puis laisse s’élever de petites bouffées incandescentes.
	if age < 0.46:
		var vague := 1.0 - smoothstep(0.13, 0.46, age)
		var taille := (0.40 + 0.96 * (1.0 - pow(1.0 - minf(1.0, age / 0.19), 3))) * vol.rayon
		var centre := p + Vector2.UP * (taille * 0.13 + age * 63)
		draw_texture_rect_region(PLANCHE, Rect2(centre - Vector2.ONE * taille * 0.5, Vector2.ONE * taille), EXPLOSION, Color(1, 1, 1, vague))
		_lueur(p, 72 * eclat, Color("fffb97", eclat))
		_etoile(p, 48 * eclat, eclat)
	for i in 8:
		var u := f + i % 3 * 0.064
		if u >= 1.0:
			continue
		var pos := p + Vector2(sin(angle + i * 2.4) * 57.0 * sqrt(u), -u * (85.0 + i * 7.0))
		var r := sin(u * PI) * 4.5
		_lueur(pos, r * 4.0, Color("ff6c14", 1.0 - u))
		draw_circle(pos, r, Color("ffce44").lerp(Color("f8532d", 0), u), true, -1, true)

func _draw() -> void:
	for vol in vols.values():
		_sillage(vol, 0.0)
	for vol in impacts:
		var age := _temps - vol.impact
		_sillage(vol, age)
		_deflagration(vol, age)
