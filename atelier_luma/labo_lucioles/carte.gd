extends "res://atelier_luma/commun/ile.gd"
## Chaque étude peut être lancée sans la visionneuse ni les modèles.
const DOSSIER := "res://atelier_luma/labo_lucioles/"
const PLAN := DOSSIER + "dessin/plan.json"
const DESSIN := Vector2(1200.,675.)
@export_enum("saule", "cascades", "racines", "marais", "spores", "minuit") var cle := "saule"

var titre: String
var nom: String
var secondes := 0.
var en_pause := false
var eau := preload("eau.gd").new()
var essaim := preload("vol.gd").new()
var format := TAILLE
var carte: Dictionary


func _ready() -> void:
	_preparer_calques(DOSSIER + "calques/")
	var donnees: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	carte = donnees[cle]
	titre = carte.titre
	nom = carte.nom
	if cle == "spores":
		format.x = 1671.
	var ile := _groupe("Ile")
	_calque(ile, "ciel_" + cle)
	var p: Array = carte.planete
	var k: float = p[2] / 90.36
	_poser(ile, preload("res://assets/atlas/bois/planete.svg"),
			Rect2(p[0]-143.36*k,p[1]-108.36*k,300*k,220*k))
	var fond := _groupe("Sol")
	_calque(fond, "sol_" + cle)
	var relief := _groupe("Terrasses")
	_calque(relief, "relief_" + cle)
	eau.name = "Eau"
	eau.installer(carte)
	relief.add_child(eau)
	_calque(relief, "avant_" + cle)
	var details := _groupe("Details")
	details.visibility_changed.connect(func():
		eau.sous_lucioles = details.visible
		eau.queue_redraw())
	if _cadres.has("arriere_" + cle):
		var arriere := _calque(fond, "arriere_" + cle)
		details.visibility_changed.connect(func(): arriere.visible = details.visible)
	_calque(details, "decor_" + cle)
	essaim.name = "Lucioles"
	essaim.installer(carte)
	details.add_child(essaim)
	_calque(_groupe("Piste"), "piste_" + cle).z_index = 1
	_acces()
	var positions := []
	for point in carte.socles:
		positions.append(Vector2(point[0],point[1]))
	var d: float = carte.diametre
	_installer_socles(positions, preload("res://assets/atlas/bois/socle.svg"),
			d/106., Rect2(-.66*d, -.24*d, 1.32*d, .68*d))
	for socle in _supports:
		socle.z_index = 2
	for groupe in couches.values():
		groupe.scale = format / DESSIN
	placer(0.)


func _acces() -> void:
	var acces := _groupe("Acces")
	acces.z_index = 1
	var p: Array = carte.portail
	var s: Array = carte.serre
	var halo := Node2D.new()
	acces.add_child(halo)
	halo.position = Vector2(p[0],p[1])
	halo.scale = Vector2(-1. if p[3] else 1., 1.) * (p[2]/88.)
	_calque(halo, "portail")
	var portail := _poser(acces, preload("res://assets/portail.webp"),
			Rect2(p[0]-p[2]*.5,p[1]-p[2]*1.147,p[2],p[2]*1.147))
	portail.flip_h = p[3]
	var ombre := Node2D.new()
	acces.add_child(ombre)
	ombre.position = Vector2(s[0],s[1])
	ombre.scale = Vector2.ONE * (s[2]/137.)
	_calque(ombre, "serre")
	_poser(acces, preload("res://assets/skins/serres/classique.png"),
			Rect2(s[0]-.607*s[2],s[1]-.867*s[2],s[2]*1.116,s[2]*.947))


func placer(t: float) -> void:
	secondes = t
	eau.placer(t)
	essaim.placer(t)


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
