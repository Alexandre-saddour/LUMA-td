@tool
extends Resource
## Une voie complète, de son portail jusqu’à la porte de la serre.
@export var identifiant := ""
@export_range(1, 15) var ouverture := 1
@export var exclusive := false
@export var courbe: Curve2D:
	set(value):
		if courbe and courbe.changed.is_connected(emit_changed):
			courbe.changed.disconnect(emit_changed)
		courbe = value
		if courbe:
			courbe.changed.connect(emit_changed)
		emit_changed()
