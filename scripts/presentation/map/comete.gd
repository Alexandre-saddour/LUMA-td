extends Node2D
## Les deux projectiles partagent le même historique de vol. Le ruban de feu
## et ses braises restent ici, les autres rendus sont dans projectile_fx.gd.

const PERSISTANCE := 0.78
const SILLAGE := 0.31
const PAS_PAR_SECONDE := 120.0
const Plans := preload("res://scripts/presentation/vfx/fx_canvas.gd")

class Vol:
	var id: String
	var ultime: bool
	var sol: Vector2
	var depart: Vector2
	var cible: Vector2
	var fleche: Vector2
	var normale: Vector2
	# Tracé en coordonnées de la carte, indépendant de l'orientation du noyau.
	var points := PackedVector2Array()
	var dates := PackedFloat64Array()
	var distances := PackedFloat32Array()
	var hauteur: float
	var duree: float
	var age: float
	var taille: float
	var variation: float
	var rayon: float
	var impact: float

	func _init(boule: Projectile, skin: GameSkin, projection: float) -> void:
		var tour := boule.source
		id = tour.definition.id
		ultime = tour.level == Plans.RANG_CINQ
		var style := skin.towers[id]
		sol = boule.position
		# Les trois tirs de réglage quittent la même bouche de canon.
		depart = tour.position + style.shot_origin(tour.level, boule.aim - boule.offset)
		hauteur = skin.creatures[boule.target.species.id].projectile_height
		cible = tour.position + boule.aim * Vector2(1, projection) - Vector2(0, hauteur)
		var delta := cible - depart
		var axe := delta.normalized()
		normale = axe.orthogonal()
		# Sur un tir vertical, incurver aussi de côté pour éviter un aller-retour sur place.
		var cote := Vector2(axe.y * (-1.0 if axe.x < 0 else 1.0), -absf(axe.x))
		var courbe := Vector2.UP.lerp(cote, 0.85 * (1.0 - smoothstep(0.1, 0.72, absf(axe.x))))
		fleche = courbe.normalized() * clampf(12.0 + 0.27 * delta.length(), 18.0, 110.0)
		# La réserve peut converger sur la même cible qu'un des deux autres tirs.
		if boule.module == "M005":
			fleche *= .40
		if id == "artillerie":
			fleche = courbe.normalized() * clampf(108.0 + delta.length() * 0.16, 120, 310)
			if boule.module == "M081":
				fleche *= .65 if boule.offset.x < 0 else .82
		points.append(depart)
		dates.append(0.0)
		distances.append(0.0)
		duree = boule.duration
		rayon = boule.radius
		taille = clampf(1.0 + (rayon - 112.0) / 230.0, 0.9, 1.3)
		if ultime:
			taille *= 1.37
		variation = fposmod(tour.slot * 0.618 + boule.target.id * 0.37 + tour.last_shot, 1.0)

	func suivre(boule: Projectile) -> void:
		var fin := minf(boule.elapsed, duree)
		if fin <= age:
			return
		sol = boule.position
		var but := sol - Vector2(0, hauteur + boule.target.jump_height)
		# À ×5, remplir les pas entre deux images. Une cible qui tourne ne
		# déplace jamais les points déjà traversés, même lors de l'impact.
		var pas := maxi(1, roundi((fin - age) * PAS_PAR_SECONDE))
		for i in range(1, pas + 1):
			var u := float(i) / pas
			var instant := lerpf(age, fin, u)
			var f := instant / duree
			var p := depart.lerp(cible.lerp(but, u), f) + fleche * (4.0 * f * (1.0 - f))
			distances.append(distances[-1] + points[-1].distance_to(p))
			points.append(p)
			dates.append(instant)
		age = fin
		cible = but

	func point(temps: float) -> Vector2:
		if temps <= 0.0:
			return depart
		if temps >= age:
			return points[-1]
		var i := dates.bsearch(temps)
		return points[i - 1].lerp(points[i], inverse_lerp(dates[i - 1], dates[i], temps))

var vols: Dictionary[Projectile, Vol] = {}
var impacts: Array[Vol] = []
var _temps := 0.0
var _projection := 1.0
var _skin: GameSkin
var _halo: Texture2D
var _trainees: Node2D
var _noyaux: Node2D
var _indices := PackedInt32Array()

func _ready() -> void:
	show_behind_parent = true
	_trainees = _plan(preload("res://scripts/presentation/map/comete_sillage.gdshader"), _rubans)
	_trainees.show_behind_parent = true
	_noyaux = _plan(preload("res://scripts/presentation/map/comete.gdshader"), _boules)

func _plan(shader: Shader, dessin: Callable) -> Node2D:
	var surface := ShaderMaterial.new()
	surface.shader = shader
	var plan := Node2D.new()
	plan.material = surface
	plan.draw.connect(dessin)
	add_child(plan)
	return plan

func _redessiner() -> void:
	_trainees.queue_redraw()
	queue_redraw()
	_noyaux.queue_redraw()

func reinitialiser(jeu: Simulation, style: GameSkin, lueur: Texture2D) -> void:
	vols.clear()
	impacts.clear()
	_temps = jeu.time
	_projection = jeu.board.route.y_scale
	_skin = style
	_halo = lueur
	_redessiner()

func exploser(boule: Projectile, temps: float) -> void:
	var vol := vols.get(boule) as Vol
	if not vol:
		vol = Vol.new(boule, _skin, _projection)
	vol.suivre(boule)
	# Les impacts attendent la synchronisation de l’horloge dans actualiser().
	vol.impact = temps
	impacts.append(vol)
	vols.erase(boule)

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
		if not vols.has(boule):
			vols[boule] = Vol.new(boule, _skin, _projection)
		vols[boule].suivre(boule)
	for i in range(impacts.size() - 1, -1, -1):
		if _temps - impacts[i].impact >= PERSISTANCE:
			impacts.remove_at(i)
	_redessiner()

