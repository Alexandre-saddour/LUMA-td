extends HudCanvas
## Les transmissions suivent le temps de présentation, même pendant la pause du jeu.

# Temps et direction des trois détonations de story_explosion.wav.
const FLASHES := [
	{"at": 0.20, "x": 0.26, "strength": 0.62},
	{"at": 1.80, "x": 0.73, "strength": 0.80},
	{"at": 3.55, "x": 0.48, "strength": 1.00},
]
const FLASH_DURATION := 0.48
const HALO := preload("../vfx/pose/halo.tres")
const INLINE_ICONS := {
	"{usine}": preload("res://assets/recherche/hud/usine-icone.svg"),
}
const INTRO_RADIO := 5.2
const REBUILD_ARRIVAL := 2.2
const FIELD_ARRIVAL := 2.15
const INTRO_END := FIELD_ARRIVAL + GameHud.INTRO_HUD_DURATION
const FOCUS_DURATION := 0.85
const FOCUS_ZOOM := 1.55
const REPAIR := Rect2(600, 893, 720, 100)
const NIGHT := Color(0.51, 0.56, 0.76)

var transition: CanvasItem
var field_depth := 0.0
var arriving: bool:
	get:
		return _modal == "intro" and _line_index == _prologue_lines("intro").size()
var arrival_settle: float:
	get:
		return smoothstep(FIELD_ARRIVAL, FIELD_ARRIVAL + 0.35, _elapsed) if arriving else 0.0
var dialogue_visible: bool:
	get:
		return not _session.story_active and not _dialogue_id.is_empty()

var _session: GameSession
var _hud: GameHud
var _terrain: MapView
var _city: CityView
var _audio: Node
var _modal := ""
var _elapsed := 0.0
var _focus_elapsed := 0.0
var _line_index := -1
var _pressed := ""
var _restored := false
var _repair_center := Vector2.ZERO
var _repair_zoom := 1.0
var _field_end := Transform2D.IDENTITY
var _slots: Array[Dictionary] = []
var _dialogue_id := ""
var _dialogue_line := 0
var _dialogue_elapsed := 0.0
var _focus_site := ""
var _focus_from_center := Vector2.ZERO
var _focus_from_zoom := 1.0
var _focus_restore := false

func _init(session: GameSession, hud: GameHud, terrain: MapView, audio: Node) -> void:
	_session = session
	_hud = hud
	_terrain = terrain
	_city = hud.city
	_audio = audio
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 8
	hide()

func refresh(delta: float) -> void:
	if _modal != _session.modal:
		if _modal == "rebuild" and _city.carte.chantier:
			_city.carte.terminer_reparation()
		if arriving and not _slots.is_empty():
			_reset_arrival()
		if _modal in GameSession.STORY_MENUS and _session.skip_story:
			_audio.stop_story()
		_modal = _session.modal
		_elapsed = 0.0
		_focus_elapsed = 0.0
		_line_index = -1
		if _modal == "intro" and not _session.skip_story:
			_audio.play("story_explosion")
		_pressed = ""
		hover = ""
		_restored = false
		_city.carte.modulate = NIGHT if _modal == "rebuild" else Color.WHITE
	if not _session.story_active:
		_refresh_dialogue(delta)
		return
	_dialogue_id = ""
	_dialogue_line = 0
	_dialogue_elapsed = 0.0
	_clear_dialogue_focus(false)
	_sync_dialogue_visibility()
	visible = true
	# Pendant l’attaque, la piste continue aussi entre deux images espacées.
	_elapsed += delta if _modal == "intro" and _line_index == -1 else minf(delta, 0.1)
	if _line_index == -1:
		if _modal == "rebuild":
			_city.carte.placer(_city.carte.cadre.get_center(), lerpf(1.16, 1.0, smoothstep(0.0, REBUILD_ARRIVAL, _elapsed)))
		if _elapsed >= (INTRO_RADIO if _modal == "intro" else REBUILD_ARRIVAL):
			_next_line()
	elif _line_index < _lines().size():
		if _elapsed >= 1.6 + _lines()[_line_index].length() * 0.042:
			_next_line()
	elif arriving:
		_arrive()
	elif _modal == "rebuild":
		if not _session.services_unlocked and not is_equal_approx(_city.carte.zoom, 1.55):
			_focus_elapsed += minf(delta, 0.1)
			var progress := smoothstep(0.0, 1.1, _focus_elapsed)
			var centre := _city.carte.cadre.get_center().lerp(_city.carte.foyer(CityState.LIGHTHOUSE), progress)
			_city.carte.placer(centre, lerpf(1.0, 1.55, progress))
		if _session.services_unlocked:
			if not _restored:
				_restored = true
				_elapsed = 0.0
				_repair_center = _city.carte.centre
				_repair_zoom = _city.carte.zoom
			var approach := smoothstep(0.0, 0.44, _elapsed)
			var retreat := smoothstep(1.38, 1.8, _elapsed)
			var zoom := lerpf(lerpf(_repair_zoom, 1.92, approach), 1.55, retreat)
			var target := _city.carte.foyer(CityState.LIGHTHOUSE) - Vector2(0, 20 * (1.0 - retreat))
			_city.carte.placer(_repair_center.lerp(target, approach), zoom)
			_city.carte.modulate = NIGHT.lerp(Color.WHITE, smoothstep(0.90, 1.56, _elapsed))
			if _elapsed >= 1.8:
				_city.carte.modulate = Color.WHITE
				_session.finish_reconstruction()
				refresh(0.0)
				return
	queue_redraw()

