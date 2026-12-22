extends "res://atelier_luma/commun/ile.gd"
const CHEMIN := "res://atelier_luma/labo_citadelle/calques/"
const POSITIONS := [
	Vector2(307, 381), Vector2(350.5, 524), Vector2(510, 385), Vector2(594.5, 385),
	Vector2(613, 549), Vector2(768, 319), Vector2(898.5, 319.5), Vector2(785.5, 501.5),
	Vector2(880.5, 501.5), Vector2(1073.5, 385), Vector2(1159.5, 385),
	Vector2(1059.5, 549), Vector2(1322.5, 524)
]


func _ready() -> void:
	_installer_ile(CHEMIN)
	_calque(_groupe("Sol"), "sol")
	var relief := _groupe("Terrasses")
	for nom in ["ouest", "centre", "est"]:
		_calque(relief, nom)
	_calque(_groupe("Piste"), "piste")
	var details := _groupe("Details")
	_calque(details, "accents")
	_poser(details, preload("res://assets/atlas/accessoires/fanion-des-ombres.svg"),
			Rect2(279, 268, 74, 73))
	_poser(details, preload("res://assets/atlas/accessoires/source-de-braise.svg"),
			Rect2(742, 383, 184, 68))
	_poser(details, preload("res://assets/atlas/accessoires/guetteur.svg"),
			Rect2(794, 616, 103, 63))
	_poser(details, preload("res://assets/atlas/accessoires/guetteur.svg"),
			Rect2(1163, 517, 100, 63))
	_acces()
	_installer_socles(POSITIONS)
