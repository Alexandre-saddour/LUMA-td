@tool
extends Node2D
## Les dunes jumelles. Le vent, les filets de sable et le fennec partagent
## le temps du décor. L’oasis reste immobile dans la vignette de l’atlas.

const HORIZON := preload("res://assets/atlas/desert/dunes/horizon.png")
const DESERT := "res://assets/atlas/desert/ile.png"
const REFLETS := [
	Vector3(925, 684, 18), Vector3(912, 694, 25), Vector3(923, 705, 11),
	Vector3(904, 716, 6), Vector3(838, 756, 12), Vector3(824, 765, 5),
	Vector3(983, 787, 9)
]
const OR := Color("ffed92")
const ECLATS := [Vector2(930, 691), Vector2(835, 754), Vector2(258, 648)]

@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _dos := $Dos as Sprite2D
@onready var _taille := _dos.scale
@onready var _gauche := $OreilleGauche as Sprite2D
@onready var _droite := $OreilleDroite as Sprite2D
@onready var _repos := Vector2(_gauche.rotation, _droite.rotation)
@onready var _palmier := $Palmier as Sprite2D
@onready var _rejet := $Rejet as Sprite2D
@onready var _aplomb := Vector2(_palmier.rotation, _rejet.rotation)
var _temps := 0.0
var _filet := PackedVector2Array()
var _teintes := PackedColorArray()
var _eclat := PackedVector2Array([
	Vector2.UP, Vector2(0.16, -0.22), Vector2(0.76, 0), Vector2(0.16, 0.22),
	Vector2.DOWN, Vector2(-0.16, 0.22), Vector2(-0.76, 0), Vector2(-0.16, -0.22)
])


func _ready() -> void:
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()
	_filet.resize(33)
	for i in _filet.size():
		_teintes.append(Color("ffb564", 0.6 * sin(PI * i / 32.0)))
	queue_redraw()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = HORIZON if visible else load(DESERT)
	_ile.get_node("CielOuest").visible = visible
	_ile.get_node("CielEst").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	_temps += delta
	# La tête et les pattes reposent sur le tapis pendant l’inspiration.
	var souffle := 0.5 - 0.5 * cos(_temps * 2.2)
	_dos.scale.y = _taille.y * (1.0 + 0.051 * souffle)
	var t := fposmod(_temps, 8.6)
	var sursaut := smoothstep(4.0, 4.12, t) - smoothstep(4.17, 4.49, t)
	_gauche.rotation = _repos.x + 0.084 * sursaut
	_droite.rotation = _repos.y - 0.068 * sursaut + 0.015 * souffle
	_palmier.rotation = _aplomb.x + 0.019 * sin(1.47 * _temps)
	_rejet.rotation = _aplomb.y + 0.024 * sin(1.47 * _temps - 0.76)
	queue_redraw()


func _vent(origine: Vector2, portee: float, phase: float) -> void:
	# La première tangente reste horizontale à la sortie de la crête.
	for j in 2:
		for i in _filet.size():
			var u := i / 32.0
			var onde := 14.0 * u + phase + j * 0.7 - 2.4 * _temps
			var y := -25.0 * smoothstep(0.0, 0.67, u) + u * (8.0 * sin(onde) - 7.0 * j)
			_filet[i] = origine + Vector2(u * portee, y)
		draw_polyline_colors(_filet, _teintes, 4.0 - 2.3 * j, true)
	for i in 15:
		var u := fposmod(_temps * 0.35 + i * 0.618 + phase, 1.0)
		var index := floori(u * 32.0)
		var pos := _filet[index].lerp(_filet[index + 1], u * 32.0 - index)
		pos.y += 9 * sin(i * 4.1)
		draw_circle(pos, 1.3 + 0.6 * cos(i * 3.1), Color(OR, 0.86 * sin(u * PI)), true, -1.0, true)


func _chute() -> void:
	# La chute accélère jusqu’au nuage. Les grains de poussière remontent en éventail.
	for i in 24:
		var u := fposmod(_temps * (0.85 + 0.06 * sin(i)) + 0.618 * i, 1.0)
		var point := Vector2(287 + 28 * sin(i * 4.65), 670 + 100 * (0.42 * u + 0.58 * u * u))
		var longueur := (7.0 + 4.0 * sin(i * 2.1)) * (0.5 + u)
		draw_line(point, point + Vector2(0, longueur), Color("fff7a4", 0.62 * sin(PI * u)), 1.7, true)
	for i in 17:
		var u := fposmod(_temps * 0.78 + i * 0.472, 1.0)
		var point := Vector2(285 + (29 + 65 * u) * sin(i * 8.1), 796 - u * (55 + 21 * sin(i)))
		draw_circle(point, 1.0 + sin(PI * u), Color(OR, 0.86 * sin(PI * u)), true, -1.0, true)


func _draw() -> void:
	if not is_node_ready():
		return
	_vent(Vector2(471, 144), 181.0, 0.0)
	_vent(Vector2(1377, 137), 210.0, 2.1)
	_chute()
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := 1.84 * _temps + 1.24 * i
		var centre := Vector2(p.x + 4 * sin(phase * 0.82), p.y + cos(phase))
		var rayon := (1.24 + 0.05 * p.z) * (0.92 + 0.14 * cos(phase))
		var bord := Vector2.RIGHT * (p.z * (0.94 + 0.15 * sin(phase)) - rayon)
		var reflet := Color("a5f4ce").lerp(Color("fffac2"), 0.66 + 0.34 * sin(phase))
		draw_line(centre - bord, centre + bord, reflet, 2.0 * rayon, true)
		draw_circle(centre - bord, rayon * 0.74, reflet, true, -1.0, true)
		draw_circle(centre + bord, rayon * 0.74, reflet, true, -1.0, true)
	for i in ECLATS.size():
		var taille := (5.0 + i) * pow(maxf(0.0, cos(_temps * 1.7 + 2.1 * i)), 10)
		if taille > 0.2:
			draw_set_transform(ECLATS[i], 0.0, Vector2.ONE * taille)
			draw_colored_polygon(_eclat, Color.WHITE)
