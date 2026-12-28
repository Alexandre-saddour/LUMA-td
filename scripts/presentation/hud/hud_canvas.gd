@tool
class_name HudCanvas
extends Control
## Primitives de dessin communes à l’interface du jeu et aux menus.

const SpecializationFX := preload("res://scripts/presentation/vfx/specialization.gd")
const TOWER_ART := preload("res://assets/recherche/Tours.png")
const TOWER_ICONS: Dictionary[String, int] = {
	"luciole": 0, "canon": 1, "sniper": 2, "comete": 3, "railgun": 4,
	"artillerie": 5, "givre": 7, "iem": 8, "inhibitrice": 9,
}
const HUD_FONT: Font = preload("res://assets/Nunito.ttf")
const DOCK_FONT: Font = preload("res://assets/hud/nacre/Nunito-ExtraBold.woff2")
const DOCK_COIN := preload("res://assets/hud/nacre/piece.svg")
const DOCK_CLOUDS := preload("res://assets/hud/nacre/nuages.svg")
const NAVY := Color("051b42")
const PAPER := Color("f7fbff")
const PALE := Color("b8d9fa")
const CYAN := Color("6af2fc")
const YELLOW := Color("ffe348")
const EDGE := Color("25568a")
const SHADE := Color("000e32b5")
const SYMBOLS := {
	"astro": preload("res://assets/hud/astro.svg"),
	"bas": preload("res://assets/hud/bas.svg"),
	"bonus": preload("res://assets/hud/bonus.svg"),
	"cadrer": preload("res://assets/hud/cadrer.svg"),
	"caseCochee": preload("res://assets/hud/caseCochee.svg"),
	"caseVide": preload("res://assets/hud/caseVide.svg"),
	"changer": preload("res://assets/hud/changer.svg"),
	"chevron": preload("res://assets/hud/chevron.svg"),
	"chevronDroit": preload("res://assets/hud/chevronDroit.svg"),
	"depart": preload("res://assets/hud/depart.svg"),
	"drapeau": preload("res://assets/hud/drapeau.svg"),
	"enTete": preload("res://assets/hud/enTete.svg"),
	"fermer": preload("res://assets/hud/fermer.svg"),
	"fleche": preload("res://assets/hud/fleche.svg"),
	"flot": preload("res://assets/hud/flot.svg"),
	"fond0": preload("res://assets/hud/fond0.svg"),
	"fond1": preload("res://assets/hud/fond1.svg"),
	"fond2": preload("res://assets/hud/fond2.svg"),
	"haut": preload("res://assets/hud/haut.svg"),
	"lancer": preload("res://assets/hud/lancer.svg"),
	"moins": preload("res://assets/hud/moins.svg"),
	"muet": preload("res://assets/hud/muet.svg"),
	"or": preload("res://assets/hud/or.svg"),
	"oui": preload("res://assets/hud/oui.svg"),
	"pause": preload("res://assets/hud/pause.svg"),
	"plus": preload("res://assets/hud/plus.svg"),
	"portRond": preload("res://assets/hud/portRond.svg"),
	"relancer": preload("res://assets/hud/relancer.svg"),
	"repere": preload("res://assets/hud/repere.svg"),
	"retour": preload("res://assets/hud/retour.svg"),
	"son": preload("res://assets/hud/son.svg"),
	"tee": preload("res://assets/hud/tee.svg"),
	"unplus": preload("res://assets/hud/unplus.svg"),
	"vie": preload("res://assets/hud/vie.svg"),
	"ville": preload("res://assets/hud/ville.svg"),
}
const PANELS := {
	"dark": [NAVY, Color("275b90")],
	"card": [Color("103563"), EDGE],
	"selected": [Color("125586"), CYAN],
	"dim": [Color("0b2854"), Color("224c79")],
	"primary": [YELLOW, Color("ffed83")],
	"red": [Color("933451"), Color("ff8ba1")],
}

