@tool
extends Node2D
## Le huit céleste. Le temps du décor anime le port même en préparation.
const HORIZON := preload("res://assets/atlas/nacre/huit/horizon.png")
const VENT := preload("res://scripts/presentation/map/voilier.gdshader")
const REFLETS := [
	Vector3(944, 282, 14), Vector3(970, 326, 16), Vector3(955, 393, 9),
	Vector3(533, 449, 13), Vector3(551, 461, 8), Vector3(691, 467, 11),
	Vector3(1329, 448, 17), Vector3(1353, 459, 8), Vector3(1176, 489, 6),
	Vector3(743, 818, 14), Vector3(770, 844, 26), Vector3(851, 884, 21),
	Vector3(706, 934, 18), Vector3(932, 870, 37), Vector3(985, 922, 20),
	Vector3(1246, 897, 24), Vector3(1156, 994, 22)
]
@onready var _voilier := $Voilier as Node2D
@onready var _mouillage := _voilier.position
@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
var _temps := 0.0


func _ready() -> void:
	for toile in [$Voilier/Voile, $Voilier/Fanion]:
		var vent := ShaderMaterial.new()
		vent.shader = VENT
		vent.set_shader_parameter("fanion", toile == $Voilier/Fanion)
		toile.material = vent
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()
	_animer()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = HORIZON if visible else load(ExtendedSky.NACRE)
	_ile.get_node("CielEst").visible = visible
	_ile.get_node("CielOuest").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta > 0.0 and is_visible_in_tree():
		_temps += delta
		_animer()


func _animer() -> void:
	# La coque est au mouillage. Le mât, la voile et le fanion suivent le roulis.
	var houle := 2.45 * _temps
	_voilier.position = _mouillage + Vector2(0.0, 1.75 * sin(houle) + 0.55 * sin(1.7 * houle))
	_voilier.rotation = -0.015 * cos(houle) + 0.004 * sin(1.7 * houle)
	$Voilier/Voile.material.set_shader_parameter("instant", _temps)
	$Voilier/Fanion.material.set_shader_parameter("instant", _temps)
	queue_redraw()


func _draw() -> void:
	if not is_node_ready() or not visible:
		return
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := _temps * 1.78 + i * 2.13
		var rayon := Vector2(p.z * (0.78 + 0.22 * cos(phase)), 0)
		var centre := Vector2(p.x + sin(phase) * 4.0, p.y)
		draw_line(centre - rayon, centre + rayon, Color("c4ffff", 0.61 + 0.28 * sin(phase)), 2.8, true)
	# Le reflet de la voile se disperse vers l'avant du bassin.
	var eau := _voilier.position + Vector2(-32, 0)
	draw_set_transform(eau, 0.0, Vector2(1.0, 0.11))
	draw_circle(Vector2(0, 20), 92, Color("01448999"), true, -1.0, true)
	for i in 2:
		var cycle := fposmod(_temps * 0.45 + i * 0.5, 1.0)
		draw_arc(Vector2.ZERO, 69 + cycle * 66, -0.45, 3.25, 38,
				Color("c0ffff", 0.86 * sin(cycle * PI)), 22.0, true)
	draw_set_transform(Vector2.ZERO)
	for i in 18:
		var t := fposmod(_temps * 0.14 + i / 18.0, 1.0)
		var phase := t * 32.0 + _temps * 1.12
		var centre := eau + Vector2(19.0 * sin(phase) - 16.0, 8 + t * 113)
		var taille := (33.0 - 20.0 * t) * (0.85 + 0.39 * cos(t * 40.0 + _temps))
		var rayon := Vector2(taille, 2.7 + 1.3 * sin(phase * 2.2))
		draw_set_transform(centre, 0.0, rayon / 20.0)
		draw_circle(Vector2.ZERO, 20.0, Color("ffe04a", 1.0 - t * t), true, -1.0, true)
