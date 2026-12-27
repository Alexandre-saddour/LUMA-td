extends "res://atelier_luma/labo_citadelle/maquette.gd"
## Maquette autonome de la Dernière Porte, dans le repère du dessin.
var _feux: Array[ShaderMaterial] = []
var _chutes: Sprite2D


func _ready() -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DOSSIER + "dessin/porte/plan.json"))
	_preparer_calques(DOSSIER + "calques/porte/")
	var horizon := _groupe("Ile")
	_calque(horizon, "eclat")
	_poser(horizon, preload("res://assets/atlas/citadelle/planete.svg"), Rect2(1471, 23, 161, 110))
	_calque(horizon, "enceinte")
	var relief := _groupe("Terrasses")
	_calque(relief, "parvis")
	_calque(relief, "remparts")
	_chutes = _calque(relief, "deversoirs")
	var decor := _groupe("Details")
	_calque(decor, "feuillage")
	for foyer in p.braseros:
		var coupe := _motif(decor, "coupe", foyer)
		var flamme := _calque(coupe, "flamme")
		var feu := ShaderMaterial.new()
		feu.shader = preload("flamme.gdshader")
		feu.set_shader_parameter("rythme", 1.0 + .27 * _feux.size())
		flamme.material = feu
		_feux.append(feu)
	# Le nuage cache la chute de gauche, même quand les plantes sont masquées.
	_calque(horizon, "nuages").z_index = 1
	_calque(_groupe("Piste"), "piste")
	var acces := _groupe("Acces")
	_motif(acces, "serre", p.serre)
	_preparer_calques(DOSSIER + "calques/chaines/")
	_motif(acces, "portail", p.portail).scale.x *= -1.
	_ajouter_vol_et_lueurs(decor, p)
	_installer_socles_du_plan(p)


func placer(instant: float) -> void:
	super(instant)
	for feu in _feux:
		feu.set_shader_parameter("secondes", instant)
	_chutes.modulate = Color(1., 1. + .05 * sin(instant * 3.2), 1.)
