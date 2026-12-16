extends Node2D
## Décor autonome. Aucun de ces nœuds ne participe aux interactions de la partie.
## Le temps de jeu pilote le mouvement et les lumières, y compris pendant la pause.
@export var excursion := Vector2.ZERO
@export_range(0.0, 10.0, 0.1) var roulis := 0.0
@export_range(0.1, 25.0, 0.1) var periode := 6.0
@export var phase := 0.0
@export_enum("Aucun", "Bulles", "Poussière d'étoiles", "Vaguelettes") var sillage := 0
@export var source := Vector2.ZERO

@onready var origine := position
@onready var angle := rotation
@onready var feux := get_node_or_null("Lumieres") as Node2D
@onready var effets = owner.get_node_or_null("Effets") if owner else null
var _instant := -1.0

func _ready() -> void:
	animer(0.0)

func _process(_delta: float) -> void:
	if effets != null and effets.partie != null:
		animer(effets.partie.time)

func animer(t: float) -> void:
	if t == _instant:
		return
	_instant = t
	var a := t * TAU / periode + phase
	if excursion != Vector2.ZERO:
		position = origine + excursion * Vector2(sin(a * 0.5), sin(a))
	if roulis != 0.0:
		rotation = angle + deg_to_rad(roulis) * cos(a)
	if feux:
		feux.modulate.a = 0.71 + 0.23 * sin(1.7 * a) + 0.06 * sin(4.0 * a)
	if sillage:
		queue_redraw()

func _draw() -> void:
	if not sillage:
		return
	var nombre := 3 if sillage == 3 else 8
	for i in nombre:
		var cycle := fposmod(_instant / (2.9 + (i % 3) * 0.47) + i * 0.618 + phase, 1.0)
		var k := sin(cycle * PI)
		var signe := -1.0 if i % 2 else 1.0
		if sillage == 1:
			var p := source + Vector2(sin(5.4 * cycle + i) * 13.0 + signe * 13.0, -cycle * 101.0)
			var r := 2.8 + (i % 4) * 1.5
			draw_circle(p, r, Color(0.59, 0.99, 1.0, k * 0.72), false, 1.6, true)
			draw_circle(p - Vector2.ONE * r * 0.36, 1.8, Color(1.0, 1.0, 1.0, k), true, -1.0, true)
		elif sillage == 2:
			var p := source + Vector2(cycle * 136.0, cycle * 52.0 + signe * sin(4.8 * cycle + i) * 19.0)
			var r := k * (3.8 + i % 3 * 2.5)
			var couleur := Color(1.0, 0.88, 0.53, k)
			draw_line(p - Vector2.RIGHT * r, p + Vector2.RIGHT * r, couleur, 2.3, true)
			draw_line(p - Vector2.DOWN * r, p + Vector2.DOWN * r, couleur, 2.3, true)
		else:
			draw_set_transform(source, 0, Vector2(1, 0.37))
			draw_arc(Vector2.ZERO, 54 + cycle * 108, 0.25, 2.9, 28, Color(0.56, 1.0, 1.0, 0.57 * k), 3.8, true)
			draw_arc(Vector2.ZERO, 54 + cycle * 108, 3.5, 6.0, 28, Color(0.56, 1.0, 1.0, 0.34 * k), 3.1, true)
			draw_set_transform(Vector2.ZERO)
