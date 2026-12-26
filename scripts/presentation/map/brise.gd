extends Node2D
## Décor animé sous la piste. L'horloge de la partie s'arrête pendant la pause.
const Plan := preload("res://scripts/presentation/vfx/plan_atlas.gd")
const Formes := preload("res://scripts/presentation/vfx/formes.gd")
var _plan := Plan.new(preload("res://assets/particules.png"), Formes.regions)

@export_enum("Bulles", "Sable", "Lucioles", "Neige", "Braises", "Pollen") var ambiance := 0
@export_range(0, 100) var quantite := 52
@onready var effets = get_node("../../Effets")
var temps := 0.0
var origines := PackedVector2Array()

func _ready() -> void:
	# Garder l'anticrénelage d'origine des traits et des disques, même à faible zoom.
	texture_filter = TEXTURE_FILTER_LINEAR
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

func _disque(motif: int, p: Vector2, r: float, teinte: Color) -> void:
	_plan.quad(motif, p, Vector2.ONE * (r + Formes.MARGE), teinte)

func _trait(motif: int, p: Vector2, delta: Vector2, largeur: float, teinte: Color) -> void:
	_plan.quad(motif, p + delta * 0.5, Formes.demi_trait(delta, largeur), teinte)

func _draw() -> void:
	for i in origines.size():
		var cycle := fposmod(temps / (3.4 + (i % 5) * 0.64) + i * 0.618, 1.0)
		var a := sin(cycle * PI)
		var p := origines[i]
		var variante := i % 4
		var r := 2.0 + float(variante) * 0.88
		var vent := sin(temps * 1.6 + i * 0.55)
		match ambiance:
			0:
				p += Vector2(8 * vent, 30 - cycle * 60)
				_disque(Formes.BULLE + variante, p, r * 1.7, Color("dffffa", 0.57 * a))
				_disque(Formes.REFLET, p - Vector2.ONE * r * 0.65, 1.6, Color("ffffff", 0.83 * a))
			1:
				p += Vector2(cycle * 120 - 60, vent * 6)
				_trait(Formes.SABLE + variante, p, Vector2(r * 3, 0.4), 2.2, Color("fff3bc", 0.47 * a))
			2:
				p += Vector2(15 * vent, 10 * cos(i + temps) - cycle * 26)
				_disque(Formes.AURA + variante, p, r * 3.2, Color("d2ff48", 0.17 * a))
				_disque(Formes.NEIGE + variante, p, r, Color("ffff96", a))
			3:
				p += Vector2(12 * vent + cycle * 24, cycle * 84 - 42)
				_disque(Formes.NEIGE + variante, p, r, Color("ffffff", 0.94 * a))
			4:
				p += Vector2(7 * vent, 45 - cycle * 90)
				_disque(Formes.FEU + variante, p, r * 2.6, Color("ff6327", 0.17 * a))
				_trait(Formes.BRAISE + variante, p, Vector2(1.0, r * 1.5), r, Color("ffd064", 0.9 * a))
			5:
				p += Vector2(18 * vent, 30 - cycle * 52)
				_disque(Formes.HALO + variante, p, 1.9 * r, Color("ffa5ed", 0.2 * a))
				_disque(Formes.POLLEN + variante, p, 0.82 * r, Color("fff7a4", a))
	_plan.dessiner(self)