# Palette du HUD combat / ville (maquette 1280 × 720, repère Godot 1920 × 1080).
const HUD_INK := Color("f4faff")
const HUD_MUTED := Color("bdd5f1")
const HUD_SKY := Color("64edff")
const HUD_GOLD := Color("ffe184")
const HUD_MINT := Color("71f7c6")
const HUD_CARD := Color("1b3c6a")
const HUD_LINE := Color("385781")
const HUD_ACTION := Color("5be9f9")
const HUD_PANEL := HudLayout.SIDE_PANEL

var skin: GameSkin
var hover := ""
var side_cloud_layers: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _styles := {}
var _draw_offset := Vector2.ZERO
var _draw_alpha := 1.0
var _side_cloud_anchor_x := 0.0
var _side_cloud_alpha := 1.0

func _alpha(color: Color) -> Color:
	return Color(color.r, color.g, color.b, color.a * _draw_alpha) if _draw_alpha < 0.999 else color

func screen_margin() -> Vector2:
	return HudLayout.margins(get_viewport_rect().size)

func screen_area() -> Rect2:
	var margin := screen_margin()
	return Rect2(-margin, HudLayout.REFERENCE_SIZE + margin * 2.0)

func move_draw(offset: Vector2) -> void:
	_draw_offset = offset
	draw_set_transform(offset)

func local_draw_transform(origin: Vector2, rotation := 0.0, factor := Vector2.ONE) -> void:
	draw_set_transform(_draw_offset + origin, rotation, factor)

# Remplissage par recadrage uniforme, également utilisable avec une région de texture.
func draw_screen_cover(texture: Texture2D, box: Rect2, region := Rect2()) -> void:
	if not region.has_area():
		region = Rect2(Vector2.ZERO, texture.get_size())
	var factor := maxf(box.size.x / region.size.x, box.size.y / region.size.y)
	var size := box.size / factor
	draw_texture_rect_region(texture, box, Rect2(region.get_center() - size * 0.5, size))


func draw_image(tex: Texture2D, x: float, y: float, w: float, alpha := 1.0) -> void:
	var extent := Vector2(w, w * tex.get_height() / tex.get_width())
	draw_texture_rect(tex, Rect2(Vector2(x, y) - extent * 0.5, extent), false, Color(1, 1, 1, alpha * _draw_alpha))

func _pilot_image(tex: Texture2D, center: Vector2, width: float) -> void:
	if tex.get_width() != tex.get_height():
		draw_image(tex, center.x, center.y, width)
		return
	var box := Rect2(center - Vector2.ONE * width * .5, Vector2.ONE * width)
	var points := rounded_contour(box, floori(width * .5))
	var coords := PackedVector2Array()
	for point in points:
		coords.append((point - box.position) / box.size)
	draw_colored_polygon(points, _alpha(Color.WHITE), coords, tex)

func _symbol(key: String, x: float, y: float, w: float, h := 0.0, alpha := 1.0) -> void:
	var box := Rect2(x, y, w, h if h > 0 else w)
	draw_texture_rect(SYMBOLS[key], box, false, Color(1, 1, 1, alpha * _draw_alpha))

