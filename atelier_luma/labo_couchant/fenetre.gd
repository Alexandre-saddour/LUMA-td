extends "res://atelier_luma/labo_couchant/jardin.gd"
## La Fenêtre du soir. La baie laisse voir le paysage du calque Ile.
var _lueurs: Array[Sprite2D] = []


func _ready() -> void:
	var p := _ouvrir_jardin("fenetre")
	_calque(_groupe("Sol"), "parois")
	var relief := _groupe("Terrasses")
	_calque(relief, "plateau")
	_calque(relief, "terrasses")
	_calque(relief, "nuages").z_index = 2
	var decor := _groupe("Details")
	for nom in ["baie", "pins", "cerisier", "jardins"]:
		_calque(decor, nom)
	_installer_petales(decor, p.petales)
	_calque(decor, "parterre").z_index = 2
	for pose in p.lanternes:
		var lanterne := _motif(decor, "pierre_fond" if pose[2] < 0. else "pierre", pose)
		# La face éclairée regarde le jardin. La lanterne proche passe
		# devant le bord de piste, son pied reste sur la mousse.
		lanterne.scale = Vector2(pose[2], absf(pose[2]))
		if pose[2] > 0.:
			lanterne.z_index = 2
		_lueurs.append(_calque(lanterne, "halo"))
	_calque(_groupe("Piste"), "piste")
	_installer_acces(p, .668)


func placer(instant: float) -> void:
	super(instant)
	for i in _lueurs.size():
		var t := instant * (2.1 + .36 * i) + .58 * i
		_lueurs[i].modulate.a = .68 + .22 * sin(t) + .09 * sin(3.2 * t)
