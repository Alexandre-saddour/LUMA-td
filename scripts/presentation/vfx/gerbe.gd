extends RefCounted
## Un maillage par détonation. L'ordre fumée, trait, étoile reste propre
## à chaque éclat, y compris au début de la gerbe quand ils se recouvrent.
const Traits := preload("traits.gd")
const Signs := preload("specialization.gd")
const NOMBRE := 15
const Disques := preload("disques.gd")
const FUMEE := Color("71324c")
const LIGHT := Color("fff9cf")

var _fumee: bool
var _directions := PackedVector2Array()
var _disques := Disques.new()
var _indices := PackedInt32Array()
var _points := PackedVector2Array()
var _couleurs := PackedColorArray()
var _reflet := PackedColorArray()

func _init(fumee: bool) -> void:
	_fumee = fumee
	_reflet.resize(Signs._star.size())
	var debut := 0
	for i in NOMBRE:
		_directions.append(Vector2.from_angle(i * 2.4) * Vector2(1, .8))
		if fumee and i % 2:
			Disques.indices(_indices, debut)
			debut += Disques.SOMMETS
		for k in Traits.FACES:
			_indices.append(debut + k)
		debut += 8
		for k in Signs._triangles:
			_indices.append(debut + k)
		debut += Signs._star.size()

func dessiner(canvas: CanvasItem, p: Vector2, r: float, rayon: float, f: float, encre: Color) -> void:
	var u := 1.0 - f
	var teinte := Traits.couleurs(Color(encre, u))
	_reflet.fill(Color(LIGHT, u))
	var brume := r * .27 * sin(PI * f)
	for i in NOMBRE:
		var q := p + _directions[i] * rayon * (.57 + .46 * fposmod(i * .618, 1)) - Vector2(0, 40 * f)
		if _fumee and i % 2:
			_disques.ajouter(_points, _couleurs, q, brume, Color(FUMEE, .52 * u))
		_points.append_array(Traits.points(p.lerp(q, .53 + f * .47), q, 8 * u + 1))
		_couleurs.append_array(teinte)
		_points.append_array(Transform2D(0, Vector2.ONE * (14 * u), 0, q) * Signs._star)
		_couleurs.append_array(_reflet)
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _indices, _points, _couleurs)
	_points.clear()
	_couleurs.clear()
