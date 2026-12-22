extends "res://atelier_luma/commun/variantes.gd"


func _ready() -> void:
	_installer(preload("ilots.tscn"), preload("reference.png"), "Îlots enchaînés")
	get_viewport().texture_mipmap_bias = -.48


func _entete() -> void:
	_entete_variante("Îlots enchaînés", "Déplacer les deux arches, la piste et les huit îlots")
