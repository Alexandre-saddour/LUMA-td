@tool
class_name TowerList
extends CardRow
## Le décalage de la rangée se mesure en largeurs de carte, espace compris.

const BASE := preload("res://assets/hud/nacre/socle.svg")
const SELECTION := preload("res://assets/hud/nacre/selection.svg")
const AURA := preload("res://assets/hud/nacre/aura.svg")
const AURA_DURATION := 0.28
const MINT := Color("78ffdb")

var _layout: HudLayout
var _level: LevelDefinition
var _catalog: Array[TowerDefinition]
var _session: GameSession
var _game: Simulation
var _lift := PackedFloat32Array()
var _target_lift := PackedFloat32Array()
var _motion: Tween
var _aura := PackedFloat32Array()
var _lit_index := -1
var _aura_motion: Tween

func setup(layout: HudLayout, level: LevelDefinition, theme_data: GameSkin, session: GameSession = null) -> void:
	_layout = layout
	_level = level
	_session = session
	skin = theme_data
	var game := session.game if session else null
	var reset := game != _game or not session
	_game = game
	_catalog = game.catalog if game else level.towers
	if reset:
		if _motion:
			_motion.kill()
		_lift.resize(_catalog.size())
		_lift.fill(0)
		_target_lift = _lift.duplicate()
		if _aura_motion:
			_aura_motion.kill()
		_lit_index = -1
		_aura.resize(_catalog.size())
		_aura.fill(0)
	configure(HudLayout.TOWER_ROW, HudLayout.VISIBLE_TOWERS, _catalog.size(), reset)

func refresh(focus: String) -> void:
	hover = focus
	queue_redraw()
	var next := PackedFloat32Array()
	next.resize(_catalog.size())
	var selected := -1
	for i in _catalog.size():
		if _session.buy == _catalog[i].id:
			selected = i
			next[i] = 10
		elif hover == "buy%d" % i:
			next[i] = 7
	if selected != _lit_index:
		_lit_index = selected
		# Un nouveau clic reprend le fondu en cours. Le survol ne le relance pas.
		if _aura_motion:
			_aura_motion.kill()
		_aura_motion = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_aura_motion.tween_method(_fade_aura.bind(_aura.duplicate()), 0.0, 1.0, AURA_DURATION)
	if next == _target_lift:
		return
	_target_lift = next
	if _motion:
		_motion.kill()
	# Seuls le socle et la tour se soulèvent. Les zones de clic restent fixes.
	_motion = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_motion.tween_method(_raise_towers.bind(_lift.duplicate()), 0.0, 1.0, 0.2)

func _raise_towers(progress: float, start: PackedFloat32Array) -> void:
	for i in _lift.size():
		_lift[i] = lerpf(start[i], _target_lift[i], progress)
	queue_redraw()

func _fade_aura(progress: float, start: PackedFloat32Array) -> void:
	for i in _aura.size():
		_aura[i] = lerpf(start[i], 1.0 if i == _lit_index else 0.0, progress)
	queue_redraw()

func _arrange() -> void:
	_layout.arrange(_catalog.size(), offset)

func show_card(index: int) -> void:
	# Un raccourci conserve l’ordre visible si la tour est déjà dans le cadre.
	stop_scroll()
	if not _layout.cards.has(index):
		_target = index - floori(HudLayout.VISIBLE_TOWERS * 0.5)
		stop_scroll()

func _draw() -> void:
	if not skin or not _level:
		return
	var small := get_screen_transform().get_scale().x < 0.8
	for slot in _layout.cards:
		_card(slot, _layout.cards[slot], small)

func _card(index: int, rect: Rect2, small: bool) -> void:
	var info := _catalog[index]
	var style := skin.towers[info.id]
	var price := _game.build_cost(info) if _game else info.ranks[0].cost
	var locked := _session != null and not _session.city.can_build_tower(info.id)
	var off := not _game.can_build(info) if _game else _level.start_gold < price
	var chosen := index == _lit_index
	var lit := hover == "buy%d" % index
	var x := rect.get_center().x
	var y := rect.position.y
	var lift := _lift[index]
	_plinth(x, y + 57 - lift * 0.6, _aura[index])
	# Le pied des portraits reste au milieu du socle, même pour les canons décentrés.
	var art := style.portrait_region
	if art.has_area():
		art.position -= style.portrait_anchor
	else:
		var size := style.icon.get_size()
		art = Rect2(size * Vector2(-0.5, -1), size)
	var factor := minf(75.0 / art.size.x, 69.0 / art.size.y)
	var foot := Vector2(x, y + 81 - lift)
	draw_texture_rect(style.icon, Rect2(foot + art.position * factor, art.size * factor),
			false, Color(1, 1, 1, 0.68 if off else 1.0))
	if locked:
		var lock := Vector2(x + 33, y + 92 - lift * 0.5)
		draw_circle(lock, 13, Color("12266b"), true, -1, true)
		draw_glyph("lock", lock, 0.48)
	if index < 9:
		var key := Vector2(x - 44, y + 21)
		var fill := MINT if chosen else (Color("fffadc") if lit else Color("1a308e"))
		draw_circle(key, 13.5, Color("a4d5ff96"), true, -1, true)
		draw_circle(key, 12, fill, true, -1, true)
		draw_label(index + 1, key.x, key.y, 19 if small else 17, NAVY if chosen or lit else Color("e3edff"), false, 0, DOCK_FONT)
	var ink := Color.WHITE.lerp(Color("8cfff3"), _aura[index])
	if locked:
		ink = Color("c5d6ff")
	elif off:
		ink = Color("ffb5bd")
	var loan := _game != null and not off and price > _game.gold
	_price(Vector2(x, y + 129), price, ink, loan, 26 if small else 24)

func _plinth(x: float, y: float, light: float) -> void:
	if light > 0.0:
		# Le faisceau et les étoiles montent depuis le disque, qui garde sa taille.
		var height := lerpf(24, 75, light)
		var beam := Rect2(x - 52.5, y + 22.5 - height, 105, height)
		draw_texture_rect(AURA, beam, false, Color(1, 1, 1, light))
	draw_image(BASE, x, y, 105)
	if light > 0.0:
		draw_image(SELECTION, x, y, 105, light)

func _price(center: Vector2, price: int, ink: Color, loan: bool, px: int) -> void:
	if price == 0:
		draw_label("Offerte", center.x, center.y, 21, ink, false, 104, DOCK_FONT)
		return
	var label := "%d · Prêt" % price if loan else str(price)
	if loan:
		px = 18
	var width := minf(80, DOCK_FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	var left := center.x - (width + 26) * 0.5
	draw_image(DOCK_COIN, left + 10, center.y, 21)
	draw_label(label, left + 26, center.y, px, MINT if loan else ink, true, 80, DOCK_FONT)

func hint(index: int) -> String:
	var info := _catalog[index]
	var text := info.display_name
	if info.tag:
		text += " · " + info.tag
	if _session and not _session.city.can_build_tower(info.id):
		text += " · À étudier" if _session.city.needs_research(info.id) else " · À l’usine"
	return text
