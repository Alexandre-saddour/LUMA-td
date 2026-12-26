class_name AchievementsPanel
extends HudCanvas
## Écran plein cadre des succès : synthèse, filtres par catégorie et état, grille défilante.

const Medal := preload("../vfx/succes/medal.gd")
const AA := preload("../vfx/succes/contour.gd")
const REPLAY := "ach_replay_"
const REPLAY_AREA := Rect2(10, 8, 112, 158)
const SKY := preload("res://assets/ciel.webp")
const STARS := preload("res://assets/etoiles.webp")

const RETURN_BTN := Rect2(1622, 35, 222, 74)
const SUMMARY_BOX := Rect2(540, 28, 1044, 86)
const TABS_ROW := Rect2(76, 136, 1428, 56)
const FILTER_ROW := Rect2(1524, 136, 320, 56)
const GRID_AREA := Rect2(76, 218, 1740, 750)
const CLIP_PAD := 6.0
const SCROLLBAR := Rect2(1830, 218, 16, 750)

const COLUMNS := 2
const COL_GAP := 24.0
const ROW_HEIGHT := 174.0
const ROW_GAP := 18.0
const ROW_STRIDE := ROW_HEIGHT + ROW_GAP
const CARD_WIDTH := (GRID_AREA.size.x - COL_GAP) / COLUMNS

const CATEGORY_ORDER := ["tous", "campagne", "combat", "arsenal", "archipel", "science", "collection"]
const CATEGORY_SHORT := {
	"tous": "Tous",
	"campagne": "Campagne",
	"combat": "Combat",
	"arsenal": "Arsenal",
	"archipel": "Archipel",
	"science": "Science",
	"collection": "Collection",
}
const MODULE_SUCCESSES := [
	"tour_elite", "usine_maximale", "savant_citadelle", "premiere_etude", "toutes_etudes",
	"premier_module", "vingt_modules", "tous_modules", "sur_mesure",
]
const FILTERS := ["all", "unlocked", "locked"]
const FILTER_LABELS := {"all": "Tous", "unlocked": "Obtenus", "locked": "À faire"}

var category := "tous"
var filter_mode := "all"

var _presenting := false
var _session: GameSession
var _areas: Dictionary = {}
var _clip: Control
var _list: HudCanvas
var _items: Array[String] = []
var _scroll := 0.0
var _target_scroll := 0.0
var _max_scroll := 0.0

func _ready() -> void:
	set_process(false)
	_clip = Control.new()
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.clip_contents = true
	_clip.position = GRID_AREA.position - Vector2(CLIP_PAD, CLIP_PAD)
	_clip.size = GRID_AREA.size + Vector2(CLIP_PAD * 2.0, CLIP_PAD * 2.0)
	add_child(_clip)
	_list = HudCanvas.new()
	_list.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.position = Vector2.ZERO
	_list.size = _clip.size
	_list.draw.connect(_draw_cards)
	_clip.add_child(_list)

func setup(session: GameSession, layout: HudLayout, theme: GameSkin) -> void:
	_session = session
	skin = theme
	_list.skin = theme
	_areas = layout.menu_buttons("achievements")
	_rebuild()

func refresh(target: String, presenting := false) -> void:
	_presenting = presenting
	hover = target
	_list.hover = target
	if _session:
		_rebuild(false)
	queue_redraw()
	_list.queue_redraw()

func navigation() -> Array:
	return [CATEGORY_ORDER.find(category), FILTERS.find(filter_mode)]

func select_category(cat: String) -> void:
	if cat not in CATEGORY_ORDER or cat == category:
		return
	category = cat
	_scroll = 0.0
	_target_scroll = 0.0
	set_process(false)
	_rebuild()

func step_category(step: int) -> void:
	var idx := CATEGORY_ORDER.find(category)
	select_category(CATEGORY_ORDER[posmod(idx + step, CATEGORY_ORDER.size())])

func select_filter(mode: String) -> void:
	if mode not in FILTERS or mode == filter_mode:
		return
	filter_mode = mode
	_scroll = 0.0
	_target_scroll = 0.0
	set_process(false)
	_rebuild()

func cycle_filter() -> void:
	var idx := FILTERS.find(filter_mode)
	select_filter(FILTERS[(idx + 1) % FILTERS.size()])

