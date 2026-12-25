extends HudCanvas
## Les transmissions suivent le temps de présentation, même pendant la pause du jeu.

const INTRO := [
	"Ici Port-Croissant… Si quelqu’un reçoit ce message…",
	"La ville est tombée. Nous avons dû évacuer.",
	"Ils arrivent sur la dernière serre.",
	"S’il vous plaît… protégez-la.",
]
const RETURN := [
	"Tu as réussi…",
	"Je ne pensais pas qu’il resterait encore quelque chose de la ville.",
	"Essaie de remettre le phare en marche. Peut-être que quelqu’un nous verra.",
]
const EXPLOSIONS := [0.12, 0.82, 1.53]
const ARRIVAL := 2.2
const FIELD_ARRIVAL := 2.15
const INTRO_END := FIELD_ARRIVAL + GameHud.INTRO_HUD_DURATION
const REPAIR := Rect2(600, 893, 720, 100)
const NIGHT := Color(0.51, 0.56, 0.76)

var field_depth := 0.0
var arriving: bool:
	get:
		return _modal == "intro" and _line_index == INTRO.size()
var arrival_settle: float:
	get:
		return smoothstep(FIELD_ARRIVAL, FIELD_ARRIVAL + 0.35, _elapsed) if arriving else 0.0

var _session: GameSession
var _hud: GameHud
var _terrain: MapView
var _city: CityView
var _audio: Node
var _modal := ""
var _elapsed := 0.0
var _focus_elapsed := 0.0
var _line_index := -1
var _explosion := 0
var _pressed := ""
var _restored := false
var _repair_center := Vector2.ZERO
var _repair_zoom := 1.0
var _field_end := Transform2D.IDENTITY
var _slots: Array[Dictionary] = []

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
		_explosion = 0
		_pressed = ""
		hover = ""
		_restored = false
		visible = _session.story_active
		_city.carte.modulate = NIGHT if _modal == "rebuild" else Color.WHITE
	if not visible:
		return
	_elapsed += minf(delta, 0.1)
	if _modal == "intro" and _line_index == -1:
		while _explosion < EXPLOSIONS.size() and _elapsed >= EXPLOSIONS[_explosion]:
			_audio.play("story_explosion")
			_explosion += 1
	if _line_index == -1:
		if _modal == "rebuild":
			_city.carte.placer(_city.carte.cadre.get_center(), lerpf(1.16, 1.0, smoothstep(0.0, ARRIVAL, _elapsed)))
		if _elapsed >= ARRIVAL:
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

func _lines() -> Array:
	return INTRO if _modal == "intro" else RETURN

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
	# Rejoindre le cadrage de jeu en rapprochant l'île, avec le ciel sur un plan distinct.
	var travel := smoothstep(0.0, FIELD_ARRIVAL, _elapsed)
	var factor := lerpf(0.62, 1.0, travel)
	var frame := _field_end.scaled(Vector2.ONE * factor)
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
	return _modal == "rebuild" and _line_index == RETURN.size() and not _session.services_unlocked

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
	if not _session.story_active:
		return false
	if _modal != _session.modal:
		refresh(0.0)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
			return true
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_activate()
		elif event.keycode == KEY_M:
			_session.toggle_sound()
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

func _radio(center: Vector2, width: float, opacity: float) -> void:
	var accent := Color(HUD_SKY, opacity)
	var left := center.x - width * 0.5
	for i in 12:
		var length := 5.0 + 14.0 * absf(sin(i * 1.9 + _elapsed * 5.0))
		var x := left + i * 7.0
		draw_line(Vector2(x, center.y - length * 0.5), Vector2(x, center.y + length * 0.5), accent, 3.0, true)
	draw_label("TRANSMISSION RADIO", left + 106, center.y, 23, accent, true)
	draw_line(Vector2(left + 370, center.y), Vector2(center.x + width * 0.5, center.y), Color(HUD_SKY, opacity * 0.28), 2.0)

func _draw() -> void:
	if not visible:
		return
	move_draw(Vector2.ZERO)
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
		draw_rect(screen_area(), Color.BLACK)
	else:
		var fade := 1.0 - smoothstep(0.0, ARRIVAL * 0.8, _elapsed) if _line_index == -1 else 0.0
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
