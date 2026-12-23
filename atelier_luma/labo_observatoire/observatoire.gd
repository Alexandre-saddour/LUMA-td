extends "res://atelier_luma/commun/ile.gd"
## Le dessin fonctionne indépendamment du comparateur et de la campagne.
const CHEMIN := "res://atelier_luma/labo_observatoire/calques/"
const PLAN := "res://atelier_luma/labo_observatoire/dessin/plan.json"

var reflets := preload("reflets.gd").new()
var etoiles: Array[Node2D] = []
var lunettes: Array[Node2D] = []
var flottants: Array[Node2D] = []
var pages: Array[Node2D] = []
var visee: Dictionary
var secondes := 0.
var en_pause := false
var lac: Sprite2D
var piste: Sprite2D
var projection := Transform2D.IDENTITY
var decalage: Vector2


func _ready() -> void:
	_preparer_calques(CHEMIN)
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	visee = plan.lunette
	decalage = Vector2(plan.decalage_ombre[0], plan.decalage_ombre[1])
	var ile := _groupe("Ile")
	ile.z_index = -2
	_calque(ile, "ciel_observatoire")
	_poser(ile, preload("res://assets/atlas/nacre/planete.svg"), Rect2(21, 76, 224, 164))
	for e in plan.etoiles:
		var etoile := _ancre(ile, "Etoile", Vector2(e[0], e[1]))
		etoile.scale = Vector2.ONE * float(e[2])
		_calque(etoile, "etoile")
		etoiles.append(etoile)
	_calque(_groupe("Sol"), "ile")
	var relief := _groupe("Terrasses")
	var eaux := _ancre(relief, "Eaux", Vector2.ZERO)
	lac = _calque(eaux, "lac")
	_calque(eaux, "vasque")
	_calque(eaux, "chute")
	reflets.name = "Reflets"
	relief.add_child(reflets)
	_calque(relief, "pont")
	var details := _groupe("Details")
	var fond := _ancre(details, "Verger", Vector2.ZERO)
	fond.z_index = -1
	for objet in plan.arriere:
		_illustrer(fond, objet)
	for objet in plan.decor:
		_illustrer(details, objet)
	piste = _calque(_groupe("Piste"), "piste")
	piste.z_index = 1
	_eclairer_lac()
	_acces()
	var positions := []
	for p in plan.socles:
		positions.append(Vector2(p[0], p[1]))
	_installer_socles(positions, preload("res://assets/atlas/nacre/socle.svg"),
			.881, Rect2(-57, -19, 125, 69))
	for socle in _supports:
		socle.z_index = 2
	placer(0.)


func _ancre(parent: Node2D, nom: String, point: Vector2) -> Node2D:
	var ancre := Node2D.new()
	ancre.name = nom.capitalize()
	ancre.position = point
	parent.add_child(ancre, true)
	return ancre


func _illustrer(parent: Node2D, objet: Array) -> void:
	var ancre := _ancre(parent, objet[0], Vector2(objet[1], objet[2]))
	if objet.size() > 3:
		ancre.scale = Vector2(objet[3], objet[4] if objet.size() > 4 else objet[3])
	match objet[0]:
		"lotus", "feuille", "feuille_fendue":
			ancre = _ancre(ancre, "Flottaison", Vector2.ZERO)
			flottants.append(ancre)
	_calque(ancre, objet[0])
	match objet[0]:
		"observatoire":
			var axe := _ancre(ancre, "Axe", Vector2(visee.axe[0], visee.axe[1]))
			_calque(axe, "lunette")
			lunettes.append(axe)
		"lecteur":
			var page := preload("feuillet.gd").new()
			page.name = "Page"
			ancre.add_child(page)
			pages.append(page)


func _eclairer_lac() -> void:
	var eau := ShaderMaterial.new()
	eau.shader = preload("lac.gdshader")
	eau.set_shader_parameter("chaussee", piste.texture)
	lac.material = eau
	_projeter()
	piste.visibility_changed.connect(_suivre_piste)
	_suivre_piste()


func _suivre_piste() -> void:
	(lac.material as ShaderMaterial).set_shader_parameter("visible_piste", piste.is_visible_in_tree())


func _projeter() -> void:
	# Projection du lac vers les pixels de la piste, indépendamment du
	# cadrage de la visionneuse. Aucun nouveau calcul de texture au zoom.
	var eau: Transform2D = couches.Terrasses.transform * lac.get_parent().transform * lac.transform
	var route: Transform2D = couches.Piste.transform * piste.transform
	var prochain := route.affine_inverse() * eau.translated(-decalage)
	if prochain == projection:
		return
	projection = prochain
	var mat := lac.material as ShaderMaterial
	mat.set_shader_parameter("origine", projection.origin)
	mat.set_shader_parameter("axe_x", projection.x)
	mat.set_shader_parameter("axe_y", projection.y)


func _acces() -> void:
	var acces := _groupe("Acces")
	acces.z_index = 1
	_calque(acces, "entree").z_index = -1
	_poser(acces, preload("res://assets/portail.webp"), Rect2(69, 277, 156, 179))
	_calque(acces, "halo")
	_calque(acces, "sortie")
	_poser(acces, preload("res://assets/skins/serres/classique.png"), Rect2(1327, 251, 288, 244))
	_calque(acces, "lueur")


func placer(t: float) -> void:
	secondes = t
	var cycle := sin(TAU * t / float(visee.periode))
	for axe in lunettes:
		axe.rotation = deg_to_rad(visee.angle + visee.amplitude * cycle)
	for i in etoiles.size():
		var onde := .5 - .5 * cos(t * 1.81 + i * 2.45)
		etoiles[i].modulate = Color(1., 1., 1., .88 + .12 * onde)
		etoiles[i].get_child(0).self_modulate = Color(1., .94 + .06 * onde, 1.)
	for i in flottants.size():
		var phase := i * 1.6
		flottants[i].position = Vector2(1.63 * sin(.91 * t), 1.25 * sin(t * 1.55 + phase))
		flottants[i].rotation = sin(t * 1.4 + phase) * .008
	for page in pages:
		page.placer(t)
	reflets.placer(t)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_projeter()
	if not en_pause:
		placer(secondes + delta)
