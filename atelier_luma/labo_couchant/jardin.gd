extends "res://atelier_luma/commun/ile.gd"
## Motifs et mouvement partagés par les deux jardins suspendus.
const DOSSIER := "res://atelier_luma/labo_couchant/"
const SOCLE_JARDIN := preload("calques/socle.png")
var secondes := 0.
var en_pause := false
var _petales: Array[Node2D] = []
var _repos := PackedVector2Array()
var _angles := PackedFloat32Array()


func _ouvrir_jardin(carte: String) -> Dictionary:
	_preparer_calques(DOSSIER + "calques/" + carte + "/")
	var fichier := DOSSIER + "dessin/" + carte + "/plan.json"
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(fichier))
	var ciel := _groupe("Ile")
	_calque(ciel, "soie")
	_calque(ciel, "astre").position += _point(p.planete)
	return p


func _installer_petales(decor: Node2D, petales: Array) -> void:
	for feuille in petales:
		var petale := _motif(decor, "petale", feuille, feuille[3])
		_petales.append(petale)
		_repos.append(petale.position)
		_angles.append(deg_to_rad(feuille[2]))


func _installer_acces(p: Dictionary, taille_socle: float) -> void:
	# La vallée et les bambous partagent le portail, la serre et l’ombre.
	_preparer_calques(DOSSIER + "calques/bambous/")
	var acces := _groupe("Acces")
	for cle in ["portail", "serre"]:
		var coord: Array = p[cle]
		_motif(acces, cle, coord, coord[2] if coord.size() > 2 else 1.)
	_installer_socles(p.socles.map(_point), SOCLE_JARDIN, taille_socle, Rect2(-43, -12, 86, 42))
	for nom in ["Piste", "Acces", "Socles"]:
		couches[nom].z_index = 1
	placer(0.)


func _point(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


func _motif(parent: Node2D, nom: String, coord: Array, k := 1.) -> Node2D:
	var pivot := Node2D.new()
	pivot.name = nom.capitalize()
	parent.add_child(pivot, true)
	pivot.position = _point(coord)
	pivot.scale = Vector2.ONE * k
	_calque(pivot, nom)
	return pivot


func placer(instant: float) -> void:
	secondes = instant
	for i in _petales.size():
		var phase := i * 1.71
		var t := instant * (.71 + .053 * i)
		var vent := sin(t + phase) - sin(phase)
		var chute := cos(t * 1.32 + phase) - cos(phase)
		_petales[i].position = _repos[i] + Vector2(vent * 11., chute * 5.)
		_petales[i].rotation = _angles[i] + .19 * chute


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
