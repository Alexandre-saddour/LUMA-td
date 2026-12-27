extends SceneTree
## Après l'import, lancer avec un affichage. Les motifs proviennent du même
## dessin que les icônes de choix et conservent leurs couleurs d'origine.
const Auras := preload("res://scripts/presentation/vfx/auras.gd")
const FX := preload("res://scripts/presentation/vfx/specialization.gd")
const Formes := preload("res://scripts/presentation/vfx/formes.gd")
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
	# Le dégradé radial est déjà à la bonne définition dans la planche des particules.
	var particules := preload("res://assets/particules.png").get_image()
	particules.convert(Image.FORMAT_RGBA8)
	var halo := Formes.regions[Formes.LUEUR]
	atlas.blit_rect(particules, Rect2i(halo.position * Formes.COTE, halo.size * Formes.COTE),
			Vector2i(Auras.BADGES[Auras.HALO].position))
	# La croix des soins tient à sa définition d'origine entre le reflet et le point blanc.
	var croix := preload("res://assets/bestiaire/soin.svg").get_image()
	croix.convert(Image.FORMAT_RGBA8)
	assert(croix.get_size() == Vector2i(Auras.SOIN.size))
	atlas.blit_rect(croix, Rect2i(Vector2i.ZERO, croix.get_size()), Vector2i(Auras.SOIN.position))
	atlas.fix_alpha_edges()
	quit(atlas.save_png("res://assets/auras.png"))

func _peindre() -> void:
	for ligne in Auras.EMBLEMES.size():
		for i in Auras.TAILLES:
			var r := lerpf(Auras.MINI, Auras.MAXI, float(i) / (Auras.TAILLES - 1))
			var zone := Auras.zone(ligne, i)
			_plan.draw_set_transform(zone.get_center(), 0, zone.size / (2 * r * Auras.BORD))
			FX.emblem(_plan, Auras.EMBLEMES[ligne], Vector2.ZERO, r, 1.0, true)
	_plan.draw_set_transform(Vector2.ZERO)
	_plan.draw_rect(Rect2(Auras.BLANC - Vector2.ONE * 8, Vector2.ONE * 16), Color.WHITE)
	var echelle := Auras.ARC.size / Auras.CADRE.size
	_plan.draw_set_transform(Auras.ARC.position - Auras.CADRE.position * echelle, 0, echelle)
	_plan.draw_arc(Vector2.ZERO, 76, -1.46, 0, 22, Color.WHITE, 5, true)

	_badge(Auras.FOND)
	_plan.draw_circle(Vector2.ZERO, 25, Color.WHITE, true, -1, true)
	_badge(Auras.BORDURE)
	_plan.draw_arc(Vector2.ZERO, 22, 0, TAU, 36, Color.WHITE, 3.6, true)
	_badge(Auras.CHARGE)
	_plan.draw_arc(Vector2.ZERO, 22, -PI * .5, PI * 1.5, 36, Color.WHITE, 3.8, true)
	_badge(Auras.REFLET)
	_plan.draw_circle(Vector2.ZERO, 3.7, Color.WHITE, true, -1, true)

	_anneau(Auras.ARC_DOUBLE, Auras.CADRE_DOUBLE, 72, 1.76)
	_anneau(Auras.CERCLE_DUO, Auras.CADRE_DUO, 50, TAU)
	_plan.draw_set_transform(Auras.ECLAT.get_center(), 0,
			Auras.ECLAT.size / (2 * Auras.BORD_ECLAT * Auras.RAYON_ECLAT))
	_plan.draw_circle(Vector2.ZERO, Auras.RAYON_ECLAT * 1.36, Color.WHITE, true, -1, true)

func _anneau(zone: Rect2, cadre: Rect2, rayon: float, longueur: float) -> void:
	var echelle := zone.size / cadre.size
	_plan.draw_set_transform(zone.position - cadre.position * echelle, 0, echelle)
	_plan.draw_arc(Vector2.ZERO, rayon, -longueur, 0, 48, Color(Color.WHITE, .27), 10, true)
	_plan.draw_arc(Vector2.ZERO, rayon, -longueur, 0, 48, Color(Color.WHITE, .93), 4, true)

func _badge(motif: int) -> void:
	var cadre := Auras.BADGES[motif]
	var demi := Auras.DEMI_REFLET if motif == Auras.REFLET else Auras.DEMI_BADGE
	_plan.draw_set_transform(cadre.get_center(), 0, cadre.size / (2 * demi))
