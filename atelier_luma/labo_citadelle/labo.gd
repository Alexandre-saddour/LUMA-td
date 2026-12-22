extends "res://atelier_luma/commun/visionneuse.gd"


func _ready() -> void:
	_installer(preload("citadelle.tscn"), preload("reference.png"), "Laboratoire de la Citadelle")


func _entete() -> void:
	_texte("LUMA    /    LABO", Rect2(7, 14, 293, 24), 17, MENTHE)
	_texte("Citadelle de l’éclipse", Rect2(7, 38, 282, 44), 25, CLAIR)
