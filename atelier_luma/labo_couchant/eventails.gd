extends "res://atelier_luma/labo_couchant/jardin.gd"
## Les Éventails d’or. Seules les trois feuilles au-dessus du col dérivent.
var _feuilles: Array[Node2D] = []


func _ready() -> void:
	var p := _ouvrir_jardin("eventails")
	_calque(_groupe("Sol"), "parois")
	var relief := _groupe("Terrasses")
	_calque(relief, "plateau")
	_calque(relief, "terrasses")
	_calque(relief, "nuages").z_index = 2
	var decor := _groupe("Details")
	for nom in ["fond", "ginkgo", "bosquet", "fleurs"]:
		_calque(decor, nom)
	# Le haut de la butte fleurie masque un court segment du bord de piste.
	_calque(decor, "parterre").z_index = 2
	for f in p.feuilles:
		var feuille := _motif(decor, f[0], [f[1], f[2]], f[4])
		_feuilles.append(feuille)
		_repos.append(feuille.position)
		_angles.append(deg_to_rad(f[3]))
	_calque(_groupe("Piste"), "piste")
	_installer_acces(p, .668)


func placer(instant: float) -> void:
	secondes = instant
	# Le centre de chaque feuille oscille sur un arc court. Le déphasage
	# à la rotation évoque le retournement du limbe en fin de course.
	for i in _feuilles.size():
		var phase := i * 2.03
		var t := instant * (.85 + .09 * i)
		var vent := sin(t + phase) - sin(phase)
		var chute := cos(1.7 * t + phase) - cos(phase)
		_feuilles[i].position = _repos[i] + Vector2(vent * 11., chute * 5.2)
		_feuilles[i].rotation = _angles[i] + .23 * chute + .065 * vent
