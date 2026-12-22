@tool
extends Node2D
## L'ellipse délimite la zone modulable du fond peint. Elle reste indépendante
## du contour de l'île, de l'animation d'arrivée et des accessoires.
@export var cadre := Rect2(64, 226, 1792, 575)
@export_range(0, 1, 0.05) var intensite := 0.86

var _precalcul: Resource
var _piste: Texture2D
var _cadre_piste: Rect2

func configurer(profil: Resource, graine: int, precalcul: Resource = null,
		piste: Texture2D = null, cadre_piste := Rect2()) -> void:
	_precalcul = precalcul
	_piste = piste
	_cadre_piste = cadre_piste
	if _precalcul:
		material = null
		queue_redraw()
		return
	var mat := ShaderMaterial.new()
	mat.shader = preload("collines.gdshader")
	for cle in ["ombre", "herbe", "soleil"]:
		mat.set_shader_parameter(cle, profil.get(cle))
	mat.set_shader_parameter("facettes", profil.facettes * 0.65)
	mat.set_shader_parameter("graine", float(graine))
	mat.set_shader_parameter("intensite", intensite)
	material = mat
	queue_redraw()

func _draw() -> void:
	if _precalcul:
		if _piste:
			draw_texture_rect(_piste, _cadre_piste, false)
		draw_texture_rect(_precalcul.image, _precalcul.cadre, false)
	elif material:
		draw_rect(cadre, Color.WHITE)
