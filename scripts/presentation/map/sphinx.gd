@tool
extends Node2D
## L’oasis du sphinx. La statue observe la partie sans en modifier le déroulement.
const HORIZON := preload("res://assets/atlas/desert/sphinx/horizon.png")
const DESERT := "res://assets/atlas/desert/ile.png"
const REFLETS := [
	Vector3(1543, 252, 29), Vector3(1551, 268, 18), Vector3(1538, 278, 14),
	Vector3(1090, 369, 17), Vector3(1081, 378, 25), Vector3(1094, 387, 11),
	Vector3(1088, 397, 6), Vector3(1191, 372, 13), Vector3(1203, 379, 6),
	Vector3(328, 755, 19), Vector3(318, 765, 25), Vector3(322, 776, 8),
	Vector3(484, 805, 13), Vector3(473, 814, 5), Vector3(625, 809, 9),
	Vector3(1549, 666, 20), Vector3(1539, 674, 11), Vector3(1542, 682, 5),
	Vector3(1647, 679, 13), Vector3(1460, 737, 17), Vector3(1453, 747, 25),
	Vector3(1468, 755, 12), Vector3(1463, 763, 7)
]
const ECLATS := [Vector2(514, 109), Vector2(646, 155), Vector2(353, 789),
		Vector2(1119, 382), Vector2(1520, 754), Vector2(1547, 256)]
const ECUME := Color("e6ffff")
## Centre, altitude de départ, surface de réception et largeur dans le dessin.
@export_storage var cascades: PackedVector4Array

@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _palmier := $Palmier as Sprite2D
@onready var _rejet := $Rejet as Sprite2D
@onready var _repos := Vector2(_palmier.rotation, _rejet.rotation)
@onready var _lotus := $Lotus as Sprite2D
@onready var _fleur := $Nenuphar as Sprite2D
@onready var _surface := Vector2(_lotus.position.y, _fleur.position.y)
@onready var _yeux := $Eveil as Sprite2D
@onready var _paupiere := $Sommeil as Sprite2D
@onready var _regard := _yeux.transform
@onready var _eclat := $Eclat as Sprite2D
var _partie: Simulation
var _temps := 0.0
var _eveil := false
var _ouverture := 0.0
var _etoile := PackedVector2Array([
	Vector2.UP, Vector2(0.13, -0.17), Vector2(0.75, 0), Vector2(0.13, 0.17),
	Vector2.DOWN, Vector2(-0.13, 0.17), Vector2(-0.75, 0), Vector2(-0.13, -0.17)
])


func _ready() -> void:
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()
	_animer()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = HORIZON if visible else load(DESERT)
	_ile.get_node("CielOuest").visible = visible
	_ile.get_node("CielEst").visible = visible


func installer(partie: Simulation) -> void:
	_partie = partie
	_temps = 0.0
	_eveil = partie.open_portals > 1
	_ouverture = float(_eveil)
	_animer()


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if not is_visible_in_tree():
		return
	var eveil := _partie != null and _partie.open_portals > 1
	if delta <= 0.0 and eveil == _eveil:
		return
	_eveil = eveil
	_ouverture = move_toward(_ouverture, float(_eveil), delta * 3.2)
	_temps += delta
	_animer()


func _animer() -> void:
	_palmier.rotation = _repos.x + 0.027 * sin(1.34 * _temps)
	_rejet.rotation = _repos.y + 0.036 * sin(1.34 * _temps - 0.72)
	_lotus.position.y = _surface.x + 1.65 * sin(2.1 * _temps)
	_fleur.position.y = _surface.y + 1.0 * sin(2.2 * _temps - 0.48)
	# Le regard suit les vrais portails, même en préparation ou à la reprise.
	var phase := fposmod(_temps, 6.7)
	var battement := smoothstep(6.39, 6.51, phase) - smoothstep(6.56, 6.7, phase)
	var hauteur := smoothstep(0.0, 1.0, _ouverture) * (1.0 - battement)
	_yeux.visible = hauteur > 0.12
	# Maintenir le centre des iris sur le masque quand les yeux s'ouvrent.
	_yeux.scale.y = _regard.y.y * maxf(0.12, hauteur)
	_yeux.position.y = _regard.origin.y + 26.0 * (1.0 - hauteur)
	_paupiere.visible = not _yeux.visible
	var lueur := pow(maxf(0, cos(1.43 * _temps - 0.62)), 18)
	_eclat.modulate.a = lueur
	_eclat.rotation = _temps * 0.84
	queue_redraw()


func _cascade(chute: Vector4) -> void:
	var pied := Vector2(chute.x, chute.z)
	var rayon := chute.w * 0.5
	for i in 12:
		var u := fposmod(_temps * (1.25 + 0.18 * cos(i)) + 0.618 * i, 1.0)
		var pos := Vector2(chute.x + rayon * sin(4.23 * i) * 0.83, lerpf(chute.y, chute.z, u * u))
		var longueur := (u + 0.3) * (3.4 + 2.6 * sin(2.4 * i))
		draw_line(pos, pos + Vector2.DOWN * longueur, Color(ECUME, sin(PI * u) * 0.8), 1.6, true)
	for i in 10:
		var u := fposmod(_temps * 1.8 + 0.452 * i, 1.0)
		var p := Vector2((rayon + 19.0 * u) * cos(4.7 * i), -u * (1.0 - u) * (34 + 23 * cos(i)))
		draw_circle(pied + p, 1.7 - u, Color(ECUME, sin(PI * u)), true, -1.0, true)
	var onde := fposmod(_temps, 1.0)
	draw_set_transform(pied, 0.0, Vector2(1.0, 0.23))
	draw_arc(Vector2.ZERO, rayon + 10 + 20 * onde, 0.15, PI - 0.15, 24,
			Color(ECUME, 0.78 * (1 - onde)), 5.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if not is_node_ready():
		return
	for chute in cascades:
		_cascade(chute)
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := _temps * 1.71 + i * 1.4
		var point := Vector2(p.x + 4.0 * sin(phase), p.y + cos(phase))
		var reflet := Color("c9ffed").lerp(Color("fff6a2"), 0.69 + 0.31 * cos(phase))
		var largeur := p.z * (0.95 + 0.22 * sin(phase * 0.81))
		# L'anticrénelage reste constant en étirant seulement le halo.
		draw_set_transform(point, 0.0, Vector2(largeur, 1.9 + 0.05 * largeur))
		draw_circle(Vector2.ZERO, 1.0, Color(reflet, 0.36), true, -1.0, true)
		draw_set_transform(Vector2.ZERO)
		var bord := Vector2.RIGHT * (largeur * 0.84 - 1.5)
		draw_line(point - bord, point + bord, reflet, 2.4 + 0.066 * largeur, true)
		draw_circle(point - bord, 1.3, reflet, true, -1.0, true)
		draw_circle(point + bord, 1.3, reflet, true, -1.0, true)
	for i in ECLATS.size():
		var taille := (6 + i) * pow(maxf(0, cos(_temps * 1.67 + 2.37 * i)), 12)
		if taille > 0.25:
			draw_set_transform(ECLATS[i], 0.0, Vector2.ONE * taille)
			draw_colored_polygon(_etoile, Color.WHITE)