func _rebuild(redraw := true) -> void:
	_items.clear()
	if not _session:
		return
	var a := _session.achievements
	var source: Array[String] = []
	if category == "tous":
		for id in Achievements.CATALOG:
			source.append(id)
	else:
		source = a.by_category(category)
	for id in source:
		var done := a.is_unlocked(id)
		if filter_mode == "unlocked" and not done:
			continue
		if filter_mode == "locked" and done:
			continue
		_items.append(id)
	var rows := ceili(float(_items.size()) / COLUMNS)
	var content_height := maxi(0.0, rows * ROW_STRIDE - ROW_GAP)
	_max_scroll = maxf(0.0, content_height - GRID_AREA.size.y)
	_scroll = clampf(_scroll, 0.0, _max_scroll)
	_target_scroll = clampf(_target_scroll, 0.0, _max_scroll)
	_arrange()
	if redraw:
		queue_redraw()
		_list.queue_redraw()

func _arrange() -> void:
	_areas.clear()
	_areas.close = RETURN_BTN
	var tab_gap := 10.0
	var tab_w := (TABS_ROW.size.x - tab_gap * (CATEGORY_ORDER.size() - 1)) / CATEGORY_ORDER.size()
	for i in CATEGORY_ORDER.size():
		var cat: String = CATEGORY_ORDER[i]
		_areas["cat_" + cat] = Rect2(TABS_ROW.position.x + i * (tab_w + tab_gap), TABS_ROW.position.y, tab_w, TABS_ROW.size.y)
	var seg_w := (FILTER_ROW.size.x - 12.0) / FILTERS.size()
	for i in FILTERS.size():
		_areas["filter_" + FILTERS[i]] = Rect2(FILTER_ROW.position.x + 6.0 + i * seg_w, FILTER_ROW.position.y + 6.0, seg_w, FILTER_ROW.size.y - 12.0)
	if _max_scroll > 0.0:
		_areas.ach_scroll = SCROLLBAR.grow_individual(10.0, 0.0, 10.0, 0.0)

func hit(point: Vector2) -> String:
	# La position de la médaille suit le défilement réel, y compris pendant
	# l'inertie. La zone rognée en haut et en bas ignore toujours les clics.
	if GRID_AREA.has_point(point):
		var local := point - GRID_AREA.position + Vector2(0, _scroll)
		var col := floori(local.x / (CARD_WIDTH + COL_GAP))
		var row := floori(local.y / ROW_STRIDE)
		var index := row * COLUMNS + col
		if index < _items.size() and _session.achievements.is_unlocked(_items[index]):
			var origin := Vector2(col * (CARD_WIDTH + COL_GAP), row * ROW_STRIDE)
			if REPLAY_AREA.has_point(local - origin):
				return REPLAY + _items[index]
	for action in _areas:
		if _areas[action].grow(3.0).has_point(point):
			return "back" if action == "close" else action
	return ""

func activate(id: String) -> bool:
	if id.begins_with("cat_"):
		select_category(id.trim_prefix("cat_"))
		return true
	if id.begins_with("filter_"):
		select_filter(id.trim_prefix("filter_"))
		return true
	return false

func key_action(key: int, shift: bool) -> String:
	match key:
		KEY_ESCAPE, KEY_P, KEY_H: return "back"
		KEY_LEFT: step_category(-1)
		KEY_RIGHT: step_category(1)
		KEY_TAB: step_category(-1 if shift else 1)
		KEY_UP: scroll(-ROW_STRIDE)
		KEY_DOWN: scroll(ROW_STRIDE)
		KEY_PAGEUP: scroll(-GRID_AREA.size.y * 0.85)
		KEY_PAGEDOWN: scroll(GRID_AREA.size.y * 0.85)
		KEY_HOME: scroll_to(0.0)
		KEY_END: scroll_to(_max_scroll)
		KEY_S: cycle_filter()
		_ when key >= KEY_1 and key <= KEY_7:
			select_category(CATEGORY_ORDER[key - KEY_1])
		_ when key >= KEY_KP_1 and key <= KEY_KP_7:
			select_category(CATEGORY_ORDER[key - KEY_KP_1])
	return ""

