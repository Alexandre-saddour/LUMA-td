@tool
extends Node2D
## Le sillon d'opale. La lunette suit le passage de l'étoile.
const CIEL := preload("res://assets/atlas/nacre/opale/ciel.png")
const FORMES := preload("res://scripts/presentation/vfx/formes.gd")
const PARTICULES := preload("res://assets/particules.png")
const CYCLE := 8.8
const ASTRES := [Vector2(807, 93), Vector2(876, 44), Vector2(1338, 62),
		Vector2(1397, 91), Vector2(1461, 36), Vector2(1765, 52)]
## Centre de la lèvre, largeur et hauteur de chaque chute du relief.
@export var chutes: Array[Vector4] = []
@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _lunette := $Lunette as Sprite2D
@onready var _lampes := [$Lanterne1, $Lanterne2, $Lanterne3]
var _temps := 0.0
var _phase := 0.0
var _trainee := PackedVector2Array()
var _couleurs := PackedColorArray()
var _lueur: Rect2 = FORMES.regions[FORMES.LUEUR]
var _etoile := PackedVector2Array()
var _reflet := PackedVector2Array([Vector2.UP, Vector2(.16, -.18), Vector2(.8, 0), Vector2(.16, .18),
		Vector2.DOWN, Vector2(-.16, .18), Vector2(-.8, 0), Vector2(-.16, -.18)])


func _ready() -> void:
	_lueur.position *= FORMES.COTE
	_lueur.size *= FORMES.COTE
	_trainee.resize(25)
	_couleurs.resize(25)
	for i in 10:
		_etoile.append(Vector2.UP.rotated(i * PI / 5.0) * (1.0 if i % 2 == 0 else .52))
	if _ile and _chemin:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()
	_animer()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = CIEL if visible else load(ExtendedSky.NACRE)
	_ile.get_node("CielOuest").visible = visible
	_ile.get_node("CielEst").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta > 0.0 and is_visible_in_tree():
		_temps += delta
		_animer()


func _animer() -> void:
	_phase = fposmod(_temps + 1.89, CYCLE)
	var t := _phase
	_lunette.rotation = -.43 - .24 * (smoothstep(.42, 2.45, t) - smoothstep(4.4, 7.3, t))
	for i in _lampes.size():
		_lampes[i].rotation = .078 * sin(1.95 * _temps + i * .79)
	queue_redraw()


func _passage(t: float) -> Vector2:
	return Vector2(1112, 74).bezier_interpolate(
			Vector2(1006, 93), Vector2(892, 126), Vector2(780, 149), t)


func _cascade(chute: Vector4) -> void:
	var k := chute.z / 50.0
	var hauteur := chute.w / k
	draw_set_transform(Vector2(chute.x, chute.y), 0.0, Vector2.ONE * k)
	# Les filets s'allongent en accélérant puis se perdent dans l'écume.
	for i in 7:
		var t := fposmod(_temps * (1.21 + .12 * (i % 3)) + i * .37 + chute.x, 1.0)
		var x := i * 6.1 - 19.0
		var y := 7.0 + (hauteur - 13.0) * t * t
		var debut := maxf(6.0, y - 25.0 * t)
		draw_line(Vector2(x, debut), Vector2(x, y), Color(.89, 1., 1., .72 * sin(t * PI)), 1.9, true)
	for i in 8:
		var t := fposmod(_temps * 1.66 + i * .37 + chute.y, 1.0)
		var x := (5.0 + (i % 4) * 6.0 + 14.0 * t) * (1.0 if i % 2 else -1.0)
		var y := hauteur - 4.0 - (44.0 + 15.0 * (i % 3)) * t * (1.0 - t) + 8.0 * t
		draw_circle(Vector2(x, y), 2.8 - t, Color(.86, 1., 1., sin(t * PI)), true, -1.0, true)


func _draw() -> void:
	if not is_node_ready():
		return
	for chute in chutes:
		_cascade(chute)
	for i in ASTRES.size():
		var eclat := maxf(0., cos(1.67 * _temps + i * 2.23))
		if eclat > .15:
			draw_set_transform(ASTRES[i], 0., Vector2.ONE * (6. + 5. * eclat))
			draw_colored_polygon(_reflet, Color(1., .95, .96, eclat * .92))
	draw_set_transform(Vector2.ZERO)
	var t := _phase
	if t <= .64 or t >= 2.98:
		return
	var alpha := smoothstep(.64, 1.16, t) - smoothstep(2.3, 2.98, t)
	var u := (t - .64) / 2.34
	var depart := maxf(0., u - .62)
	for i in _trainee.size():
		var f := float(i) / (_trainee.size() - 1)
		_trainee[i] = _passage(lerpf(depart, u, f))
		_couleurs[i] = Color(1., .74 + .26 * f, .99, alpha * f)
	draw_polyline_colors(_trainee, _couleurs, 3.25, true)
	var tete := _trainee[-1]
	draw_texture_rect_region(PARTICULES, Rect2(tete - Vector2(40, 40), Vector2(80, 80)),
			_lueur, Color(1., .61, .26, alpha))
	draw_set_transform(tete, -.38 + .47 * u, Vector2.ONE * 13.4)
	draw_colored_polygon(_etoile, Color(1., .99, .79, alpha))
