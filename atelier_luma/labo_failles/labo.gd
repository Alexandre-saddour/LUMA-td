extends "res://atelier_luma/commun/variantes.gd"


func _ready() -> void:
	_installer(preload("failles.tscn"), preload("reference.png"), "Failles et ponts")
	get_viewport().texture_mipmap_bias = -.48


func _entete() -> void:
	_entete_variante("Failles et ponts", "Déplacer les virages, le pont et huit socles")