# --- Défilement fluide (molette, trackpad, glisser tactile, barre latérale) ---

func can_drag(point: Vector2) -> bool:
	return _max_scroll > 0.0 and (GRID_AREA.has_point(point) or SCROLLBAR.grow_individual(12.0, 4.0, 12.0, 4.0).has_point(point))

func is_scrollbar(point: Vector2) -> bool:
	return _max_scroll > 0.0 and SCROLLBAR.grow_individual(12.0, 4.0, 12.0, 4.0).has_point(point)

func _thumb() -> Rect2:
	var content_h := _max_scroll + GRID_AREA.size.y
	var ratio := clampf(GRID_AREA.size.y / maxf(1.0, content_h), 0.12, 1.0)
	var thumb_h := SCROLLBAR.size.y * ratio
	var travel := SCROLLBAR.size.y - thumb_h
	var frac := _scroll / _max_scroll if _max_scroll > 0.0 else 0.0
	return Rect2(SCROLLBAR.position.x, SCROLLBAR.position.y + travel * frac, SCROLLBAR.size.x, thumb_h)

func begin_drag(point: Vector2) -> float:
	set_process(false)
	if is_scrollbar(point):
		var thumb := _thumb()
		if point.y < thumb.position.y or point.y > thumb.end.y:
			var frac := clampf((point.y - SCROLLBAR.position.y - thumb.size.y * 0.5) / maxf(1.0, SCROLLBAR.size.y - thumb.size.y), 0.0, 1.0)
			_set_scroll(frac * _max_scroll)
	return _scroll

func drag(origin: float, delta_y: float, scrollbar: bool) -> void:
	if _max_scroll <= 0.0:
		return
	if scrollbar:
		var thumb := _thumb()
		var travel := maxf(1.0, SCROLLBAR.size.y - thumb.size.y)
		_set_scroll(origin + delta_y * _max_scroll / travel)
	else:
		_set_scroll(origin - delta_y)

func pan(delta_y: float) -> void:
	if _max_scroll <= 0.0:
		return
	_set_scroll(_scroll + delta_y)

func scroll(delta_y: float) -> void:
	scroll_to(_target_scroll + delta_y)

func scroll_to(dest: float) -> void:
	_target_scroll = clampf(dest, 0.0, _max_scroll)
	set_process(absf(_target_scroll - _scroll) > 0.5)
	if not is_processing():
		_set_scroll(_target_scroll)

func stop_scroll() -> void:
	set_process(false)
	_set_scroll(_target_scroll)

func _set_scroll(value: float) -> void:
	var clamped := clampf(value, 0.0, _max_scroll)
	if not is_equal_approx(clamped, _scroll):
		_scroll = clamped
		_target_scroll = clamped if not is_processing() else _target_scroll
		queue_redraw()
		_list.queue_redraw()

func _process(delta: float) -> void:
	var next := lerpf(_scroll, _target_scroll, 1.0 - exp(-20.0 * minf(delta, 0.03)))
	if absf(next - _target_scroll) < 0.5:
		_scroll = _target_scroll
		set_process(false)
	else:
		_scroll = next
	queue_redraw()
	_list.queue_redraw()

# --- Dessin principal ---

