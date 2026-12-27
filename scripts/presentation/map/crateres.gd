@tool
extends Node2D
## Tous les mouvements sont dans le repère du décor, sous les accès et la piste.
## Les transformations de caméra et les changements de vitesse restent indépendants.
const HORIZON := preload("res://assets/atlas/nacre/crateres/horizon.png")
const REFLETS := [
	Vector3(348, 496, 10), Vector3(315, 518, 9), Vector3(397, 489, 13),
	Vector3(1543, 500, 12), Vector3(1608, 514, 10), Vector3(1642, 488, 8),
	Vector3(314, 815, 23), Vector3(445, 842, 22), Vector3(644, 860, 30),
	Vector3(823, 846, 19), Vector3(746, 861, 22), Vector3(957, 899, 33),
	Vector3(171, 210, 14), Vector3(87, 255, 13), Vector3(141, 321, 17)
]
const ANNEAU := Vector2(120, -43) * 2.0 # En pixels de la planche double définition.
const PECHE := 6.4

@export var cascades: PackedVector4Array
@export var profondeur: Vector2
@export var rayon: float
@export var pales: int
@onready var _aubes := $Aubes as Node2D
@onready var _face := $Face as Node2D
@onready var _roue := $Face/Roue as Sprite2D
@onready var _bateaux: Array[Sprite2D] = [$Barque, $BateauRose, $Bateau]
@onready var _fil := $Fil as Node2D
@onready var _canne := $Canne as Sprite2D
@onready var _casque := $Casque as Sprite2D
@onready var _botte_gauche := $BotteGauche as Sprite2D
@onready var _botte_droite := $BotteDroite as Sprite2D
var _amarres := PackedVector2Array()
var _bois := PackedColorArray([Color("a03b0f"), Color("923908"), Color("ffaf1a"), Color("ffde89")])
var _bouchon := Vector2.ZERO
var _tirage := 0.0
var _immersion := 0.0
var temps := 0.0


func _ready() -> void:
	_aubes.draw.connect(_dessiner_aubes)
	_fil.draw.connect(_ligne)
	for bateau in _bateaux:
		_amarres.append(bateau.position)
	var chemin := get_node_or_null("../../Chemin") as Path2D
	if chemin:
		# La signature du précalcul pilote aussi les accessoires. Un changement
		# de courbe ou de socle ne laisse ni eau ni jardins suspendus dans le vide.
		chemin.geometrie_changee.connect(_suivre.bind(chemin))
		_suivre(chemin)
	_animer()


func _suivre(chemin: Path2D) -> void:
	var relief: Resource = chemin.relief_precalcule
	visible = chemin.relief_actif and relief != null and relief.valable(chemin)
	var ile := get_node("../Ile") as Sprite2D
	ile.texture = HORIZON if visible else load(ExtendedSky.NACRE)
	ile.get_node("CielEst").visible = visible
	ile.get_node("CielOuest").visible = visible


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	temps += delta
	_animer()


func _animer() -> void:
	$Lunette.rotation = deg_to_rad(-27.0 + 8.5 * sin(TAU * temps / 11.6))
	# Côté chute (à gauche), les pales descendent avec le courant.
	_roue.rotation = -0.16 - TAU * fmod(temps / 16.0, 1.0)
	_aubes.queue_redraw()
	for i in _bateaux.size():
		var phase := temps * (1.72 + 0.23 * i) + 2.1 * i
		_bateaux[i].position = _amarres[i] + Vector2(3.2 * sin(phase * 0.47), 1.6 * sin(phase))
		_bateaux[i].rotation = 0.052 * sin(phase + 1.1)
	_pecher(fposmod(temps, PECHE))
	_fil.queue_redraw()
	queue_redraw()


func _pecher(t: float) -> void:
	# Le bouchon s'enfonce avant que le pêcheur relève sa canne.
	_immersion = smoothstep(1.64, 1.87, t) - smoothstep(1.96, 2.26, t)
	_tirage = smoothstep(1.93, 2.31, t) - smoothstep(2.52, 3.42, t)
	var phase := t * TAU / PECHE
	var guetter := smoothstep(1.2, 1.86, t) - smoothstep(2.05, 2.43, t)
	var balancer := sin(phase * 3.0) * (1.0 - _tirage)
	_casque.rotation = 0.045 * sin(phase * 2.0) + 0.14 * guetter - 0.06 * _tirage
	_botte_gauche.rotation = 0.23 * balancer + 0.1 * _tirage
	_botte_droite.rotation = -0.19 * balancer + 0.17 * _tirage
	_canne.rotation = 0.026 * sin(phase * 2.0) + 0.11 * _immersion - 0.14 * _tirage
	_bouchon = _canne.position + Vector2(97 + 4 * sin(phase) - 7 * _tirage, 42 + 1.5 * sin(phase * 4.0))