func _prologue_lines(stage: String) -> PackedStringArray:
	return StoryCatalog.texts_for(StoryCatalog.PROLOGUE_INTRO if stage == "intro" else StoryCatalog.PROLOGUE_RETURN)

func _lines() -> PackedStringArray:
	return _prologue_lines(_modal)

func _dialogue_lines(id: String) -> Array:
	return StoryCatalog.lines_for(id, _session.city if _session else null)

func _context_ready(context: String) -> bool:
	match context:
		"map_intro":
			return _session.modal.is_empty() and _session.game and _session.game.state == "ready"
		"map_event":
			return _session.modal.is_empty() and _session.game and _session.game.ongoing
		"map_victory":
			return _session.modal == "won"
		"city":
			return _session.modal == "city" and not _city.carte.chantier
		"workshop":
			return _session.modal == "workshop"
	return false

func _ready_dialogue() -> String:
	if _session.story_active or not _session.dialogue_active:
		return ""
	if transition and transition.visible:
		return ""
	for id in _session.dialogue_queue:
		if _context_ready(StoryCatalog.context_for(id)):
			return id
	return ""

func _current_focus_site() -> String:
	if _dialogue_id.is_empty() or _session.modal != "city":
		return ""
	var lines := _dialogue_lines(_dialogue_id)
	if _dialogue_line < 0 or _dialogue_line >= lines.size():
		return ""
	return str(lines[_dialogue_line].get("focus", ""))

func _sync_dialogue_focus(starting := false) -> void:
	var next_site := _current_focus_site()
	if not next_site.is_empty() and next_site not in _city.carte.lieux:
		_city.actualiser()
	if next_site not in _city.carte.lieux:
		next_site = ""
	if starting:
		_focus_restore = not next_site.is_empty() and _dialogue_id == StoryCatalog.MODULES_BUILDINGS_UNLOCKED
		_focus_site = ""
	if next_site != _focus_site:
		_focus_site = next_site
		_focus_elapsed = 0.0
		_focus_from_center = _city.carte.centre
		_focus_from_zoom = _city.carte.zoom

func _clear_dialogue_focus(restore := true) -> void:
	if restore and _focus_restore and _session.modal == "city":
		if _session.city.islands.size() > 1:
			_city.carte.cadrer_ile("port")
		else:
			_city.carte.ensemble()
	_focus_site = ""
	_focus_elapsed = 0.0
	_focus_restore = false

