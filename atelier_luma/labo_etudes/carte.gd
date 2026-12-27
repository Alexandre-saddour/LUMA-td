extends "res://atelier_luma/commun/ile.gd"
## Une étude indépendante du comparateur. Les ancrages restent dans le
## repère de l'illustration, quelle que soit la résolution des calques.
const DESSIN := Vector2(855, 481)
var format := TAILLE
var cle: String
var carte: Dictionary
var secondes := 0.
var en_pause := false
var mouvement: Node2D


func _ready() -> void:
	var dossier := scene_file_path.get_base_dir() + "/"
	cle = scene_file_path.get_file().get_basename()
	_preparer_calques(dossier + "calques/")
	var donnees: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dossier + "dessin/plan.json"))
	carte = donnees[cle]
	if carte.has("format"):
		format = Vector2(carte.format[0], carte.format[1])
	var ile := _groupe("Ile")
	_calque(ile, "ciel_" + cle)
	_planete(ile)
	_calque(_groupe("Sol"), "sol_" + cle)
	var relief := _groupe("Terrasses")
	_calque(relief, "relief_" + cle)
	mouvement = load(dossier + "mouvement.gd").new()
	mouvement.name = "Mouvement"
	relief.add_child(mouvement)
	_calque(relief, "avant_" + cle)
	var details := _groupe("Details")
	_calque(details, "decor_" + cle)
	mouvement.installer(carte, self)
	_calque(_groupe("Piste"), "piste_" + cle)
	if _cadres.has("bord_" + cle):
		_calque(couches.Piste, "bord_" + cle)
	_acces()
	var positions := []
	for point in carte.socles:
		positions.append(Vector2(point[0],point[1]))
	var d: float = carte.diametre
	var profil: String = donnees.profil
	_installer_socles(positions, load("res://assets/atlas/" + profil + "/socle.svg"),
			d/106., Rect2(-.66*d, -.24*d, 1.32*d, .68*d))
	for couche in couches.values():
		couche.scale = format / DESSIN
	placer(0.)


func _planete(ile: Node2D) -> void:
	var p: Array = carte.planete
	var k: float = p[2] / 90.36
	_poser(ile, load(_dossier + "planete.svg"),
			Rect2(p[0]-143.36*k,p[1]-108.36*k,300*k,220*k))


func _acces() -> void:
	var acces := _groupe("Acces")
	var p: Array = carte.portail
	var s: Array = carte.serre
	var halo := Node2D.new()
	acces.add_child(halo)
	halo.position = Vector2(p[0],p[1])
	halo.scale = Vector2(-1. if p[3] else 1., 1.) * (p[2]/54.)
	_calque(halo, "portail")
	var portail := _poser(acces, preload("res://assets/portail.webp"),
			Rect2(p[0]-p[2]*.53,p[1]-p[2]*1.18,p[2]*1.064,p[2]*1.21))
	portail.flip_h = p[3]
	var ombre := Node2D.new()
	acces.add_child(ombre)
	ombre.position = Vector2(s[0],s[1])
	ombre.scale = Vector2.ONE * (s[2]/85.)
	_calque(ombre, "serre")
	_poser(acces, preload("res://assets/skins/serres/classique.png"),
			Rect2(s[0]-.682*s[2],s[1]-.903*s[2],s[2]*1.259,s[2]*1.006))


func placer(t: float) -> void:
	secondes = t
	mouvement.placer(t)


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
