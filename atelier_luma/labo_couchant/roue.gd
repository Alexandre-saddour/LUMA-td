extends "res://atelier_luma/labo_couchant/jardin.gd"
## La Roue des carpes. Le modèle de comparaison reste dans la visionneuse.
const PAS_PAR_SECONDE := 20.
var _tambour: Sprite2D
var _reflets := ShaderMaterial.new()
var _courant := ShaderMaterial.new()
var _carpes: Array[Node2D] = []
var _bassin := PackedVector2Array()


func _ready() -> void:
	var p := _ouvrir_jardin("roue")
	_reflets.shader = preload("reflets.gdshader")
	_courant.shader = preload("courant.gdshader")
	var sol := _groupe("Sol")
	_calque(sol, "gorges")
	_calque(sol, "or").material = _reflets
	_calque(sol, "chutes").material = _courant

	var decor := _groupe("Details")
	_tambour = _calque(decor, "moulin")
	_tambour.hframes = int(p.roue.colonnes)
	_tambour.vframes = int(p.roue.lignes)
	_tambour.position = _point(p.roue.cadre)
	_calque(decor, "jet").material = _courant
	_calque(decor, "axe")
	_calque(decor, "amont")
	_installer_petales(decor, p.petales)

	var sol_haut := _groupe("Terrasses")
	_calque(sol_haut, "terrasses")
	_calque(sol_haut, "rivages")
	_calque(sol_haut, "premier").z_index = 2
	_calque(decor, "feuilles").z_index = 1
	var rides := _calque(decor, "rides")
	rides.material = _reflets
	rides.z_index = 1
	for poisson in p.carpes:
		var droite: bool = poisson[2] < 0
		var carpe := _motif(decor, "koi" if droite else "carpe", poisson, absf(poisson[2]))
		if droite:
			carpe.scale.x *= -1.
		carpe.z_index = 1
		_carpes.append(carpe)
		_bassin.append(carpe.position)
	_calque(decor, "pin").z_index = 1
	_calque(decor, "jardins").z_index = 1
	var piste := _groupe("Piste")
	_calque(piste, "piste")
	_calque(piste, "pont")
	_installer_acces(p, .66)


func placer(instant: float) -> void:
	super(instant)
	_reflets.set_shader_parameter("instant", instant)
	_courant.set_shader_parameter("instant", instant)
	_tambour.frame = posmod(floori(instant * PAS_PAR_SECONDE), _tambour.hframes * _tambour.vframes)
	# Les carpes remontent doucement le courant à l'intérieur des rides.
	for i in _carpes.size():
		var t := instant * (1.14 + i * .29)
		var sens := 1. if i == 0 else -1.
		_carpes[i].position = _bassin[i] + Vector2(6. * sin(t) * sens, -3.2 * sin(.89 * t))
		_carpes[i].rotation = .094 * sin(1.7 * t) * sens
