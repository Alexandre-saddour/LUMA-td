extends Resource
## Une planche par apparence. Chaque pose ordonne les AtlasTexture de l'arrière
## vers l'avant. Les poses ouest réutilisent les mêmes pièces que les poses est.

@export var poses: Array[Array]
@export var mirrors: PackedByteArray

func piece(view: int, layer: String) -> AtlasTexture:
	for image: AtlasTexture in poses[view]:
		if image.resource_name == layer:
			return image
	return null

func draw(canvas: CanvasItem, view: int, cell: Rect2, tint: Color) -> void:
	if mirrors[view]:
		canvas.draw_set_transform(Vector2.ZERO, 0, Vector2(-1, 1))
	for image: AtlasTexture in poses[view]:
		if image.resource_name == "emission":
			continue
		canvas.draw_texture_rect(image, cell, false, tint)
	if mirrors[view]:
		canvas.draw_set_transform(Vector2.ZERO)