func _draw() -> void:
	if not _session:
		return
	var area := screen_area()
	draw_screen_cover(SKY, area)
	draw_screen_cover(STARS, area)
	draw_rect(area, Color(NAVY, 0.72))
	_hud_fades(false)

	var a := _session.achievements
	var done := a.unlocked_count()
	var total := a.total_count()
	var pct := floori(100.0 * done / maxf(1.0, float(total)))

	# Emblème et titre à gauche
	AchievementBadge.draw_medallion(self, Vector2(114, 71), 34.0, "campagne", "or", true, false, 1.0, 0.4)
	draw_label("Succès", 168, 52, 46, PAPER, true, 320.0)
	draw_label("%d / %d débloqués   ·   %d %%" % [done, total, pct], 170, 96, 24, CYAN, true, 350.0)

	# Bandeau de synthèse : barre globale + décompte par palier
	if not _presenting:
		_draw_summary(a, done, total)

	# Bouton Retour (identique à l’atlas)
	draw_pill(RETURN_BTN, 37, "dark", hover == "back")
	_symbol("retour", RETURN_BTN.position.x + 18, RETURN_BTN.position.y + 16, 42)
	draw_label("Retour", RETURN_BTN.position.x + 130, RETURN_BTN.get_center().y + 1, 33)

	# Onglets de catégories
	_draw_tabs(a)

	# Sélecteur de filtre (Tous / Obtenus / À faire)
	_draw_filters()

	# Barre de défilement si nécessaire
	if _max_scroll > 0.0:
		draw_rounded(SCROLLBAR, 8, Color("06193b"))
		draw_rounded(SCROLLBAR, 8, EDGE, 1)
		var thumb := _thumb()
		var lit := hover == "ach_scroll"
		draw_rounded(thumb, 8, CYAN if lit else Color("3b7ab8"))

	# Pied de page : raccourcis et compteur filtré
	draw_label("← → Catégories   •   ↑ ↓ / Molette Parcourir   •   S Filtre   •   Échap Retour",
			960, 1034, 21, Color(HUD_MUTED, 0.72))
	var shown := "%d succès affiché%s" % [_items.size(), "s" if _items.size() > 1 else ""]
	draw_text_at(shown, 1844, 1041, 21, HUD_SKY, 260.0, HORIZONTAL_ALIGNMENT_RIGHT)

