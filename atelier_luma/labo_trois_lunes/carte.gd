extends "res://atelier_luma/commun/ile.gd"
## Chaque scène s'ouvre seule et charge uniquement les dessins de sa carte.
const DOSSIER := "res://atelier_luma/labo_trois_lunes/"
const PLAN := DOSSIER + "dessin/plan.json"

@export_enum("voilier", "lotus", "arches") var cle: String = "voilier"

var titre: String
var secondes := 0.
var en_pause := false
var eau := preload("eau.gd").new()
var mouvements: Array[Callable] = []
var orbite := PackedVector2Array()
var astre: Node2D


func _ready() -> void:
	_preparer_calques(DOSSIER + "calques/")
	var donnees: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	var carte: Dictionary = donnees[cle]
	titre = carte.titre
	var ile := _groupe("Ile")
	_calque(ile, "ciel_" + cle)
	_poser(ile, preload("res://assets/atlas/nacre/planete.svg"), Rect2(21, 76, 224, 164))
	if carte.has("orbite"):
		for point in carte.orbite:
			orbite.append(Vector2(point[0],point[1]))
		astre = _ancre(ile, "Satellite", Vector2.ZERO)
		astre.draw.connect(_dessiner_astre)
	_calque(_groupe("Sol"), "ile_" + cle)
	var relief := _groupe("Terrasses")
	_calque(relief, "paliers_" + cle)
	eau.name = "Eau"
	eau.installer(carte)
	relief.add_child(eau)
	_calque(relief, "avant_" + cle)
	var details := _groupe("Details")
	for objet in carte.decor:
		_illustrer(details, objet)
	_calque(_groupe("Piste"), "piste_" + cle).z_index = 1
	_acces()
	var positions := []
	for p in donnees.socles:
		positions.append(Vector2(p[0],p[1]))
	_installer_socles(positions, preload("res://assets/atlas/nacre/socle.svg"),
			.881, Rect2(-57, -19, 125, 69))
	for socle in _supports:
		socle.z_index = 2
	if cle == "lotus":
		var douce := load(DOSSIER + "calques/ombre_claire.png")
		for ombre in _ombres:
			ombre.texture = douce
	placer(0.)


func _acces() -> void:
	var acces := _groupe("Acces")
	acces.z_index = 1
	_calque(acces, "entree").z_index = -1
	_poser(acces, preload("res://assets/portail.webp"), Rect2(69, 277, 156, 179))
	_calque(acces, "halo")
	_calque(acces, "sortie")
	_poser(acces, preload("res://assets/skins/serres/classique.png"), Rect2(1327, 251, 288, 244))
	_calque(acces, "lueur")


func _ancre(parent: Node2D, nom: String, point: Vector2) -> Node2D:
	var ancre := Node2D.new()
	ancre.name = nom.capitalize()
	ancre.position = point
	parent.add_child(ancre, true)
	return ancre


func _illustrer(parent: Node2D, objet: Array) -> void:
	var nom: String = objet[0]
	var sujet := _ancre(parent, nom, Vector2(objet[1], objet[2]))
	if objet.size() > 3:
		sujet.scale = Vector2(objet[3], objet[4] if objet.size() > 4 else objet[3])
	match nom:
		"barque", "nenuphar":
			var mobile := _ancre(sujet, "Flottaison", Vector2.ZERO)
			_calque(mobile, nom)
			mouvements.append(_flotter.bind(mobile, nom, sujet.position.x * .025))
		"arbre", "arbre_fleuri":
			_calque(sujet, nom)
			for point in objet[5] if objet.size() > 5 else []:
				var lampe := _ancre(sujet, "Attache", Vector2(point[0],point[1]))
				_calque(lampe, "lanterne")
				mouvements.append(_osciller.bind(lampe, .114, 1.87, point[0] * .07))
		"buveur":
			_calque(sujet, nom)
			var vapeur := preload("vapeur.gd").new()
			vapeur.position = Vector2(35,-35)
			sujet.add_child(vapeur)
			mouvements.append(vapeur.placer)
		"jardinier":
			_calque(sujet, nom)
			var main := _ancre(sujet, "Main", Vector2(-14,-22))
			_calque(main, "pelle")
			mouvements.append(_osciller.bind(main, .21, 2.41, 0.))
		_:
			_calque(sujet, nom)


func _dessiner_astre() -> void:
	astre.draw_circle(Vector2.ZERO, 7.9, Color("7affd9"), true, -1., true)


func _flotter(t: float, sujet: Node2D, nom: String, phase: float) -> void:
	match nom:
		"barque":
			sujet.position = Vector2(12. * sin(t * .82), 1.9 * sin(t * 2.28))
			sujet.rotation = .088 * sin(t * 2.28)
		_:
			sujet.position = Vector2(1.63 * sin(.91 * t), 1.25 * sin(t * 1.55 + phase))
			sujet.rotation = sin(t * 1.4 + phase) * .013


func _osciller(t: float, sujet: Node2D, amplitude: float, vitesse: float, phase: float) -> void:
	sujet.rotation = amplitude * sin(t * vitesse + phase)


func placer(t: float) -> void:
	secondes = t
	eau.placer(t)
	if astre:
		var u := .56 + .305 * cos(.44 * t + .85)
		astre.position = orbite[0].bezier_interpolate(orbite[1], orbite[2], orbite[3], u)
	for mouvement in mouvements:
		mouvement.call(t)


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
