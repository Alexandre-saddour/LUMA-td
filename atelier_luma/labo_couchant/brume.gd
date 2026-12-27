extends "res://atelier_luma/labo_couchant/jardin.gd"
## La Brume des hortensias. Le voile couvre le bas des deux cascades.
var _lueurs: Array[Sprite2D] = []
var _reflets := ShaderMaterial.new()
var _courant := ShaderMaterial.new()


func _ready() -> void:
	var p := _ouvrir_jardin("brume")
	_calque(_groupe("Sol"), "parois")
	var relief := _groupe("Terrasses")
	_calque(relief, "plateau")
	_calque(relief, "marches")
	var eau := Node2D.new()
	eau.name = "Source"
	relief.add_child(eau)
	_reflets.shader = preload("reflets.gdshader")
	_courant.shader = preload("courant.gdshader")
	_calque(eau, "bassin")
	_calque(eau, "reflets").material = _reflets
	_calque(eau, "cascades").material = _courant
	_calque(eau, "nuages")

	var decor := _groupe("Details")
	_calque(decor, "jardins")
	_calque(decor, "branche")
	for pose in p.lampions:
		var globe := _motif(decor, "lampion", pose, pose[2])
		_lueurs.append(_calque(globe, "halo"))
	var pierre := _motif(decor, "pierre", p.lanterne)
	var foyer := _calque(pierre, "halo")
	foyer.position *= .66
	foyer.scale *= .66
	_lueurs.append(foyer)
	_calque(decor, "cadre").z_index = 2
	_calque(_groupe("Piste"), "piste")
	_installer_acces(p, .58)


func placer(instant: float) -> void:
	super(instant)
	_reflets.set_shader_parameter("instant", instant)
	_courant.set_shader_parameter("instant", instant)
	for i in _lueurs.size():
		var phase := instant * (1.7 + .13 * i) + .82 * i
		_lueurs[i].modulate.a = .65 + .25 * sin(phase) + .09 * sin(phase * 2.7)
