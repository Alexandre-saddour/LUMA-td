extends "res://atelier_luma/commun/controle.gd"


func _initialize() -> void:
	_controler.call_deferred("res://build/labo-citadelle/", preload("labo.tscn"), 13)


func _captures(vue: SubViewport) -> void:
	var carte := preload("citadelle.tscn").instantiate()
	vue.add_child(carte)
	await _photo("Reconstruction",vue)
	carte.couches.Socles.hide()
	await _photo("Sans-socles",vue)
	for cle in ["Details","Acces","Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain",vue)
