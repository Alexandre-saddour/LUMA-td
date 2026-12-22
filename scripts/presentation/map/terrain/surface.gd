@tool
extends Node2D
## Calque local à une carte. Aucune texture partagée n'est modifiée.
const Empreinte := preload("empreinte.gd")
const Berge := preload("berge.gd")
const Cours := preload("cours.gd")
const Profil := preload("profil.gd")
const RELIEF := preload("relief.gdshader")
var cadre: Rect2
var masque: ImageTexture
var berge: Berge
var _temps := 0.0

func peindre(courbes: Array[Curve2D], largeur: float, projection: float, profil: Profil, graine: int, profondeur: float, lit: Cours = null) -> void:
	cadre = Empreinte.cadre_pour(courbes, largeur)
	var image := Empreinte.calculer(courbes, largeur, projection, cadre)
	if not image:
		return
	masque = ImageTexture.create_from_image(image)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var mat := ShaderMaterial.new()
	mat.shader = RELIEF
	for teinte in ["piste", "lumiere", "bord", "ombre", "roche", "herbe", "soleil", "facettes"]:
		mat.set_shader_parameter(teinte, profil.get(teinte))
	mat.set_shader_parameter("origine", cadre.position)
	mat.set_shader_parameter("graine", float(graine))
	mat.set_shader_parameter("profondeur", profondeur)
	mat.set_shader_parameter("rayon", largeur * 0.5)
	if lit:
		mat.set_shader_parameter("fluide", lit.matiere)
		mat.set_shader_parameter("source", lit.courbe.get_point_position(0))
		mat.set_shader_parameter("embouchure", lit.courbe.get_point_position(lit.courbe.point_count - 1))
		berge = Berge.new()
		berge.lit = lit
		berge.profil = profil
		berge.graine = graine
		add_child(berge, false, Node.INTERNAL_MODE_BACK)
	material = mat
	show_behind_parent = true
	queue_redraw()

func animer(temps: float) -> void:
	if not berge or temps == _temps or berge.lit.matiere == Cours.Matiere.FAILLE:
		return
	_temps = temps
	material.set_shader_parameter("temps", temps)
	if berge.cascade:
		berge.temps = temps
		berge.cascade.queue_redraw()

func _draw() -> void:
	if masque:
		draw_texture_rect(masque, cadre, false)
