extends RefCounted
## Chaque braise occupe les mêmes sommets dans le sillage et après l'impact.
## Un seul dessin conserve l'ordre des halos, queues, disques et étoiles.
const Disques := preload("disques.gd")
const Auras := preload("auras.gd")
const ATLAS := preload("res://assets/auras.png")
const SOMMETS := 4 + 3 + 2 * Disques.SOMMETS
const PICS := [Vector2(0, -1), Vector2(.19, -.19), Vector2(.83, 0), Vector2(.19, .19),
	Vector2(0, 1), Vector2(-.19, .19), Vector2(-.83, 0), Vector2(-.19, -.19)]

var _disques := Disques.new()
var _etoile := PackedVector2Array()
var _points := PackedVector2Array()
var _couleurs := PackedColorArray()
var _uv := PackedVector2Array()
var _indices := PackedInt32Array()
var _par_braise := 0
var _nombre := 0

func _init() -> void:
	# Garder les arêtes droites des huit sommets, sans les rééchantillonner.
	for i in Disques.COTES:
		_etoile.append(PICS[floori(i * PICS.size() / float(Disques.COTES))])

func _reserver() -> void:
	var debut := _uv.size()
	_uv.append_array(Auras._coins(Auras.regions_badges[Auras.HALO]))
	for i in SOMMETS - 4:
		_uv.append(Auras.BLANC / Auras.COTE)
	for i in Auras.FACES:
		_indices.append(debut + i)
	_indices.append_array(PackedInt32Array([debut + 4, debut + 5, debut + 6]))
	Disques.indices(_indices, debut + 7)
	Disques.indices(_indices, debut + 7 + Disques.SOMMETS)
	if not debut:
		_par_braise = _indices.size()

func ajouter(p: Vector2, queue: Vector2, r: float, alpha: float, etoile: bool) -> void:
	if r < .06 or alpha <= 0.0:
		return
	if _points.size() == _uv.size():
		_reserver()
	_nombre += 1
	var demi := Vector2.ONE * (14 * r)
	_points.append_array(Auras._coins(Rect2(p - demi, demi * 2)))
	var halo := Color("ff540b", alpha * .85)
	var feu := Color("ff6921", alpha)
	_couleurs.append_array(PackedColorArray([halo, halo, halo, halo, feu, feu, feu]))
	var rayon := 4.3 * r
	# Une queue brève est entièrement cachée dans le disque.
	var cote := queue.orthogonal().normalized() * rayon if queue.length_squared() > rayon * rayon else Vector2.ZERO
	_points.append_array(PackedVector2Array([p - queue, p + cote, p - cote]))
	_disques.ajouter(_points, _couleurs, p, rayon, Color("ff9c15", alpha))
	if etoile:
		_disques.ajouter(_points, _couleurs, p, 12.5 * r, Color("fffce0", alpha), _etoile)
	else:
		_disques.ajouter(_points, _couleurs, p, 3.2 * r, Color("fffac8", alpha))

func dessiner(canvas: CanvasItem) -> void:
	if _points.is_empty():
		return
	var taille := _nombre * _par_braise
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _indices.slice(0, taille),
			_points, _couleurs, _uv.slice(0, _points.size()), PackedInt32Array(), PackedFloat32Array(), ATLAS.get_rid())
	_nombre = 0
	_points.clear()
	_couleurs.clear()
