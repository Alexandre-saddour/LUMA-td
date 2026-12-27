@tool
extends Node2D
## Le ciel, l'eau et le phoque suivent la même horloge que le plateau.
const HORIZON := preload("res://assets/atlas/glace/pont/horizon.png")
const LUMIERE := preload("res://scripts/presentation/map/fjord.gdshader")
const GLACE := "res://assets/atlas/glace/ile.png"
const POINTES := [
	Vector2(669, 164), Vector2(704, 212), Vector2(1698, 491), Vector2(1653, 534),
	Vector2(1073, 847), Vector2(815, 856), Vector2(1111, 388), Vector2(184, 761)
]

@export var cascade: Vector2
@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _radeau := $Radeau as Node2D
@onready var _queue := $Radeau/Queue as Sprite2D
@onready var _tete := $Radeau/Tete as Node2D
@onready var _repos := _radeau.position
@onready var _cou := _tete.position
var _reflets := ShaderMaterial.new()
var _temps := 0.0


func _ready() -> void:
	_reflets.shader = LUMIERE
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = HORIZON if visible else load(GLACE)
	_ile.material = _reflets if visible else null
	_ile.get_node("Ouest").visible = visible
	_ile.get_node("Est").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	_temps += delta
	_reflets.set_shader_parameter("instant", _temps)
	_radeau.position = _repos + Vector2(3.2 * sin(_temps * 0.66), 2.8 * sin(_temps * 1.4))
	_radeau.rotation = 0.017 * sin(_temps * 1.4 + 0.5)
	var cycle := fposmod(_temps, 11.4)
	var eveil := smoothstep(3.8, 4.5, cycle) - smoothstep(6.6, 7.5, cycle)
	var regarde := eveil > 0.48 and absf(cycle - 5.41) > 0.083
	$Radeau/Tete/Sommeil.visible = not regarde
	$Radeau/Tete/Reveil.visible = regarde
	_tete.position = _cou + Vector2(-1.7 * eveil, -7.0 * eveil + 1.55 * sin(_temps * 2.65))
	_tete.rotation = 0.04 * sin(_temps * 1.6) + 0.12 * eveil
	_queue.rotation = 0.06 * sin(_temps * 2.65) - eveil * (0.25 + 0.24 * sin(_temps * 6.4))
	queue_redraw()


func _draw() -> void:
	# La brume de la cheminée s'éteint juste avant le bandeau.
	for i in 5:
		var age := fposmod(_temps * 0.36 + i * 0.2, 1.0)
		var vent := 37.0 * age * age + 5.0 * sin(_temps + age * 10.0)
		draw_circle(Vector2(1583 + vent, 105 - age * 54), 3 + age * 10,
			Color("ffe2d9", 0.38 * sin(age * PI)), true, -1.0, true)
	for i in POINTES.size():
		var pointe: Vector2 = POINTES[i]
		var feu := pow(maxf(0.0, sin(_temps * 1.67 + 2.29 * i)), 12.0)
		if feu < 0.065:
			continue
		var rayon := 6.6 * feu
		var ton := Color("f6fffe", feu)
		draw_line(pointe - Vector2.UP * rayon, pointe + Vector2.UP * rayon, ton, 1.9, true)
		draw_line(pointe - Vector2.RIGHT * rayon, pointe + Vector2.RIGHT * rayon, ton, 1.6, true)
	# Filets et embruns partent de l'extrémité du cours calculée dans l'atelier.
	for i in 12:
		var t := fposmod(_temps * (0.84 + 0.11 * (i % 3)) + 0.382 * i, 1.0)
		var chute := cascade + Vector2(-25.0 + 4.5 * i - 11.0 * t * t, -10.0 + 99.0 * t * t)
		var jet := Vector2(-4.0 * t, 6.0 + t * 15)
		draw_line(chute, chute + jet, Color("ecffff", 0.75 * sin(PI * t)), 2.1, true)
		var signe := -1 if i % 2 == 0 else 1
		var goutte := Vector2(-12.0 + signe * (18 + t * (33 + i)), 113.0 - (65 + i * 4) * t * (1 - t))
		draw_circle(cascade + goutte, 2.5 * (1 - t), Color("efffff", 0.94 * sin(PI * t)), true, -1.0, true)
