extends Node2D
## Chorégraphie en pixels du dessin 1J-F. Tous les grains ont une trajectoire
## analytique, identique au ralenti, après une pause et dans l'aperçu du menu.

const PORTES := [Vector2(280, 461), Vector2(1392, 461)]
const COURONNE := Vector2(836, 76)
const CENTRE := Vector2(836, 200)
const EXPLOSION := 2.52
const SERRE := Vector2(832, 764)
const OR := Color("ffac3a")
const MIEL := Color("fff3a8")
const LAGON := Color("39dafa")
const ROSE := Color("ff688f")
const TEINTES := [LAGON, ROSE, OR]
const AXES := Vector2(1672.0 / 1920.0, 941.0 / 1080.0)

var _halo: Texture2D
var _routes: Array[Curve2D]
var _t: float
var _retrait: float
var _avance: float
var _nuit: float
var _grains: Array[Vector4] = []


func preparer(routes: Array[Curve2D], halo: Texture2D) -> void:
	_routes = routes
	_halo = halo
	var lumiere := CanvasItemMaterial.new()
	lumiere.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = lumiere
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 6125
	for i in 156:
		_grains.append(Vector4(hasard.randf(), hasard.randf(), hasard.randf(), hasard.randf()))


func dessiner(temps: float, retrait: float, avance: float, nuit: float) -> void:
	_t = temps
	_retrait = retrait
	_avance = avance
	_nuit = nuit
	queue_redraw()


func _draw() -> void:
	# La poussière remonte avec l'énergie aspirée par les deux arches.
	for i in 116:
		var g := _grains[i]
		var phase := fposmod(g.y + _t * (0.28 + g.w * 0.26), 1.0)
		var p := Vector2(g.x * 1672 + sin(g.y * TAU + _t) * 32, g.z * 980 - 92 * phase)
		var force := sin(phase * PI) * _nuit
		_etoile(p, (2.5 + g.w * 5.5) * force, Color(MIEL, force * 0.75), g.w + _t * 0.4)
	if _t < 2.81:
		for i in 2:
			_affluent(i)
			_vol(i)
	_sacre()
	if _t > 2.84:
		_piste(2, _avance, 1.0)
	if _t > 4.93:
		_gerbe(SERRE, _t - 4.93, 0.89, 205, 64)
		_pulsation(SERRE, _t - 4.93, 0.74, 175, MIEL)


func _lueur(p: Vector2, rayon: float, couleur: Color) -> void:
	var taille := Vector2.ONE * rayon
	draw_texture_rect(_halo, Rect2(p - taille, taille * 2.0), false, couleur)


func _etoile(p: Vector2, rayon: float, couleur: Color, angle := 0.0) -> void:
	if rayon < 0.65:
		return
	var u := Vector2.from_angle(angle) * rayon
	var v := u.orthogonal()
	var a := u * 0.20
	var b := v * 0.20
	draw_colored_polygon(PackedVector2Array([p + u, p + a + b, p + v * 1.4, p - a + b,
			p - u, p - a - b, p - v * 1.4, p + a - b]), couleur)


func _comete(p: Vector2, rayon: float, couleur: Color, force: float) -> void:
	_lueur(p, rayon * 5.2, Color(couleur, force * 0.43))
	_lueur(p, rayon * 2.1, Color(couleur, force * 0.72))
	draw_circle(p, rayon * 0.52, Color(MIEL, force), true, -1.0, true)
	_etoile(p, rayon * 1.84, Color(Color.WHITE, force), _t * 3.6)


func _piste(i: int, progression: float, sens: float) -> void:
	var force := smoothstep(-0.02, 0.03, progression) * (1.0 - smoothstep(0.99, 1.06, progression))
	if force <= 0.0:
		return
	var axe := _routes[i]
	var longueur := axe.get_baked_length()
	var s := clampf(progression, 0.0, 1.0) * longueur
	var teinte: Color = TEINTES[i]
	var largeur := 23.0 if i == 2 else 16.0
	for j in 52:
		var u := 1.0 - j / 52.0
		var distance := s - j * 7 * sens
		if distance < 0.0 or distance > longueur:
			break
		var pose := axe.sample_baked_with_rotation(distance)
		var p := pose.origin * AXES
		if j % 3 == 0:
			_lueur(p, largeur * 2.3, Color(teinte, 0.24 * u * force))
		var g := _grains[j]
		var poussiere := p + pose.y * (g.y - 0.5) * (125.0 - 92.0 * u)
		_etoile(poussiere, u * (4.0 + g.w * 8.0), Color(MIEL, force * u), g.z * PI)
	_comete(axe.sample_baked(s) * AXES, largeur, teinte, force)


func _affluent(i: int) -> void:
	if _t > 2.04:
		return
	_piste(i, _retrait, -1.0)
	var p: Vector2 = PORTES[i]
	var teinte: Color = TEINTES[i]
	var aspiration := smoothstep(0.5, 1.15, _t) * (1.0 - smoothstep(1.34, 1.58, _t))
	var sens := 1 - 2 * i
	for j in 42:
		var g := _grains[j]
		var u := fposmod(g.w - _t * 1.35, 1.0)
		var angle := sens * (g.x * TAU + 7.0 * _t - 4.0 * u)
		var pos := p + Vector2.from_angle(angle) * u * 115.0
		_etoile(pos, (2.0 + 7.0 * g.z) * aspiration, Color(MIEL, sin(u * PI) * aspiration), angle)
	var r := 72.0 - smoothstep(1.10, 1.50, _t) * 68.0
	for j in 3:
		var a := sens * (_t * 5.75 + j * TAU / 3.0)
		draw_arc(p, r, a, a + 1.83, 44, Color(teinte, aspiration), 3.0, true)
		_etoile(p + Vector2.from_angle(a) * r, 12.0 * aspiration, MIEL, a)
	_lueur(p, 132, Color(teinte, aspiration * 0.7))
	_pulsation(p, _t - 1.33, 0.6, 121, teinte)


