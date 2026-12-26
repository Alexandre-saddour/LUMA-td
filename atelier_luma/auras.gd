extends SceneTree
## Après l'import, lancer avec un affichage. Les motifs proviennent du même
## dessin que les icônes de choix et conservent leurs couleurs d'origine.
const Auras := preload("res://scripts/presentation/vfx/auras.gd")
const FX := preload("res://scripts/presentation/vfx/specialization.gd")
var _plan := Node2D.new()

func _initialize() -> void:
	_preparer.call_deferred()

func _preparer() -> void:
	var vue := SubViewport.new()
	vue.size = Vector2i.ONE * Auras.COTE
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	vue.add_child(_plan)
	_plan.draw.connect(_peindre)
	await process_frame
	RenderingServer.force_draw(false)
	var atlas := vue.get_texture().get_image()
	if not atlas or atlas.get_used_rect().size == Vector2i.ZERO:
		push_error("La génération des auras nécessite un affichage")
		quit(1)
		return
	atlas.convert(Image.FORMAT_RGBA8)
	# Le viewport prémultiplie. Restaurer les teintes au bord de chaque motif.
	for y in atlas.get_height():
		for x in atlas.get_width():
			var c := atlas.get_pixel(x, y)
			if c.a > 0.0 and c.a < 1.0:
				atlas.set_pixel(x, y, Color(c.r / c.a, c.g / c.a, c.b / c.a, c.a))
	atlas.fix_alpha_edges()
	quit(atlas.save_png("res://assets/auras.png"))

func _peindre() -> void:
	for ligne in Auras.SIGNES.size():
		for i in Auras.TAILLES:
			var r := lerpf(Auras.MINI, Auras.MAXI, float(i) / (Auras.TAILLES - 1))
			var zone := Auras.zone(ligne, i)
			_plan.draw_set_transform(zone.get_center(), 0, zone.size / (2 * r * Auras.BORD))
			FX.emblem(_plan, Auras.SIGNES[ligne], Vector2.ZERO, r, 1.0, true)
	_plan.draw_set_transform(Vector2.ZERO)
	_plan.draw_rect(Rect2(Auras.BLANC - Vector2.ONE * 8, Vector2.ONE * 16), Color.WHITE)
	var echelle := Auras.ARC.size / Auras.CADRE.size
	_plan.draw_set_transform(Auras.ARC.position - Auras.CADRE.position * echelle, 0, echelle)
	_plan.draw_arc(Vector2.ZERO, 76, -1.46, 0, 22, Color.WHITE, 5, true)
