extends SceneTree
## Rendu des icônes de la collection pour les outils d'import des magasins.

const Medal := preload("res://scripts/presentation/vfx/succes/medal.gd")
const COLUMNS := 9
const SIZE := 256
var ids := Achievements.CATALOG.keys()

func render_icons(locked := false) -> Image:
	var view := SubViewport.new()
	view.size = Vector2i(COLUMNS, ceili(float(ids.size()) / COLUMNS)) * SIZE
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(view)
	var canvas := HudCanvas.new()
	view.add_child(canvas)
	canvas.draw.connect(_draw_icons.bind(canvas, locked))
	await RenderingServer.frame_post_draw
	var sheet := view.get_texture().get_image()
	view.free()
	return sheet


func _corner(i: int) -> Vector2i:
	return Vector2i(i % COLUMNS, i / COLUMNS) * SIZE

func _draw_icons(canvas: HudCanvas, locked: bool) -> void:
	for i in ids.size():
		var center := Vector2(_corner(i)) + Vector2.ONE * (SIZE / 2)
		canvas.draw_rect(Rect2(_corner(i), Vector2.ONE * SIZE), Color("10244b"))
		if locked:
			var entry: Dictionary = Achievements.CATALOG[ids[i]]
			AchievementBadge.draw_medallion(canvas, center, 89.0, entry.category, entry.tier, false, entry.hidden)
			if not entry.hidden:
				var badge := center + Vector2(63, 63)
				canvas.draw_circle(badge, 32, Color("11294f"), true, -1, true)
				canvas.draw_glyph("lock", badge, 1.0)
			continue
		Medal.FX.glow(canvas, center, Vector2.ONE * 128, Color("386abc"))
		Medal.draw(canvas, ids[i], center, 89.0, 1.0)