func _refresh_dialogue(delta: float) -> void:
	var next_id := _ready_dialogue()
	if next_id != _dialogue_id:
		# Sur le plateau, le déclic annonce la transmission au premier affichage.
		# Les bilans, la ville et l’atelier gardent leur propre accompagnement.
		if _session.skip_story:
			_audio.stop_story()
		elif not next_id.is_empty() and _session.modal.is_empty():
			_audio.play("story_radio")
		if next_id.is_empty():
			_clear_dialogue_focus(true)
		_dialogue_id = next_id
		_dialogue_line = 0
		_dialogue_elapsed = 0.0
		_pressed = ""
		hover = ""
		if not _dialogue_id.is_empty():
			_sync_dialogue_focus(true)
	visible = not _dialogue_id.is_empty()
	_sync_dialogue_visibility()
	if not visible:
		return
	var step := minf(delta, 0.1)
	_dialogue_elapsed += step
	if not _focus_site.is_empty() and _session.modal == "city" and _focus_site in _city.carte.lieux:
		_focus_elapsed += step
		var progress := smoothstep(0.0, FOCUS_DURATION, _focus_elapsed)
		var target := _city.carte.foyer(_focus_site)
		_city.carte.placer(_focus_from_center.lerp(target, progress), lerpf(_focus_from_zoom, FOCUS_ZOOM, progress))
	var lines := _dialogue_lines(_dialogue_id)
	if _dialogue_line < lines.size():
		var text: String = lines[_dialogue_line].text
		if _dialogue_elapsed >= 1.6 + text.length() * 0.042:
			_advance_dialogue()
			return
	queue_redraw()

func _sync_dialogue_visibility() -> void:
	_hud.set_dialogue_visible(dialogue_visible)

func _advance_dialogue() -> void:
	var lines := _dialogue_lines(_dialogue_id)
	_dialogue_line += 1
	_dialogue_elapsed = 0.0
	if _dialogue_line >= lines.size():
		var finished_id := _dialogue_id
		_dialogue_id = ""
		_dialogue_line = 0
		_clear_dialogue_focus(true)
		_session.finish_dialogue(finished_id)
		refresh(0.0)
	else:
		_sync_dialogue_focus(false)
		queue_redraw()

func _next_line() -> void:
	_line_index += 1
	_elapsed = 0.0
	if _line_index < _lines().size():
		_audio.play("story_radio")
	elif _modal == "intro":
		_begin_arrival()

func resize_arrival() -> void:
	# La caméra vient de recalculer la destination pour la nouvelle fenêtre.
	_field_end = _terrain.transform

func _begin_arrival() -> void:
	resize_arrival()
	_slots.clear()
	var markers := _terrain.get_node("Socles").get_children()
	markers.sort_custom(func(a, b): return a.position.x < b.position.x)
	for slot in markers:
		_slots.append({"node": slot, "scale": slot.scale, "tint": slot.self_modulate})
	_arrive()

func _arrive() -> void:
	# Les rives occupent tout le cadre. Pendant l'approche, garder les voiliers
	# au niveau de l'horizon fixe et les bords du dessin hors champ.
	var travel := smoothstep(0.0, FIELD_ARRIVAL, _elapsed)
	var baie := _terrain.get_node_or_null("Decor/Verger") as CanvasItem
	var littoral := baie != null and baie.visible
	var factor := lerpf(0.90 if littoral else 0.62, 1.0, travel)
	var frame := _field_end.scaled(Vector2.ONE * factor)
	if littoral:
		frame.origin += Vector2(960, 184) * (1.0 - factor)
	else:
		frame.origin += HudLayout.REFERENCE_SIZE * 0.5 * (1.0 - factor)
		frame.origin += Vector2(116, 142) * (1.0 - travel)
	_terrain.transform = frame
	field_depth = 1.0 - travel
	var stagger := (FIELD_ARRIVAL - 1.18 - 0.42) / maxi(1, _slots.size() - 1)
	for i in _slots.size():
		var slot: Dictionary = _slots[i]
		var progress := clampf((_elapsed - 1.18 - i * stagger) / 0.42, 0.0, 1.0)
		slot.node.self_modulate = Color(slot.tint, slot.tint.a * smoothstep(0.0, 0.60, progress))
		var pop := 1.0 - pow(1.0 - progress, 3.0)
		slot.node.scale = slot.scale * lerpf(0.76, 1.0, pop)
	_hud.intro_arrival(maxf(0.0, _elapsed - FIELD_ARRIVAL))
	if _elapsed >= INTRO_END:
		_reset_arrival()
		_session.finish_intro()

