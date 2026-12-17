class_name MapAtlas
extends HudCanvas
## Une rangée de cartes défile au-dessus de la fiche du bestiaire.

signal request_preview(number: int)

const SKY := preload("res://assets/ciel.webp")
const STARS := preload("res://assets/etoiles.webp")
const GOLD := Color("#ffde87")
const MAP_ROW := Rect2(96, 139, 1728, 320)
const VISIBLE_CARDS := 3
const GAP := 30.0
const STRIDE := (MAP_ROW.size.x + GAP) / VISIBLE_CARDS
const PREVIOUS := Rect2(12, 263, 72, 72)
const NEXT := Rect2(1836, 263, 72, 72)
const SCROLLBAR := Rect2(96, 469, 1728, 36)
const ROSTER := Rect2(141, 613, 714, 168)
const WAVES := Rect2(936, 937, 841, 54)

class Page:
	var book: Bestiary
	var theme: GameSkin
	var preview: Texture2D
	var card: HudCanvas
	var view: MapView
	var simulation: Simulation
	var stars := 0

var pages: Array[Page] = []
var map_index := 0
var enemy_index := 0
var wave_index := -1
var current: Page:
	get:
		return pages[map_index]
var entry: Bestiary.Entry:
	get:
		return current.book.entries[enemy_index]

var _session: GameSession
var _areas: Dictionary
var _numbers: Array[int]
var _records: Dictionary
var _clip: Control
# Le décalage est exprimé en largeurs de carte, fractions comprises.
var _position := 0.0
var _destination := 0.0
var _pan_delay := 0.0
var _last: int:
	get:
		return maxi(0, pages.size() - VISIBLE_CARDS)

func _ready() -> void:
	set_process(false)
	_clip = Control.new()
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip.clip_contents = true
	_clip.position = MAP_ROW.position - Vector2(6, 6)
	_clip.size = MAP_ROW.size + Vector2(12, 15)
	add_child(_clip)

func _page(index: int) -> Page:
	if not pages[index]:
		request_preview.emit(_numbers[index])
	return pages[index]

func neighbours() -> Array[int]:
	var result: Array[int] = []
	# Pendant le glissement, préparer aussi les cartes au-delà du bord déplacé.
	var before := floori(minf(_position, _destination)) - 1
	var after := ceili(maxf(_position, _destination)) + VISIBLE_CARDS
	for i in [before, after]:
		if i >= 0 and i < pages.size() and not pages[i]:
			result.append(_numbers[i])
	return result

func scrolling() -> bool:
	return is_processing() or _position != _destination

func add_map(level: LevelDefinition, map: MapView, collection: SkinCollection) -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(832, 468)
	viewport.size_2d_override = Vector2i(1920, 1080)
	viewport.size_2d_override_stretch = true
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	viewport.process_mode = Node.PROCESS_MODE_DISABLED
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)
	viewport.add_child(map)
	var game := Simulation.new(level, map.layout())
	map.bind(game, collection)
	map.actualiser(game, -1, -1, "", 0.0)
	var page := Page.new()
	page.book = Bestiary.new(level)
	page.preview = viewport.get_texture()
	page.theme = map.skin
	page.view = map
	page.simulation = game
	page.stars = _records.get(level.id, 0)
	var index := _numbers.find(level.number)
	pages[index] = page
	page.card = HudCanvas.new()
	page.card.skin = skin
	page.card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.card.hide()
	page.card.draw.connect(_map_card.bind(index))
	_clip.add_child(page.card)

func refresh_skins(collection: SkinCollection) -> void:
	for page in pages:
		if not page:
			continue
		page.view.equip(collection, page.simulation)
		page.view.actualiser(page.simulation, -1, -1, "", 0.0)
		var viewport := page.view.get_viewport() as SubViewport
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func setup(session: GameSession, layout: HudLayout, theme: GameSkin, records: Dictionary, numbers: Array[int]) -> void:
	_session = session
	skin = theme
	_areas = layout.menu_buttons("atlas")
	_numbers = numbers
	_records = records
	pages.resize(numbers.size())
	select_number(session.game.level.number)

func refresh_record() -> void:
	var index := _numbers.find(_session.game.level.number)
	pages[index].stars = _session.best
	pages[index].card.queue_redraw()
	queue_redraw()

func select_number(number: int) -> void:
	var index := _numbers.find(number)
	if index >= 0:
		select_map(index)

func select_map(index: int) -> void:
	# À l’ouverture et au raccourci clavier, centrer la carte si possible.
	index = posmod(index, pages.size())
	_destination = clampf(index - (VISIBLE_CARDS - 1) * 0.5, 0, _last)
	_pan_delay = 0.0
	set_process(false)
	_position = _destination
	_select(index)

