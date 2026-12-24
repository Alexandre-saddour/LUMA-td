class_name ShopArt
extends RefCounted
## Ressources et primitives de dessin de la boutique Nuées.

var canvas: HudCanvas

func _init(surface: HudCanvas) -> void:
	canvas = surface

const SHOP_DIVIDER := 1124.0
const FAMILY_INK := {
	"D": Color("ffdb62"), "A": Color("71ecff"), "E": Color("80dcf7"),
	"I": Color("bfb5ff"), "C": Color("a2ef8e"), "J": Color("55ecce"), "H": Color("ff9985"),
}
const FAMILY_SCENES := {"D": 7, "A": 5, "E": 4, "I": 8, "C": 6, "J": 2, "H": 1}
const PORTRAITS := {
	"pilote": preload("res://assets/boutique/pilotes/guide_classique.webp"),
	"pilote_lunaire": preload("res://assets/boutique/pilotes/guide_lunaire.webp"),
	"pilote_amanite": preload("res://assets/boutique/pilotes/guide_amanite.webp"),
	"pilote_emerveillement": preload("res://assets/boutique/pilotes/guide_emerveillement.webp"),
	"pilote_printemps_eternel": preload("res://assets/boutique/pilotes/guide_printemps_eternel.webp"),
	"pilote_zelie": preload("res://assets/boutique/pilotes/zelie_classique.webp"),
	"pilote_zelie_lunaire": preload("res://assets/boutique/pilotes/zelie_lunaire.webp"),
	"pilote_zelie_amanite": preload("res://assets/boutique/pilotes/zelie_amanite.webp"),
	"pilote_zelie_emerveillement": preload("res://assets/boutique/pilotes/zelie_emerveillement.webp"),
	"pilote_zelie_printemps_eternel": preload("res://assets/boutique/pilotes/zelie_printemps_eternel.webp"),
	"pilote_tao": preload("res://assets/boutique/pilotes/tao_classique.webp"),
	"pilote_tao_lunaire": preload("res://assets/boutique/pilotes/tao_lunaire.webp"),
	"pilote_tao_amanite": preload("res://assets/boutique/pilotes/tao_amanite.webp"),
	"pilote_tao_emerveillement": preload("res://assets/boutique/pilotes/tao_emerveillement.webp"),
	"pilote_tao_printemps_eternel": preload("res://assets/boutique/pilotes/tao_printemps_eternel.webp"),
	"pilote_alba": preload("res://assets/boutique/pilotes/alba_classique.webp"),
	"pilote_alba_lunaire": preload("res://assets/boutique/pilotes/alba_lunaire.webp"),
	"pilote_alba_amanite": preload("res://assets/boutique/pilotes/alba_amanite.webp"),
	"pilote_alba_emerveillement": preload("res://assets/boutique/pilotes/alba_emerveillement.webp"),
	"pilote_alba_printemps_eternel": preload("res://assets/boutique/pilotes/alba_printemps_eternel.webp"),
	"pilote_nils": preload("res://assets/boutique/pilotes/nils_classique.webp"),
	"pilote_nils_lunaire": preload("res://assets/boutique/pilotes/nils_lunaire.webp"),
	"pilote_nils_amanite": preload("res://assets/boutique/pilotes/nils_amanite.webp"),
	"pilote_nils_emerveillement": preload("res://assets/boutique/pilotes/nils_emerveillement.webp"),
	"pilote_nils_printemps_eternel": preload("res://assets/boutique/pilotes/nils_printemps_eternel.webp"),
	"pilote_mei": preload("res://assets/boutique/pilotes/mei_classique.webp"),
	"pilote_mei_lunaire": preload("res://assets/boutique/pilotes/mei_lunaire.webp"),
	"pilote_mei_amanite": preload("res://assets/boutique/pilotes/mei_amanite.webp"),
	"pilote_mei_emerveillement": preload("res://assets/boutique/pilotes/mei_emerveillement.webp"),
	"pilote_mei_printemps_eternel": preload("res://assets/boutique/pilotes/mei_printemps_eternel.webp"),
}
const MINT := Color("74ffd6")
const GOLD := Color("ffdf72")
const SOFT := Color("bfdaff")
const LINE := Color("7d88d14d")
const HOVER := Color("374a81ba")
const CARD_FILL := Color("102e58ad")
const ACTIVE_LEFT := Color("174a7ee8")
const ACTIVE_RIGHT := Color("195a7bae")
const ACTIVE_EDGE := Color("ffdf71")
const EQUIPPED_FILL := Color("25466a")
const EQUIPPED_INK := Color("8cffdc")
const CTA_TOP := Color("fff586")
const CTA_MID := Color("ffdf64")
const CTA_BOT := Color("ffc855")
const CTA_LIP := Color("ee965b")
const CTA_INK := Color("071c49")
const GHOST_EDGE := Color("96aee898")