# Dans la maquette les textes sont placés par leur ligne de base.
func draw_text_at(value, x: float, y: float, px: int, ink := PAPER, limit := 0.0,
		align := HORIZONTAL_ALIGNMENT_LEFT, font: Font = HUD_FONT) -> void:
	var text := str(value)
	if text.is_empty() or _draw_alpha <= 0.004:
		return
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if limit > 0 and width > limit:
		px = maxi(1, floori(px * limit / width))
		width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		x -= width * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= width
	draw_string(font, Vector2(x, y).round(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, _alpha(ink))

func draw_label(value, x: float, y: float, px: int, ink = null, left := false, limit := 0.0, font: Font = HUD_FONT) -> void:
	draw_text_at(value, x, y + px * 0.34, px, PAPER if ink == null else ink, limit,
			HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER, font)

func _ability_wait(tower: TowerState, now: float) -> float:
	# Éviter qu’un arrondi du pas de simulation ajoute un dixième au compteur.
	return ceilf(maxf(0, tower.ability_ready_at - now - .000001) * 10) * .1

func _freeze_label(wait: float) -> String:
	return ("Gel dans %.1f s" % wait).replace(".", ",") if wait > 0 else "Gel prêt"

static func seconds_label(duration: float) -> String:
	return str(duration).replace(".", ",") + " s"

func format_money(amount: int) -> String:
	var result := str(absi(amount))
	for i in range(result.length() - 3, 0, -3):
		result = result.insert(i, " ")
	return "−" + result if amount < 0 else result

func _top(amount: int) -> void:
	_symbol("haut", 0, 0, 1920, 120)
	_symbol("or", 35, 21, 54)
	draw_text_at(format_money(amount), 103, 62, 40, YELLOW, 114)
	var end := 115 + HUD_FONT.get_string_size(format_money(amount), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
	draw_text_at("or", minf(223, end), 61, 28, YELLOW, 32)
	draw_rect(Rect2(288, 26, 2, 44), Color("305a8c"))

func draw_meter(box: Rect2, ratio: float, color := CYAN, track := Color("041938")) -> void:
	var height := box.size.y
	draw_rounded(box, roundi(height * 0.5), track)
	box.size.x *= clampf(ratio, 0.0, 1.0)
	if box.size.x > 0:
		draw_rounded(box, roundi(minf(box.size.x, height) * 0.5), color)

func _paragraph_lines(value: String, width: float, px := 24) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	var total := HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var target := total * 0.5 if total > width else width
	for word in value.split(" "):
		var next := word if line.is_empty() else line + " " + word
		var before := HUD_FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var after := HUD_FONT.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		# Équilibrer les deux lignes, même si le dernier mot tient seul.
		var split := lines.is_empty() and total - before <= width and absf(after - target) > absf(before - target)
		if not line.is_empty() and (after > width or split):
			lines.append(line)
			line = word
		else:
			line = next
	lines.append(line)
	return lines

func draw_paragraph(value: String, p: Vector2, width: float, px := 24, ink := PALE) -> void:
	var lines := _paragraph_lines(value, width, px)
	for i in lines.size():
		var y := p.y + (i - (lines.size() - 1) * 0.5) * (px + 5)
		draw_label(lines[i], p.x, y, px, ink, false, width)

func draw_rounded(rect: Rect2, radius: int, color: Color, stroke := 0, cache := true) -> void:
	if _draw_alpha <= 0.004:
		return
	var effective := _alpha(color)
	var use_cache := cache and _draw_alpha >= 0.999
	var key := [radius, effective, stroke]
	if use_cache and _styles.has(key):
		draw_style_box(_styles[key], rect)
		return
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(radius)
	style.corner_detail = 12
	if stroke > 0:
		style.draw_center = false
		style.border_color = effective
		style.set_border_width_all(stroke)
	else:
		style.bg_color = effective
	if use_cache:
		_styles[key] = style
	draw_style_box(style, rect)

func rounded_contour(rect: Rect2, r: int) -> PackedVector2Array:
	# Un contour légèrement rentré évite deux sommets identiques sur les ronds.
	var radius := minf(r, minf(rect.size.x, rect.size.y) * 0.5 - 0.1)
	var inside := rect.grow(-radius)
	var points := PackedVector2Array()
	var centers := [
		inside.position, Vector2(inside.end.x, inside.position.y),
		inside.end, Vector2(inside.position.x, inside.end.y),
	]
	for corner in 4:
		for j in 13:
			var a := PI * (1.0 + (corner + j / 12.0) * 0.5)
			points.append(centers[corner] + Vector2.from_angle(a) * radius)
	return points

func draw_frame(rect: Rect2, radius: int, fill: Color, edge: Color, width := 2) -> void:
	draw_rounded(rect, radius, fill)
	if width > 0:
		draw_rounded(rect.grow(width * 0.5), radius + 1, edge, width)

func _surface(rect: Rect2, radius := 28) -> void:
	draw_rounded(Rect2(rect.position + Vector2(0, 8), rect.size), radius, Color("02153665"))
	draw_frame(rect, radius, NAVY, Color("275b90"))

func draw_pill(rect: Rect2, r: int, mode := "dark", lit := false) -> void:
	var colors: Array = PANELS[mode]
	var radius := mini(r, 24 if rect.size.y > 140 else HudLayout.SMALL_PILL_RADIUS)
	var fill: Color = colors[0]
	draw_frame(rect, radius, fill.lightened(0.08) if lit else fill, CYAN if lit else colors[1],
			3 if mode == "selected" else 2)

func _highlight(box: Rect2, action: String, r := 16) -> void:
	if hover == action:
		draw_frame(box, r, Color("d7ffff12"), Color("81eaff"))

func draw_close_button(rect: Rect2, action := "back") -> void:
	draw_pill(rect, 18, "card", hover == action)
	var c := rect.get_center()
	_symbol("fermer", c.x - 20, c.y - 20, 40)

func draw_hud_line(a: Vector2, b: Vector2, ink = null, width := 5.0) -> void:
	if _draw_alpha <= 0.004:
		return
	if ink == null:
		ink = PAPER
	var tinted := _alpha(ink)
	draw_line(a, b, tinted, width, true)
	draw_circle(a, width * 0.5, tinted, true, -1, true)
	draw_circle(b, width * 0.5, tinted, true, -1, true)

func draw_coin(center: Vector2, diameter: float) -> void:
	_symbol("or", center.x - diameter * 0.5, center.y - diameter * 0.5, diameter)

func draw_arrow(rect: Rect2, id: String, direction: int, enabled := true) -> void:
	draw_pill(rect, roundi(rect.size.x * 0.5), "card" if enabled else "dim", enabled and hover == id)
	var ink := CYAN if enabled else Color(PALE, 0.4)
	var span := roundf(rect.size.x * 0.195)
	var tip := rect.get_center() + Vector2(direction * span * 0.5, 0)
	for dy in [-span, span]:
		draw_hud_line(tip, tip + Vector2(-direction * span, dy), ink, span * 0.5)

func _gold_balance(origin: Vector2, amount: int) -> void:
	draw_pill(Rect2(origin, Vector2(282, 76)), 18)
	draw_coin(origin + Vector2(49, 37), 49)
	draw_label(format_money(amount) + " or", origin.x + 169, origin.y + 39, 38, YELLOW, false, 174)

func _city_button(rect: Rect2, available: bool) -> void:
	draw_pill(rect, 16, "card" if available else "dim", available and hover == "city")
	var c := rect.get_center()
	if available:
		_symbol("ville", c.x - 74, c.y - 21, 45, 40)
	else:
		draw_glyph("lock", c - Vector2(51, 0), 0.85)
	draw_text_at("Ma ville", c.x - 21, c.y + 10, 26, PAPER if available else PALE, 100)

func _zoom_strip(box: Rect2, actions: Dictionary, zoom: float, maximum: float) -> void:
	_surface(box, 23)
	var i := 0
	for key in actions:
		var rect: Rect2 = actions[key]
		var c := rect.get_center()
		var enabled := zoom < maximum if i == 0 else zoom > 1
		if i:
			draw_rect(Rect2(c.x - 24.5, rect.position.y - 4, 49, 2), EDGE)
		_symbol(["plus", "cadrer", "moins"][i], c.x - 19.5, c.y - 19.5, 39, 39, 1.0 if enabled else 0.68)
		if enabled:
			_highlight(rect, key)
		i += 1

func _priority_icon(mode: String, center: Vector2, scale_factor := 1.0) -> void:
	draw_circle(center, 37 * scale_factor, NAVY, true, -1, true)
	local_draw_transform(center, 0.0, Vector2.ONE * scale_factor)
	match mode:
		TowerState.FIRST:
			_symbol("drapeau", -24, -24, 48)
		TowerState.NEAREST:
			draw_arc(Vector2.ZERO, 17, 0, TAU, 48, CYAN, 4, true)
			for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_hud_line(dir * 13, dir * 23, CYAN, 4)
			draw_circle(Vector2.ZERO, 4.5, YELLOW, true, -1, true)
		TowerState.LEAST_HP, TowerState.MOST_HP:
			_symbol("vie", -29, -18, 38)
			var sign_y := 1 if mode == TowerState.LEAST_HP else -1
			var tip := Vector2(17, 12 * sign_y)
			draw_hud_line(tip, tip - Vector2(0, 24 * sign_y), CYAN, 4)
			for dx in [-8, 8]:
				draw_hud_line(tip, tip + Vector2(dx, -9 * sign_y), CYAN, 4)
	local_draw_transform(Vector2.ZERO)

func _strategic_icon(center: Vector2, scale_factor := 1.0) -> void:
	local_draw_transform(center, 0.0, Vector2.ONE * scale_factor)
	draw_circle(Vector2.ZERO, 37, NAVY, true, -1, true)
	var shield := PackedVector2Array([
		Vector2(0, -23), Vector2(11, -18), Vector2(21, -16), Vector2(20, 0),
		Vector2(17, 9), Vector2(11, 17), Vector2(0, 24), Vector2(-11, 17),
		Vector2(-17, 9), Vector2(-20, 0), Vector2(-21, -16), Vector2(-11, -18),
	])
	draw_colored_polygon(shield, Color("135486"))
	shield.append(shield[0])
	draw_polyline(shield, CYAN, 4, true)
	_symbol("bonus", -12, -14, 24)
	local_draw_transform(Vector2.ZERO)

func draw_glyph(symbol: String, center: Vector2, scale_factor := 1.0) -> void:
	local_draw_transform(center, 0.0, Vector2.ONE * scale_factor)
	match symbol:
		"sliders":
			for y in [-13, 0, 13]:
				draw_hud_line(Vector2(-17, y), Vector2(17, y), PAPER, 3.5)
				draw_circle(Vector2(8 if y == 0 else -8, y), 5, PAPER, true, -1, true)
		"music":
			draw_hud_line(Vector2(-8, 11), Vector2(-8, -12), PAPER, 4)
			draw_hud_line(Vector2(-8, -12), Vector2(15, -17), PAPER, 6)
			draw_hud_line(Vector2(15, -17), Vector2(15, 6), PAPER, 4)
			draw_circle(Vector2(-13, 11), 7, PAPER, true, -1, true)
			draw_circle(Vector2(10, 6), 7, PAPER, true, -1, true)
		"music_muted":
			var muted_ink := Color(PALE, 0.48)
			draw_hud_line(Vector2(-8, 11), Vector2(-8, -12), muted_ink, 4)
			draw_hud_line(Vector2(-8, -12), Vector2(15, -17), muted_ink, 6)
			draw_hud_line(Vector2(15, -17), Vector2(15, 6), muted_ink, 4)
			draw_circle(Vector2(-13, 11), 7, _alpha(muted_ink), true, -1, true)
			draw_circle(Vector2(10, 6), 7, _alpha(muted_ink), true, -1, true)
			draw_hud_line(Vector2(-17, -17), Vector2(17, 17), PAPER, 4.5)
		"lock":
			draw_arc(Vector2(0, -5), 10, PI, TAU, 18, _alpha(PALE), 5, true)
			draw_rounded(Rect2(-15, -6, 30, 22), 5, PALE)
			draw_circle(Vector2(0, 4), 3.5, _alpha(NAVY), true, -1, true)
		"check":
			draw_hud_line(Vector2(-14, 0), Vector2(-4, 10), CYAN, 6)
			draw_hud_line(Vector2(-4, 10), Vector2(14, -11), CYAN, 6)
		"play": _symbol("lancer", -22, -22, 44)
		"skip":
			for x in [-20.0, 0.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(x, -14), Vector2(x + 19, 0), Vector2(x, 14)]), PAPER)
		"window":
			draw_rounded(Rect2(-18, -15, 36, 30), 5, PAPER, 3)
			draw_hud_line(Vector2(-15, -6), Vector2(15, -6), PAPER, 2.5)
			draw_colored_polygon(PackedVector2Array([Vector2(-4, -1), Vector2(8, 4.5), Vector2(-4, 10)]), _alpha(PAPER))
		"trophy":
			AchievementBadge.draw_trophy_glyph(self, Vector2.ZERO, 1.0, HUD_GOLD)
		"x": _symbol("fermer", -22, -22, 44)
		_ when symbol in SYMBOLS: _symbol(symbol, -22, -22, 44)
	local_draw_transform(Vector2.ZERO)

