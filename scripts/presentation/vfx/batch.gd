extends Node2D
## Un seul maillage par plan. Les particules sont échantillonnées sur l'horloge
## du combat, sans nœud par étincelle, texture, TIME ou générateur aléatoire.
enum { TRAIT, ETOILE, PERLE, PETALE, PRISME, ANNEAU, BRUME, FLOCON, OBUS, FIL }

static var _motifs: Array[PackedVector2Array] = []
static var _uv_fil: PackedVector2Array

var intensite := 1.0
var _points := PackedVector2Array()
var _uv := PackedVector2Array()
var _couleurs := PackedColorArray()
var _indices := PackedInt32Array()

static func _static_init() -> void:
	# La première case accueille le tir rouge (motif −1).
	for i in range(-1, FIL + 1):
		var x := 2 * i
		_motifs.append(PackedVector2Array([Vector2(x, 0), Vector2(x + 1, 0), Vector2(x + 1, 1), Vector2(x, 1)]))
	var haut := Vector2(2 * FIL + .5, 0)
	var bas := Vector2(2 * FIL + .5, 1)
	_uv_fil = PackedVector2Array([haut, haut, bas, bas])

func _init(parent: Node2D, programme: Shader, derriere := false) -> void:
	var surface := ShaderMaterial.new()
	surface.shader = programme
	material = surface
	show_behind_parent = derriere
	parent.add_child(self)

func vider() -> void:
	if _points.is_empty():
		return
	_points.clear()
	_uv.clear()
	_couleurs.clear()
	queue_redraw()

## Les shaders de particules réservent deux unités UV par silhouette.
## Pour les autres plans, le rectangle couvre simplement [0,1]².
func quad(p: Vector2, demi: Vector2, couleur: Color, angle := 0.0, motif := 0) -> void:
	couleur.a *= intensite
	if couleur.a <= 0.002 or demi.x <= 0.03 or demi.y <= 0.03:
		return
	if _points.is_empty():
		queue_redraw()
	var axe := Vector2.from_angle(angle)
	var x := axe * demi.x
	var y := Vector2(-axe.y, axe.x) * demi.y
	_points.append(p - x - y)
	_points.append(p + x - y)
	_points.append(p + x + y)
	_points.append(p - x + y)
	_uv.append_array(_motifs[motif + 1])
	_couleurs.append(couleur)
	_couleurs.append(couleur)
	_couleurs.append(couleur)
	_couleurs.append(couleur)

func segment(a: Vector2, b: Vector2, demi_largeur: float, couleur: Color, motif := TRAIT) -> void:
	quad((a + b) * 0.5, Vector2(a.distance_to(b) * 0.5, demi_largeur), couleur, a.angle_to_point(b), motif)

## Le ruban suit une courbe de la tête vers la queue. Deux tronçons
## adjacents partagent leur bord, même au sommet d'une boucle.
func ruban(chemin: PackedVector2Array, largeur: float, teinte: Color, pas: float) -> void:
	if chemin.size() < 2:
		return
	if _points.is_empty():
		queue_redraw()
	var gauche := Vector2.ZERO
	var droite := Vector2.ZERO
	var couleur := teinte
	var dernier := chemin.size() - 1
	var alpha := teinte.a * intensite
	for i in chemin.size():
		var axe := chemin[mini(i + 1, dernier)] - chemin[maxi(i - 1, 0)]
		var k := maxf(0, 1 - i * pas)
		var n := axe.orthogonal().normalized() * largeur * k
		var c := Color(teinte, alpha * k)
		var a := chemin[i] - n
		var b := chemin[i] + n
		if i > 0:
			_points.append(gauche)
			_points.append(a)
			_points.append(b)
			_points.append(droite)
			_uv.append_array(_uv_fil)
			_couleurs.append(couleur)
			_couleurs.append(c)
			_couleurs.append(c)
			_couleurs.append(couleur)
		gauche = a
		droite = b
		couleur = c

func _draw() -> void:
	if _points.is_empty():
		return
	var taille := int(_points.size() * 1.5)
	while _indices.size() < taille:
		var j := int(_indices.size() / 6.0) * 4
		_indices.append_array(PackedInt32Array([j, j + 1, j + 2, j, j + 2, j + 3]))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _indices.slice(0, taille), _points, _couleurs, _uv)
