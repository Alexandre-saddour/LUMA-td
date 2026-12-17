@tool
class_name TowerSkin
extends Resource
## Le visuel, ses aperçus et les points de tir de chaque rang.

const FLASH_TIME := 0.18

@export var icon: Texture2D
@export var icon_width := 99.0
@export var color := Color.WHITE
@export var bases: Array[Texture2D]
@export var heads: Array[Texture2D]
@export var head_material: ShaderMaterial
@export var base_anchor := 0.76
@export var width := 120.0
@export var growth := 5.0
@export var head_height := 0.94
@export var recoil := 29.0
@export var sparkles := false
@export_enum("laser", "frost", "comet", "none") var effect := "laser"
## Centre de la lentille en coordonnées relatives à chaque vue de tête, depuis l'est.
@export var head_lenses := PackedVector2Array()

func is_valid() -> bool:
	return icon != null and not bases.is_empty() and not bases.has(null) \
		and heads.size() in [0, 8] and not heads.has(null) and head_lenses.size() == heads.size()

func direction(aim: Vector2, fallback := 0) -> int:
	return fallback if aim == Vector2.ZERO else posmod(roundi(aim.angle() * 4.0 / PI), 8)

## Les poses découpées sur la fiche ont déjà les couleurs du skin.
func material_for(facing: int) -> ShaderMaterial:
	return null if heads.is_empty() or heads[facing] is MeshTexture else head_material

func shot_origin(level: int, aim: Vector2) -> Vector2:
	if heads.is_empty():
		return base_rect(level).get_center()
	var facing := direction(aim)
	var head := head_rect(level, facing)
	return head.position + head.size * head_lenses[facing]

func recoil_vector(facing: int) -> Vector2:
	return -Vector2.from_angle(facing * PI / 4.0) * recoil

func base(level: int) -> Texture2D:
	return bases[mini(level, bases.size() - 1)]

func base_rect(level: int) -> Rect2:
	var image := base(level)
	var size := image.get_size() * ((width + level * growth) / image.get_width())
	return Rect2(-size * Vector2(0.5, base_anchor), size)

func head_rect(level: int, facing: int, flash := 0.0) -> Rect2:
	var image := heads[facing]
	var height := (width + level * growth) * head_height * 0.788
	var size := image.get_size() * (height / image.get_height())
	var origin := Vector2(-size.x * 0.5, -base_rect(level).size.y * 0.6 - size.y * 0.89)
	return Rect2(origin + recoil_vector(facing) * flash, size)

## Si la vue de face nécessite un shader, l'aperçu utilise l'illustration complète.
func preview_rect() -> Rect2:
	var rect := base_rect(0)
	if material_for(1):
		var size := icon.get_size() * (width / icon.get_width())
		return Rect2(rect.end - size, size)
	return rect if heads.is_empty() else rect.merge(head_rect(0, 1))

func draw_preview(canvas: CanvasItem, facing := 1, tint := Color.WHITE) -> void:
	if material_for(1):
		canvas.draw_texture_rect(icon, preview_rect(), false, tint)
		return
	canvas.draw_texture_rect(base(0), base_rect(0), false, tint)
	if not heads.is_empty():
		canvas.draw_texture_rect(heads[facing], head_rect(0, facing), false, tint)