func _round_button(rect: Rect2, action: String, symbol: String) -> void:
	draw_pill(rect, 16, "card", hover == action)
	var center := rect.get_center()
	if symbol in SYMBOLS:
		_symbol(symbol, center.x - 18, center.y - 18, 36)
	elif symbol == "x":
		draw_glyph("x", center)
	else:
		draw_label(symbol, center.x, center.y + 1, 27, PAPER, false, rect.size.x - 9)

func _sheet_icon(index: int, center: Vector2, span: float, sheet: Texture2D) -> void:
	var cell := sheet.get_width() / 4.0
	var from := Vector2(index % 4, floori(index / 4.0)) * cell
	var dest := Rect2(center - Vector2.ONE * span * 0.5, Vector2.ONE * span)
	draw_texture_rect_region(sheet, dest, Rect2(from, Vector2.ONE * cell))

func tower_skin(id: String) -> TowerSkin:
	return skin.towers.get(id)

func draw_tower_portrait(id: String, p: Vector2, span: float) -> void:
	var look := tower_skin(id)
	if look:
		var bounds := look.preview_rect()
		var factor := 0.86 * span / maxf(bounds.size.x, bounds.size.y)
		draw_preview_tower(look, p - bounds.get_center() * factor, factor)
	elif id in TOWER_ICONS:
		_sheet_icon(TOWER_ICONS[id], p, span, TOWER_ART)

