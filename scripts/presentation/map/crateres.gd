@tool
extends Node2D
## Tous les mouvements sont dans le repère du décor, sous les accès et la piste.
## Les transformations de caméra et les changements de vitesse restent indépendants.
const REFLETS := [
	Vector3(541, 451, 27), Vector3(469, 463, 17), Vector3(516, 486, 23),
	Vector3(1366, 452, 31), Vector3(1405, 466, 15), Vector3(1460, 459, 13),
	Vector3(966, 790, 62), Vector3(1007, 819, 35), Vector3(891, 842, 52),
	Vector3(1129, 837, 31), Vector3(804, 849, 27)
]

@onready var origine: Vector2 = $Bateau.position
var temps := 0.0


func _ready() -> void:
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


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	temps += delta
	_animer()


func _animer() -> void:
	$Lunette.rotation = deg_to_rad(-27.0 + 8.5 * sin(TAU * temps / 11.6))
	$Lanterne.rotation = 0.08 * sin(1.7 * temps)
	$Bateau.position = origine + Vector2(1.7 * sin(1.2 * temps), 2.1 * sin(2.2 * temps))
	$Bateau.rotation = 0.053 * sin(2.2 * temps + 1.1)
	queue_redraw()


func _draw() -> void:
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := temps * 1.51 + i * 2.4
		var point := Vector2(p.x + sin(phase) * 4.0, p.y)
		var rayon := p.z * (0.47 + 0.08 * cos(phase))
		var teinte := Color("bdffff", 0.53 + 0.19 * cos(phase))
		var hauteur := 2.4 if i < 6 else 3.2
		draw_set_transform(point, 0.0, Vector2(rayon, hauteur) / 12.0)
		draw_circle(Vector2.ZERO, 12.0, teinte, true, -1, true)
	draw_set_transform(Vector2.ZERO)
	# Filets bornés par la cassure en haut et les nuages en bas.
	for i in 6:
		var cycle := fposmod(temps * (0.82 + 0.11 * (i % 3)) + i * 0.414, 1.0)
		var debut := Vector2(909 + i * 9.5, 870.0 + 61.0 * cycle * cycle)
		var fin := debut + Vector2(0, 8.0 + cycle * 9.0)
		draw_line(debut, fin, Color("f6ffff", sin(cycle * PI) * 0.86), 2.7, true)
