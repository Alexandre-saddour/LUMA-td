class_name ShopArt
extends RefCounted
## Ressources et cache des portraits utilisés par la galerie.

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
const MINT := Color("71f7c6")
const GOLD := Color("ffe184")
const SOFT := Color("bdd5f1")
const LINE := Color("385781")
const HOVER := Color("1b3c6a")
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

## Les deux listes et l'inventaire partagent une planche légère.
## Une colonne par modèle, une ligne par famille (atelier_luma/miniatures_boutique.gd).
func _thumbnail(id: String, box: Rect2) -> void:
	if not _thumbnails:
		_thumbnails = load("res://assets/boutique/bleu_nuit/tours.webp")
	var column := CityState.ALL_TOWERS.find(id.get_slice("_", 0))
	var row := SkinCollection.FAMILIES.keys().find(id.get_slice("_", 1))
	var cell := _thumbnails.get_width() / float(CityState.ALL_TOWERS.size())
	var region := Rect2(Vector2(column, row) * cell, Vector2.ONE * cell)
	canvas.draw_texture_rect_region(_thumbnails, box, region)

func scene(index: int) -> void:
	var path := "res://assets/boutique/bleu_nuit/decor%d.webp" % index
	if not _background or _background.resource_path != path:
		_background = load(path)
	var margin := canvas.screen_margin()
	if margin == Vector2.ZERO:
		canvas.draw_texture_rect(_background, Rect2(Vector2.ZERO, HudLayout.REFERENCE_SIZE), false)
	elif index == 9:
		canvas.draw_screen_cover(_background, canvas.screen_area())
	else:
		# Les décors contiennent la silhouette du panneau. Le paysage occupe la largeur restante.
		var split := SHOP_DIVIDER
		var scene := Rect2(-margin, Vector2(split, 1080) + margin * 2.0)
		canvas.draw_screen_cover(_background, scene, Rect2(0, 0, split, 1080))
		canvas.draw_hud_gradient(Rect2(scene.position, Vector2(scene.size.x, margin.y + 170)), Color("071637d0"), Color("07163700"))
		canvas.draw_hud_gradient(Rect2(scene.position.x, 830, scene.size.x, 250 + margin.y), Color("081b3d00"), Color("081b3db0"))
		var panel := Rect2(split + margin.x, -margin.y, 1920 - split, 1080 + margin.y * 2.0)
		canvas.draw_texture_rect_region(_background, panel, Rect2(split, 0, 1920 - split, 1080))

func mark(id: String, p: Vector2, width: float, tint := Color.WHITE) -> void:
	canvas.draw_texture_rect(GLYPHS[id], Rect2(p - Vector2.ONE * width * .5, Vector2.ONE * width), false, tint)

func tick(p: Vector2, diameter := 28.0) -> void:
	canvas.draw_circle(p, diameter / 2, MINT, true, -1, true)
	mark("check", p, diameter * .73, HudCanvas.NAVY)

func circle(r: Rect2, key: String, icon: String) -> void:
	var c := r.get_center()
	var lit := key == canvas.hover
	canvas.draw_circle(c, r.size.x * .5, HudCanvas.PAPER if lit else Color("8acaff23"), true, -1, true)
	canvas.draw_circle(c, r.size.x * .5, Color("d5faff66"), false, 2, true)
	mark(icon, c, r.size.x * .51, HudCanvas.NAVY if lit else HudCanvas.PAPER)

func button(r: Rect2, key: String, title: String, icon := "", primary := false) -> void:
	var lit := canvas.hover == key
	var fill := (Color("94f5ff") if lit else Color("5be9f9")) if primary else (HOVER if lit else Color.TRANSPARENT)
	canvas.draw_frame(r, 20, fill, fill if primary else (HudCanvas.CYAN if lit else Color("4f80b4")))
	var c := r.get_center()
	if icon:
		mark(icon, c - Vector2(text_width(title, 27) * .5 + 6, 0), 30, HudCanvas.NAVY if primary else HudCanvas.CYAN)
		c.x += 20
	text(title, c.x, c.y, 27, HudCanvas.NAVY if primary else HudCanvas.PAPER, r.size.x - (58 if icon else 20))

func text_width(value: String, px: int) -> float:
	return HudCanvas.HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func text(value: String, x: float, y: float, px: int, ink := HudCanvas.PAPER, limit := 1650.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	canvas.draw_text_at(value, x, y + px * 0.34, px, ink, limit, align)

func _crop(tex: Texture2D, box: Rect2, radius: int, uv := Rect2(0, 0, 1, 1), tint := Color.WHITE) -> void:
	var points := canvas.rounded_contour(box, radius)
	var coords := PackedVector2Array()
	for p in points:
		coords.append(uv.position + (p - box.position) / box.size * uv.size)
	canvas.draw_colored_polygon(points, tint, coords, tex)

func _cover(tex: Texture2D, box: Rect2, radius: int, anchor := 0.5, tint := Color.WHITE) -> void:
	var ratios := box.size / tex.get_size()
	var size_uv := ratios / maxf(ratios.x, ratios.y)
	_crop(tex, box, radius, Rect2((Vector2.ONE - size_uv) * Vector2(0.5, anchor), size_uv), tint)

func _shadow_floor(p: Vector2, w: float) -> void:
	canvas.local_draw_transform(p, 0, Vector2(w * 0.45, w * 0.049))
	canvas.draw_circle(Vector2.ZERO, 1, Color("0319347a"), true, -1, true)
	canvas.local_draw_transform(Vector2.ZERO)

func _building(id: String, box: Rect2) -> void:
	var tex: Texture2D = canvas.skin.outfits[id] if id.get_slice("_", 0) == "serre" else city_view.texture_apparence(id)
	var size := tex.get_size() * minf(box.size.x / tex.get_width(), box.size.y / tex.get_height())
	var pos := box.get_center() - size * 0.5
	canvas.draw_texture_rect(tex, Rect2(pos, size), false)

func picture(id: String, box: Rect2, radius: int, reuse := false) -> void:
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
	var picture := _tower_pictures[id]
	var bounds := picture.style.preview_rect()
	var factor := minf(box.size.x / bounds.size.x, box.size.y / bounds.size.y)
	var size := bounds.size * factor
	var center := box.get_center()
	if box.size.y > 150:
		_shadow_floor(center - bounds.get_center() * factor, minf(size.x, size.y) * .94)
	picture.draw(canvas, Rect2(center - size * .5, size), 1.0, reuse)