## Une seule texture HD par portrait visible. Le seuil porte sur les pixels
## physiques du carré source, indépendamment de la taille logique du HUD.
class TowerPicture:
	var style: TowerSkin
	var texture: Texture2D

	func _init(look: TowerSkin) -> void:
		style = look

	func draw(canvas: CanvasItem, dest: Rect2, factor := 1.0, reuse := false, tint := Color.WHITE) -> void:
		var region := style.portrait_region
		var scale_px := canvas.get_screen_transform().get_scale().abs()
		var pixels := dest.size * factor * scale_px / region.size
		var resolution := 2048 if maxf(pixels.x, pixels.y) > 1024 else 1024
		# La confirmation d'achat réutilise le portrait visible derrière elle.
		if not texture or (not reuse and texture.get_width() != resolution):
			texture = load("res://assets/skins/tours_hd/%d/%s.png" % [resolution, style.code])
		var source := Rect2(region.position * texture.get_size(), region.size * texture.get_size())
		canvas.draw_texture_rect_region(texture, dest, source, tint)

var _large_tower: TowerPicture

func cached_portrait(style: TowerSkin) -> TowerPicture:
	return _large_tower if _large_tower and _large_tower.style == style else null

func tower_picture(style: TowerSkin) -> TowerPicture:
	if not cached_portrait(style):
		_large_tower = TowerPicture.new(style)
	return _large_tower