func pick_card(index: int) -> void:
	# Une carte coupée au bord devient entièrement visible après sélection.
	_scroll_to(clampf(_position, index - VISIBLE_CARDS + 1, index), index)

func step_selection(step: int) -> void:
	var index := map_index + step
	if index < 0 or index >= pages.size():
		select_map(index)
	else:
		_scroll_to(clampf(_destination, index - VISIBLE_CARDS + 1, index), index)

func _select(index: int) -> void:
	if pages[map_index]:
		current.card.queue_redraw()
	map_index = index
	_page(map_index).card.queue_redraw()
	var first := 0
	for i in current.book.entries.size():
		if current.book.entries[i].species.boss:
			first = i
			break
	select_enemy(first)

func can_drag(point: Vector2) -> bool:
	return _last > 0 and (MAP_ROW.grow(5).has_point(point) or SCROLLBAR.grow(4).has_point(point))

func _thumb() -> Rect2:
	var unit := SCROLLBAR.size.x / pages.size()
	return Rect2(SCROLLBAR.position.x + unit * _position, SCROLLBAR.get_center().y - 10, unit * VISIBLE_CARDS, 20)

func begin_drag(point: Vector2) -> float:
	_pan_delay = 0.0
	set_process(false)
	if SCROLLBAR.grow(4).has_point(point):
		var thumb := _thumb()
		if point.x < thumb.position.x or point.x > thumb.end.x:
			_move((point.x - SCROLLBAR.position.x) * pages.size() / SCROLLBAR.size.x - VISIBLE_CARDS * 0.5)
	return _position

func drag(origin: float, distance: float, scrollbar: bool) -> void:
	# Le curseur et les cartes se déplacent en sens opposés.
	var scale_x := pages.size() / SCROLLBAR.size.x if scrollbar else -1.0 / STRIDE
	_move(origin + distance * scale_x)

func end_drag() -> void:
	_scroll_to(_position)

func pan(amount: float) -> void:
	if _last == 0:
		return
	_move(_position + amount)
	_pan_delay = 0.12
	set_process(true)

func scroll(step: int) -> void:
	_scroll_to(_destination + step)

func _scroll_to(first: float, selection := -1) -> void:
	_destination = clampf(first, 0, _last)
	_pan_delay = 0.0
	# Conserver la fiche tant que le centre de sa carte reste dans le cadre.
	var left := roundi(_destination)
	var index := clampi(map_index, left, left + VISIBLE_CARDS - 1) if selection < 0 else selection
	if index != map_index:
		_select(index)
	else:
		_arrange()
		queue_redraw()
	set_process(_position != _destination)

func stop_scroll() -> void:
	_pan_delay = 0.0
	set_process(false)
	_move(_destination)

func _process(delta: float) -> void:
	if _pan_delay > 0.0:
		_pan_delay -= delta
		if _pan_delay <= 0.0:
			end_drag()
		return
	# Une image lente au chargement d’un biome ne doit pas sauter l'animation.
	var next := lerpf(_position, _destination, 1.0 - exp(-23.0 * minf(delta, 0.025)))
	if absf(next - _destination) * STRIDE < 0.5:
		stop_scroll()
	else:
		_move(next)

func _move(value: float) -> void:
	var position_in_row := clampf(value, 0, _last)
	if position_in_row != _position:
		_position = position_in_row
		_arrange()
		queue_redraw()

func select_enemy(index: int) -> void:
	enemy_index = posmod(index, current.book.entries.size())
	wave_index = -1
	_arrange()
	queue_redraw()

func select_wave(index: int) -> void:
	if index == -1 or entry.counts[index] > 0:
		wave_index = -1 if wave_index == index else index
		_arrange()
		queue_redraw()

func cycle_wave(step: int) -> void:
	var index := wave_index
	while true:
		index = posmod(index + step + 1, entry.counts.size() + 1) - 1
		if index == -1 or entry.counts[index] > 0:
			select_wave(index)
			return

func _slot(row: Rect2, count: int, index: int, gap: float, limit: float) -> Rect2:
	var w := minf(limit, (row.size.x + gap) / count - gap)
	var first := row.get_center().x - (count * (w + gap) - gap) * 0.5
	return Rect2(first + index * (w + gap), row.position.y, w, row.size.y)

