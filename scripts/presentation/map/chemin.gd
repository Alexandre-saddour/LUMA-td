@tool
extends Path2D
## La piste peinte et la simulation utilisent les mêmes points de Bézier.

const CADRE_ILLUSTRATION := Rect2(80, 128, 1760, 720)
const Voie := preload("res://scripts/presentation/map/voie.gd")

## Illustration de la piste et de ses flèches dans le cadre logique de l’atlas.
## Libérer cette texture permet de dessiner un autre tracé directement dans l’éditeur.
@export var illustration: Texture2D:
	set(value):
		illustration = value
		queue_redraw()

@export_range(0.1, 1.0, 0.01) var projection_y := 0.8:
	set(value):
		projection_y = value
		queue_redraw()

@export_range(44, 140, 2) var largeur: int = 88:
	set(value):
		largeur = value
		queue_redraw()

## Par ordre d’ouverture. La première voie correspond à la courbe du Path2D.
@export var voies: Array[Voie] = []:
	set(value):
		for voie in voies:
			if voie and voie.changed.is_connected(queue_redraw):
				voie.changed.disconnect(queue_redraw)
		voies = value
		for voie in voies:
			if voie and not voie.changed.is_connected(queue_redraw):
				voie.changed.connect(queue_redraw)
		queue_redraw()

## Les biomes peuvent adapter la piste sans dupliquer tout le thème du jeu.
@export var teintes: Dictionary[String, Color] = {}:
	set(value):
		teintes = value
		queue_redraw()
@export_range(0, 10, 0.5) var epaisseur_contour := 2.0:
	set(value):
		epaisseur_contour = value
		queue_redraw()
@export_range(0, 8, 0.5) var epaisseur_lisere := 3.0:
	set(value):
		epaisseur_lisere = value
		queue_redraw()

var skin: GameSkin
var _observee: Curve2D
var _transformation: Transform2D

func _ready() -> void:
	set_process(Engine.is_editor_hint())
	_observer()

func _process(_delta: float) -> void:
	if curve != _observee:
		_observer()
	elif transform != _transformation:
		_actualiser()

func _observer() -> void:
	if _observee and _observee.changed.is_connected(_actualiser):
		_observee.changed.disconnect(_actualiser)
	_observee = curve
	if curve:
		curve.changed.connect(_actualiser)
	_actualiser()

func _actualiser() -> void:
	_transformation = transform
	queue_redraw()
	if not is_inside_tree() or not curve or curve.point_count < 2:
		return
	var debut := get_node_or_null("../Acces/Entree") as Node2D
	var fin := get_node_or_null("../Acces/Sortie") as Node2D
	if debut and fin:
		debut.position = transform * curve.get_point_position(0)
		fin.position = transform * curve.get_point_position(curve.point_count - 1)

func plateau() -> BoardLayout:
	var board := BoardLayout.new(GroundPath.new(curve, projection_y, transform))
	# Les murs sont fixes dans le repère du combat, quel que soit le zoom.
	board.bounds = transform * BoardLayout.TERRAIN
	for voie in voies:
		if voie:
			board.add_route(GroundPath.new(voie.courbe, projection_y, transform), voie.ouverture)
	return board

func _draw() -> void:
	if not skin or not curve or curve.point_count < 2:
		return
	if illustration:
		draw_texture_rect(illustration, CADRE_ILLUSTRATION, false)
		return
	_dessiner_voie(curve)
	for voie in voies:
		if voie and voie.courbe:
			_dessiner_voie(voie.courbe)

func _dessiner_voie(piste: Curve2D) -> void:
	var projection := Vector2(1.0, projection_y)
	var route := PackedVector2Array()
	for p in piste.get_baked_points():
		route.append(p / projection)
	if route.size() < 2:
		return
	var bord := largeur - 4.0 + 2.0 * epaisseur_lisere
	var contour := bord + 2.0 * epaisseur_contour
	var depart: Color = teintes.get("depart", skin.path_ends)
	var milieu: Color = teintes.get("milieu", skin.path_middle)
	var marques: Color = teintes.get("marques", skin.path_dashes)
	var grain: Color = teintes.get("grain", skin.path_grain_dark)
	draw_set_transform(Vector2(0, 5), 0.0, projection)
	draw_polyline(route, teintes.get("ombre", skin.path_shadow), contour + 4, true)
	draw_set_transform(Vector2.ZERO, 0.0, projection)
	draw_polyline(route, teintes.get("contour", skin.path_outline), contour, true)
	draw_polyline(route, teintes.get("lisere", skin.path_border), bord, true)
	var tons := PackedColorArray()
	for i in route.size():
		var t := float(i) / (route.size() - 1)
		tons.append(depart.lerp(milieu, sin(t * PI)))
	draw_polyline_colors(route, tons, largeur - 4, true)
	draw_polyline(route, skin.path_highlight, largeur - 25.0, true)
	draw_set_transform(Vector2.ZERO)
	var longueur := piste.get_baked_length()
	var s := 6.0
	while s < longueur:
		draw_line(piste.sample_baked(s), piste.sample_baked(s + 12), marques, 4.5, true)
		draw_line(piste.sample_baked(s + 44), piste.sample_baked(s + 67), marques, 4.5, true)
		s += 118.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 3974
	for i in 840:
		s = rng.randf() * longueur
		var point := piste.sample_baked(s)
		var droite := (piste.sample_baked(s + 1.0) - piste.sample_baked(s - 1.0)).normalized().orthogonal()
		var ecart := rng.randf_range(0.33, 0.46) * largeur * (-1 if i % 2 else 1)
		var centre := point + droite * projection * ecart
		var teinte := skin.path_grain_light if rng.randf() > 0.5 else grain
		draw_line(centre, centre + Vector2(rng.randf_range(2, 8), 0), teinte, rng.randf_range(1.5, 3.2), true)