func _draw_summary(a: Achievements, done: int, total: int) -> void:
	draw_frame(SUMMARY_BOX, 22, Color("0b2349e8"), Color("2f649a"), 2)
	# Barre globale à gauche
	var bar_x := SUMMARY_BOX.position.x + 28.0
	draw_label("Progression globale", bar_x, SUMMARY_BOX.position.y + 26.0, 20, HUD_MUTED, true)
	draw_text_at("%d / %d" % [done, total], bar_x + 446.0, SUMMARY_BOX.position.y + 33.0, 20, HUD_GOLD, 120.0, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_meter(Rect2(bar_x, SUMMARY_BOX.position.y + 48.0, 446.0, 14.0), float(done) / maxf(1.0, float(total)), HUD_GOLD if done == total else CYAN)

	# Séparateur vertical
	var sep_x := SUMMARY_BOX.position.x + 506.0
	draw_rect(Rect2(sep_x, SUMMARY_BOX.position.y + 18.0, 1.0, SUMMARY_BOX.size.y - 36.0), HUD_LINE)

	# Décompte par palier (Bronze / Argent / Or)
	var counts := {"bronze": [0, 0], "argent": [0, 0], "or": [0, 0]}
	for id in Achievements.CATALOG:
		var t: String = Achievements.CATALOG[id].tier
		counts[t][1] += 1
		if a.is_unlocked(id):
			counts[t][0] += 1
	var tier_x := sep_x + 34.0
	var tier_step := 168.0
	for i in Achievements.TIERS.size():
		var t: String = Achievements.TIERS[i]
		var cx := tier_x + i * tier_step
		var cy := SUMMARY_BOX.get_center().y
		var accent := AchievementBadge.tier_accent(t)
		AchievementBadge.draw_medallion(self, Vector2(cx + 22.0, cy), 20.0, "campagne", t, counts[t][0] > 0)
		draw_label(AchievementBadge.tier_label(t), cx + 52.0, cy - 13.0, 15, accent, true, 100.0)
		draw_label("%d / %d" % [counts[t][0], counts[t][1]], cx + 52.0, cy + 13.0, 21, PAPER, true, 100.0)

func _draw_tabs(a: Achievements) -> void:
	for cat: String in CATEGORY_ORDER:
		var action := "cat_" + cat
		var rect: Rect2 = _areas[action]
		var selected := cat == category
		var counts := {"unlocked": a.unlocked_count(), "total": a.total_count()} if cat == "tous" else a.category_counts(cat)
		var complete: bool = counts.total > 0 and counts.unlocked == counts.total
		draw_pill(rect, 18, "selected" if selected else "card", hover == action)
		var c := rect.get_center()
		draw_label(CATEGORY_SHORT[cat], c.x, c.y - 10.0, 20, CYAN if selected else PAPER, false, rect.size.x - 16.0)
		var sub := "%d / %d" % [counts.unlocked, counts.total]
		draw_label(sub, c.x, c.y + 14.0, 16, HUD_GOLD if complete else (PAPER if selected else HUD_MUTED), false, rect.size.x - 16.0)

func _draw_filters() -> void:
	draw_frame(FILTER_ROW, 18, Color("091e42"), EDGE, 2)
	for mode: String in FILTERS:
		var action := "filter_" + mode
		var rect: Rect2 = _areas[action]
		var selected := mode == filter_mode
		if selected:
			draw_rounded(rect, 13, Color("135586"))
			draw_rounded(rect, 13, CYAN, 2)
		elif hover == action:
			draw_rounded(rect, 13, Color("1b3c6a"))
		draw_label(FILTER_LABELS[mode], rect.get_center().x, rect.get_center().y + 1.0, 19, CYAN if selected else PALE, false, rect.size.x - 8.0)

# --- Dessin des cartes dans le conteneur découpé ---

func _draw_cards() -> void:
	if not _session:
		return
	if _items.is_empty():
		var msg := "Tous les succès de cette catégorie sont débloqués !" if filter_mode == "locked" \
			else "Aucun succès débloqué dans cette catégorie pour le moment."
		var c := GRID_AREA.size * 0.5
		NueesScenery.draw_star_gleam(_list, c - Vector2(0, 44), 26.0, HUD_GOLD if filter_mode == "locked" else HUD_SKY)
		_list.draw_label(msg, c.x, c.y + 18.0, 28, HUD_GOLD if filter_mode == "locked" else PALE, false, 1100.0)
		return
	var a := _session.achievements
	var first_row := maxi(0, floori(_scroll / ROW_STRIDE))
	var last_row := mini(ceili(float(_items.size()) / COLUMNS) - 1, ceili((_scroll + GRID_AREA.size.y) / ROW_STRIDE))
	for row in range(first_row, last_row + 1):
		for col in COLUMNS:
			var idx := row * COLUMNS + col
			if idx >= _items.size():
				break
			var x := CLIP_PAD + col * (CARD_WIDTH + COL_GAP)
			var y := CLIP_PAD + row * ROW_STRIDE - _scroll
			_draw_card(Rect2(x, y, CARD_WIDTH, ROW_HEIGHT), _items[idx], a)

func _draw_card(rect: Rect2, id: String, a: Achievements) -> void:
	var info := a.entry(id)
	var unlocked := a.is_unlocked(id)
	var hidden := bool(info.hidden) or (not _session.city.modules_revealed and id in MODULE_SUCCESSES)
	var secret_locked := not unlocked and hidden
	var tier: String = info.tier
	var style := AchievementBadge.style_for(tier, unlocked)
	var accent: Color = style.accent
	var rim: Color = style.rim

	# Fond de carte selon état (débloqué / verrouillé / secret)
	if unlocked:
		_list.draw_rounded(Rect2(rect.position + Vector2(0, 5), rect.size), 22, Color("020f2a55"))
		_list.draw_frame(rect, 22, Color("103360"), Color(accent.r, accent.g, accent.b, 0.78), 2)
	elif secret_locked:
		_list.draw_frame(rect, 22, Color("091c3d"), Color("384e7d"), 2)
	else:
		_list.draw_frame(rect, 22, Color("0b2449"), Color("234d7e"), 2)

	# Médaille de gauche
	var medal_center := Vector2(rect.position.x + 68.0, rect.get_center().y)
	if unlocked:
		var lit := hover == REPLAY + id
		medal_center.y -= 16.
		Medal.draw(_list, id, medal_center, 45. if lit else 41., 1.)
		var button := Rect2(medal_center + Vector2(-47, 57), Vector2(94, 31))
		_list.draw_rounded(button, 15, accent if lit else Color(NAVY, .94))
		_list.draw_rounded(button, 15, Color(accent, .85), 1)
		var ink := NAVY if lit else rim
		var p := button.get_center() - Vector2(30, 0)
		AA.solid(_list, PackedVector2Array([p + Vector2(-4, -6), p + Vector2(6, 0), p + Vector2(-4, 6)]), ink)
		_list.draw_label("Revoir", p.x + 39, p.y, 17, ink)
	else:
		AchievementBadge.draw_medallion(_list, medal_center, 40., info.category, tier, false, secret_locked, .78)
	if not unlocked and not secret_locked:
		var badge := medal_center + Vector2(28.0, 28.0)
		_list.draw_circle(badge, 14.0, Color("11294f"), true, -1, true)
		_list.draw_glyph("lock", badge, 0.45)

	# Zone de texte
	var tx := rect.position.x + 128.0
	var right := rect.end.x - 22.0
	var max_w := right - tx

	# Pilule de palier alignée en haut à droite
	var tier_pill := Rect2(right - 92.0, rect.position.y + 18.0, 92.0, 26.0)
	var pill_color := accent if unlocked else Color(AchievementBadge.tier_accent(tier), 0.42)
	_list.draw_rounded(tier_pill, 13, Color(pill_color.r, pill_color.g, pill_color.b, 0.18))
	_list.draw_rounded(tier_pill, 13, Color(pill_color.r, pill_color.g, pill_color.b, 0.55), 1)
	_list.draw_label(AchievementBadge.tier_label(tier), tier_pill.get_center().x, tier_pill.get_center().y, 13, rim if unlocked else PALE)

	var title_limit := max_w - 104.0
	if hidden:
		var secret_pill := Rect2(tier_pill.position.x - 84.0, rect.position.y + 18.0, 76.0, 26.0)
		var sec_col := HUD_SKY if unlocked else Color("7c8ec4")
		_list.draw_rounded(secret_pill, 13, Color(sec_col.r, sec_col.g, sec_col.b, 0.16))
		_list.draw_label("SECRET", secret_pill.get_center().x, secret_pill.get_center().y, 12, sec_col)
		title_limit -= 86.0

	# Titre + description (masqués si succès secret encore verrouillé)
	var title: String = "Succès secret" if secret_locked else info.name
	var desc: String = "Débloque ce succès pour découvrir son intitulé et sa condition." if secret_locked else info.desc
	_list.draw_label(title, tx, rect.position.y + 32.0, 26, HUD_INK if unlocked else PALE, true, title_limit)
	_list._hud_wrap(desc, Vector2(tx, rect.position.y + 56.0), max_w, 20, HUD_MUTED if unlocked else Color(HUD_MUTED, 0.74), 2)

	# Pied de carte : barre de progression ou statut / date
	var foot_y := rect.end.y - 26.0
	var category_name: String = Achievements.CATEGORIES[info.category]
	if info.category == "science" and not _session.city.modules_revealed:
		category_name = "Science"
	var target := a.goal(id)
	if target > 1 and not secret_locked:
		var current := a.progress(id)
		var bar_w := max_w - 165.0
		var bar_color := accent if unlocked else HUD_SKY
		_list.draw_meter(Rect2(tx, foot_y - 5.0, bar_w, 10.0), a.progress_ratio(id), bar_color, Color("061836"))
		var count_txt := "%s / %s" % [_list.format_money(current), _list.format_money(target)]
		_list.draw_text_at(count_txt, right, foot_y + 7.0, 19, rim if unlocked else HUD_SKY, 155.0, HORIZONTAL_ALIGNMENT_RIGHT)
	elif unlocked:
		var ts := a.timestamp(id)
		var stamp := _format_date(ts) if ts > 0 else "Débloqué"
		_list.draw_label(stamp, tx, foot_y, 18, HUD_MINT, true, max_w - 130.0)
		_list.draw_text_at(category_name, right, foot_y + 6.0, 16, Color(HUD_MUTED, 0.72), 200.0, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		var status := "Secret  ·  Verrouillé" if secret_locked else "Verrouillé"
		_list.draw_label(status, tx, foot_y, 18, Color(HUD_MUTED, 0.56), true, 280.0)
		_list.draw_text_at(category_name, right, foot_y + 6.0, 16, Color(HUD_MUTED, 0.52), 200.0, HORIZONTAL_ALIGNMENT_RIGHT)

static func _format_date(unix_time: int) -> String:
	var dt := Time.get_datetime_dict_from_unix_time(unix_time)
	return "Débloqué le %02d/%02d/%04d" % [dt.day, dt.month, dt.year]