func _release_portrait() -> void:
	_large_tower = null

func draw_preview_tower(style: TowerSkin, foot: Vector2, factor: float) -> void:
	local_draw_transform(foot, 0, Vector2.ONE * factor)
	draw_texture_rect(skin.images.ombre, Rect2(-83, -23, 166, 58), false)
	var rect := style.preview_rect()
	if not style.code:
		style.draw_preview(self)
	elif maxf(rect.size.x, rect.size.y) * factor <= 150:
		draw_texture_rect(style.icon, rect, false)
	else:
		tower_picture(style).draw(self, rect, factor)
	local_draw_transform(Vector2.ZERO)

# Les dégradés gardent le décor visible entre les commandes.
func draw_hud_gradient(rect: Rect2, top: Color, bottom: Color) -> void:
	if _draw_alpha <= 0.004:
		return
	var t := _alpha(top)
	var b := _alpha(bottom)
	draw_polygon(PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)]), PackedColorArray([t, t, b, b]))

func _hud_fades(combat: bool, right := -1.0, top_offset := 0.0, bottom_offset := 0.0) -> void:
	var area := screen_area()
	if right >= 0:
		area.size.x = right + screen_margin().x - area.position.x
	draw_hud_gradient(Rect2(area.position + Vector2(0, top_offset), Vector2(area.size.x, 174)), Color("071637ef"), Color("07163700"))
	if combat:
		var height := HudLayout.DOCK_HEIGHT
		_dock_clouds(Rect2(area.position.x, area.end.y - height + bottom_offset, area.size.x, height))
	else:
		draw_hud_gradient(Rect2(area.position.x, area.end.y - 192 + bottom_offset, area.size.x, 192), Color("03163900"), Color("03163988"))