const GLYPHS := {
	"back": preload("res://assets/hud/retour.svg"),
	"check": preload("res://assets/boutique/bleu_nuit/check.svg"),
	"close": preload("res://assets/boutique/bleu_nuit/close.svg"),
	"compare": preload("res://assets/boutique/bleu_nuit/compare.svg"),
	"dot": preload("res://assets/boutique/bleu_nuit/dot.svg"),
	"hanger": preload("res://assets/boutique/bleu_nuit/hanger.svg"),
	"left": preload("res://assets/boutique/bleu_nuit/left.svg"),
	"plus": preload("res://assets/boutique/bleu_nuit/plus.svg"),
	"right": preload("res://assets/boutique/bleu_nuit/right.svg"),
	"shirt": preload("res://assets/boutique/bleu_nuit/shirt.svg"),
	"tab0": preload("res://assets/boutique/bleu_nuit/tab0.svg"),
	"tab1": preload("res://assets/boutique/bleu_nuit/tab1.svg"),
	"tab2": preload("res://assets/boutique/bleu_nuit/tab2.svg"),
	"tab3": preload("res://assets/boutique/bleu_nuit/tab3.svg"),
	"undo": preload("res://assets/boutique/bleu_nuit/undo.svg"),
	"zoom": preload("res://assets/boutique/bleu_nuit/zoom.svg"),
}
var city_view: CityView
var planet_texture: Texture2D
var _background: Texture2D
var _thumbnails: Texture2D
var _tower_pictures: Dictionary[String, HudCanvas.TowerPicture] = {}

func retain_portraits(preview: String, compared: String) -> void:
	for id in _tower_pictures.keys():
		if id != preview and id != compared:
			_tower_pictures.erase(id)

func release_towers() -> void:
	_thumbnails = null
	_tower_pictures.clear()

const THUMBNAIL_COLUMNS: Dictionary[String, int] = {
	"luciole": 0, "givre": 1, "comete": 2, "canon": 3, "sniper": 4,
	"railgun": 5, "artillerie": 6, "iem": 8, "inhibitrice": 9,
}

## Les deux listes et l'inventaire partagent une planche légère.
## Une colonne par modèle, une ligne par famille (atelier_luma/miniatures_boutique.gd).
func _thumbnail(id: String, box: Rect2) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	if not _thumbnails:
		_thumbnails = load("res://assets/boutique/bleu_nuit/tours.webp")
	var column: int = THUMBNAIL_COLUMNS[id.get_slice("_", 0)]
	var row := SkinCollection.FAMILIES.keys().find(id.get_slice("_", 1))
	var cell := _thumbnails.get_height() / float(SkinCollection.FAMILIES.size())
	var region := Rect2(Vector2(column, row) * cell, Vector2.ONE * cell)
	canvas.draw_texture_rect_region(_thumbnails, box, region, canvas._alpha(Color.WHITE))

func scene(index: int) -> void:
	var path := "res://assets/boutique/bleu_nuit/decor%d.webp" % index
	if not _background or _background.resource_path != path:
		_background = load(path)
	var margin := canvas.screen_margin()
	if margin == Vector2.ZERO:
		canvas.draw_texture_rect(_background, Rect2(Vector2.ZERO, HudLayout.REFERENCE_SIZE), false)
	else:
		canvas.draw_screen_cover(_background, canvas.screen_area())

