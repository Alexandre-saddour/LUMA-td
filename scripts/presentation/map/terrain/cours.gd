@tool
extends Resource
## Un lit en coordonnées d'illustration, indépendant des itinéraires ennemis.
enum Matiere { EAU = 1, LAVE, FAILLE }
enum Ouvrage { BOIS, BASALTE, GLACE }

@export var courbe: Curve2D:
	set(value):
		if courbe and courbe.changed.is_connected(emit_changed):
			courbe.changed.disconnect(emit_changed)
		courbe = value
		if courbe:
			courbe.changed.connect(emit_changed)
		emit_changed()
@export_range(4, 150) var largeur := 36.0:
	set(value):
		largeur = value
		emit_changed()
@export var matiere := Matiere.EAU:
	set(value):
		matiere = value
		emit_changed()
@export var ouvrage := Ouvrage.BOIS:
	set(value):
		ouvrage = value
		emit_changed()
## Remplacement local de l'ouvrage, axe du tablier de gauche à droite.
@export var tablier: Texture2D:
	set(value):
		tablier = value
		emit_changed()
@export_range(0, 40) var appui := 9.0:
	set(value):
		appui = value
		emit_changed()
## Fraction de la longueur du lit. Une valeur négative désactive la chute.
@export_range(-1, 1, 0.001) var chute := -1.0:
	set(value):
		chute = value
		emit_changed()