func _boules() -> void:
	for vol in vols.values():
		if vol.id != "comete":
			continue
		var taille: float = vol.taille * lerpf(0.65, 1.0, smoothstep(0.0, 0.08, vol.age))
		var r := Vector2.ONE * 56.0 * taille
		var rect := Rect2(vol.point(vol.age) - r, 2.0 * r)
		_noyaux.draw_texture_rect(_halo, rect, false, Color(vol.age, vol.variation, 1.0))

func _rubans() -> void:
	for vol in vols.values():
		if vol.id != "comete":
			continue
		_ruban(vol, 0.0)
	for vol in impacts:
		if vol.id != "comete":
			continue
		if vol.impact > _temps:
			break
		_ruban(vol, _temps - vol.impact)

func _ruban(vol: Vol, apres: float) -> void:
	var t := vol.age + apres
	var alpha := 1.0 - smoothstep(0.0, 0.17, apres)
	if alpha <= 0.0 or vol.points.size() < 2:
		return
	var debut := maxi(0, vol.dates.bsearch(t - SILLAGE) - 1)
	var sommets := PackedVector2Array()
	var uv := PackedVector2Array()
	var couleurs := PackedColorArray()
	var segments := vol.points.size() - debut - 1
	# La topologie est la même pour tous les tirs. Réutiliser les deux triangles par segment.
	while _indices.size() < segments * 6:
		var j := int(_indices.size() / 3.0)
		_indices.append_array(PackedInt32Array([j, j + 1, j + 2, j + 2, j + 1, j + 3]))
	# Deux bords par point. La coordonnée longitudinale est la distance
	# parcourue et non une fraction de la longueur courante du ruban.
	for i in range(debut, vol.points.size()):
		var p := vol.points[i]
		var axe := vol.points[mini(i + 1, vol.points.size() - 1)] - vol.points[maxi(0, i - 1)]
		var vie := clampf(1.0 - (t - vol.dates[i]) / SILLAGE, 0.0, 1.0)
		var bord := axe.orthogonal().normalized() * (16.0 + 29.0 * vie) * vol.taille
		var x := vol.distances[i] / 48.0
		var recul := (vol.distances[-1] - vol.distances[i]) / vol.taille
		var parametres := Color(vie, t, vol.variation, alpha * smoothstep(0.0, 24.0, recul))
		sommets.append(p - bord)
		sommets.append(p + bord)
		uv.append(Vector2(x, -1.0))
		uv.append(Vector2(x, 1.0))
		couleurs.append(parametres)
		couleurs.append(parametres)
	RenderingServer.canvas_item_add_triangle_array(_trainees.get_canvas_item(), _indices.slice(0, segments * 6), sommets, couleurs, uv)

func _lueur(p: Vector2, r: float, couleur: Color) -> void:
	draw_texture_rect(_halo, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, couleur)

func _etoile(p: Vector2, r: float, alpha: float) -> void:
	draw_set_transform(p, 0, Vector2.ONE * r)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -1), Vector2(.19, -.19), Vector2(.83, 0),
			Vector2(.19, .19), Vector2(0, 1), Vector2(-.19, .19), Vector2(-.83, 0), Vector2(-.19, -.19)]),
			Color("fffce0", alpha))
	draw_set_transform(Vector2.ZERO)

func _etincelle(p: Vector2, queue: Vector2, r: float, alpha: float, etoile: bool) -> void:
	if r < 0.06 or alpha <= 0.0:
		return
	_lueur(p, 14.0 * r, Color("ff540b", alpha * 0.85))
	var rayon := 4.3 * r
	if queue.length_squared() > rayon * rayon:
		var cote := queue.orthogonal().normalized() * rayon
		# Trianguler près de l’origine pour garder la précision des petites étincelles sur les grands terrains.
		draw_set_transform(p)
		draw_colored_polygon(PackedVector2Array([-queue, cote, -cote]), Color("ff6921", alpha))
		draw_set_transform(Vector2.ZERO)
	draw_circle(p, rayon, Color("ff9c15", alpha), true, -1, true)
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
	# Chaque braise part dans le repère du tir à sa naissance, puis dérive seule.
	for i in range(maxi(1, vol.dates.bsearch(t - SILLAGE)), vol.points.size()):
		var f := (t - vol.dates[i]) / SILLAGE
		var axe := vol.points[i - 1].direction_to(vol.points[i])
		var cote := axe.orthogonal() * (-1.0 if i % 2 else 1.0)
		var grain := fposmod(i * 0.618 + vol.variation, 1.0)
		var vitesse := cote * (20.0 + 44.0 * grain) - axe * (9.0 + 17.0 * sin(i * 1.73))
		var p := vol.points[i] + vitesse * (1.0 - (1.0 - f) * (1.0 - f))
		p += Vector2.DOWN * 24.0 * f * f
		var r := (1.0 - f) * vol.taille * (0.53 + 0.55 * grain)
		var queue := (vitesse * (1.0 - f) + Vector2.DOWN * 24.0 * f) * 0.25 * r
		var alpha := smoothstep(0.0, 0.21, f) * minf(1.0, 2.6 * r) * force
		_etincelle(p, queue, r, alpha, i % 7 == 0)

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
	_onde(vol.sol, vol.rayon, age, angle)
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
		if vol.id != "comete":
			continue
		_sillage(vol, 0.0)
	for vol in impacts:
		if vol.id != "comete":
			continue
		if vol.impact > _temps:
			break
		var age := _temps - vol.impact
		_sillage(vol, age)
		_deflagration(vol, age)
