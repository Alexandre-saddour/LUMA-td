@tool
extends Node2D
## Le gant et la conque partagent le même pivot au bout de la manche.
## La pose de repos est aussi celle des miniatures et de l’éditeur.
const CYCLE := 5.6
const SECOND_COUP := 1.48
@onready var _buste := $Buste as Node2D
@onready var _casque := $Buste/Casque as Node2D
@onready var _bras := $Buste/Manche as Node2D
@onready var _main := $Buste/Manche/Main as Node2D
@onready var _coquille := $Coquille as Node2D
var _geste := 0.0


func _ready() -> void:
	# Les gouttes passent devant la main au bord de l’eau.
	_buste.show_behind_parent = true


func actualiser(temps: float) -> void:
	var phase := fposmod(temps, CYCLE)
	var second := phase >= SECOND_COUP
	var t := phase - SECOND_COUP if second else phase
	_geste = t
	var force := 0.77 if second else 1.0
	# La tête accompagne le buste avec un léger retard. Le poignet se
	# retourne quand la conque ressort, puis la main revient au bord de l’eau.
	var elan := force * (smoothstep(0.0, 0.52, t) - smoothstep(0.56, 0.82, t))
	var appui := force * (smoothstep(0.60, 0.85, t) - smoothstep(0.97, 1.35, t))
	var tirer := force * (smoothstep(0.82, 1.03, t) - smoothstep(1.05, 1.32, t))
	var lever := force * (smoothstep(1.04, 1.23, t) - smoothstep(1.23, 1.47, t))
	var regard := smoothstep(2.98, 3.78, phase) - smoothstep(4.62, 5.52, phase)
	var souffle := sin(phase * TAU * 2.0 / CYCLE)
	_buste.rotation = 0.18 * elan - 0.095 * appui + 0.11 * lever + 0.27 * regard + 0.016 * souffle
	_bras.rotation = 0.22 * elan - 0.075 * tirer + 0.13 * lever - 0.21 * regard
	var poignet := 0.04 * elan - 0.045 * appui - 0.066 * tirer + 0.032 * lever - 0.11 * regard
	_main.rotation = poignet - _buste.rotation - _bras.rotation
	var hochement := smoothstep(0.71, 0.95, t) - smoothstep(0.96, 1.43, t)
	var signe := smoothstep(3.88, 4.14, phase) - smoothstep(4.14, 4.53, phase)
	_casque.rotation = -0.10 * elan - 0.12 * hochement * force - 0.13 * regard - 0.14 * signe
	# La petite coquille oscille au passage de l’onde.
	var age := maxf(0.0, t - 0.81)
	_coquille.rotation = -force * 0.18 * sin(age * 14.0) * exp(-age * 5.5)
	queue_redraw()


func pointe_conque() -> Vector2:
	return _buste.transform * _bras.transform * _main.transform * Vector2(-36, 16)


func _draw() -> void:
	if _geste < 0.7 or _geste > 1.45:
		return
	var pointe := pointe_conque()
	if pointe.y > 0.0:
		var hauteur := minf(1.0, pointe.y / 3.0)
		draw_set_transform(Vector2(pointe.x + 1.0, 3.4), -0.18, Vector2(1.0, 0.45) * hauteur)
		draw_circle(Vector2.ZERO, 7.0, Color("4ddef1"), true, -1.0, true)
		draw_circle(Vector2(1.1, -1.25), 5.6, Color("afffff"), true, -1.0, true)
		draw_set_transform(Vector2.ZERO)
	# Trois gouttes retombent après le retrait de la conque.
	for i in 3:
		var u := (_geste - 1.07 - i * 0.039) / (0.38 - i * 0.045)
		if u < 0.0 or u > 1.0:
			continue
		var point := Vector2(-43 + (19 - i * 7) * u, 3.0 - (76 - i * 21) * u * (1.0 - u))
		var r := (2.8 - i * 0.45) * sin(PI * u)
		draw_circle(point, r, Color("2db9ef"), true, -1.0, true)
		draw_circle(point - Vector2.ONE * r * 0.28, r * 0.6, Color("e3ffff"), true, -1.0, true)
