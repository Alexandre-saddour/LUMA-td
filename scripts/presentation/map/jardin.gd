@tool
extends Node2D
## Le ciel, les accessoires et le relief reviennent ensemble au fond de Nacre
## si le dessin est périmé. Aucun mouvement n'utilise l'horloge de la machine.
const Activites := preload("res://ville/archipel/vie/activites.gd")
const BLANC := Color("fbffff")
const REFLETS := [
	Vector3(502, 430, 14), Vector3(619, 418, 13), Vector3(1393, 425, 11),
	Vector3(1326, 467, 17), Vector3(852, 567, 24), Vector3(792, 594, 12),
	Vector3(715, 575, 17), Vector3(861, 674, 22), Vector3(873, 852, 21),
	Vector3(590, 944, 24), Vector3(1337, 916, 17), Vector3(1522, 887, 26)
]
@export var cascades: PackedVector4Array
@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _flamme := $Flamme as Sprite2D
@onready var _lanterne := $Lanterne as Node2D
@onready var _barque := $Barque as Sprite2D
@onready var _voilier := $Voilier as Sprite2D
@onready var _voile := $Voile as Sprite2D
@onready var _amarrage := _barque.position
@onready var _ouest := _voilier.position
@onready var _est := _voile.position
@onready var _jardinier := $Jardinier as Node2D
var _temps := 0.0
var _pont := Vector2.ZERO


func _ready() -> void:
	_lanterne.draw.connect(_eclairer)
	if not _chemin or not _ile:
		return
	_chemin.geometrie_changee.connect(_suivre)
	_suivre()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = load(ExtendedSky.JARDIN if visible else ExtendedSky.NACRE)
	if visible:
		var ponts := preload("terrain/pont.gd").trouver(
				_chemin.courbes(), _chemin.cours[0], _chemin.largeur / absf(_chemin.scale.x), _chemin.projection_y)
		if ponts.size() == 1:
			_pont = ponts[0].pose.origin
	queue_redraw()


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	_temps += delta
	_lanterne.queue_redraw()
	_flamme.rotation = 0.06 * sin(_temps * 4.2) + 0.03 * sin(_temps * 7.0)
	_flamme.scale.y = _flamme.scale.x * (0.95 + 0.13 * sin(_temps * 5.2))
	_barque.position = _amarrage + Vector2(1.7 * sin(_temps * 1.5), 1.45 * sin(_temps * 2.45))
	_barque.rotation = sin(_temps * 2.45 + 1.0) * 0.048
	_voilier.position = _ouest + Vector2(sin(_temps * 0.24) * 34.0, sin(_temps * 2.1))
	_voile.position = _est + Vector2(-sin(_temps * 0.19) * 24.0, sin(_temps * 2.3) * 0.8)
	_jardinier.actualiser(_temps)
	queue_redraw()


func _eclairer() -> void:
	# Le ciel de jour et les nuages clairs atténuent le contraste.
	Activites.lanterne(_lanterne, _temps, Vector2.ZERO, 258.0, 1.75)


func _draw() -> void:
	if not visible:
		return
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := _temps * 1.65 + 2.6 * i
		var r := Vector2(p.z * (0.79 + 0.18 * cos(phase)), 0)
		var centre := Vector2(p.x + sin(phase) * 4.0, p.y)
		draw_line(centre - r, centre + r, Color("a6ffff", 0.55 + 0.23 * cos(phase)), 3.1, true)
	for chute in cascades:
		_chute(chute.x, chute.y, chute.z, chute.w)
	# Le scintillement vient de la lanterne et se prolonge après la voûte.
	for depart in [Vector2(962, 399), _pont + Vector2(7, 188)]:
		for i in 8:
			var t := fposmod(_temps * 0.31 + i * 0.13, 1.0)
			var centre: Vector2 = depart + Vector2(sin(29.0 * t) * 14.0, t * 86.0)
			var r := Vector2(9.0 + 8.0 * sin(t * PI), 0)
			draw_line(centre - r, centre + r, Color("fff7a4", sin(PI * t) * 0.83), 2.8, true)


func _chute(x: float, haut: float, bas: float, largeur: float) -> void:
	var k := largeur / 100.0
	for i in 5:
		var t := fposmod(_temps * (1.35 + (i % 3) * 0.19) + i * 0.43, 1.0)
		var debut := Vector2(x + ((i - 2) * 17.0 + t * 6.0) * k, lerpf(haut + 7, bas - 4.0, t * t))
		var fin := Vector2(debut.x, minf(debut.y + (7.0 + 8.0 * t) * k, bas))
		draw_line(debut, fin, Color(BLANC, sin(PI * t) * 0.85), 2.9 * k, true)
	for i in 7:
		var t := sin(_temps * 6.5 + i * 2.6)
		var centre := Vector2(x + (i - 3) * 14.0 * k, bas - (3.0 + 2.5 * t) * k)
		draw_circle(centre, k * (7.1 + t), BLANC, true, -1.0, true)
	# Deux ondes elliptiques, en aval seulement.
	for i in 2:
		var t := fposmod(_temps * 0.65 + i * 0.5, 1.0)
		var r := k * lerpf(42.0, 76.0, t)
		draw_set_transform(Vector2(x, bas), 0.0, Vector2(1.0, 0.21))
		draw_arc(Vector2.ZERO, r, 0.3 + i * 0.81, 2.12 + i * 0.7,
				26, Color(BLANC, sin(t * PI) * 0.93), 8.0, true)
	draw_set_transform(Vector2.ZERO)
