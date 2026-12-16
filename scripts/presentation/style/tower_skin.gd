@tool
class_name TowerSkin
extends Resource
## La tour, son fantôme et son aperçu dans l’éditeur partagent la même pose.

@export var icon: Texture2D
@export var icon_width := 99.0
@export var color := Color.WHITE
@export var bases: Array[Texture2D]
@export var heads: Array[Texture2D]
@export var base_anchor := 0.76
@export var width := 120.0
@export var growth := 5.0
@export var head_height := 0.94
@export var sparkles := false
@export_enum("laser", "frost", "comet", "none") var effect := "laser"
## Position de la lentille dans une illustration monobloc, en fraction de sa taille.
@export var fixed_lens := Vector2.ZERO
@export var origins := PackedVector2Array([
	Vector2(56, -75), Vector2(35, -59), Vector2(0, -51), Vector2(-36, -59),
	Vector2(-56, -75), Vector2(-31, -97), Vector2(0, -105), Vector2(33, -98)
])

func is_valid() -> bool:
	return icon != null and not bases.is_empty() and not bases.has(null) \
		and heads.size() in [0, 8] and not heads.has(null) and origins.size() == 8

func direction(aim: Vector2, fallback := 0) -> int:
	return fallback if aim == Vector2.ZERO else posmod(roundi(aim.angle() * 4.0 / PI), 8)

func shot_origin(level: int, aim: Vector2) -> Vector2:
	if fixed_lens != Vector2.ZERO:
		var rect := base_rect(level)
		return rect.position + rect.size * fixed_lens
	return origins[direction(aim)]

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
	return Rect2(origin - Vector2.from_angle(facing * PI / 4.0) * flash * 29.0, size)
