extends "res://atelier_luma/commun/ile.gd"
## La maquette et ses dessins sont autonomes. La visionneuse s'occupe du modèle.
const CHEMIN := "res://atelier_luma/labo_nacre/calques/"
const PLAN := "res://atelier_luma/labo_nacre/dessin/plan.json"
var courant := preload("courant.gd").new()


func _ready() -> void:
	_preparer_calques(CHEMIN)
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	var ile := _groupe("Ile")
	_calque(ile, "ciel_nacre")
	_poser(ile, preload("res://assets/atlas/nacre/planete.svg"), Rect2(21, 76, 224, 164))
	_calque(_groupe("Sol"), "ile")
	var relief := _groupe("Terrasses")
	_calque(relief, "relief")
	_calque(relief, "eau")
	courant.name = "Courant"
	relief.add_child(courant)
	var details := _groupe("Details")
	_calque(details, "jardin")
	_calque(_groupe("Piste"), "piste")
	for objet in plan.decor:
		var sujet := _calque(details, objet[0])
		var facteur := float(objet[3]) if objet.size() > 3 else 1.
		sujet.scale *= facteur
		sujet.position = Vector2(objet[1], objet[2]) + sujet.position * facteur
	_acces()
	var positions := []
	for p in plan.socles:
		positions.append(Vector2(p[0], p[1]))
	_installer_socles(positions, preload("res://assets/atlas/nacre/socle.svg"),
			.873, Rect2(-57, -19, 125, 69))


func _acces() -> void:
	var acces := _groupe("Acces")
	_calque(acces, "entree")
	_poser(acces, preload("res://assets/portail.webp"), Rect2(69, 277, 156, 179))
	_calque(acces, "halo")
	_calque(acces, "sortie")
	_poser(acces, preload("res://assets/skins/serres/classique.png"), Rect2(1327, 251, 288, 244))
	_calque(acces, "lueur")
