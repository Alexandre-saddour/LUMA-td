@tool
extends Node2D
## À placer sur un Sprite2D ou un groupe sous Decor. Choisir une seule cible.
const Cours := preload("cours.gd")
@export var lit: Cours
@export var portail := ""
@export var socle := ""
## Une fraction négative suit la cascade du lit.
@export_range(-1, 1, 0.001) var fraction := 0.5
## En pixels du dessin. Sur une courbe, X suit la tangente et Y sa normale.
@export var decalage := Vector2.ZERO
## Rayon de la base à laisser libre autour du pivot pour le contrôle des conflits.
@export_range(0, 256) var degagement := 0.0
var anomalie := ""
@onready var _position_fixe := position

func _ready() -> void:
	get_node("../../Chemin").geometrie_changee.connect(recomposer)
	recomposer()

func recomposer() -> void:
	anomalie = _placer()
	visible = anomalie.is_empty()

func _placer() -> String:
	var carte := get_node("../..")
	var chemin := carte.get_node("Chemin") as Path2D
	if int(lit != null) + int(portail != "") + int(socle != "") != 1:
		return "choisir un lit, un portail ou un socle"
	if socle:
		var support: BuildSlot = carte.socle_par_id(socle)
		if not support:
			return "socle introuvable " + socle
		if not support.fondation_deplacee.is_connected(recomposer):
			support.fondation_deplacee.connect(recomposer)
		position = get_parent().to_local(support.global_position) + decalage
		return ""
	var courbe: Curve2D
	var part := fraction
	if lit:
		if not chemin.relief_dynamique():
			position = _position_fixe
			return ""
		if lit not in chemin.cours:
			return "lit absent de la carte"
		courbe = lit.courbe
		if part < 0:
			part = lit.chute
	elif chemin.identifiant == portail:
		courbe = chemin.curve
	else:
		for voie in chemin.voies:
			if voie and voie.identifiant == portail:
				courbe = voie.courbe
				break
	if not courbe or courbe.point_count < 2 or part < 0:
		return "courbe ou cascade introuvable " + portail
	var pose := courbe.sample_baked_with_rotation(part * courbe.get_baked_length())
	position = get_parent().to_local(chemin.to_global(pose * decalage))
	return ""
