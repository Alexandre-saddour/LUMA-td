extends Node2D
## Un seul maillage par plan. Les particules sont échantillonnées sur l'horloge
## du combat, sans nœud par étincelle, texture, TIME ou générateur aléatoire.
enum { TRAIT, ETOILE, PERLE, PETALE, PRISME, ANNEAU, BRUME, FLOCON, OBUS, FIL }

static var _motifs: Array[PackedVector2Array] = []
static var _uv_eclairs := PackedVector2Array()
static var _uv_fil: PackedVector2Array
static var _uv_ruban := PackedVector2Array()

var _couleurs_fil := PackedColorArray()
var _normales := PackedVector2Array()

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
	var axe := Vector2.RIGHT if angle == 0.0 else Vector2.from_angle(angle)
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

## Insérer les rectangles déjà préparés sans déplacer les autres effets du plan.
func ajouter(points: PackedVector2Array, uv: PackedVector2Array, couleurs: PackedColorArray) -> void:
	if _points.is_empty():
		queue_redraw()
	_points.append_array(points)
	_uv.append_array(uv)
	_couleurs.append_array(couleurs)

func segment(a: Vector2, b: Vector2, demi_largeur: float, couleur: Color, motif := TRAIT) -> void:
	quad((a + b) * 0.5, Vector2(a.distance_to(b) * 0.5, demi_largeur), couleur, a.angle_to_point(b), motif)

## Chaque tronçon électrique est peint deux fois à des épaisseurs différentes.
## Les deux plans partagent les mêmes axes. La teinte reste uniforme sur un arc.
func filaments(centres: PackedVector2Array, axes: PackedVector2Array, normales: PackedVector2Array,
		largeur: float, couleur: Color) -> void:
	couleur.a *= intensite
	if couleur.a <= .002 or centres.is_empty():
		return
	if _points.is_empty():
		queue_redraw()
	var taille := centres.size() * 4
	while _uv_eclairs.size() < taille:
		_uv_eclairs.append_array(_motifs[FIL + 1])
	_uv.append_array(_uv_eclairs.slice(0, taille))
	_couleurs_fil.resize(taille)
	_couleurs_fil.fill(couleur)
	_couleurs.append_array(_couleurs_fil)
	for i in centres.size():
		var a := centres[i] - axes[i]
		var b := centres[i] + axes[i]
		var y := normales[i] * largeur
		_points.append(a - y)
		_points.append(b - y)
		_points.append(b + y)
		_points.append(a + y)

## Le ruban suit une courbe de la tête vers la queue. Deux tronçons
## adjacents partagent leur bord, même au sommet d'une boucle.
func ruban(chemin: PackedVector2Array, largeur: float, teinte: Color, pas: float,
		largeur_interieure := 0.0, interieur := Color.WHITE) -> void:
	var dernier := chemin.size() - 1
	if dernier < 1:
		return
	if _points.is_empty():
		queue_redraw()
	# Les deux traits d'une rafale ont la même courbe et le même dégradé.
	# La tangente tient compte des deux points voisins, même dans une boucle.
	_normales.resize(chemin.size())
	for i in chemin.size():
		var axe := chemin[mini(i + 1, dernier)] - chemin[maxi(i - 1, 0)]
		_normales[i] = axe.orthogonal().normalized()
	var taille := dernier * 4
	while _uv_ruban.size() < taille:
		_uv_ruban.append_array(_uv_fil)
	var uv := _uv_ruban.slice(0, taille)
	_couche(chemin, largeur, teinte, pas, uv)
	if largeur_interieure > 0.0:
		_couche(chemin, largeur_interieure, interieur, pas, uv)

func _couche(chemin: PackedVector2Array, largeur: float, teinte: Color, pas: float, uv: PackedVector2Array) -> void:
	_uv.append_array(uv)
	var alpha := teinte.a * intensite
	var gauche := chemin[0] - _normales[0] * largeur
	var droite := chemin[0] + _normales[0] * largeur
	var couleur := Color(teinte, alpha)
	for i in range(1, chemin.size()):
		var k := maxf(0, 1 - i * pas)
		var n := _normales[i] * largeur * k
		var c := Color(teinte, alpha * k)
		var a := chemin[i] - n
		var b := chemin[i] + n
		_points.append(gauche)
		_points.append(a)
		_points.append(b)
		_points.append(droite)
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
