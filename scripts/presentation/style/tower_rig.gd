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
	# Retourner la cellule centrée sur le pied sans écraser l'échelle du socle.
	if mirrors[view]:
		cell.size.x *= -1
	for image: AtlasTexture in poses[view]:
		if image.resource_name == "emission":
			continue
		canvas.draw_texture_rect(image, cell, false, tint)