func _arrange() -> void:
	_areas.clear()
	_areas.close = Rect2(1602, 35, 222, 74)
	_areas.visit = Rect2(142, 893, 713, 90)
	if _last > 0:
		_areas.atlas_scroll = SCROLLBAR
		if _destination > 0:
			_areas.atlas_prev = PREVIOUS
		if _destination < _last:
			_areas.atlas_next = NEXT
	for i in pages.size():
		var rect := _slot(MAP_ROW, mini(pages.size(), VISIBLE_CARDS), i, GAP, 600)
		rect.position.x -= _position * STRIDE
		if not rect.intersects(MAP_ROW):
			if pages[i]:
				pages[i].card.hide()
			continue
		var card := _page(i).card
		card.position = rect.position - _clip.position
		card.size = rect.size
		card.show()
		_areas["map_%d" % i] = rect.intersection(MAP_ROW)
	for i in current.book.entries.size():
		_areas["mob_%d" % i] = _slot(ROSTER, current.book.entries.size(), i, 13, 144)
	for i in entry.counts.size():
		if entry.counts[i]:
			_areas["wave_%d" % i] = _wave_rect(i)
	if wave_index >= 0:
		_areas.all_waves = Rect2(1519, 878, 258, 46)

func _wave_rect(i: int) -> Rect2:
	return _slot(WAVES, entry.counts.size(), i, 12, 64)

func _draw() -> void:
	if not _session:
		return
	_image(SKY, 960, 540, 1920)
	_image(STARS, 960, 540, 1920)
	draw_rect(Rect2(0, 0, 1920, 1080), Color("#160d4095"))
	_image(skin.images.embleme, 142, 71, 100)
	_label("Cartes et bestiaire", 215, 72, 58, skin.white, true)
	_gold_balance(Vector2(1291, 34), _session.game.gold)
	_pill(_areas.close, 37, "dark", hover == "back")
	_line(Vector2(1639, 72), Vector2(1652, 59), skin.mint, 6)
	_line(Vector2(1639, 72), Vector2(1652, 85), skin.mint, 6)
	_label("Retour", 1732, 73, 33)
	if _last > 0:
		_arrow(PREVIOUS, "atlas_prev", -1, _areas.has("atlas_prev"))
		_arrow(NEXT, "atlas_next", 1, _areas.has("atlas_next"))
		_scrollbar()
	for i in pages.size():
		if pages[i]:
			var card := pages[i].card
			var lit := hover if hover == "map_%d" % i else ""
			if card.hover != lit:
				card.hover = lit
				card.queue_redraw()
	_pill(Rect2(96, 510, 1728, 516), 47)
	_line(Vector2(894, 557), Vector2(894, 976), Color("#b887e872"), 3)
	_roster()
	_details()

func _scrollbar() -> void:
	var track := SCROLLBAR.grow_individual(0, -11, 0, -11)
	_rounded(track, 7, Color("#291747"))
	_rounded(track, 7, Color("#8559ae"), 2)
	var thumb := _thumb()
	_rounded(thumb, 10, skin.mint.lightened(0.25) if hover == "atlas_scroll" else skin.mint)
	_rounded(thumb, 10, Color("#dcfff2"), 2)
	for x in [-9, 0, 9]:
		var at := thumb.get_center() + Vector2(x, 0)
		_line(at + Vector2.UP * 4, at + Vector2.DOWN * 4, Color("#30686e"), 3)

func _map_card(i: int) -> void:
	var page := pages[i]
	var card := page.card
	var rect := Rect2(Vector2.ZERO, card.size)
	var active := i == map_index
	card._pill(rect, 35, "selected" if active else "card", not card.hover.is_empty())
	var image := Rect2(rect.position + Vector2(10, 10), rect.size - Vector2(20, 81))
	var points := _contour(image, 27)
	var uv := PackedVector2Array()
	# Conserver l’échelle de l’île en rognant seulement le ciel et le bas du décor.
	var extent := Vector2(image.size.x, image.size.x * 9.0 / 16.0)
	for point in points:
		uv.append((point - image.get_center()) / extent + Vector2(0.5, 0.49))
	card.draw_polygon(points, PackedColorArray([Color.WHITE]), uv, page.preview)
	card._rounded(image, 27, Color("#f3deff46"), 2)
	var y := rect.end.y - 36
	var number := Vector2(rect.position.x + 44, y)
	card.draw_circle(number, 24, skin.mint if active else Color("#392260"), true, -1, true)
	card._label(page.book.level.number, number.x, y, 29, skin.plum if active else skin.light)
	card._label(page.book.level.title, number.x + 42, y, 33, skin.white, true, rect.size.x - 219)
	for j in 3:
		card._image(skin.images.etoile, rect.end.x - 105 + j * 34, y, 35, 1.0 if j < page.stars else 0.29)
	if active:
		card._rounded(rect.grow(2), 37, skin.mint, 6)

func _portrait(texture: Texture2D, center: Vector2, width: float, height: float) -> void:
	_image(texture, center.x, center.y, minf(width, height * texture.get_width() / texture.get_height()))

