extends "res://atelier_luma/commun/ile.gd"
## Maquette indépendante de la référence et des scènes de la campagne.
const CHEMIN := "res://atelier_luma/labo_moulin/calques/"
const PLAN := "res://atelier_luma/labo_moulin/dessin/plan.json"
var reflets := preload("reflets.gd").new()
var rotors: Array[Node2D] = []
var vitesse: float
var secondes := 0.
var en_pause := false


func _ready() -> void:
	_preparer_calques(CHEMIN)
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	var ile := _groupe("Ile")
	_calque(ile, "ciel_moulin")
	_poser(ile, preload("res://assets/atlas/nacre/planete.svg"), Rect2(20, 75, 224, 164))
	_calque(_groupe("Sol"), "ile")
	var relief := _groupe("Terrasses")
	_calque(relief, "prairie")
	_calque(relief, "bassin")
	reflets.name = "Reflets"
	relief.add_child(reflets)
	var details := _groupe("Details")
	vitesse = float(plan.moulin.tours_par_minute) * TAU / 60.
	for objet in plan.decor:
		var ancre := _ancre(details, objet[0], Vector2(objet[1], objet[2]))
		if objet.size() > 3:
			ancre.scale = Vector2.ONE * float(objet[3])
		_calque(ancre, objet[0])
		if objet[0] == "moulin":
			_equiper_moulin(ancre, plan.moulin)
	# Les ombres des socles portent sur le sol et s'arrêtent au pied de la piste.
	_calque(_groupe("Piste"), "piste").z_index = 1
	_acces()
	var positions := []
	for p in plan.socles:
		positions.append(Vector2(p[0], p[1]))
	_installer_socles(positions, preload("res://assets/atlas/nacre/socle.svg"),
			.885, Rect2(-57, -19, 131, 73))
	for socle in _supports:
		socle.z_index = 2
	placer(0.)


func _ancre(parent: Node2D, nom: String, point: Vector2) -> Node2D:
	var ancre := Node2D.new()
	ancre.name = nom.capitalize()
	ancre.position = point
	parent.add_child(ancre, true)
	return ancre


func _equiper_moulin(tour: Node2D, reglages: Dictionary) -> void:
	var axe := _ancre(tour, "Axe", Vector2(reglages.axe[0], reglages.axe[1]))
	# La rotation se fait dans le plan des ailes, avant la projection.
	var cadre := _ancre(axe, "Projection", Vector2.ZERO)
	cadre.scale.y = reglages.projection
	var rotor := _ancre(cadre, "Rotor", Vector2.ZERO)
	_calque(rotor, "ailes")
	_calque(axe, "moyeu")
	rotors.append(rotor)


func _acces() -> void:
	var acces := _groupe("Acces")
	acces.position = Vector2(-1, -1)
	acces.z_index = 1
	_calque(acces, "entree").z_index = -1
	_poser(acces, preload("res://assets/portail.webp"), Rect2(69, 277, 156, 179))
	_calque(acces, "halo")
	_calque(acces, "sortie")
	_poser(acces, preload("res://assets/skins/serres/classique.png"), Rect2(1327, 251, 288, 244))
	_calque(acces, "lueur")


func placer(t: float) -> void:
	secondes = t
	for rotor in rotors:
		rotor.rotation = fposmod(t * vitesse, TAU)
	reflets.placer(t)


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
