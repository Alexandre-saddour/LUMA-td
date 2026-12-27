extends "res://atelier_luma/commun/ile.gd"
## Étude autonome. La référence est réservée à la visionneuse.
const DOSSIER := "res://atelier_luma/labo_couchant/"
const SOCLE_ETANG := preload("calques/socle.png")
var secondes := 0.
var en_pause := false
var _reflets := ShaderMaterial.new()
var _petales: Array[Node2D] = []
var _repos := PackedVector2Array()


func _ready() -> void:
	_preparer_calques(DOSSIER + "calques/")
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DOSSIER + "dessin/plan.json"))
	_reflets.shader = preload("reflets.gdshader")
	var ciel := _groupe("Ile")
	_calque(ciel, "ciel_couchant")
	_calque(ciel, "planete").position += _point(p.planete)
	var socle := _groupe("Sol")
	_calque(socle, "falaise")
	_calque(socle, "etang")
	_calque(socle, "paroi")
	var reflet := _calque(socle, "or")
	reflet.position += _point(p.soleil) + Vector2(0, 187)
	reflet.material = _reflets
	var terrasses := _groupe("Terrasses")
	_calque(terrasses, "terrasse")
	_calque(terrasses, "promontoire").position += _point(p.arbre)
	_calque(terrasses, "nuages")
	var details := _groupe("Details")
	var arbre := _ancre(details, "Cerisier", _point(p.arbre))
	# Le reflet suit le tronc, en dessous de la terre qui en occulte le bord.
	var rose := _calque(arbre, "rosee")
	rose.material = _reflets
	rose.z_index = -1
	_calque(arbre, "cerisier")
	var ilot := _ancre(details, "Bonsai", _point(p.ilot))
	_calque(ilot, "reflet_ilot").material = _reflets
	_calque(ilot, "ilot")
	for sujet in p.flore + p.jardin:
		var motif := _ancre(details, sujet[0], Vector2(sujet[1], sujet[2]))
		if sujet.size() > 3:
			motif.scale = Vector2.ONE * float(sujet[3])
		if sujet[0] == "fleur":
			# La grande fleur passe devant la feuille, son reflet reste dans l'eau.
			_calque(motif, "reflet_lotus").z_index = -1
		_calque(motif, sujet[0])
	for feuille in p.petales:
		var petale := _ancre(details, "Petale", _point(feuille))
		petale.rotation_degrees = feuille[2]
		if feuille.size() > 3:
			petale.scale = Vector2.ONE * float(feuille[3])
		_calque(petale, "petale")
		_petales.append(petale)
		_repos.append(petale.position)
	_calque(_groupe("Piste"), "piste")
	_acces_etang(p)
	_installer_socles(p.socles.map(_point), SOCLE_ETANG, .66, Rect2(-43, -12, 86, 42))
	for cle in ["Terrasses", "Details", "Piste", "Acces", "Socles"]:
		couches[cle].z_index = 1
	placer(0.)


func _point(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


func _ancre(parent: Node2D, nom: String, point: Vector2) -> Node2D:
	var ancre := Node2D.new()
	ancre.name = nom.capitalize()
	ancre.position = point
	parent.add_child(ancre, true)
	return ancre


func _acces_etang(p: Dictionary) -> void:
	var acces := _groupe("Acces")
	var portail := _ancre(acces, "Portail", _point(p.portail))
	_calque(portail, "entree")
	_poser(portail, preload("res://assets/portail.webp"), Rect2(-53,-107,110,124))
	_calque(portail, "halo")
	var serre := _ancre(acces, "Serre", _point(p.serre))
	_calque(serre, "sortie")
	_poser(serre, preload("res://assets/skins/serres/classique.png"), Rect2(-101,-152,198,168))
	_calque(serre, "reflet_serre")


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)


func placer(instant: float) -> void:
	secondes = instant
	_reflets.set_shader_parameter("instant", instant)
	for i in _petales.size():
		var angle := instant * (.62 + .067 * (i % 5))
		var phase := i * 1.94
		var derive := 5. * (sin(angle + phase) - sin(phase))
		var houle := 1.4 * (cos(1.7 * angle + phase) - cos(phase))
		_petales[i].position = _repos[i] + Vector2(derive, houle)
