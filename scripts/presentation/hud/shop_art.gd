extends HudCanvas
## Le bois et les serres ont une fiche illustrée complète. Les autres tours
## sont posées sur un décor séparé, comme dans la maquette de la boutique.

const SKY := preload("res://assets/boutique/fond.png")
const ICONS := {
	"shop": preload("res://assets/boutique/icones/boutique.webp"),
	"coin": preload("res://assets/boutique/icones/or.webp"),
	"tours": preload("res://assets/boutique/icones/tours.webp"),
	"pilote": preload("res://assets/boutique/icones/pilotes.webp"),
	"serre": preload("res://assets/boutique/icones/serre.webp"),
	"ville": preload("res://assets/boutique/icones/ville.webp"),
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
const INK := Color("28154c")
const MILK := Color("fff5da")
const WHITE := Color("fff6ff")
const GOLD := Color("ffdc60")
const MINT := Color("87ffe3")
const BEVELS := {
	"normal": ["52297b", "3b1c5e", "291045", "a96ad6", "170934"],
	"active": ["aafff4", "54eddb", "22cfbc", "cefff7", "16898f"],
	"selected": ["107178", "0a4b5a", "092c41", "9effed", "008b92"],
	"locked": ["65517c", "4f3d64", "443459", "867095", "251638"],
	"buy": ["fff2a1", "ffcf4f", "ffae28", "fff4c4", "ae5817"],
	"done": ["245b68", "1f4856", "193848", "51bda9", "1a1637"],
	"card": ["65338e", "57297b", "240e41", "cd88fa", "19072f"],
	"worn": ["296476", "144051", "133348", "76ffe4", "19072f"],
	"dialog": ["51276f", "321956", "23113e", "d392ff", "19072f"],
}
const CITY_PALETTES := [
	["63368c", "2b184d", "d5a5ff"], ["197f9c", "152351", "7bfcff"],
	["237c5c", "132644", "ddfb96"], ["643488", "1d1149", "d6acff"],
]
var city_view: CityView
var _gradients := {}
var _shadows := {}

func _text_width(value: String, px: int) -> float:
	return skin.font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _text(value: String, x: float, y: float, px: int, ink := MILK, limit := 1650.0, align := HORIZONTAL_ALIGNMENT_CENTER, bold := false) -> void:
	var w := _text_width(value, px)
	if w > limit:
		px = maxi(1, floori(px * limit / w))
		w = _text_width(value, px)
	var left := x if align == HORIZONTAL_ALIGNMENT_LEFT else x - (w if align == HORIZONTAL_ALIGNMENT_RIGHT else w * 0.5)
	var at := Vector2(left, y + px * 0.34).round()
	var shade := Color("ffffff66") if ink == INK else Color("12072b7a")
	draw_string(skin.font, at + Vector2(0, maxf(1, px * 0.057)), value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, shade)
	if bold or px >= 26:
		var thickness := 3 if px > 49 else (2 if px >= 33 or (bold and px >= 28) else 1)
		draw_string_outline(skin.font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, thickness, ink)
	draw_string(skin.font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)

func _icon(id: String, center: Vector2, width: float) -> void:
	var tex: Texture2D = ICONS[id]
	_image(tex, center.x, center.y + 3, width, 0.24)
	_image(tex, center.x, center.y, width)

func _ticks(center: Vector2, size: float) -> void:
	var u := size / 24
	var bend := center + Vector2(-2, 6) * u
	_line(center - Vector2(9, 1) * u, bend, MINT, 4.1 * u)
	_line(bend, center + Vector2(9, -7) * u, MINT, 4.1 * u)

func _chevron(center: Vector2, direction: int, size: float, ink := MILK) -> void:
	var tip := Vector2(direction * size / 6.0, 0)
	for dy in [-1, 1]:
		_line(center + tip, center - tip + Vector2(0, dy * size / 3), ink, size / 6)

func _gradient(colors: Array, radial := false) -> Texture2D:
	var key := [colors, radial]
	if not _gradients.has(key):
		var g := GradientTexture2D.new()
		g.gradient = Gradient.new()
		g.gradient.colors = PackedColorArray(colors)
		if colors.size() == 3:
			g.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		g.width = 160 if radial else 2
		g.height = 192
		g.fill_to = Vector2(0, 1)
		if radial:
			g.fill = GradientTexture2D.FILL_RADIAL
			g.fill_from = Vector2(0.5, 0.5)
			g.fill_to = Vector2(1, 0.5)
		_gradients[key] = g
	return _gradients[key]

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
	var colors: Array = BEVELS[mode]
	var lit := action != "" and hover == action
	var glow := mode in ["active", "selected", "worn"]
	var card := mode in ["card", "worn", "dialog"]
	var key := [r, glow, mode == "dialog"]
	if not _shadows.has(key):
		var shadow := StyleBoxFlat.new()
		shadow.bg_color = Color("19072f")
		shadow.set_corner_radius_all(r)
		shadow.corner_detail = 12
		shadow.shadow_color = Color("42ffde65") if glow else Color("0d042499")
		shadow.shadow_size = 30 if mode == "dialog" else (21 if glow else 10)
		shadow.shadow_offset = Vector2(0, 4 if glow else 7)
		_shadows[key] = shadow
	draw_style_box(_shadows[key], rect)
	if not card:
		_rounded(Rect2(rect.position + Vector2(0, 4), rect.size), r, Color(colors[4]))
	_crop(_gradient([Color(colors[0]), Color(colors[1]), Color(colors[2])]), rect, r)
	if lit:
		_rounded(rect, r, Color("ffffff18"))
	_rounded(rect.grow(2), r + 2, MILK if lit else Color(colors[3]), 5 if mode == "selected" or card else 3)
	if not card or mode == "dialog":
		var d := 7 if card else 3
		_rounded(rect.grow(-d), r - d, Color("ffffff29"), 2)

func _spark(p: Vector2, diameter: float) -> void:
	_image(skin.images.etoile, p.x, p.y, diameter * 1.16)

func _shadow_floor(p: Vector2, w: float) -> void:
	var tex := _gradient([Color("090822c0"), Color("11062548"), Color("08072600")], true)
	var size := Vector2(w, w * 0.17)
	draw_texture_rect(tex, Rect2(p - size * 0.5, size), false)

func _building(id: String, box: Rect2, radius: int) -> void:
	var center := box.get_center()
	var d := minf(box.size.x, box.size.y)
	var small := d < 112
	var index := CityView.COLLECTIONS.keys().find(id.get_slice("_", 1)) + 1
	var colors: Array = CITY_PALETTES[index]
	var light := Color(colors[2])
	_crop(_gradient([Color(colors[0]), Color(colors[1])]), box, radius)
	_crop(_gradient([Color(light, 0.51), Color(light, 0.19), Color(light, 0.0)], true), box, radius)
	if not small:
		draw_circle(center, d * 0.399, Color(light, 0.05), true, -1, true)
		draw_arc(center, d * 0.399, 0, TAU, 96, Color(light, 0.35), d * 0.008, true)
		for p: Vector3 in [Vector3(.1, .23, .069), Vector3(.79, .105, .044), Vector3(.865, .859, .061), Vector3(.22, .91, .032)]:
			_spark(box.position + box.size * Vector2(p.x, p.y), p.z * d)
		for j in range(1, 24):
			var pos := Vector2(.045 + (j * 67 % 103) / 114.0, .065 + (j * 29 % 101) / 118.0)
			draw_circle(box.position + pos * box.size, d * (.0018 + .0016 * (j % 3)), Color(light, .58), true, -1, true)
	if index == 0:
		var frame := CityView.portrait_classique(id)
		var r := d * (0.498 if small else 0.386)
		var rect := Rect2(center - Vector2.ONE * r, Vector2.ONE * r * 2)
		if not small:
			draw_circle(center, r * 1.053, Color("ffe6a3"), true, -1, true)
		var source := frame.atlas.get_size()
		_crop(frame.atlas, rect, ceili(r), Rect2(frame.region.position / source, frame.region.size / source))
	else:
		var tex := city_view.texture_apparence(id)
		var size := tex.get_size() * minf(box.size.x * (0.86 if small else 0.965) / tex.get_width(), box.size.y * 0.81 / tex.get_height())
		var pos := center - size * 0.5 + Vector2.DOWN * d * .02
		_shadow_floor(Vector2(center.x, pos.y + size.y - d * .018), size.x * .98)
		draw_texture_rect(tex, Rect2(pos + Vector2.DOWN * d * .016, size), false, Color("0807246e"))
		draw_texture_rect(tex, Rect2(pos, size), false)

func _picture(id: String, box: Rect2, radius: int) -> void:
	var slot := id.get_slice("_", 0)
	if slot == "pilote":
		_cover(PORTRAITS[id], box, radius, 0.03)
		return
	if slot == "socle":
		_cover(city_view.texture_apparence(id), box, radius)
		return
	if slot in CityState.IDS:
		_building(id, box, radius)
		return
	if id in ILLUSTRATIONS:
		_cover(ILLUSTRATIONS[id], box, radius, 0.22 if slot == "serre" else 0.5)
		return
	var tower := skin.tower_variant(id)
	if not tower:
		return
	var center := box.get_center()
	if not id in SCENERY:
		_rounded(box, radius, INK)
		_image(tower.icon, center.x, center.y, minf(box.size.x, box.size.y) * .85)
		return
	_cover(SCENERY[id], box, radius)
	var width := minf(box.size.x * 1.025, box.size.y * .98)
	var foot := Vector2(center.x, box.position.y + box.size.y * .935)
	_shadow_floor(foot - Vector2.DOWN * width * .024, width * .82)
	draw_texture_rect(tower.icon, Rect2(foot - Vector2(.5, .928) * width, Vector2.ONE * width), false)
