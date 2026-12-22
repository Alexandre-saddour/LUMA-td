extends "res://atelier_luma/commun/ile.gd"
## La scène du plateau fonctionne seule, sans la visionneuse ni son modèle.
const CHEMIN := "res://atelier_luma/labo_forges/calques/"
const MECANISMES := "res://atelier_luma/labo_forges/dessin/mecanismes.json"
const POSITIONS := [
	Vector2(307, 381), Vector2(350.5, 524), Vector2(510, 385), Vector2(594.5, 385),
	Vector2(544, 481), Vector2(613, 549), Vector2(768, 319), Vector2(898.5, 319.5),
	Vector2(785.5, 501.5), Vector2(880.5, 501.5), Vector2(1073.5, 385),
	Vector2(1159.5, 385), Vector2(1127, 481), Vector2(1059.5, 549), Vector2(1322.5, 524)
]
var rouages := preload("res://atelier_luma/commun/rouages.gd").new()


func _ready() -> void:
	_installer_ile(CHEMIN, Vector2(1671, 941))
	_calque(_groupe("Sol"), "sol")
	var relief := _groupe("Terrasses")
	_calque(relief, "puits")
	rouages.name = "Rouages"
	relief.add_child(rouages)
	var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MECANISMES))
	for r in config.roues:
		var fenetre := _calque(rouages, "lueur_" + r.nom)
		var cle: String = "roue_" + r.disque
		var disque := load(CHEMIN + cle + ".png") as Texture2D
		rouages.ajouter(fenetre, disque, _cadres[cle][2], Vector2(r.pivot[0], r.pivot[1]),
				r.projection, r.profondeur, Color(r.reflet), r.phase, r.tr_min)
	_calque(relief, "rebords")
	_calque(_groupe("Piste"), "piste")
	var details := _groupe("Details")
	_calque(details, "accents")
	_poser(details, preload("res://assets/atlas/accessoires/fanion-des-ombres.svg"),
			Rect2(279, 268, 74, 73))
	_acces()
	_installer_socles(POSITIONS)
