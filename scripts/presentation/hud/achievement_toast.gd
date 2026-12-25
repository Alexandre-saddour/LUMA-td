class_name AchievementToast
extends HudCanvas
## Bannière animée affichée au déblocage d’un succès, au-dessus de tous les écrans.
## Indépendante de la pause et de la vitesse de simulation ; n’intercepte jamais les clics.

const DISPLAY_DURATION := 4.2
const QUEUED_DURATION := 3.1
const ENTER_TIME := 0.46
const EXIT_TIME := 0.42
const CARD_SIZE := Vector2(640.0, 108.0)
const TOP_Y := 104.0

var _session: GameSession
var _source: Achievements
var _queue: Array[String] = []
var _current := ""
var _elapsed := 0.0
var _duration := DISPLAY_DURATION

var active: bool:
	get:
		return not _current.is_empty()

var current_id: String:
	get:
		return _current

var queued_count: int:
	get:
		return _queue.size()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	visible = false

func bind(session: GameSession) -> void:
	if _source and _source != session.achievements and _source.unlocked.is_connected(_on_unlocked):
		_source.unlocked.disconnect(_on_unlocked)
		clear()
	_session = session
	_source = session.achievements
	if _source and not _source.unlocked.is_connected(_on_unlocked):
		_source.unlocked.connect(_on_unlocked)

func clear() -> void:
	_queue.clear()
	_current = ""
	_elapsed = 0.0
	visible = false
	queue_redraw()

func _on_unlocked(id: String) -> void:
	if id == _current or id in _queue or not Achievements.CATALOG.has(id):
		return
	_queue.append(id)
	if _current.is_empty():
		_next()
	else:
		# Accélérer légèrement le défilement lorsque plusieurs succès s’enchaînent.
		_duration = minf(_duration, maxf(QUEUED_DURATION, _elapsed + EXIT_TIME + 0.35))

func _next() -> void:
	if _queue.is_empty():
		_current = ""
		_elapsed = 0.0
		visible = false
		queue_redraw()
		return
	_current = _queue.pop_front()
	_elapsed = 0.0
	_duration = QUEUED_DURATION if not _queue.is_empty() else DISPLAY_DURATION
	visible = true
	queue_redraw()

func advance(dt: float) -> void:
	if _current.is_empty():
		if not _queue.is_empty():
			_next()
		return
	_elapsed += minf(dt, 0.05)
	if _elapsed >= _duration:
		_next()
		return
	queue_redraw()

func _exit_tree() -> void:
	if _source and _source.unlocked.is_connected(_on_unlocked):
		_source.unlocked.disconnect(_on_unlocked)