func _ligne() -> void:
	# Le tirant du fil et son point d'attache suivent la rotation réelle de la canne.
	var haut := _canne.transform * ANNEAU
	var flotteur := _bouchon + Vector2.UP * (5.0 + 5.0 * _tirage - 4.0 * _immersion)
	var mou := 1.0 - maxf(_tirage, _immersion)
	var milieu := haut.lerp(flotteur, 0.5) + Vector2(7.5, 1.5) * mou
	var fil := PackedVector2Array()
	for i in 12:
		var u := i / 11.0
		fil.append(haut.lerp(milieu, u).lerp(milieu.lerp(flotteur, u), u))
	_fil.draw_polyline(fil, Color("f5faff"), 1.65, true)
	_fil.draw_set_transform(_bouchon, 0.0, Vector2(1.0, 0.27))
	_fil.draw_circle(Vector2.ZERO, 9.0, Color("0276ab"), true, -1.0, true)
	for i in 2:
		var u := fposmod(temps * 4.0 / PECHE + i * 0.5, 1.0)
		_fil.draw_arc(Vector2.ZERO, 9.0 + 26.0 * u, 0.22, 5.87, 36,
				Color("c6ffff", sin(PI * u) * 0.82), 4.0, true)
	_fil.draw_set_transform(Vector2.ZERO)
	_fil.draw_circle(flotteur, 6.0 - _immersion * 2.1, Color("fffcda"), true, -1.0, true)
	_fil.draw_circle(flotteur + Vector2.UP * 1.9, 4.7 - _immersion * 1.6, Color("ff5356"), true, -1.0, true)
	_fil.draw_circle(flotteur + Vector2(-1, -3), 1.45, Color.WHITE, true, -1.0, true)


func _dessiner_aubes() -> void:
	# La face avant occulte les pales lointaines. À la tangente, la
	# largeur visible s'annule avant de passer derrière la jante.
	for i in pales:
		var direction := Vector2.from_angle(_roue.rotation + TAU * i / pales)
		var point := _face.scale * direction * rayon
		var saillie := point.normalized().dot(profondeur.normalized())
		if saillie <= 0.02:
			continue
		var dos := point + profondeur * smoothstep(0, 0.42, saillie)
		var bord := _face.scale * direction * 9.0
		# L'épaisseur du bois reste visible quand on regarde une pale de face.
		var epaisseur := profondeur.orthogonal().normalized() * (3.4 * saillie)
		if absf(bord.cross(dos - point)) > 0.1:
			_aubes.draw_polygon(PackedVector2Array([
				point - bord, dos - bord, dos + bord, point + bord
			]), _bois)
		_aubes.draw_line(point, dos, Color("f8840e"), 8.0 * saillie, true)
		_aubes.draw_line(point - epaisseur, dos - epaisseur, Color("ffdc74"), 4.5 * saillie, true)
		_aubes.draw_line(point + bord, dos + bord, Color("fff3a1"), 2.4 * saillie, true)


func _cascade(chute: Vector4) -> void:
	var k := chute.w / 100.0
	for i in 6:
		var t := fposmod(temps * (1.14 + 0.15 * (i % 3)) + i * 0.413, 1.0)
		var a := Vector2(chute.x + k * (i - 2.5) * 15, lerpf(chute.y + 5.0, chute.z - 5.0, t * t))
		var b := Vector2(a.x, minf(chute.z, a.y + (7.0 + 14.0 * t) * k))
		draw_line(a, b, Color("ffffff", sin(PI * t) * 0.86), 1.2 + k * 2.0, true)
	for i in 8:
		var phase := temps * 6.7 + 4.31 * i
		var point := Vector2(chute.x + (i - 3.5) * 13.0 * k, chute.z - (4.0 + 3.2 * sin(phase)) * k)
		draw_circle(point, k * (6.6 + 1.5 * cos(phase)), Color("efffff"), true, -1.0, true)


func _draw() -> void:
	if not is_node_ready() or not visible:
		return
	for chute in cascades:
		_cascade(chute)
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := temps * 1.51 + i * 2.4
		var centre := Vector2(p.x + sin(phase) * 4.0, p.y)
		var r := Vector2(p.z * (0.53 + 0.19 * cos(phase)), 0)
		draw_line(centre - r, centre + r, Color("baffff", 0.62 + 0.23 * sin(phase)), 2.9, true)
	for i in _bateaux.size():
		var t := fposmod(temps * 0.69 + i * 0.32, 1.0)
		draw_set_transform(_bateaux[i].position + Vector2.DOWN * 2.0, 0, Vector2(1.0, 0.2))
		draw_arc(Vector2.ZERO, 27 + 30 * t, 0.06, 3.0, 28, Color("98ffff", 0.77 * sin(PI * t)), 9, true)
	draw_set_transform(Vector2.ZERO)