func _dock_clouds(box: Rect2) -> void:
	# Les fleurs et les étoiles gardent leur largeur. Seuls les nuages du milieu s’étirent.
	var tint := _alpha(Color.WHITE)
	if box.size.x == HudLayout.REFERENCE_SIZE.x:
		draw_texture_rect(DOCK_CLOUDS, box, false, tint)
		return
	var size := DOCK_CLOUDS.get_size()
	var edge := 240.0
	var source := edge * size.x / HudLayout.REFERENCE_SIZE.x
	draw_texture_rect_region(DOCK_CLOUDS, Rect2(box.position, Vector2(edge, box.size.y)),
			Rect2(0, 0, source, size.y), tint)
	draw_texture_rect_region(DOCK_CLOUDS, box.grow_individual(-edge, 0, -edge, 0),
			Rect2(source, 0, size.x - source * 2, size.y), tint)
	draw_texture_rect_region(DOCK_CLOUDS, Rect2(box.end.x - edge, box.position.y, edge, box.size.y),
			Rect2(size.x - source, 0, source, size.y), tint)

func _hud_card(rect: Rect2, action := "", selected := false, primary := false, disabled := false, radius := HudLayout.CARD_RADIUS) -> void:
	var fill := HUD_ACTION if primary else Color("114979") if selected else HUD_CARD
	if disabled:
		fill = Color("142f58")
	elif action != "" and hover == action:
		fill = fill.lightened(0.13)
	draw_frame(rect, radius, fill, HUD_SKY if selected else Color("7ab8ee27"), 3 if selected else 1)

func _hud_glass(rect: Rect2, radius := 32) -> void:
	draw_rounded(Rect2(rect.position + Vector2(0, 7), rect.size), radius, Color("00113238"))
	draw_frame(rect, radius, Color("10294ff7"), Color("82bcf64f"), 1)

func _hud_side_panel() -> void:
	var saved := _draw_offset
	draw_set_transform(Vector2(_side_cloud_anchor_x, 0.0))
	NueesScenery.draw_side_panel_clouds(self, screen_margin(), side_cloud_layers, _side_cloud_alpha)
	draw_set_transform(saved)

