extends Node2D
## Décor animé sous la piste. L'horloge de la partie s'arrête pendant la pause.
@export_enum("Bulles", "Sable", "Lucioles", "Neige", "Braises", "Pollen") var ambiance := 0
@export_range(0, 100) var quantite := 52
@onready var effets = get_node("../../Effets")
var temps := 0.0
var origines := PackedVector2Array()

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9179 + ambiance
	for i in quantite:
		var angle := rng.randf_range(0.0, TAU)
		var rayon := sqrt(rng.randf()) * 0.94
		origines.append(Vector2(1600, 747) + Vector2.from_angle(angle) * rayon * Vector2(1400, 446))

func _process(_delta: float) -> void:
	if effets.partie == null or effets.partie.time == temps:
		return
	temps = effets.partie.time
	queue_redraw()

func _draw() -> void:
	for i in origines.size():
		var cycle := fposmod(temps / (3.4 + (i % 5) * 0.64) + i * 0.618, 1.0)
		var a := sin(cycle * PI)
		var p := origines[i]
		var r := 2.0 + float(i % 4) * 0.88
		var vent := sin(temps * 1.6 + i * 0.55)
		match ambiance:
			0:
				p += Vector2(8 * vent, 30 - cycle * 60)
				draw_circle(p, r * 1.7, Color("dffffa", 0.57 * a), false, 1.6, true)
				draw_circle(p - Vector2.ONE * r * 0.65, 1.6, Color("ffffff", 0.83 * a), true, -1, true)
			1:
				p += Vector2(cycle * 120 - 60, vent * 6)
				draw_line(p, p + Vector2(r * 3, 0.4), Color("fff3bc", 0.47 * a), 2.2, true)
			2:
				p += Vector2(15 * vent, 10 * cos(i + temps) - cycle * 26)
				draw_circle(p, r * 3.2, Color("d2ff48", 0.17 * a), true, -1, true)
				draw_circle(p, r, Color("ffff96", a), true, -1, true)
			3:
				p += Vector2(12 * vent + cycle * 24, cycle * 84 - 42)
				draw_circle(p, r, Color("ffffff", 0.94 * a), true, -1, true)
			4:
				p += Vector2(7 * vent, 45 - cycle * 90)
				draw_circle(p, r * 2.6, Color("ff6327", 0.17 * a), true, -1, true)
				draw_line(p, p + Vector2(1.0, r * 1.5), Color("ffd064", 0.9 * a), r, true)
			5:
				p += Vector2(18 * vent, 30 - cycle * 52)
				draw_circle(p, 1.9 * r, Color("ffa5ed", 0.2 * a), true, -1, true)
				draw_circle(p, 0.82 * r, Color("fff7a4", a), true, -1, true)
