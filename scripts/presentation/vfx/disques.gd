extends RefCounted
## Disque de 64 côtés avec la même frange que draw_circle(..., true).
## Les deux contours sont concentriques. Le second s'efface au bord.
const COTES := 64
const SOMMETS := 1 + 2 * COTES
static var _cercle := PackedVector2Array()
var _plage := PackedColorArray()

static func _static_init() -> void:
	for i in COTES:
		_cercle.append(Vector2.from_angle(i * TAU / COTES))

func _init() -> void:
	_plage.resize(COTES)

static func indices(faces: PackedInt32Array, debut: int) -> void:
	for i in COTES:
		var a := debut + 1 + i
		var b := debut + 1 + (i + 1) % COTES
		faces.append_array(PackedInt32Array([debut, a, b, a, b, b + COTES, a, b + COTES, a + COTES]))

func ajouter(points: PackedVector2Array, couleurs: PackedColorArray, p: Vector2, rayon: float,
		encre: Color, contour := PackedVector2Array()) -> void:
	var coeur := maxf(0, rayon - .3125)
	var bord := coeur + (1.25 if coeur >= .5 else coeur * 1.25)
	points.append(p)
	if contour.is_empty():
		points.append_array(Transform2D(0, Vector2.ONE * coeur, 0, p) * _cercle)
		points.append_array(Transform2D(0, Vector2.ONE * bord, 0, p) * _cercle)
	else:
		# Une étoile a un bord net. Superposer les deux anneaux élimine la frange.
		var forme := Transform2D(0, Vector2.ONE * rayon, 0, p) * contour
		points.append_array(forme)
		points.append_array(forme)
	couleurs.append(encre)
	_plage.fill(encre)
	couleurs.append_array(_plage)
	_plage.fill(Color(encre, 0))
	couleurs.append_array(_plage)
