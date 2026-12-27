@tool
extends Node2D
## Le ciel, l'horloge de l'observatoire et les narvals partagent le temps du décor.
const NUIT := preload("res://assets/atlas/glace/glacier/nuit.png")
const AURORE := preload("res://scripts/presentation/map/polaire.gdshader")
const GLACE := "res://assets/atlas/glace/ile.png"
const POINTES := [
	Vector2(789, 149), Vector2(837, 182), Vector2(880, 214), Vector2(266, 555),
	Vector2(1606, 650), Vector2(441, 714), Vector2(1236, 797), Vector2(812, 876),
	Vector2(462, 486), Vector2(1132, 519), Vector2(1429, 723)
]

@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _roue := $Observatoire/Roue as Sprite2D
@onready var _astre := $Observatoire/Etoile as Sprite2D
@onready var _satellite := $Observatoire/Satellite as Sprite2D
@onready var _orbite := $Observatoire/Orbite as Sprite2D
@onready var _grand := $Narval as Node2D
@onready var _petit := $Petit as Node2D
@onready var _depart := _grand.position
@onready var _suite := _petit.position
var _voiles := ShaderMaterial.new()
var _temps := 0.0


func _ready() -> void:
	_voiles.shader = AURORE
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = NUIT if visible else load(GLACE)
	_ile.material = _voiles if visible else null
	_ile.get_node("Ouest").visible = visible
	_ile.get_node("Est").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	_temps += delta
	_voiles.set_shader_parameter("instant", _temps)
	_roue.rotation = _temps * 0.084
	_astre.rotation = -0.22 * sin(_temps * 0.61)
	_astre.scale = Vector2.ONE * (0.50 + 0.038 * sin(_temps * 1.72))
	var angle := _temps * 0.62
	_satellite.position = Vector2(107.0 * cos(angle), 27.0 * sin(angle)).rotated(_orbite.rotation)
	_satellite.scale = Vector2.ONE * (0.50 + 0.09 * sin(angle))
	_nager(_grand, _depart, _temps)
	_nager(_petit, _suite, _temps * 1.28 - 1.1)
	queue_redraw()


func _nager(animal: Node2D, repos: Vector2, phase: float) -> void:
	animal.position = repos + Vector2(9.0 * sin(0.53 * phase), 7.5 * sin(1.34 * phase))
	animal.rotation = 0.07 + 0.045 * cos(1.34 * phase)
	animal.get_node("Queue").rotation = 0.155 * sin(phase * 2.68)
	animal.get_node("Nageoire").rotation = 0.22 * sin(phase * 1.34 + 1.2)
	var ouvert := fposmod(phase + 2.0, 5.6) > 0.17
	animal.get_node("Oeil").visible = ouvert
	animal.get_node("Repos").visible = not ouvert


func _eclat(centre: Vector2, rayon: float, alpha: float) -> void:
	var couleur := Color("fbffff", alpha)
	draw_line(centre - Vector2.UP * rayon, centre + Vector2.UP * rayon, couleur, 1.7, true)
	draw_line(centre - Vector2.RIGHT * rayon, centre + Vector2.RIGHT * rayon, couleur, 1.5, true)


func _draw() -> void:
	for i in POINTES.size():
		var feu := pow(maxf(0.0, sin(_temps * 1.67 + 2.29 * i)), 14.0)
		if feu > 0.07:
			_eclat(POINTES[i], 6.6 * feu, feu)
	# Filets lumineux accélérant sous le seuil. L'écume se dissout dans le nuage.
	for i in 18:
		var t := fposmod(_temps * (0.64 + 0.1 * (i % 3)) + 0.382 * i, 1.0)
		var x := (i * 41 % 101) - 50
		var point := Vector2(1430 + x * (1.0 + 0.14 * t), 764.0 + 129.0 * t * t)
		var brillance := sin(PI * t)
		draw_line(point, point + Vector2(x * t * 0.07, 4.0 + 16.0 * t),
				Color("efffff", 0.73 * brillance), 2.1, true)
		var goutte := Vector2(1430 + x * (1.0 + t), 893.0 - (80 + i * 6) * t * (1.0 - t))
		draw_circle(goutte, 2.5 * (1.0 - t), Color("efffff", brillance), true, -1.0, true)
	# Le sillage suit les corps, sous les deux nageoires.
	for animal: Node2D in [_grand, _petit]:
		for i in 6:
			var t := fposmod(0.42 * _temps + i * 0.167, 1.0)
			var p := animal.transform * Vector2(-85 - 124 * t, 14 + 31 * t + 16 * sin(i * 5.3))
			_eclat(p, (2.5 + i * 0.37) * animal.scale.x, 0.94 * sin(PI * t))
