extends SceneTree
## Après l'import, lancer avec un affichage pour conserver l'anticrénelage natif.
const Formes := preload("res://scripts/presentation/vfx/formes.gd")
const SORTIE := "res://assets/particules.png"
var _plan := Node2D.new()

func _initialize() -> void:
	_preparer.call_deferred()

func _preparer() -> void:
	var vue := SubViewport.new()
	vue.size = Vector2i.ONE * Formes.COTE
	vue.transparent_bg = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	vue.add_child(_plan)
	_plan.draw.connect(_peindre)
	var halo := GradientTexture2D.new()
	halo.gradient = Gradient.new()
	halo.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5, 0.5)
	halo.fill_to = Vector2(0.5, 0.0)
	halo.width = 192
	halo.height = 192
	await process_frame
	RenderingServer.force_draw(false)
	var atlas := vue.get_texture().get_image()
	if not atlas or atlas.get_used_rect().size == Vector2i.ZERO:
		push_error("La génération des particules nécessite un affichage")
		quit(1)
		return
	atlas.convert(Image.FORMAT_RGBA8)
	# Le viewport prémultiplie. Les masques sont blancs, alpha indépendant.
	for y in atlas.get_height():
		for x in atlas.get_width():
			atlas.set_pixel(x, y, Color(Color.WHITE, atlas.get_pixel(x, y).a))
	for i in [Formes.LUEUR, Formes.ETOILE, Formes.BOIS]:
		var texture := halo as Texture2D if i == Formes.LUEUR else load(Formes.SOURCES[i - Formes.ETOILE]) as Texture2D
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		var cadre := Formes.regions[i]
		var coin := Vector2i(cadre.position * Formes.COTE)
		atlas.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), coin)
	quit(atlas.save_png(SORTIE))

func _placer(id: int, demi: Vector2) -> void:
	var cadre := Formes.regions[id]
	_plan.draw_set_transform(cadre.get_center() * Formes.COTE, 0, cadre.size * Formes.COTE * 0.5 / demi)

func _cercle(id: int, r: float, plein := true) -> void:
	_placer(id, Vector2.ONE * (r + Formes.MARGE))
	_plan.draw_circle(Vector2.ZERO, r, Color.WHITE, plein, -1 if plein else 1.6, true)

func _trait(id: int, delta: Vector2, largeur: float) -> void:
	_placer(id, Formes.demi_trait(delta, largeur))
	_plan.draw_line(-delta * 0.5, delta * 0.5, Color.WHITE, largeur, true)

func _peindre() -> void:
	for i in Formes.RAYONS.size():
		_cercle(i, Formes.RAYONS[i])
	for i in 4:
		var r := 2.0 + float(i) * 0.88
		_cercle(Formes.BULLE + i, r * 1.7, false)
		_trait(Formes.SABLE + i, Vector2(r * 3, 0.4), 2.2)
		_cercle(Formes.AURA + i, r * 3.2)
		_cercle(Formes.NEIGE + i, r)
		_cercle(Formes.FEU + i, r * 2.6)
		_trait(Formes.BRAISE + i, Vector2(1, r * 1.5), r)
		_cercle(Formes.HALO + i, r * 1.9)
		_cercle(Formes.POLLEN + i, r * 0.82)
