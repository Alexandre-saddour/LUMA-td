extends "res://atelier_luma/commun/ile.gd"
## Maquette autonome. Chaque petit îlot, son socle et son ombre ont
## le même point d'ancrage dans le plan, quel que soit le tracé choisi.
const CHEMIN := "res://atelier_luma/labo_ilots/calques/"
var variante := false
var satellites := {}
var _plans: Dictionary


func _ready() -> void:
	_installer_ile(CHEMIN, Vector2(1670, 941), 280.)
	_plans = JSON.parse_string(FileAccess.get_file_as_string(CHEMIN + "plans.json"))
	var nuit := _calque(couches.Ile, "nuit")
	couches.Ile.move_child(nuit, 1)
	_calque(couches.Ile, "debris")
	var relief := _groupe("Terrasses")
	for nom in ["ouest", "centre", "est"]:
		var masse := Node2D.new()
		masse.name = nom.capitalize()
		relief.add_child(masse)
		_calque(masse, nom)
	# Les pics sont positionnés par leur sommet. Leurs pointes passent
	# devant les piles du viaduc, qui restent avec la piste.
	for id in _plans.satellites:
		var i := int(id) - 1
		var ancre := Node2D.new()
		ancre.name = "Ilot_%02d" % (i + 1)
		ancre.z_index = 1
		relief.get_child(0 if i < 6 else 2).add_child(ancre)
		_calque(ancre, "pic" if i % 2 == 0 else "aiguille")
		satellites[i] = ancre

	var piste := _groupe("Piste")
	for nom in ["original", "variante"]:
		var passage := Node2D.new()
		passage.name = nom
		piste.add_child(passage)
		for prefixe in ["voutes_", "piste_", "remparts_"]:
			_calque(passage, prefixe + nom)

	var details := _groupe("Details")
	_calque(details, "chaine_ouest")
	_calque(details, "chaine_est")
	_calque(details, "chute")
	var coulee := _calque(details, "chute")
	coulee.position.x = 1670. - coulee.position.x
	coulee.scale.x = -coulee.scale.x
	_poser(details, preload("res://assets/atlas/accessoires/fanion-des-ombres.svg"),
			Rect2(275, 265, 78, 76))
	_poser(details, preload("res://assets/atlas/accessoires/source-de-braise.svg"),
			Rect2(742, 383, 178, 67))
	var guetteur := preload("res://assets/atlas/accessoires/guetteur.svg")
	_poser(details, guetteur, Rect2(787, 612, 99, 69))
	_poser(details, guetteur, Rect2(1418, 518, 98, 68))
	_calque(details, "accents")
	_acces()
	couches.Acces.get_node("SerreOmbre").modulate.a = .33
	_installer_socles(_positions("original"))
	for nom in ["Details", "Acces", "Socles"]:
		couches[nom].z_index = 2
	choisir(false)


func _positions(nom: String) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for p in _plans[nom].socles:
		points.append(Vector2(p[0], p[1]))
	return points


func choisir(deplace: bool) -> void:
	var nom := "variante" if deplace else "original"
	variante = deplace
	for version in couches.Piste.get_children():
		version.visible = version.name == nom
	var points := _positions(nom)
	for i in points.size():
		var taille: float = _plans[nom].tailles[i]
		var p := points[i]
		_supports[i].position = p
		_supports[i].scale = Vector2.ONE * .66 * taille
		_ombres[i].position = p - taille * Vector2(54, 18)
		_ombres[i].scale = taille * Vector2(114, 52) / _ombres[i].texture.get_size()
		if satellites.has(i):
			satellites[i].position = p
			satellites[i].scale = Vector2.ONE * taille
