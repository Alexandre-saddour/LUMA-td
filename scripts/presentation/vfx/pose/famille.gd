extends RefCounted
## La chorégraphie reçoit le temps absolu de la pose. Même image en pause,
## au retour d'une vue miroir ou après un saut de plusieurs trames.
const Piece := preload("res://scripts/presentation/vfx/pose/piece.gd")
const COURBE := preload("res://scripts/presentation/vfx/assembly_motion.gd")
const EFFETS := preload("res://scripts/presentation/vfx/pose/demarrage.gd")
const OR := Color("ffcd23")
const BLANC := Color.WHITE
var sens := 1.
var teinte: Color
var axe: Vector3


func _init(couleur: Color, direction: Vector3) -> void:
	teinte = couleur
	axe = direction


func poser(_p: Piece, _t: float) -> void:
	pass


func dessous(_c: CanvasItem, _t: float) -> void:
	pass


func dessus(_c: CanvasItem, _t: float) -> void:
	pass


func phase(t: float, debut: float, duree: float) -> float:
	return clampf((t - debut) / duree, 0., 1.)


func halo(c: CanvasItem, pos: Vector2, taille: Vector2, ton: Color) -> void:
	c.draw_texture_rect(EFFETS.HALO, Rect2(pos - taille, taille * 2.), false, ton)


func ellipse(c: CanvasItem, p: Vector2, r: Vector2, ton: Color, angle := 0.) -> void:
	if minf(r.x, r.y) < .1:
		return
	# Éviter de grossir la frange d'anticrénelage avec le rayon.
	var rayon := maxf(r.x, r.y)
	c.draw_set_transform(p, angle, r / rayon)
	c.draw_circle(Vector2.ZERO, rayon, ton, true, -1., true)
	c.draw_set_transform(Vector2.ZERO)


func triangle(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, ton: Color) -> void:
	if absf((b - a).cross(d - a)) > .01:
		c.draw_colored_polygon(PackedVector2Array([a, b, d]), ton)


# Ruban entre deux bords échantillonnés ensemble. Les triangles restent
# dessinables quand le courant s'enroule ou qu'un pétale se replie.
func ruban(c: CanvasItem, gauche: PackedVector2Array, droite: PackedVector2Array, a: Color, b: Color) -> void:
	var points := PackedVector2Array()
	var tons := PackedColorArray()
	var indices := PackedInt32Array()
	for i in gauche.size():
		points.append(gauche[i])
		points.append(droite[i])
		tons.append(a)
		tons.append(b)
		if i:
			var j := 2 * i
			indices.append_array(PackedInt32Array([j - 2, j - 1, j, j, j - 1, j + 1]))
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), indices, points, tons)