func _reset_arrival() -> void:
	_terrain.transform = _field_end
	for slot in _slots:
		slot.node.scale = slot.scale
		slot.node.self_modulate = slot.tint
	_slots.clear()
	field_depth = 0.0
	_hud.intro_arrival(-1.0)

func _repair_ready() -> bool:
	return _modal == "rebuild" and _line_index == _prologue_lines("rebuild").size() and not _session.services_unlocked

func _repair_hit(point: Vector2) -> bool:
	return REPAIR.has_point(point - Vector2(0, screen_margin().y)) \
		or _city.carte.cible(point) == "lieu_" + CityState.LIGHTHOUSE

func _activate() -> void:
	if _repair_ready():
		if not _session.skip_story and _session.rebuild_lighthouse():
			_city.actualiser()
			_city.carte.animer_reparation(CityState.LIGHTHOUSE, true)
	elif _line_index >= 0 and _line_index < _lines().size() and _elapsed >= 0.25:
		_next_line()

func intercept(event: InputEvent) -> bool:
	if _session.story_active:
		if _modal != _session.modal:
			refresh(0.0)
		if event is InputEventKey and event.pressed and not event.echo:
			if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
				return true
			if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				_activate()
			elif event.keycode == KEY_M:
				_session.toggle_audio()
		elif event is InputEventMouseMotion:
			hover = "repair" if _repair_ready() and _repair_hit(event.position) else ""
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover else Input.CURSOR_ARROW)
		elif event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
			if event is InputEventScreenTouch and event.canceled:
				_pressed = ""
				return true
			var action := ""
			if _repair_ready():
				action = "repair" if _repair_hit(event.position) else ""
			elif _line_index >= 0 and _line_index < _lines().size():
				action = "advance"
			if event.pressed:
				_pressed = action
			elif action != "" and action == _pressed:
				_pressed = ""
				_activate()
			else:
				_pressed = ""
		return true
	var active_id := _ready_dialogue()
	if active_id.is_empty():
		return false
	if _dialogue_id != active_id:
		refresh(0.0)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
			return true
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			if _dialogue_elapsed >= 0.25:
				_advance_dialogue()
		elif event.keycode == KEY_ESCAPE:
			var skipped_id := _dialogue_id
			_dialogue_id = ""
			_dialogue_line = 0
			_dialogue_elapsed = 0.0
			_clear_dialogue_focus(true)
			_session.skip_dialogue(skipped_id)
			refresh(0.0)
		elif event.keycode == KEY_M:
			_session.toggle_audio()
	elif event is InputEventMouseMotion:
		hover = ""
		_hud.hover = ""
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	elif event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event is InputEventScreenTouch and event.canceled:
			_pressed = ""
			return true
		if event.pressed:
			_pressed = "advance"
		elif _pressed == "advance":
			_pressed = ""
			if _dialogue_elapsed >= 0.25:
				_advance_dialogue()
		else:
			_pressed = ""
	return true