func _hud_close(rect: Rect2, action := "back") -> void:
	_hud_card(rect, action, false, false, false, roundi(rect.size.x * 0.5))
	var c := rect.get_center()
	_symbol("fermer", c.x - 16, c.y - 16, 32)

func _hud_wallet(rect: Rect2, amount: int) -> void:
	draw_rounded(rect, 28, Color("061b3f"))
	draw_coin(rect.position + Vector2(28, rect.size.y * 0.5), 30)
	draw_label(format_money(amount), rect.position.x + 50, rect.get_center().y, 26, HUD_GOLD, true, rect.size.x - 60)

func _hud_orbit(center: Vector2, width: float, height: float) -> void:
	if _draw_alpha <= 0.004:
		return
	for i in 5:
		draw_circle(center, width * (0.5 - i * 0.065), _alpha(Color("308fd4", 0.035)), true, -1, true)
	local_draw_transform(center, -0.26, Vector2(1, height / width))
	draw_arc(Vector2.ZERO, width * 0.5, 0, TAU, 96, _alpha(Color("6597d58a")), 2, true)
	local_draw_transform(center, 0.26, Vector2(1, height / width))
	draw_arc(Vector2.ZERO, width * 0.5, 0, TAU, 96, _alpha(Color("73b5e87d")), 1.5, true)
	local_draw_transform(Vector2.ZERO)
	for offset in [Vector2(-0.45, -0.25), Vector2(0.43, 0.25), Vector2(0.3, -0.45)]:
		draw_circle(center + offset * Vector2(width, height), 3.5, _alpha(HUD_SKY), true, -1, true)

func _hud_wrap(value: String, origin: Vector2, width: float, px := 24, ink := HUD_MUTED, max_lines := 0) -> float:
	var lines: Array[String] = []
	var line := ""
	for word in value.split(" ", false):
		var next := word if line.is_empty() else line + " " + word
		if not line.is_empty() and HUD_FONT.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
			lines.append(line)
			line = word
		else:
			line = next
	if not line.is_empty():
		lines.append(line)
	var y := origin.y
	for i in lines.size():
		if max_lines > 0 and i >= max_lines:
			break
		draw_text_at(lines[i], origin.x, y + px, px, ink, width)
		y += px + 8
	return y

func _hud_section(title: String, x: float, y: float, width: float) -> void:
	draw_text_at(title, x, y, 25, HUD_SKY, width)
	var span := HUD_FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x
	draw_line(Vector2(x + span + 16, y - 9), Vector2(x + width, y - 9), _alpha(HUD_LINE), 1, true)

func _hud_balance(amount: int, divider := true) -> void:
	draw_coin(Vector2(56, 61), 42)
	var balance := format_money(amount)
	var ink := Color("ffacaf") if amount < 0 else HUD_GOLD
	draw_text_at(balance, 86, 72, 36, ink, 151)
	var width := HUD_FONT.get_string_size(balance, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x
	draw_text_at("or", minf(245, 94 + width), 71, 23, ink)
	if divider:
		draw_rect(Rect2(284, 43, 1, 36), _alpha(HUD_LINE))

func _hud_nav(rect: Rect2, action: String, symbol: String, caption: String, enabled := true) -> void:
	if enabled and hover == action:
		draw_rounded(rect, HudLayout.NAV_RADIUS, Color("2b5687a3"))
	var c := rect.get_center()
	if caption.is_empty():
		_symbol(symbol, c.x - 18, c.y - 18, 36, 36, 1.0 if enabled else 0.45)
	else:
		if action == "city" and not enabled:
			draw_glyph("lock", Vector2(rect.position.x + 30, c.y), 0.8)
		else:
			_symbol(symbol, rect.position.x + 12, c.y - 18, 36, 36, 1.0 if enabled else 0.45)
		draw_label(caption, rect.position.x + 58, c.y, 23, HUD_INK if enabled else HUD_MUTED, true, rect.size.x - 65)
