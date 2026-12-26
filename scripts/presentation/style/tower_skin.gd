class_name TowerSkin
extends Resource
## Les coordonnées de combat sont indépendantes du portrait de présentation.

const Rig := preload("res://scripts/presentation/style/tower_rig.gd")
const FLASH_TIME := 0.18
const CELL := Vector2(512, 512)
const FOOT := Vector2(256, 436)

@export var icon: Texture2D
@export var broken: Texture2D
@export var color := Color.WHITE
## Largeur visible du profil dans le monde, puis augmentation par rang.
@export var width := 120.0
@export var growth := 5.0
@export var sparkles := false
@export_enum("laser", "frost", "comet", "pulse", "none") var effect := "laser"

@export_group("Tours modulaires")
@export var code := ""
@export var profile_pixels := 0.0
## Rectangle du dessin et pied dans le carré HD, en coordonnées normalisées.
@export var portrait_region: Rect2
@export var portrait_anchor: Vector2
## Points de départ et vecteurs de recul déjà orientés, miroirs compris.
@export var origins := PackedVector2Array()
@export var kicks := PackedVector2Array()

@export_group("Tours à sprites séparés")
@export var icon_width := 99.0
@export var bases: Array[Texture2D]
@export var heads: Array[Texture2D]
@export var head_material: ShaderMaterial
@export var base_anchor := 0.76
@export var head_height := 0.94
@export var recoil := 29.0
@export var head_lenses := PackedVector2Array()

func scaled(factor: float) -> TowerSkin:
	var style := duplicate() as TowerSkin
	style.width *= factor
	style.growth *= factor
	style.recoil *= factor
	return style

func is_valid() -> bool:
	if code:
		return icon != null and profile_pixels > 0 and portrait_region.has_area() \
			and origins.size() in [3, 8] and kicks.size() == origins.size() \
			and ResourceLoader.exists(rig_path())
	return icon != null and not bases.is_empty() and not bases.has(null) \
		and heads.size() in [0, 8] and not heads.has(null) and head_lenses.size() == heads.size()

func rig_path() -> String:
	return "res://assets/skins/tours_modulaires/%s.tres" % code

## Le catalogue conserve les planches utiles tant que le niveau est ouvert.
func combat_rig() -> Rig:
	if not code:
		return null
	var path := rig_path()
	# Un glissement ou achat immédiat peut précéder la fin du chargement.
	# Assembler les pièces sans attendre la requête du catalogue. Le script
	# et la texture importée restent partagés entre les deux ressources.
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as Rig
	return load(path) as Rig

func tracks_target() -> bool:
	return origins.size() == 8 if code else not heads.is_empty()

func direction(aim: Vector2, fallback := 0) -> int:
	return fallback if aim == Vector2.ZERO else posmod(roundi(aim.angle() * 4.0 / PI), 8)

func material_for(facing: int) -> ShaderMaterial:
	return null if heads.is_empty() or heads[facing] is MeshTexture else head_material

func shot_origin(level: int, aim: Vector2) -> Vector2:
	if code:
		var view := direction(aim) if tracks_target() else 0
		return (origins[view] - FOOT) * _cell_scale(level)
	if heads.is_empty():
		return base_rect(level).get_center()
	var facing := direction(aim)
	var head := head_rect(level, facing)
	return head.position + head.size * head_lenses[facing]

func recoil_vector(facing: int, level := 0) -> Vector2:
	if code:
		return kicks[facing if tracks_target() else 0] * _cell_scale(level) / FLASH_TIME
	return -Vector2.from_angle(facing * PI / 4.0) * recoil

func _cell_scale(level: int) -> float:
	return (width + level * growth) / profile_pixels

func base(level: int, facing := 0) -> Texture2D:
	if code:
		return combat_rig().piece(facing if tracks_target() else 0, "socle")
	return bases[mini(level, bases.size() - 1)]

func base_rect(level: int) -> Rect2:
	if code:
		return Rect2(-FOOT * _cell_scale(level), CELL * _cell_scale(level))
	var image := base(level)
	var size := image.get_size() * ((width + level * growth) / image.get_width())
	return Rect2(-size * Vector2(0.5, base_anchor), size)

func head_rect(level: int, facing: int, flash := 0.0) -> Rect2:
	if code:
		var rect := base_rect(level)
		rect.position += recoil_vector(facing, level) * flash
		return rect
	var image := heads[facing]
	var height := (width + level * growth) * head_height * 0.788
	var size := image.get_size() * (height / image.get_height())
	var origin := Vector2(-size.x * 0.5, -base_rect(level).size.y * 0.6 - size.y * 0.89)
	return Rect2(origin + recoil_vector(facing) * flash, size)

func preview_rect() -> Rect2:
	if code:
		var factor := width / portrait_region.size.x
		return Rect2((portrait_region.position - portrait_anchor) * factor, portrait_region.size * factor)
	var rect := base_rect(0)
	if material_for(1):
		var size := icon.get_size() * (width / icon.get_width())
		return Rect2(rect.end - size, size)
	return rect if heads.is_empty() else rect.merge(head_rect(0, 1))

func draw_preview(canvas: CanvasItem, facing := 0, tint := Color.WHITE) -> Rig:
	if code:
		var rig := combat_rig()
		rig.draw(canvas, facing if tracks_target() else 0, base_rect(0), tint)
		return rig
	if material_for(1):
		canvas.draw_texture_rect(icon, preview_rect(), false, tint)
	else:
		canvas.draw_texture_rect(base(0, facing), base_rect(0), false, tint)
		if not heads.is_empty():
			canvas.draw_texture_rect(heads[facing], head_rect(0, facing), false, tint)
	return null

func draw_broken(canvas: CanvasItem, facing := 0, tint := Color.WHITE, texture: Texture2D = null) -> void:
	var image := texture if texture else broken
	if not image:
		draw_preview(canvas, facing, Color(tint.r * 0.65, tint.g * 0.65, tint.b * 0.72, tint.a))
		return
	var cell := base_rect(0)
	if facing in [3, 4, 5]:
		cell.size.x *= -1
	canvas.draw_texture_rect(image, cell, false, tint)
