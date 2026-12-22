extends "res://atelier_luma/commun/ile.gd"
## Deux tracés, avec le même terrain et les mêmes instances de BuildSlot.
const CHEMIN := "res://atelier_luma/labo_failles/calques/"
var variante := false
var _plans: Dictionary


func _ready() -> void:
	_installer_ile(CHEMIN)
	_plans = JSON.parse_string(FileAccess.get_file_as_string(CHEMIN + "plans.json"))
	_calque(_groupe("Sol"), "sol")
	var relief := _groupe("Terrasses")
	_calque(relief, "strates")
	_calque(relief, "ravin")
	var piste := _groupe("Piste")
	for nom in ["original", "variante"]:
		var passage := Node2D.new()
		passage.name = nom
		piste.add_child(passage)
		for partie in ["arche_", "piste_", "parapets_"]:
			_calque(passage, partie + nom)
	_calque(relief, "front").z_index = 1

	var details := _groupe("Details")
	_poser(details, preload("res://assets/atlas/accessoires/fanion-des-ombres.svg"),
			Rect2(279, 268, 74, 73))
	_poser(details, preload("res://assets/atlas/accessoires/source-de-braise.svg"),
			Rect2(745, 383, 178, 67))
	_poser(details, preload("res://assets/atlas/accessoires/guetteur.svg"),
			Rect2(793, 659, 103, 63))
	_calque(details, "accents")
	_acces()
	couches.Acces.get_node("SerreOmbre").modulate.a = .33
	_installer_socles(_positions("original"))
	for nom in ["Details", "Acces", "Socles"]:
		couches[nom].z_index = 2
	choisir(variante)


func _positions(nom: String) -> Array[Vector2]:
	var positions: Array[Vector2] = []
	for p in _plans[nom].socles:
		positions.append(Vector2(p[0], p[1]))
	return positions


func choisir(deplace: bool) -> void:
	variante = deplace
	var nom := "variante" if deplace else "original"
	for passage in couches.Piste.get_children():
		passage.visible = passage.name == nom
	_placer_socles(_positions(nom))
