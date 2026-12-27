extends "res://atelier_luma/labo_couchant/jardin.gd"
## Le Torii des marées. L'eau du lac passe derrière les deux rives.
var _reflets := ShaderMaterial.new()
var _courant := ShaderMaterial.new()
var _foyer: Sprite2D


func _ready() -> void:
	var p := _ouvrir_jardin("torii")
	_reflets.shader = preload("reflets.gdshader")
	_courant.shader = preload("courant.gdshader")
	var sol := _groupe("Sol")
	_calque(sol, "lac")
	_calque(sol, "ilot")
	_calque(sol, "or").material = _reflets
	_calque(sol, "berges")

	var decor := _groupe("Details")
	var porte := _motif(decor, "torii", p.torii)
	_calque(porte, "reflet").material = _reflets
	_calque(decor, "pin")
	_calque(decor, "flottants")
	var oiseau := _motif(decor, "grue", p.grue)
	# Le dos blanc se détache devant le rocher de la rive droite.
	oiseau.z_index = 1
	_calque(oiseau, "rides").material = _reflets
	_calque(decor, "cerisier")
	_calque(decor, "fond")
	_installer_petales(decor, p.petales)
	_calque(decor, "jardins").z_index = 1
	_calque(decor, "iris").z_index = 1
	_calque(decor, "lianes").z_index = 2
	var lanterne := _motif(decor, "pierre", p.lanterne)
	lanterne.scale = Vector2(-1, 1) * float(p.lanterne[2])
	lanterne.z_index = 2
	_foyer = _calque(lanterne, "halo")

	# Les tiges passent derrière la corniche, les lianes devant.
	var relief := _groupe("Terrasses")
	_calque(relief, "plateau")
	_calque(relief, "parois")
	var front := Node2D.new()
	front.name = "Aval"
	relief.add_child(front)
	_calque(front, "corniche").z_index = 1
	var chute := _calque(front, "chute")
	chute.material = _courant
	chute.z_index = 1
	_calque(front, "nuages").z_index = 2
	var piste := _groupe("Piste")
	_calque(piste, "piste")
	_calque(piste, "pont")
	_installer_acces(p, .668)


func placer(instant: float) -> void:
	super(instant)
	_reflets.set_shader_parameter("instant", instant)
	_courant.set_shader_parameter("instant", instant)
	_foyer.modulate.a = .65 + .22 * sin(instant * 2.1) + .11 * sin(instant * 6.5)
