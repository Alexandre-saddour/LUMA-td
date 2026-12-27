extends "res://atelier_luma/labo_etudes/carte.gd"
## Lumière réfléchie par la neige. Les BuildSlot gardent leur texture d’atlas.

func _ready() -> void:
	super()
	var reflet := ShaderMaterial.new()
	reflet.shader = preload("socle_derive.gdshader")
	for support in _supports:
		support.material = reflet
	for ombre in _ombres:
		ombre.modulate.a = .51


func _planete(ile: Node2D) -> void:
	var p: Array = carte.planete
	var planete := Node2D.new()
	ile.add_child(planete)
	planete.position = Vector2(p[0], p[1])
	planete.scale = Vector2.ONE * (p[2] / 29.)
	_calque(planete, "planete_derive")


func _acces() -> void:
	var acces := _groupe("Acces")
	for motif in ["portail", "serre"]:
		var p: Array = carte[motif]
		var point := Node2D.new()
		point.name = motif.capitalize()
		acces.add_child(point)
		point.position = Vector2(p[0], p[1])
		point.scale = Vector2.ONE * (p[2] / (52. if motif == "portail" else 84.))
		if motif == "serre":
			# Le centre de la porte est légèrement en retrait de la fin de la piste.
			point.position.x -= 8. * DESSIN.x / format.x
		_calque(point, motif + "_derive")