func mark(id: String, p: Vector2, width: float, tint := Color.WHITE) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	canvas.draw_texture_rect(GLYPHS[id], Rect2(p - Vector2.ONE * width * .5, Vector2.ONE * width), false, canvas._alpha(tint))

func tick(p: Vector2, diameter := 28.0) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	canvas.draw_circle(p, diameter * 0.5, canvas._alpha(MINT), true, -1, true)
	mark("check", p, diameter * .73, HudCanvas.NAVY)

func circle(r: Rect2, key: String, icon: String, pager := false) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var c := r.get_center()
	var lit := key == canvas.hover
	if pager:
		var fill := Color("207fc7") if lit else Color("9897dc30")
		var edge := Color("eedfff99") if lit else Color("eedfff60")
		canvas.draw_circle(c, r.size.x * 0.5, canvas._alpha(fill), true, -1, true)
		canvas.draw_circle(c, r.size.x * 0.5, canvas._alpha(edge), false, 2.0, true)
		mark(icon, c, r.size.x * 0.44, HudCanvas.PAPER)
		return
	canvas.draw_circle(c, r.size.x * .5, canvas._alpha(HudCanvas.PAPER if lit else Color("8acaff23")), true, -1, true)
	canvas.draw_circle(c, r.size.x * .5, canvas._alpha(Color("d5faff66")), false, 2, true)
	mark(icon, c, r.size.x * .51, HudCanvas.NAVY if lit else HudCanvas.PAPER)

func draw_active_card(rect: Rect2, radius: int) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var points := canvas.rounded_contour(rect, radius)
	var colors := PackedColorArray()
	var w := maxf(1.0, rect.size.x)
	for p in points:
		var t := clampf((p.x - rect.position.x) / w, 0.0, 1.0)
		colors.append(canvas._alpha(ACTIVE_LEFT.lerp(ACTIVE_RIGHT, t)))
	canvas.draw_polygon(points, colors)
	var outline := points.duplicate()
	outline.append(points[0])
	canvas.draw_polyline(outline, canvas._alpha(ACTIVE_EDGE), 2.5, true)

func draw_gold_cta(rect: Rect2, radius: int, lit := false) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	canvas.draw_rounded(Rect2(rect.position + Vector2(0.0, 11.0), rect.size), radius, Color("05094338"))
	canvas.draw_rounded(Rect2(rect.position + Vector2(0.0, 6.0), rect.size), radius, CTA_LIP)
	var points := canvas.rounded_contour(rect, radius)
	var colors := PackedColorArray()
	var top := CTA_TOP.lightened(0.06) if lit else CTA_TOP
	var mid := CTA_MID.lightened(0.06) if lit else CTA_MID
	var bot := CTA_BOT.lightened(0.06) if lit else CTA_BOT
	var denom := maxf(1.0, rect.size.y + rect.size.x * 0.25)
	for p in points:
		var t := clampf(((p.x - rect.position.x) * 0.25 + (p.y - rect.position.y)) / denom, 0.0, 1.0)
		var c := top.lerp(mid, t / 0.63) if t < 0.63 else mid.lerp(bot, (t - 0.63) / 0.37)
		colors.append(canvas._alpha(c))
	canvas.draw_polygon(points, colors)

func draw_pilot_medallion(id: String, rect: Rect2) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var k := rect.size.x / 584.0
	var radius := roundi(rect.size.x * 0.5)
	var ring_pad := roundi(21.0 * k)
	var orbit_pad := roundi(46.0 * k)
	var rim := maxi(4, roundi(8.0 * k))
	canvas.draw_rounded(rect.grow(ring_pad), radius + ring_pad, Color("ffffff77"), 2, false)
	var orbit := canvas.rounded_contour(rect.grow(orbit_pad), radius + orbit_pad)
	orbit.append(orbit[0])
	var dash_ink := canvas._alpha(Color("ffffff60"))
	for i in orbit.size() - 1:
		canvas.draw_dashed_line(orbit[i], orbit[i + 1], dash_ink, 2, 6, true, true)
	canvas.draw_rounded(rect, radius, HudCanvas.PAPER)
	picture(id, rect.grow(-rim), radius - rim)
	mark("dot", rect.position + Vector2(61.0, 99.0) * k, 53.0 * k)
	mark("dot", rect.end - Vector2(73.0, 93.0) * k, 68.0 * k, GOLD)