func _draw() -> void:
	if _current.is_empty() or not _session:
		return
	var info := _session.achievements.entry(_current)
	if info.is_empty():
		return
	var enter_t := clampf(_elapsed / ENTER_TIME, 0.0, 1.0)
	var exit_t := clampf((_elapsed - (_duration - EXIT_TIME)) / EXIT_TIME, 0.0, 1.0)
	var slide := NueesScenery.spring(enter_t)
	var fade := smoothstep(0.0, 0.45, enter_t) * (1.0 - smoothstep(0.0, 1.0, exit_t))
	if fade <= 0.004:
		return
	var offset_y := -48.0 * (1.0 - slide) - 28.0 * NueesScenery.ease_in_out(exit_t)
	var margin := screen_margin()
	move_draw(Vector2(0.0, -margin.y + offset_y))
	_draw_alpha = fade

	var tier: String = info.tier
	var style := AchievementBadge.style_for(tier, true)
	var accent: Color = style.accent
	var rim: Color = style.rim
	var side_open := MenuNavigation.backdrop(_session.flow) in HudLayout.SIDE_MENUS
	var center_x := 640.0 if side_open else 960.0
	var card := Rect2(center_x - CARD_SIZE.x * 0.5, TOP_Y, CARD_SIZE.x, CARD_SIZE.y)

	# Ombre douce et halo extérieur
	draw_rounded(Rect2(card.position + Vector2(0, 10), card.size), 26, Color("020e2885"), 0, false)
	draw_rounded(card.grow(3.0), 27, Color(accent.r, accent.g, accent.b, 0.18), 0, false)
	# Fond vitré nuit + bordure lumineuse du palier
	draw_rounded(card, 24, Color("0a1e42f2"), 0, false)
	draw_rounded(card, 24, Color(accent.r, accent.g, accent.b, 0.88), 2, false)

	# Balayage lumineux diagonal à l’apparition
	var sweep := clampf((_elapsed - 0.18) / 0.85, 0.0, 1.0)
	if sweep > 0.0 and sweep < 1.0:
		var sx := lerpf(card.position.x - 40.0, card.end.x + 40.0, sweep)
		var glint := sin(PI * sweep) * 0.16 * fade
		var band := PackedVector2Array([
			Vector2(clampf(sx - 34.0, card.position.x + 12.0, card.end.x - 12.0), card.position.y + 4.0),
			Vector2(clampf(sx + 26.0, card.position.x + 12.0, card.end.x - 12.0), card.position.y + 4.0),
			Vector2(clampf(sx - 6.0, card.position.x + 12.0, card.end.x - 12.0), card.end.y - 4.0),
			Vector2(clampf(sx - 66.0, card.position.x + 12.0, card.end.x - 12.0), card.end.y - 4.0),
		])
		draw_colored_polygon(band, Color(rim.r, rim.g, rim.b, glint))

	# Médaille animée + onde d’éclat + étoiles scintillantes
	var medal_center := Vector2(card.position.x + 62.0, card.get_center().y)
	var pop := lerpf(0.62, 1.0, slide)
	var pulse := 0.5 + 0.5 * sin(_elapsed * 4.5)
	if enter_t < 1.0:
		var ring_r := 34.0 * lerpf(0.9, 1.65, enter_t)
		draw_arc(medal_center, ring_r, 0.0, TAU, 36, Color(rim.r, rim.g, rim.b, (1.0 - enter_t) * 0.65 * fade), 2.5, true)
	AchievementBadge.draw_medallion(self, medal_center, 33.0 * pop, info.category, tier, true, false, fade, pulse)
	for i in 5:
		var angle := i * TAU / 5.0 - 0.4 + _elapsed * 0.25
		var dist := 38.0 + 10.0 * clampf(_elapsed * 2.0, 0.0, 1.0)
		var star_t := clampf(1.0 - _elapsed / 1.4, 0.28, 1.0)
		var glint_r := (5.5 + 2.5 * sin(_elapsed * 6.0 + i * 1.4)) * star_t
		NueesScenery.draw_star_gleam(self, medal_center + Vector2.from_angle(angle) * dist,
				glint_r, Color(rim.r, rim.g, rim.b, 0.85 * fade))

	# En-tête : étiquette + palier + compteur global
	var text_x := card.position.x + 114.0
	var header_text := "SUCCÈS SECRET DÉBLOQUÉ" if info.hidden else "SUCCÈS DÉBLOQUÉ"
	draw_label(header_text, text_x, card.position.y + 24.0, 16, accent, true, 300.0)

	# Pilule de palier + compteur X / 72 alignés à droite
	var count_str := "%d / %d" % [_session.achievements.unlocked_count(), _session.achievements.total_count()]
	var tier_pill := Rect2(card.end.x - 196.0, card.position.y + 12.0, 86.0, 24.0)
	draw_rounded(tier_pill, 12, Color(accent.r, accent.g, accent.b, 0.20), 0, false)
	draw_rounded(tier_pill, 12, Color(accent.r, accent.g, accent.b, 0.55), 1, false)
	draw_label(AchievementBadge.tier_label(tier), tier_pill.get_center().x, tier_pill.get_center().y, 13, rim)
	draw_label(count_str, card.end.x - 58.0, card.position.y + 24.0, 16, HUD_MUTED, false, 88.0)

	# Titre et description
	draw_label(info.name, text_x, card.position.y + 55.0, 26, HUD_INK, true, card.size.x - 138.0)
	draw_label(info.desc, text_x, card.position.y + 84.0, 18, HUD_MUTED, true, card.size.x - 138.0)

	# Barre fine de durée restante en bas
	var life_ratio := 1.0 - clampf(_elapsed / _duration, 0.0, 1.0)
	var bar_w := (card.size.x - 48.0) * life_ratio
	if bar_w > 2.0:
		draw_rounded(Rect2(card.position.x + 24.0, card.end.y - 5.0, bar_w, 3.0), 2, Color(accent.r, accent.g, accent.b, 0.72), 0, false)

	_draw_alpha = 1.0
	move_draw(Vector2.ZERO)