func _vol(i: int) -> void:
	# Deux rubans à contre-rotation. Les courbes se croisent puis se
	# resserrent au-dessus du sceau avant la percussion de la couronne.
	var t := (_t - 1.38) / 1.14
	if t <= 0.0 or t > 1.26:
		return
	var force := smoothstep(0.0, 0.09, t) * (1.0 - smoothstep(1.0, 1.21, t))
	var teinte: Color = TEINTES[i]
	var tete := _orbite(i, minf(t, 1.0))
	var precedent := tete
	for j in 55:
		var u := t - j * 0.0048
		if u < 0.0:
			break
		if u > 1.0:
			continue
		var p := _orbite(i, u)
		var k := 1.0 - j / 55.0
		var alpha := force * k
		draw_line(precedent, p, Color(teinte, alpha * 0.73), 21.0 * k, true)
		draw_line(precedent, p, Color(MIEL, alpha), 7.0 * k, true)
		if j % 2 == 0:
			_lueur(p, 48.0, Color(teinte, alpha * 0.16 * clampf(precedent.distance_to(p) / 5.0, 0.0, 1.0)))
		var g := _grains[j]
		var dep := (p - precedent).normalized().orthogonal() * (g.x - 0.5) * (20.0 + 102.0 * (1.0 - k))
		_etoile(p + dep, 9.0 * k * g.y, Color(MIEL, alpha), _t + g.z)
		precedent = p
	_comete(tete, 24.0, teinte, force)


func _orbite(i: int, t: float) -> Vector2:
	var s := 1.0 - 2.0 * i
	var u := lerpf(t, smoothstep(0.0, 1.0, t), 0.54)
	var x := 556.0 * (1.0 - u) * cos(PI * (2.15 * u - 0.22 * sin(TAU * u)))
	var y := 461.0 - 285.0 * u + 83.0 * sin(TAU * u) + s * 34.0 * sin(PI * u)
	return Vector2(836.0 - s * x, y)


func _sacre() -> void:
	var t := _t - EXPLOSION
	if t < -0.75:
		return
	var charge := smoothstep(-0.75, 0.0, t) * (1.0 - smoothstep(0.0, 0.86, t))
	var r := 121.0 - 40.0 * smoothstep(-0.70, 0.0, t) + 188.0 * (1.0 - pow(1.0 - clampf(t, 0, 1), 3))
	if charge > 0.0:
		_lueur(CENTRE, 216.0, Color(OR, charge * 0.28))
		draw_arc(CENTRE, r, 0, TAU, 120, Color(OR, charge), 2.0, true)
		for j in 12:
			var a := j * PI / 6.0 + t * 1.9
			var p := CENTRE + Vector2.from_angle(a) * r
			draw_arc(CENTRE, r + 12.0, a + 0.07, a + 0.45, 16, Color(MIEL, charge * 0.83), 2.5, true)
			_etoile(p, (16.0 if j % 3 == 0 else 8.0) * charge, MIEL, a)
		_comete(COURONNE, 17.0, MIEL, charge * 0.66)
	if t <= 0.0:
		return
	_pulsation(CENTRE, t, 0.94, 420, OR)
	_gerbe(CENTRE, t, 1.43, 581, 156)
	if t < 0.70:
		var k := sin(pow(t / 0.7, 0.48) * PI)
		for j in 28:
			var v := Vector2.from_angle(TAU * j / 28.0 + t * 0.26)
			var n := v.orthogonal() * 12.0 * k
			var p := CENTRE + v * 64.0
			draw_colored_polygon(PackedVector2Array([p + n, p + v * (134 + 277 * _grains[j].x) * k, p - n]),
					Color(OR, 0.27 * k))


func _pulsation(p: Vector2, age: float, duree: float, rayon: float, couleur: Color) -> void:
	if age <= 0.0 or age >= duree:
		return
	var k := age / duree
	var e := 1.0 - pow(1.0 - k, 3.0)
	var r := rayon * e
	var a := pow(1.0 - k, 2.0)
	_lueur(p, rayon * 0.76, Color(couleur, a * 0.55))
	draw_arc(p, r, 0, TAU, 144, Color(MIEL, a), 1.0 + 5.0 * a, true)
	draw_arc(p, r * 0.82, 0, TAU, 144, Color(couleur, a), 1.5, true)


func _gerbe(p: Vector2, age: float, duree: float, rayon: float, nombre: int) -> void:
	if age <= 0.0 or age >= duree:
		return
	for i in nombre:
		var g := _grains[i]
		var k := age / (duree * (0.43 + 0.57 * g.z))
		if k >= 1.0:
			continue
		var v := Vector2.from_angle(TAU * g.x)
		var d := rayon * (0.25 + 0.75 * g.y)
		var q := p + v * d * (1.0 - pow(1.0 - k, 3.0)) + Vector2.DOWN * k * k * 98.0
		var taille := (5.0 + 11.0 * g.w) * (1.0 - k)
		var couleur := Color(MIEL if i % 3 else LAGON, 1.0 - k)
		if i % 2:
			_etoile(q, taille, couleur, TAU * (g.z + k))
		else:
			draw_line(q, q - v * taille * 2.6, couleur, taille * 0.31, true)
		if i % 4 == 0:
			_lueur(q, 38.0, Color(OR, couleur.a * 0.43))
