extends Node2D
## La lumière et les étincelles suivent le portail, y compris sur les cartes en miroir.

const PERIODE := 8.0
const CENTRE := Vector2(186, 152)
const RAYONS := Vector2(57, 103)
const INCLINAISON := 0.137

var _surface := ShaderMaterial.new()
var _lueur: Texture2D
var _etoile: Texture2D
var _phase := 0.0
var _repos := 1.0

func _init(lueur: Texture2D, etoile: Texture2D) -> void:
	_lueur = lueur
	_etoile = etoile
	_surface.shader = preload("res://scripts/presentation/map/portail.gdshader")
	_surface.set_shader_parameter("centre", CENTRE)
	_surface.set_shader_parameter("rayons", RAYONS)
	_surface.set_shader_parameter("inclinaison", INCLINAISON)

func _ready() -> void:
	var porte := get_parent() as Sprite2D
	position = porte.get_rect().position + CENTRE
	porte.material = _surface

func reinitialiser() -> void:
	_phase = 0.0
	_repos = 1.0
	_eclairer()

func actualiser(delta: float, attente: bool) -> void:
	if delta <= 0.0:
		return
	# Le rythme est indépendant de la vitesse de combat. Un menu fige aussi le shader.
	_phase = fposmod(_phase + TAU * delta / PERIODE, TAU)
	_repos = move_toward(_repos, 1.0 if attente else 0.0, delta * 1.6)
	_eclairer()

func _eclairer() -> void:
	_surface.set_shader_parameter("phase", _phase)
	_surface.set_shader_parameter("repos", _repos)
	queue_redraw()

func _orbite(angle: float, rayon: float) -> Vector2:
	var p := Vector2.from_angle(angle) * RAYONS * rayon
	p.x -= p.y * INCLINAISON
	return p

func _halo(p: Vector2, rayon: Vector2, teinte: Color) -> void:
	draw_texture_rect(_lueur, Rect2(p - rayon, rayon * 2.0), false, teinte)

func _etincelle(p: Vector2, r: float, intensite: float, etoile: bool) -> void:
	_halo(p, Vector2.ONE * r * 3.4, Color("ffb64b", 0.55 * intensite))
	if etoile:
		var taille := Vector2(1.0, 1.24) * r
		draw_texture_rect(_etoile, Rect2(p - taille, taille * 2.0), false, Color(1.3, 1.23, 1.42, intensite))
	else:
		draw_circle(p, r, Color("fffbd1", intensite), true, -1, true)

func _draw() -> void:
	var souffle := 0.5 + 0.5 * sin(_phase * 2.0)
	var force := 0.32 + 0.68 * _repos
	_halo(Vector2(50, 105), Vector2(132, 38), Color("ffb55e", force * (0.32 + 0.19 * souffle)))
	_halo(Vector2(-12, 0), Vector2(160, 201), Color("ff7181", force * (0.10 + 0.07 * souffle)))
	# Deux éclats accompagnent les reflets qui parcourent la monture.
	for i in 2:
		var angle := _phase + i * PI - 0.84
		var p := _orbite(angle, 1.12)
		var eclat := 0.5 + 0.5 * sin(5.0 * _phase + i * PI)
		_etincelle(p, 8.0 + eclat * 9.0, force * (0.75 + eclat * 0.25), true)
	# Poussière aspirée en spirale, puis quelques braises au-dessus des pierres.
	for i in 11:
		var age := fposmod(_phase / TAU * 2.0 + i / 11.0, 1.0)
		var p := _orbite(i * 2.4 + age * 5.5, 1.0 - age * 0.87)
		_etincelle(p, 1.3 + i % 3 * 0.7, sin(age * PI) * force, false)
	for i in 17:
		var age := fposmod(_phase / TAU * (2 + i % 3) + i * 0.618, 1.0)
		var x := (64.0 + i % 5 * 12.0) * (-1 if i % 2 else 1) + 16.0 * sin(i + TAU * age)
		var p := Vector2(x, 100 - age * (227 + i % 4 * 32))
		var eclat := sin(age * PI) * (0.72 + 0.28 * cos(15.0 * age + i))
		var etoile := i % 7 == 2 or i % 7 == 5
		var taille := (5.0 + 8.0 * eclat) if etoile else (2.1 + i % 3)
		_etincelle(p, taille, eclat * force, etoile)
