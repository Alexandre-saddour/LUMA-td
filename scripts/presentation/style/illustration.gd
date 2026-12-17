@tool
extends MeshTexture
## La fiche et le sprite utilisent le même WebP. Les silhouettes en pixels
## sélectionnent les parties à dessiner, sans le paysage de la boutique.

@export var frame: Rect2
@export var contours: Array[PackedVector2Array]:
	set(value):
		contours = value
		_assemble()

## Autres poses et rangs issus de la même fiche, de l'arrière vers l'avant.
@export var placements: Array[Transform2D]
@export var parts: Array[MeshTexture]:
	set(value):
		parts = value
		_assemble()

func _assemble() -> void:
	var vertices := PackedVector2Array()
	var coords := PackedVector2Array()
	var triangles := PackedInt32Array()
	if not parts.is_empty():
		if placements.size() != parts.size() or parts.has(null):
			return
		base_texture = parts[0].base_texture
		for i in parts.size():
			var part := parts[i]
			if part.mesh == null or part.base_texture != base_texture:
				push_error("Élément incompatible dans " + resource_path)
				return
			var arrays := part.mesh.surface_get_arrays(0)
			for index in arrays[Mesh.ARRAY_INDEX]:
				triangles.append(vertices.size() + index)
			for v in arrays[Mesh.ARRAY_VERTEX]:
				vertices.append(placements[i] * Vector2(v.x, v.y))
			coords.append_array(arrays[Mesh.ARRAY_TEX_UV])
	else:
		if not base_texture or not frame.has_area() or contours.is_empty():
			return
		for outline in contours:
			var indices := Geometry2D.triangulate_polygon(outline)
			if indices.is_empty():
				push_error("Contour invalide pour " + base_texture.resource_path)
				return
			for i in indices:
				triangles.append(vertices.size() + i)
			for point in outline:
				vertices.append((point - frame.position) * image_size / frame.size)
				coords.append(point / base_texture.get_size())
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_TEX_UV] = coords
	data[Mesh.ARRAY_INDEX] = triangles
	var surface := ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	mesh = surface