func _radio(center: Vector2, width: float, opacity: float, header := "TRANSMISSION RADIO", clock := -1.0) -> void:
	var t := _elapsed if clock < 0.0 else clock
	var accent := Color(HUD_SKY, opacity)
	var left := center.x - width * 0.5
	for i in 12:
		var length := 5.0 + 14.0 * absf(sin(i * 1.9 + t * 5.0))
		var x := left + i * 7.0
		draw_line(Vector2(x, center.y - length * 0.5), Vector2(x, center.y + length * 0.5), accent, 3.0, true)
	draw_label(header, left + 106, center.y, 23, accent, true)
	var header_w := HUD_FONT.get_string_size(header, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
	var line_x := left + 106.0 + header_w + 22.0
	if line_x < center.x + width * 0.5:
		draw_line(Vector2(line_x, center.y), Vector2(center.x + width * 0.5, center.y), Color(HUD_SKY, opacity * 0.28), 2.0)

func _has_inline_icon(text: String) -> bool:
	for token in INLINE_ICONS:
		if token in text:
			return true
	return false

func _token_width(token: String, px: int) -> float:
	if token in INLINE_ICONS:
		return px * 1.45
	return HUD_FONT.get_string_size(token, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _rich_line_width(tokens: PackedStringArray, px: int) -> float:
	var space_w := HUD_FONT.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var total := 0.0
	for i in tokens.size():
		if i > 0:
			total += space_w
		total += _token_width(tokens[i], px)
	return total

func _wrap_rich_lines(value: String, width: float, px: int) -> Array[PackedStringArray]:
	var words := value.split(" ", false)
	var space_w := HUD_FONT.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var total := _rich_line_width(words, px)
	var target := total * 0.5 if total > width else width
	var lines: Array[PackedStringArray] = []
	var line := PackedStringArray()
	var line_w := 0.0
	for word in words:
		var word_w := _token_width(word, px)
		var next_w := word_w if line.is_empty() else line_w + space_w + word_w
		var split := lines.is_empty() and total - line_w <= width and absf(next_w - target) > absf(line_w - target)
		if not line.is_empty() and (next_w > width or split):
			lines.append(line)
			line = PackedStringArray([word])
			line_w = word_w
		else:
			line.append(word)
			line_w = next_w
	if not line.is_empty():
		lines.append(line)
	return lines

func _draw_dialogue_text(text: String, center: Vector2, opacity: float, max_width := 1240.0) -> void:
	var ink := Color(PAPER, opacity)
	if not _has_inline_icon(text):
		if HUD_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x <= max_width:
			draw_label(text, center.x, center.y, 38, ink, false, max_width)
			return
		var px := 31 if _paragraph_lines(text, max_width, 31).size() <= 2 else 26
		draw_paragraph(text, center, max_width, px, ink)
		return
	var words := text.split(" ", false)
	var px := 38
	var lines: Array[PackedStringArray] = [words]
	if _rich_line_width(words, 38) > max_width:
		lines = _wrap_rich_lines(text, max_width, 31)
		px = 31
		if lines.size() > 2:
			px = 26
			lines = _wrap_rich_lines(text, max_width, 26)
	var space_w := HUD_FONT.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var step_y := px + 8.0
	for i in lines.size():
		var tokens := lines[i]
		var y := center.y + (i - (lines.size() - 1) * 0.5) * step_y
		var x := center.x - _rich_line_width(tokens, px) * 0.5
		for j in tokens.size():
			if j > 0:
				x += space_w
			var token := tokens[j]
			var w := _token_width(token, px)
			if token in INLINE_ICONS:
				draw_image(INLINE_ICONS[token], x + w * 0.5, y - px * 0.06, w, opacity)
			else:
				draw_label(token, x, y, px, ink, true)
			x += w

func _draw_flash(area: Rect2) -> void:
	for flash in FLASHES:
		var age: float = _elapsed - flash.at
		if age < 0.0 or age >= FLASH_DURATION:
			continue
		var center := area.position + area.size * Vector2(flash.x, 0.53)
		var strength: float = flash.strength * smoothstep(0.0, 0.025, age)
		# Le cœur de l’éclair s’éteint vite, sa lumière ambrée se dissipe plus lentement.
		var fade := smoothstep(0.04, FLASH_DURATION, age)
		var glow := area.size * lerpf(2.05, 2.55, fade)
		draw_texture_rect(HALO, Rect2(center - glow * 0.5, glow), false, Color(1.0, 0.55, 0.26, strength * 0.58 * (1.0 - fade)))
		var burst := smoothstep(0.05, 0.23, age)
		var core := area.size * lerpf(0.92, 1.4, burst)
		draw_texture_rect(HALO, Rect2(center - core * 0.5, core), false, Color(1.0, 0.90, 0.72, strength * 0.54 * (1.0 - burst)))
		return

func _draw() -> void:
	if not visible:
		return
	move_draw(Vector2.ZERO)
	if not _session.story_active:
		if _dialogue_id.is_empty():
			return
		var entries := _dialogue_lines(_dialogue_id)
		if _dialogue_line >= entries.size():
			return
		var entry: Dictionary = entries[_dialogue_line]
		var opacity := smoothstep(0.0, 0.32, _dialogue_elapsed)
		if not _focus_site.is_empty() and _session.modal == "city" and _focus_site in _city.carte.lieux:
			var point := _city.carte.ecran(_city.carte.foyer(_focus_site))
			var base_r := clampf(_city.carte.lieux[_focus_site].taille.x * _city.carte.scale.x * 0.45, 48.0, 96.0)
			var r := base_r + 4.5 * sin(_dialogue_elapsed * 4.2)
			draw_arc(point, r + 4.0, 0.0, TAU, 64, Color(HUD_GOLD, 0.28 * opacity), 8.0, true)
			draw_arc(point, r, 0.0, TAU, 64, Color(HUD_GOLD, opacity), 3.5, true)
		var y := 869.0 + screen_margin().y
		var side_panel := _session.modal == "won"
		var box := Rect2(48, y - 93, 1120, 216) if side_panel else Rect2(280, y - 93, 1360, 216)
		var cx := box.get_center().x
		draw_rounded(box, 22, Color(0.015, 0.04, 0.10, 0.94 * opacity), 0, false)
		draw_rounded(box, 22, Color(HUD_SKY, opacity * 0.28), 2, false)
		var speaker: String = entry.speaker
		var header := "TRANSMISSION RADIO" if speaker == "Voix à la radio" else "TRANSMISSION RADIO  ·  " + speaker.to_upper()
		_radio(Vector2(cx, y - 55), box.size.x - 200.0, opacity, header, _dialogue_elapsed)
		_draw_dialogue_text(entry.text, Vector2(cx, y + 15), opacity, box.size.x - 120.0)
		draw_label("Clic ou Espace pour avancer  ·  Échap pour passer", cx, y + 88, 22, Color(HUD_MUTED, opacity * 0.8))
		return
	if arriving:
		var area := screen_area()
		var opacity := 1.0 - smoothstep(0.0, 0.64, _elapsed)
		if opacity > 0.0:
			draw_rect(area, Color(0, 0, 0, opacity))
		# Laisser respirer le plan large avant de dégager les commandes.
		var height := 104.0 * (1.0 - smoothstep(1.13, FIELD_ARRIVAL, _elapsed))
		if height > 0.0:
			draw_rect(Rect2(area.position, Vector2(area.size.x, height)), Color.BLACK)
			draw_rect(Rect2(area.position.x, area.end.y - height, area.size.x, height), Color.BLACK)
		return
	if _modal == "intro":
		var area := screen_area()
		draw_rect(area, Color.BLACK)
		if _line_index < 0:
			_draw_flash(area)
	else:
		var fade := 1.0 - smoothstep(0.0, REBUILD_ARRIVAL * 0.8, _elapsed) if _line_index == -1 else 0.0
		draw_rect(screen_area(), Color(0.015, 0.025, 0.07, fade))
		draw_label("Port-Croissant", 960, 82 - screen_margin().y, 42, Color(PAPER, 1.0 - fade))
	if _line_index < 0:
		return
	var lines := _lines()
	if _line_index < lines.size():
		var opacity := smoothstep(0.0, 0.32, _elapsed)
		var y := 500.0 if _modal == "intro" else 869.0 + screen_margin().y
		if _modal == "rebuild":
			draw_rounded(Rect2(280, y - 93, 1360, 216), 22, Color(0.015, 0.04, 0.10, 0.94))
		_radio(Vector2(960, y - 55), 1160, opacity)
		draw_label(lines[_line_index], 960, y + 15, 41, Color(PAPER, opacity), false, 1240)
		draw_label("Clic ou Espace pour avancer", 960, y + 88, 23, Color(HUD_MUTED, opacity * 0.8))
	elif _modal == "rebuild":
		if _session.services_unlocked:
			var opacity := smoothstep(0.92, 1.13, _elapsed)
			var y := 957 + screen_margin().y
			draw_rounded(Rect2(706, y - 40, 508, 80), 24, Color(NAVY, opacity * 0.9))
			draw_label("Le phare est rallumé.", 960, y, 42, Color(PAPER, opacity))
			return
		var point := _city.carte.ecran(_city.carte.foyer(CityState.LIGHTHOUSE))
		draw_arc(point, 58.0 + 4.0 * sin(_elapsed * 3.0), 0.0, TAU, 64, HUD_GOLD, 3.0, true)
		move_draw(Vector2(0, screen_margin().y))
		_hud_card(REPAIR, "repair", false, true)
		draw_label("Reconstruire le phare", 960, 927, 33, NAVY)
		draw_label("Gratuit", 960, 966, 26, NAVY)
		move_draw(Vector2.ZERO)
