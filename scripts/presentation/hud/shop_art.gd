extends HudCanvas
## Décors et pictogrammes Bleu Nuit. Les apparences restent celles du jeu.

const ICONS := {
	"bois": preload("res://assets/boutique/icones/bois.webp"),
	"minuit": preload("res://assets/boutique/icones/minuit.webp"),
	"recif": preload("res://assets/boutique/icones/recif.webp"),
}
const SCENERY := {
	"luciole_minuit": preload("res://assets/boutique/decors/lune.webp"),
	"givre_minuit": preload("res://assets/boutique/decors/aurore.webp"),
	"comete_minuit": preload("res://assets/boutique/decors/crepuscule.webp"),
	"luciole_recif": preload("res://assets/boutique/decors/lagon.webp"),
	"givre_recif": preload("res://assets/boutique/decors/recif.webp"),
	"comete_recif": preload("res://assets/boutique/decors/corail.webp"),
}
const ILLUSTRATIONS := {
	"luciole": preload("res://assets/boutique/illustrations/luciole.webp"),
	"givre": preload("res://assets/boutique/illustrations/givre.webp"),
	"comete": preload("res://assets/boutique/illustrations/comete.webp"),
}
const PORTRAITS := {
	"pilote": preload("res://assets/boutique/pilotes/guide_classique.webp"),
	"pilote_lunaire": preload("res://assets/boutique/pilotes/guide_lunaire.webp"),
	"pilote_amanite": preload("res://assets/boutique/pilotes/guide_amanite.webp"),
	"pilote_zelie": preload("res://assets/boutique/pilotes/zelie_classique.webp"),
	"pilote_zelie_lunaire": preload("res://assets/boutique/pilotes/zelie_lunaire.webp"),
	"pilote_zelie_amanite": preload("res://assets/boutique/pilotes/zelie_amanite.webp"),
	"pilote_tao": preload("res://assets/boutique/pilotes/tao_classique.webp"),
	"pilote_tao_lunaire": preload("res://assets/boutique/pilotes/tao_lunaire.webp"),
	"pilote_tao_amanite": preload("res://assets/boutique/pilotes/tao_amanite.webp"),
	"pilote_alba": preload("res://assets/boutique/pilotes/alba_classique.webp"),
	"pilote_alba_lunaire": preload("res://assets/boutique/pilotes/alba_lunaire.webp"),
	"pilote_alba_amanite": preload("res://assets/boutique/pilotes/alba_amanite.webp"),
	"pilote_nils": preload("res://assets/boutique/pilotes/nils_classique.webp"),
	"pilote_nils_lunaire": preload("res://assets/boutique/pilotes/nils_lunaire.webp"),
	"pilote_nils_amanite": preload("res://assets/boutique/pilotes/nils_amanite.webp"),
	"pilote_mei": preload("res://assets/boutique/pilotes/mei_classique.webp"),
	"pilote_mei_lunaire": preload("res://assets/boutique/pilotes/mei_lunaire.webp"),
	"pilote_mei_amanite": preload("res://assets/boutique/pilotes/mei_amanite.webp"),
}
const MINT := Color("71f7c6")
const GOLD := Color("ffe184")
const SOFT := Color("bdd5f1")
const LINE := Color("385781")
const HOVER := Color("1b3c6a")
const GLYPHS := {
	"brand": preload("res://assets/boutique/bleu_nuit/brand.svg"),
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

func _scene(index: int) -> void:
	var path := "res://assets/boutique/bleu_nuit/decor%d.webp" % index
	if not _background or _background.resource_path != path:
		_background = load(path)
	draw_texture_rect(_background, Rect2(0, 0, 1920, 1080), false)

func _mark(id: String, p: Vector2, width: float, tint := Color.WHITE) -> void:
	draw_texture_rect(GLYPHS[id], Rect2(p - Vector2.ONE * width * .5, Vector2.ONE * width), false, tint)

func _tick(p: Vector2, diameter := 28.0) -> void:
	draw_circle(p, diameter / 2, MINT, true, -1, true)
	_mark("check", p, diameter * .73, NAVY)

func _circle(r: Rect2, key: String, icon: String) -> void:
	var c := r.get_center()
	var lit := key == hover
	draw_circle(c, r.size.x * .5, PAPER if lit else Color("8acaff23"), true, -1, true)
	draw_circle(c, r.size.x * .5, Color("d5faff66"), false, 2, true)
	_mark(icon, c, r.size.x * .51, NAVY if lit else PAPER)

func _button(r: Rect2, key: String, title: String, icon := "", primary := false) -> void:
	var lit := hover == key
	var fill := (Color("94f5ff") if lit else Color("5be9f9")) if primary else (HOVER if lit else Color.TRANSPARENT)
	_frame(r, 20, fill, fill if primary else (CYAN if lit else Color("4f80b4")))
	var c := r.get_center()
	if icon:
		_mark(icon, c - Vector2(_text_width(title, 27) * .5 + 6, 0), 30, NAVY if primary else CYAN)
		c.x += 20
	_text(title, c.x, c.y, 27, NAVY if primary else PAPER, r.size.x - (58 if icon else 20))

func _text_width(value: String, px: int) -> float:
	return HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _text(value: String, x: float, y: float, px: int, ink := PAPER, limit := 1650.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	_text_at(value, x, y + px * 0.34, px, ink, limit, align)

func _crop(tex: Texture2D, box: Rect2, radius: int, uv := Rect2(0, 0, 1, 1), tint := Color.WHITE) -> void:
	var points := _contour(box, radius)
	var coords := PackedVector2Array()
	for p in points:
		coords.append(uv.position + (p - box.position) / box.size * uv.size)
	draw_colored_polygon(points, tint, coords, tex)

func _cover(tex: Texture2D, box: Rect2, radius: int, anchor := 0.5, tint := Color.WHITE) -> void:
	var ratios := box.size / tex.get_size()
	var size_uv := ratios / maxf(ratios.x, ratios.y)
	_crop(tex, box, radius, Rect2((Vector2.ONE - size_uv) * Vector2(0.5, anchor), size_uv), tint)

func _shadow_floor(p: Vector2, w: float) -> void:
	draw_set_transform(p, 0, Vector2(w * 0.45, w * 0.049))
	draw_circle(Vector2.ZERO, 1, Color("0319347a"), true, -1, true)
	draw_set_transform(Vector2.ZERO)

func _building(id: String, box: Rect2) -> void:
	var tex: Texture2D = skin.outfits[id] if id.get_slice("_", 0) == "serre" else city_view.texture_apparence(id)
	var size := tex.get_size() * minf(box.size.x / tex.get_width(), box.size.y / tex.get_height())
	var pos := box.get_center() - size * 0.5
	draw_texture_rect(tex, Rect2(pos, size), false)

func _picture(id: String, box: Rect2, radius: int) -> void:
	var slot := id.get_slice("_", 0)
	if slot == "pilote":
		_cover(PORTRAITS[id], box, radius, 0.22)
		return
	if slot == "serre" or slot in CityState.STRATEGIC:
		_building(id, box)
		return
	if id in ILLUSTRATIONS:
		_cover(ILLUSTRATIONS[id], box, radius)
		return
	var tower := skin.tower_variant(id)
	if not tower:
		return
	var center := box.get_center()
	if not id in SCENERY:
		_rounded(box, radius, NAVY)
		_image(tower.icon, center.x, center.y, minf(box.size.x, box.size.y) * .85)
		return
	_cover(SCENERY[id], box, radius)
	var width := minf(box.size.x * 1.025, box.size.y * .98)
	var foot := Vector2(center.x, box.position.y + box.size.y * .935)
	_shadow_floor(foot - Vector2.DOWN * width * .024, width * .82)
	draw_texture_rect(tower.icon, Rect2(foot - Vector2(.5, .928) * width, Vector2.ONE * width), false)