func _roster() -> void:
	var book := current.book
	_label("Bestiaire", 143, 564, 45, skin.white, true)
	_label(book.level.title, 607, 567, 30, skin.mint, false, 470)
	for i in book.entries.size():
		var id := "mob_%d" % i
		var rect: Rect2 = _areas[id]
		var species := book.entries[i].species
		var active := i == enemy_index
		_pill(rect, 29, "selected" if active else "card", hover == id)
		var x := rect.get_center().x
		_portrait(current.theme.creatures[species.id].right, Vector2(x, 676), rect.size.x - 24, 95)
		_label(species.display_name, x, 750, 24, GOLD if species.boss else skin.white, false, rect.size.x - 12)
	_label("%d vagues" % book.level.waves.size() if book.level.waves.size() > 1 else "1 vague", 228, 841, 29, skin.light)
	_label("•", 348, 841, 26, skin.mint)
	_label("%d créatures" % book.total if book.total > 1 else "1 créature", 492, 841, 29)
	_label("•", 638, 841, 26, skin.mint)
	_coin(Vector2(678, 840), 40)
	var gain := "%d de base" % book.gold if _session.city.income_per_wave > 0 else "%d max." % book.gold
	_label(gain, 779, 841, 28, GOLD, false, 145)
	var label := "Jouer au niveau %d" % book.level.number
	if book.level == _session.game.level:
		label = "Reprendre la partie" if _session.game.ongoing else "Rejouer le niveau"
	_pill(_areas.visit, 34, "mint", hover == "visit")
	_glyph("play", Vector2(256, 938), 1.08)
	_label(label, 520, 939, 37, skin.plum)

func _details() -> void:
	var species := entry.species
	var style := current.theme.creatures[species.id]
	var spot := Vector2(1045, 632)
	for i in 4:
		draw_circle(spot, 101 - i * 14, Color(skin.mint, 0.065), true, -1, true)
	draw_arc(spot, 101, 0, TAU, 96, Color(skin.mint, 0.38), 3, true)
	_image(skin.images.etoile, 955, 575, 32)
	_image(skin.images.etoile, 1134, 689, 24)
	_portrait(style.right, spot, 184, 164)
	_label(species.display_name, 1184, 571, 48, skin.white, true, 341)
	var count := entry.total if wave_index < 0 else entry.counts[wave_index]
	var badge := "BOSS" if species.boss else "× %d" % count
	var tint := GOLD if species.boss else skin.mint
	_rounded(Rect2(1611, 546, 156, 53), 26, Color(tint, 0.14))
	_label(badge, 1689, 573, 27, tint)
	var lines := species.guide.split("\n")
	for i in lines.size():
		_label(lines[i], 1186, 641 + 40 * i, 27, skin.light, true, 583)
	var hp := str(entry.min_hp)
	if wave_index >= 0:
		hp = str(species.health_at(current.book.level.waves[wave_index].power))
	elif entry.min_hp != entry.max_hp:
		hp = "%d – %d" % [entry.min_hp, entry.max_hp]
	_rounded(Rect2(936, 750, 841, 115), 30, Color("#241449ab"))
	_stat(1040, "Points de vie", hp)
	_stat(1250, "Vitesse", "%d px/s" % species.speed)
	_stat(1460, "Dégâts", str(species.hurt), true)
	_image(current.theme.images.coeur, 1426, 828, 41)
	_stat(1670, "Butin", str(species.loot), true)
	_coin(Vector2(1636, 828), 38)
	for x in [1145, 1355, 1565]:
		_line(Vector2(x, 775), Vector2(x, 840), Color("#b887e84d"), 2)
	var caption := "Vagues d’apparition"
	if wave_index >= 0:
		caption = "Vague %d   •   %s" % [wave_index + 1, current.book.level.waves[wave_index].title]
		_rounded(_areas.all_waves, 23, Color(skin.mint, 0.26 if hover == "all_waves" else 0.12))
		_label("Toutes les vagues", 1648, 901, 24, skin.mint)
	_label(caption, 941, 901, 27, skin.white, true, 562)
	for i in entry.counts.size():
		var id := "wave_%d" % i
		var rect := _wave_rect(i)
		var present := entry.counts[i] > 0
		var active := i == wave_index
		var color := skin.mint if active else (Color("#7648a6") if present else Color("#2c1a50"))
		_rounded(rect, 18, color)
		if present:
			_rounded(rect, 18, skin.white if hover == id else skin.mint, 2)
		_label(i + 1, rect.get_center().x, rect.get_center().y, 26, skin.plum if active else (skin.white if present else Color("#9479b4")))

func _stat(x: int, label: String, value: String, with_icon := false) -> void:
	_label(label, x, 785, 24, skin.light)
	_label(value, x + (23 if with_icon else 0), 828, 31, skin.white, false, 192)
