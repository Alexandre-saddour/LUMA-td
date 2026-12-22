extends Node2D
## Horloge commune. Le masque et l'éclairage appartiennent au décor.
## Chaque mécanisme conserve son pivot, sa projection et son propre régime.
const METAL := preload("engrenage.gdshader")
var roues: Array[Sprite2D] = []
var _angles: Array[float] = []
var _vitesses: Array[float] = []
var secondes := 0.
var en_pause := false


func ajouter(fenetre: Sprite2D, disque: Texture2D, diametre: float, pivot: Vector2, projection: float,
		profondeur: float, reflet: Color, phase: float, tours_minute: float) -> void:
	var taille := fenetre.texture.get_size() * fenetre.scale
	assert(diametre > 0. and projection > 0. and disque.get_width() == disque.get_height())
	var mat := ShaderMaterial.new()
	mat.shader = METAL
	mat.set_shader_parameter("disque", disque)
	mat.set_shader_parameter("origine", (pivot - fenetre.position) / taille)
	mat.set_shader_parameter("taille", taille / (Vector2(1., projection) * diametre))
	mat.set_shader_parameter("epaisseur", profondeur / (diametre * projection))
	mat.set_shader_parameter("reflet", reflet)
	fenetre.material = mat
	roues.append(fenetre)
	_angles.append(deg_to_rad(phase))
	_vitesses.append(TAU * tours_minute / 60.)
	placer(secondes)


func placer(temps: float) -> void:
	secondes = temps
	for i in roues.size():
		var mat := roues[i].material as ShaderMaterial
		mat.set_shader_parameter("angle", fposmod(_angles[i] + secondes * _vitesses[i], TAU))


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
