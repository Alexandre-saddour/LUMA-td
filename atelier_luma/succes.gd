extends SceneTree
## godot --headless --path . --script res://atelier_luma/succes.gd
## Découpe les silhouettes une fois, hors jeu. Le filet clair suit les
## contours opaques sans encadrer les ombres ou les halos des sprites.
const Motifs := preload("res://scripts/presentation/vfx/succes/motifs.gd")
const SIZE := Motifs.CELL
const MARGIN := 14
const OUT := "res://assets/succes/figurines.png"


func _initialize() -> void:
	var city := load("res://ville/archipel/archipel.tres")
	var regions := Motifs.regions()
	var rows := ceili(float(regions.size()) / Motifs.COLUMNS)
	var sheet := Image.create(Motifs.COLUMNS * SIZE, rows * SIZE, false, Image.FORMAT_RGBA8)
	for key in regions:
		var path: String = Motifs.SOURCES[key]
		var pic := Image.new()
		if path.begins_with("@"):
			if pic.load_svg_from_string(city.svg[path.substr(1)]) != OK:
				push_error(path)
				quit(1)
				return
		elif _read(pic, path) != OK:
			push_error(path)
			quit(1)
			return
		var cell := _cutout(pic)
		sheet.blit_rect(cell, Rect2i(0, 0, SIZE, SIZE), regions[key].position)
	quit(sheet.save_png(OUT))


func _read(pic: Image, path: String) -> Error:
	var bytes := FileAccess.get_file_as_bytes("res://assets/" + path)
	match path.get_extension():
		"png":
			return pic.load_png_from_buffer(bytes)
		"webp":
			return pic.load_webp_from_buffer(bytes)
		"svg":
			return pic.load_svg_from_buffer(bytes)
	return ERR_FILE_UNRECOGNIZED


func _cutout(source: Image) -> Image:
	var pic := source.get_region(source.get_used_rect())
	var ratio := float(SIZE - 2 * MARGIN) / maxi(pic.get_width(), pic.get_height())
	var size := Vector2i((Vector2(pic.get_size()) * ratio).round())
	pic.convert(Image.FORMAT_RGBA8)
	pic.fix_alpha_edges()
	pic.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	var mask := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		var ink := Color("fff7cf").lerp(Color("ffd183"), float(y) / size.y)
		for x in size.x:
			if pic.get_pixel(x, y).a >= .47:
				mask.set_pixel(x, y, ink)
	var tile := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var center := (Vector2i(SIZE, SIZE) - size) / 2
	var rect := Rect2i(Vector2i.ZERO, size)
	for i in 32:
		var d := Vector2i((Vector2.from_angle(i * TAU / 32.) * 5.).round())
		tile.blend_rect(mask, rect, center + d)
	tile.blend_rect(pic, rect, center)
	return tile