func button(r: Rect2, key: String, title: String, icon := "", primary := false) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var lit := canvas.hover == key
	if primary:
		draw_gold_cta(r, 20, lit)
	else:
		var fill := Color("374a8155") if lit else Color.TRANSPARENT
		canvas.draw_frame(r, 20, fill, HudCanvas.CYAN if lit else GHOST_EDGE)
	var c := r.get_center()
	var ink := CTA_INK if primary else (HudCanvas.CYAN if lit else HudCanvas.PAPER)
	if icon:
		mark(icon, c - Vector2(text_width(title, 26) * .5 + 6, 0), 28, ink)
		c.x += 19
	text(title, c.x, c.y, 26, ink, r.size.x - (56 if icon else 20))

func text_width(value: String, px: int) -> float:
	return HudCanvas.HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func text(value: String, x: float, y: float, px: int, ink := HudCanvas.PAPER, limit := 1650.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	canvas.draw_text_at(value, x, y + px * 0.34, px, ink, limit, align)

func _crop(tex: Texture2D, box: Rect2, radius: int, uv := Rect2(0, 0, 1, 1), tint := Color.WHITE) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var points := canvas.rounded_contour(box, radius)
	var coords := PackedVector2Array()
	for p in points:
		coords.append(uv.position + (p - box.position) / box.size * uv.size)
	canvas.draw_colored_polygon(points, canvas._alpha(tint), coords, tex)

func _cover(tex: Texture2D, box: Rect2, radius: int, anchor := 0.5, tint := Color.WHITE) -> void:
	var ratios := box.size / tex.get_size()
	var size_uv := ratios / maxf(ratios.x, ratios.y)
	_crop(tex, box, radius, Rect2((Vector2.ONE - size_uv) * Vector2(0.5, anchor), size_uv), tint)

func _shadow_floor(p: Vector2, w: float) -> void:
	canvas.local_draw_transform(p, 0, Vector2(w * 0.45, w * 0.049))
	canvas.draw_circle(Vector2.ZERO, 1, canvas._alpha(Color("0319347a")), true, -1, true)
	canvas.local_draw_transform(Vector2.ZERO)

func _building(id: String, box: Rect2) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var tex: Texture2D = canvas.skin.outfits[id] if id.get_slice("_", 0) == "serre" else city_view.texture_apparence(id)
	var size := tex.get_size() * minf(box.size.x / tex.get_width(), box.size.y / tex.get_height())
	var pos := box.get_center() - size * 0.5
	canvas.draw_texture_rect(tex, Rect2(pos, size), false, canvas._alpha(Color.WHITE))

func picture(id: String, box: Rect2, radius: int, reuse := false, floor_shadow := false) -> void:
	if canvas._draw_alpha <= 0.004:
		return
	var slot := id.get_slice("_", 0)
	if slot == "pilote":
		_cover(PORTRAITS[id], box, radius, 0.22)
		return
	if slot == "serre" or slot in CityState.STRATEGIC:
		_building(id, box)
		return
	if box.size.x <= 110:
		_thumbnail(id, box)
		return
	if not _tower_pictures.has(id):
		var style := canvas.skin.tower_variant(id)
		if not style:
			return
		_tower_pictures[id] = HudCanvas.TowerPicture.new(style)
	var pic := _tower_pictures[id]
	var bounds := pic.style.preview_rect()
	var factor := minf(box.size.x / bounds.size.x, box.size.y / bounds.size.y)
	var size := bounds.size * factor
	var center := box.get_center()
	if floor_shadow and box.size.y > 150:
		_shadow_floor(center - bounds.get_center() * factor, minf(size.x, size.y) * .94)
	pic.draw(canvas, Rect2(center - size * .5, size), 1.0, reuse, canvas._alpha(Color.WHITE))
