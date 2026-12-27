extends "res://atelier_luma/labo_citadelle/maquette.gd"
## Maquette autonome du Pont des chaînes, en pixels de la planche.
var _pont: Node2D


func _ready() -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DOSSIER + "dessin/chaines/plan.json"))
	_preparer_calques(DOSSIER + "calques/chaines/")
	var horizon := _groupe("Ile")
	_calque(horizon, "ciel")
	_calque(horizon, "citadelle")
	_poser(horizon, preload("res://assets/atlas/citadelle/planete.svg"), Rect2(1250.4, 25.9, 150, 110))
	_calque(_groupe("Sol"), "gouffre")
	var relief := _groupe("Terrasses")
	for nom in ["ouest", "est", "devant"]:
		_calque(relief, nom)
	var decor := _groupe("Details")
	_calque(decor, "jardin")
	_ajouter_vol_et_lueurs(decor, p)
	# Couvrir les ombres des touffes aux deux endroits où la voie
	# passe devant le rebord de la terrasse.
	var voie := _groupe("Piste")
	_calque(voie, "piste")
	_pont = _motif(voie, "pont", p.pont)
	_installer_acces_et_socles(p)
