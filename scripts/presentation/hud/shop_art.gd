extends HudCanvas
## Le bois et les serres ont une fiche illustrée complète. Les autres tours
## sont posées sur un décor séparé, comme dans la maquette de la boutique.

const ICONS := {
	"tours": preload("res://assets/boutique/icones/tours.webp"),
	"pilote": preload("res://assets/boutique/icones/pilotes.webp"),
	"serre": preload("res://assets/boutique/icones/serre.webp"),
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
	"serre": preload("res://assets/boutique/illustrations/serre.webp"),
	"serre_lunaire": preload("res://assets/boutique/illustrations/serre_lunaire.webp"),
	"serre_amanite": preload("res://assets/boutique/illustrations/serre_amanite.webp"),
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
const STYLES := {
	"normal": PANELS.card, "card": PANELS.card,
	"selected": PANELS.selected, "worn": PANELS.selected,
	"active": [CYAN, CYAN], "done": [CYAN, CYAN],
	"buy": PANELS.primary, "locked": PANELS.dim,
}
var city_view: CityView

func _text_width(value: String, px: int) -> float:
	return HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _text(value: String, x: float, y: float, px: int, ink := PAPER, limit := 1650.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	_text_at(value, x, y + px * 0.34, px, ink, limit, align)

func _icon(id: String, center: Vector2, width: float) -> void:
	match id:
		"coin": _coin(center, width * 0.70)
		"ville": _image(SYMBOLS.ville, center.x, center.y, width * 0.85)
		_: _image(ICONS[id], center.x, center.y, width)

func _ticks(center: Vector2, size: float) -> void:
	_image(SYMBOLS.oui, center.x, center.y, size * 1.33)

func _chevron(center: Vector2, direction: int, size: float, ink := PAPER) -> void:
	var tip := Vector2(direction * size / 6.0, 0)
	for dy in [-1, 1]:
		_line(center + tip, center - tip + Vector2(0, dy * size / 3), ink, size / 6)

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

func _box(rect: Rect2, r: int, mode := "normal", action := "") -> void:
	if mode == "dialog":
		_surface(rect, 28)
		return
	var colors: Array = STYLES[mode]
	var lit := action != "" and hover == action
	var active := mode in ["selected", "worn"]
	var fill: Color = colors[0]
	_frame(rect, mini(r, 22), fill.lightened(0.08) if lit else fill, CYAN if lit else colors[1], 3 if active else 2)

func _shadow_floor(p: Vector2, w: float) -> void:
	draw_set_transform(p, 0, Vector2(w * 0.45, w * 0.049))
	draw_circle(Vector2.ZERO, 1, Color("0319347a"), true, -1, true)
	draw_set_transform(Vector2.ZERO)

func _building(id: String, box: Rect2) -> void:
	var tex := city_view.texture_apparence(id)
	var size := tex.get_size() * minf(box.size.x * 0.88 / tex.get_width(), box.size.y * 0.88 / tex.get_height())
	var pos := box.get_center() - size * 0.5
	_shadow_floor(Vector2(box.get_center().x, pos.y + size.y - 2), size.x)
	draw_texture_rect(tex, Rect2(pos, size), false)

func _picture(id: String, box: Rect2, radius: int) -> void:
	var slot := id.get_slice("_", 0)
	if slot == "pilote":
		_cover(PORTRAITS[id], box, radius, 0.03)
		return
	if slot in CityState.STRATEGIC:
		_building(id, box)
		return
	if id in ILLUSTRATIONS:
		_cover(ILLUSTRATIONS[id], box, radius, 0.22 if slot == "serre" else 0.5)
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
