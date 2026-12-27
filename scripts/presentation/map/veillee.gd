@tool
extends Node2D
## Les lampions et le renard avancent sur le temps du décor, pause comprise.
const CIEL := preload("res://assets/atlas/glace/volutes/aurore.png")
const VOILES := preload("res://scripts/presentation/map/polaire.gdshader")
const GLACE := "res://assets/atlas/glace/ile.png"
const POINTES := [
	Vector2(476, 59), Vector2(476, 173), Vector2(288, 513),
	Vector2(637, 188), Vector2(485, 611), Vector2(1424, 117),
	Vector2(1601, 62), Vector2(1256, 174), Vector2(1644, 499),
	Vector2(944, 660), Vector2(934, 958), Vector2(1510, 781), Vector2(421, 767)
]

@onready var _fond := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _tete := $Renard/Tete as Node2D
@onready var _oreille_gauche := $Renard/Tete/Gauche as Sprite2D
@onready var _oreille_droite := $Renard/Tete/Droite as Sprite2D
@onready var _regard := $Renard/Tete/Regard as Sprite2D
@onready var _repos := $Renard/Tete/Repos as Sprite2D
@onready var _queue := $Renard/Queue as Sprite2D
@onready var _lueur := $Lueur as Sprite2D
@onready var _depart := _lueur.position
@onready var _pivot := _tete.position
@onready var _lampions := $Lampions.get_children()
var _attaches: Array[Vector2] = []
var _aurore := ShaderMaterial.new()
var _temps := 0.0


func _ready() -> void:
	for lampe: Sprite2D in _lampions:
		_attaches.append(lampe.position)
	_aurore.shader = VOILES
	if _chemin and _fond:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_fond.texture = CIEL if visible else load(GLACE)
	_fond.material = _aurore if visible else null
	_fond.get_node("Ouest").visible = visible
	_fond.get_node("Est").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	_temps += delta
	_aurore.set_shader_parameter("instant", _temps)
	for i in _lampions.size():
		var lampe := _lampions[i] as Sprite2D
		var vent := 0.74 * _temps + i * 0.92
		lampe.position = _attaches[i] + Vector2(10 * sin(vent), 17 * sin(vent * 1.22 + i))
		lampe.rotation = 0.13 * cos(vent) + 0.038 * sin(vent * 2.4)
		lampe.self_modulate.g = 0.94 + 0.06 * sin(vent * 5.7)
	_renard()
	queue_redraw()


func _renard() -> void:
	# La tête suit la hauteur de la luciole. Le sursaut des oreilles
	# précède le clignement et la queue bat plus lentement.
	var souffle := sin(_temps * 2.41)
	var balancier := _temps * 1.26
	var bond := Vector2(4.0 * sin(balancier), 16.0 * sin(balancier * 1.65))
	_lueur.position = _depart + bond
	_lueur.scale = Vector2.ONE * (0.44 + 0.079 * sin(_temps * 4.52))
	_lueur.rotation = 0.55 * _temps
	_tete.position = _pivot + Vector2(0, 1.45 * souffle + 0.068 * bond.y)
	_tete.rotation = -0.07 + 0.0059 * bond.y
	_queue.rotation = 0.105 * sin(balancier - 0.33) + 0.023 * souffle
	var ecoute := pow(maxf(0.0, cos(_temps * 1.75)), 24.0)
	_oreille_gauche.rotation = -0.28 + ecoute * 0.25
	_oreille_droite.rotation = 0.29 - 0.092 * ecoute + 0.03 * souffle
	var ferme := fposmod(_temps + 1.41, 3.59) < 0.16
	_regard.visible = not ferme
	_repos.visible = ferme


func _draw() -> void:
	for i in POINTES.size():
		var eclat := pow(maxf(0.0, sin(_temps * 1.81 + i * 2.2)), 12.0)
		if eclat < 0.06:
			continue
		var p: Vector2 = POINTES[i]
		var l := (12.0 if i in [0, 5, 6] else 7.0) * eclat
		var ton := Color("fffde6", eclat)
		draw_line(p - Vector2.UP * l, p + Vector2.UP * l, ton, 1.9, true)
		draw_line(p - Vector2.RIGHT * l, p + Vector2.RIGHT * l, ton, 1.6, true)
