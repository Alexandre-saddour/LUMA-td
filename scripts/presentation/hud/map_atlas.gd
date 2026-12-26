class_name MapAtlas
extends HudCanvas
## Une rangée de cartes défile au-dessus de la fiche du bestiaire.

signal request_preview(number: int)

const PreviewCache := preload("res://scripts/presentation/hud/preview_cache.gd")
const SKY := preload("res://assets/ciel.webp")
const STARS := preload("res://assets/etoiles.webp")
const PLANETS := [
	preload("res://assets/atlas/nacre/planete.svg"),
	preload("res://assets/atlas/bois/planete.svg"),
	preload("res://assets/atlas/desert/planete.svg"),
	preload("res://assets/atlas/glace/planete.svg"),
	preload("res://assets/atlas/couchant/planete.svg"),
	preload("res://assets/atlas/citadelle/planete.svg"),
]
const MAPS_PER_BIOME := 5
const MAP_ROW := Rect2(96, 139, 1728, 320)
const VISIBLE_CARDS := 3
const GAP := 30.0
const STRIDE := (MAP_ROW.size.x + GAP) / VISIBLE_CARDS
const PREVIOUS := Rect2(12, 263, 72, 72)
const NEXT := Rect2(1836, 263, 72, 72)
const SCROLLBAR := Rect2(96, 469, 1728, 36)
const ROSTER := Rect2(141, 613, 714, 168)
const WAVES := Rect2(936, 937, 841, 54)
const VISIT := Rect2(142, 893, 713, 90)

class Page:
	var book: Bestiary
	var theme: GameSkin
	var preview: Texture2D
	var card: HudCanvas
	var view: MapView
	var simulation: Simulation
	var stars := 0
	var slot_texture_path := ""
	var slot_count := 0
	var starters := {}
	var wrecks := {}
	var greenhouse: Texture2D

var pages: Array[Page] = []
var map_index := 0
var enemy_index := 0
var wave_index := -1
var strategies := false
var portrait_index := 0
var current: Page:
	get:
		return pages[map_index]
var entry: Bestiary.Entry:
	get:
		return current.book.entries[enemy_index]

var _cache := PreviewCache.new()
var _session: GameSession
var _areas: Dictionary
var _numbers: Array[int]
var _clip: Control
# Le décalage est exprimé en largeurs de carte, fractions comprises.
var _position := 0.0
var _destination := 0.0
var _pan_delay := 0.0
var _page_turn := 0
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
	if not pages[index] or not pages[index].preview:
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

## Le bestiaire, le record et la sélection n'ont besoin que du niveau.
func _register(level: LevelDefinition, theme: GameSkin) -> Page:
	var index := _numbers.find(level.number)
	var page := pages[index]
	if not page:
		page = Page.new()
		pages[index] = page
		page.card = HudCanvas.new()
		page.card.skin = skin
		page.card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.card.hide()
		page.card.draw.connect(_map_card.bind(index))
		_clip.add_child(page.card)
	if not page.book or page.book.level != level:
		page.book = Bestiary.new(level)
	page.theme = theme
	page.stars = _session.profile.records.get(level.id, 0)
	return page

func add_cached(number: int, scene: String, local_map: MapView) -> bool:
	var data := _cache.entry(number, scene)
	if data.is_empty() or data.id != _session.campaign.level_ids.get(number):
		return false
	var level := _session.game.level
	if number == level.number:
		if level.resource_path != data.level or local_map.scene_file_path != data.map:
			return false
	elif ResourceLoader.exists(data.level):
		level = load(data.level) as LevelDefinition
	else:
		return false
	if not level or level.number != number or level.id != data.id:
		return false
	var page := _register(level, local_map.skin)
	var texture := _cache.texture(data, _session.collection)
	if not texture:
		return false
	page.preview = texture
	page.slot_texture_path = data.slot
	page.slot_count = data.count
	page.starters = data.starters
	page.wrecks = data.wrecks
	page.greenhouse = page.theme.outfits.get(_session.collection.current("serre"))
	page.card.queue_redraw()
	return true

## Le générateur et les cartes indépendantes partagent le rendu d'origine.
static func render_preview(parent: Node, level: LevelDefinition, map: MapView,
		campaign: CampaignData, collection: SkinCollection) -> Simulation:
	var viewport := SubViewport.new()
	viewport.size = PreviewCache.SIZE
	viewport.size_2d_override = Vector2i(1920, 1080)
	viewport.size_2d_override_stretch = true
	viewport.disable_3d = true
	viewport.gui_disable_input = true
	viewport.process_mode = Node.PROCESS_MODE_DISABLED
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	parent.add_child(viewport)
	viewport.add_child(map)
	var game := Simulation.new(level, map.layout(), campaign)
	map.bind(game, collection)
	map.actualiser(game, -1, -1, "", 0.0)
	return game

func add_map(level: LevelDefinition, map: MapView, collection: SkinCollection) -> void:
	var game := render_preview(self, level, map, _session.campaign, collection)
	var page := _register(level, map.skin)
	page.preview = map.get_viewport().get_texture()
	page.view = map
	page.simulation = game
	page.slot_texture_path = map.slot_texture.resource_path if map.slot_texture else ""
	page.slot_count = game.board.slots.size()
	page.starters = game.board.starters
	page.wrecks = game.board.wrecks
	page.greenhouse = map._serre.texture if map._serre else null
	page.card.queue_redraw()

func refresh_skins(collection: SkinCollection) -> void:
	for page in pages:
		if not page:
			continue
		if not page.view:
			if page.greenhouse != page.theme.outfits.get(collection.current("serre")) or not page.starters.is_empty():
				request_preview.emit(page.book.level.number)
			continue
		page.view.equip(collection, page.simulation)
		page.view.actualiser(page.simulation, -1, -1, "", 0.0)
		if page.view._serre:
			page.greenhouse = page.view._serre.texture
		var viewport := page.view.get_viewport() as SubViewport
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _release(index: int) -> void:
	var page := pages[index]
	if page.view:
		page.view.get_viewport().queue_free()
	page.card.queue_free()
	pages[index] = null

func trim() -> void:
	# La transition garde son rectangle. À la réouverture, les trois images
	# visibles et la fiche choisie sont immédiatement disponibles.
	for i in pages.size():
		if pages[i] and not pages[i].card.visible and i != map_index:
			_release(i)

func setup(session: GameSession, layout: HudLayout, theme: GameSkin, numbers: Array[int]) -> void:
	_session = session
	skin = theme
	_areas = layout.menu_buttons("atlas")
	_numbers = numbers
	_cache.open()
	pages.resize(numbers.size())
	select_number(session.game.level.number)

func refresh_record() -> void:
	var index := _numbers.find(_session.game.level.number)
	if pages[index]:
		pages[index].stars = _session.best
	for page in pages:
		if page:
			page.card.queue_redraw()
	if _areas.has("visit") != _session.can_visit_map(current.book.level.id):
		_arrange()
	queue_redraw()

## Les raccourcis locaux modifient la sélection. Seules la sortie et
## la visite d’une carte reviennent au contrôleur de niveau.
func key_action(key: int, shift: bool) -> String:
	match key:
		KEY_ESCAPE, KEY_SPACE, KEY_P: return "back"
		KEY_HOME: select_map(0)
		KEY_END: select_map(-1)
		KEY_LEFT, KEY_RIGHT:
			var step := -1 if key == KEY_LEFT else 1
			if shift:
				step_biome(step)
			else:
				step_selection(step)
		KEY_UP: select_enemy(enemy_index - 1)
		KEY_DOWN, KEY_TAB: select_enemy(enemy_index + 1)
		KEY_V: next_portrait()
		KEY_S: toggle_strategies()
		KEY_PAGEUP: cycle_wave(-1)
		KEY_PAGEDOWN: cycle_wave(1)
		KEY_ENTER, KEY_KP_ENTER: return "visit"
		_ when key >= KEY_1 and key <= KEY_9: select_number(key - KEY_1 + (10 if shift else 1))
		_ when key >= KEY_KP_1 and key <= KEY_KP_9: select_number(key - KEY_KP_1 + (10 if shift else 1))
	return ""

func activate(id: String) -> bool:
	match id:
		"portrait": next_portrait()
		"strategies": toggle_strategies()
		"atlas_prev": scroll(-1)
		"atlas_next": scroll(1)
		_ when id.begins_with("biome_"):
			select_biome(id.trim_prefix("biome_").to_int())
		_ when id.begins_with("map_"):
			pick_card(id.trim_prefix("map_").to_int())
		_ when id.begins_with("mob_"):
			select_enemy(id.trim_prefix("mob_").to_int())
		_ when id.begins_with("wave_"):
			select_wave(id.trim_prefix("wave_").to_int())
		"all_waves":
			select_wave(-1)
		_: return false
	return true

func select_biome(index: int) -> void:
	# Aligner le début du biome sur le bord gauche de la rangée.
	var first := index * MAPS_PER_BIOME
	if first >= 0 and first < pages.size():
		_show_map(first, first)

func step_biome(step: int) -> void:
	if _areas.has("biome_0"):
		select_biome(posmod(map_index / MAPS_PER_BIOME + step, PLANETS.size()))
	else:
		step_selection(step)

func select_number(number: int) -> void:
	var index := _numbers.find(number)
	if index >= 0:
		select_map(index)

func select_map(index: int) -> void:
	# À l’ouverture et au raccourci clavier, centrer la carte si possible.
	index = posmod(index, pages.size())
	_show_map(index, index - (VISIBLE_CARDS - 1) * 0.5)

func navigation() -> Array:
	return [map_index, _page_turn, enemy_index, strategies, portrait_index]

func _show_map(index: int, first: float) -> void:
	_destination = clampf(first, 0, _last)
	_pan_delay = 0.0
	set_process(false)
	# Seuls les sauts directs changent de page. Le glissement suit déjà le doigt.
	if _position != _destination:
		_page_turn += 1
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
		if current.book.entries[i].species == current.book.level.discovery or current.book.entries[i].species.boss:
			first = i
			break
	strategies = false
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
	portrait_index = 0
	wave_index = -1
	strategies = strategies and not entry.species.rule.is_empty()
	_arrange()
	queue_redraw()

func next_portrait() -> void:
	if _areas.has("portrait"):
		var portraits := current.theme.creatures[entry.species.id].portraits
		portrait_index = (portrait_index + 1) % (portraits.size() + 1)
		queue_redraw()

func toggle_strategies() -> void:
	if not entry.species.rule.is_empty():
		strategies = not strategies
		_arrange()
		queue_redraw()

func select_wave(index: int) -> void:
	strategies = false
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
	if _session.can_visit_map(current.book.level.id):
		_areas.visit = VISIT
	if pages.size() == PLANETS.size() * MAPS_PER_BIOME:
		for i in PLANETS.size():
			_areas["biome_%d" % i] = Rect2(681 + 99 * i, 31, 87, 83)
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
				# Libérer les grands calques des cartes éloignées. Les deux
				# voisines restent prêtes pour le prochain glissement.
				if i != map_index and (i < floori(_position) - 1 or i > ceili(_position) + VISIBLE_CARDS):
					_release(i)
			continue
		var card := _page(i).card
		card.position = rect.position - _clip.position
		card.size = rect.size
		card.show()
		_areas["map_%d" % i] = rect.intersection(MAP_ROW)
	for i in current.book.entries.size():
		var count := current.book.entries.size()
		if count > 5:
			var columns := ceili(count * .5)
			var row := Rect2(141, 613 if i < columns else 706, 714, 83)
			_areas["mob_%d" % i] = _slot(row, columns if i < columns else count - columns, i % columns, 10, 156)
		else:
			_areas["mob_%d" % i] = _slot(ROSTER, count, i, 13, 144)
	if not entry.species.rule.is_empty():
		_areas.strategies = Rect2(1572, 542, 207, 57)
	if strategies:
		return
	if not current.theme.creatures[entry.species.id].portraits.is_empty():
		_areas.portrait = Rect2(943, 531, 204, 207)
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
	draw_screen_cover(SKY, screen_area())
	draw_screen_cover(STARS, screen_area())
	draw_rect(screen_area(), Color(NAVY, 0.65))
	draw_image(skin.images.embleme, 142, 71, 100)
	if _areas.has("biome_0"):
		draw_label("Cartes et bestiaire", 215, 51, 46, PAPER, true, 445)
		draw_label(current.book.level.biome, 216, 99, 31, CYAN, true, 340)
		draw_label("%d / %d" % [map_index % MAPS_PER_BIOME + 1, MAPS_PER_BIOME], 610, 99, 28, PALE)
		for i in PLANETS.size():
			var action := "biome_%d" % i
			var box: Rect2 = _areas[action]
			var selected := map_index / MAPS_PER_BIOME == i
			draw_pill(box, 25, "selected" if selected else "card", hover == action)
			var c := box.get_center()
			draw_image(PLANETS[i], c.x, c.y, 84 if selected or hover == action else 74)
	else:
		draw_label("Cartes et bestiaire", 215, 72, 58, PAPER, true)
	_gold_balance(Vector2(1291, 34), _session.game.gold)
	draw_pill(_areas.close, 37, "dark", hover == "back")
	_symbol("retour", 1620, 51, 42)
	draw_label("Retour", 1732, 73, 33)
	if _last > 0:
		draw_arrow(PREVIOUS, "atlas_prev", -1, _areas.has("atlas_prev"))
		draw_arrow(NEXT, "atlas_next", 1, _areas.has("atlas_next"))
		_scrollbar()
	for i in pages.size():
		if pages[i]:
			var card := pages[i].card
			var lit := hover if hover == "map_%d" % i else ""
			if card.hover != lit:
				card.hover = lit
				card.queue_redraw()
	draw_pill(Rect2(96, 510, 1728, 516), 47)
	draw_hud_line(Vector2(894, 557), Vector2(894, 976), EDGE, 3)
	_roster()
	_details()

func _scrollbar() -> void:
	var track := SCROLLBAR.grow_individual(0, -11, 0, -11)
	draw_rounded(track, 7, NAVY)
	draw_rounded(track, 7, EDGE, 2)
	if _areas.has("biome_0"):
		for i in range(1, PLANETS.size()):
			var x := track.position.x + track.size.x * i / PLANETS.size()
			draw_hud_line(Vector2(x, track.position.y), Vector2(x, track.end.y), EDGE, 4)
	var thumb := _thumb()
	draw_rounded(thumb, 10, CYAN.lightened(0.25) if hover == "atlas_scroll" else CYAN)
	draw_rounded(thumb, 10, PAPER, 2)
	for x in [-9, 0, 9]:
		var at := thumb.get_center() + Vector2(x, 0)
		draw_hud_line(at + Vector2.UP * 4, at + Vector2.DOWN * 4, EDGE, 3)

func _picture_rect(card_size: Vector2) -> Rect2:
	return Rect2(Vector2(10, 10), card_size - Vector2(20, 81))

## Cadre de départ du voyage, dans le même repère que le terrain.
func picture_rect(number: int) -> Rect2:
	var i := _numbers.find(number)
	if i < 0 or not pages[i] or not pages[i].card.visible:
		return Rect2()
	var card := pages[i].card
	var picture := _picture_rect(card.size)
	picture.position += _clip.position + card.position
	return picture if MAP_ROW.encloses(picture) else Rect2()

func _map_card(i: int) -> void:
	var page := pages[i]
	var card := page.card
	var rect := Rect2(Vector2.ZERO, card.size)
	var active := i == map_index
	card.draw_pill(rect, 35, "selected" if active else "card", not card.hover.is_empty())
	var image := _picture_rect(card.size)
	var points := rounded_contour(image, 27)
	var uv := PackedVector2Array()
	# Conserver l’échelle de l’île en rognant seulement le ciel et le bas du décor.
	var extent := Vector2(image.size.x, image.size.x * 9.0 / 16.0)
	for point in points:
		uv.append((point - image.get_center()) / extent + Vector2(0.5, 0.49))
	card.draw_polygon(points, PackedColorArray([Color.WHITE]), uv, page.preview)
	if not _session.can_visit_map(page.book.level.id):
		card.draw_rounded(image, 27, Color("051b428c"))
		card.draw_circle(image.get_center(), 42, Color("051b42e6"), true, -1, true)
		card.draw_glyph("lock", image.get_center(), 2.0)
	card.draw_rounded(image, 27, Color(PALE, 0.25), 2)
	var y := rect.end.y - 36
	var number := Vector2(rect.position.x + 44, y)
	card.draw_circle(number, 24, CYAN if active else NAVY, true, -1, true)
	card.draw_label(page.book.level.number, number.x, y, 29, NAVY if active else PALE)
	card.draw_label(page.book.level.title, number.x + 42, y, 33, PAPER, true, rect.size.x - 219)
	for j in 3:
		card.draw_image(skin.images.etoile, rect.end.x - 105 + j * 34, y, 35, 1.0 if j < page.stars else 0.29)
	if active:
		card.draw_rounded(rect.grow(2), 25, CYAN, 5)

func _portrait(texture: Texture2D, center: Vector2, width: float, height: float) -> void:
	draw_image(texture, center.x, center.y, minf(width, height * texture.get_width() / texture.get_height()))

func _show_species(species: Species, center: Vector2, width: float, height: float) -> void:
	var style := current.theme.creatures[species.id]
	if species.id == "duolys":
		_portrait(style.right, center - Vector2(width * 0.21, 0), width * 0.58, height)
		_portrait(style.variants.duolys_lilas, center + Vector2(width * 0.21, 0), width * 0.58, height)
	else:
		_portrait(style.right, center, width, height)

func _discovery_tag(rect: Rect2) -> Rect2:
	# Avec deux rangées, placer les étiquettes sur les bords extérieurs.
	var y := rect.position.y - 13.0
	if rect.size.y < ROSTER.size.y:
		y = rect.position.y - 25.0 if rect.position.y == ROSTER.position.y else rect.end.y - 7.0
	return Rect2(rect.get_center().x - 58, y, 116, 32)

func _roster() -> void:
	var book := current.book
	var discoveries := book.level.discoveries
	draw_label("Bestiaire", 143, 564, 45, PAPER, true)
	draw_label(book.level.title, 607, 567, 30, CYAN, false, 470)
	for i in book.entries.size():
		var id := "mob_%d" % i
		var rect: Rect2 = _areas[id]
		var species := book.entries[i].species
		var active := i == enemy_index
		draw_pill(rect, 29, "selected" if active else "card", hover == id)
		var x := rect.get_center().x
		var compact := book.entries.size() > 5
		_show_species(species, Vector2(x, rect.position.y + (29 if compact else 68)), rect.size.x - 21, 52 if compact else 95)
		var short_name := "Fourgon" if species.id == "fourgon" else species.display_name.trim_prefix("Le ")
		draw_label(short_name, x, rect.end.y - (17 if compact else 31), 20 if compact else 24, YELLOW if species.boss else PAPER, false, rect.size.x - 12)
		if species in discoveries:
			var tag := _discovery_tag(rect)
			draw_rounded(tag, 16, YELLOW)
			draw_label("BOSS" if species.boss else "NOUVEAU", x, tag.get_center().y, 19, NAVY)
	draw_label("%d vagues" % book.level.waves.size() if book.level.waves.size() > 1 else "1 vague", 228, 841, 29, PALE)
	draw_label("•", 348, 841, 26, CYAN)
	draw_label("%d ennemis" % book.total if book.total > 1 else "1 ennemi", 492, 841, 29)
	draw_label("•", 638, 841, 26, CYAN)
	draw_coin(Vector2(678, 840), 40)
	var gain := "%d de base" % book.gold if _session.city.income_per_wave > 0 else "%d max." % book.gold
	draw_label(gain, 779, 841, 28, YELLOW, false, 145)
	var label := "Jouer au niveau %d" % book.level.number
	if book.level == _session.game.level:
		label = "Reprendre la partie" if _session.game.ongoing else "Rejouer le niveau"
	if _areas.has("visit"):
		draw_pill(_areas.visit, 34, "primary", hover == "visit")
		draw_glyph("play", Vector2(256, 938), 1.08)
		draw_label(label, 520, 939, 37, NAVY)
	else:
		draw_pill(VISIT, 34, "dim")
		draw_glyph("lock", Vector2(256, 938), 1.08)
		draw_label("Carte verrouillée", 520, 923, 32, PALE)
		draw_label("Poursuis la campagne pour y accéder.", 520, 958, 23, PALE)

func _strategies(species: Species) -> void:
	draw_label(species.display_name, 942, 569, 41, PAPER, true, 600)
	var headings := [species.role, "Stratégie ciblée", "Avec plus d’or"]
	var paragraphs := [species.rule, species.strategy, species.alternative]
	var px := 24
	# Réserver la place des trois en-têtes et ajuster la fiche la plus longue.
	while px > 17:
		var full_height := 0.0
		for paragraph in paragraphs:
			full_height += HUD_FONT.get_multiline_string_size(paragraph, HORIZONTAL_ALIGNMENT_LEFT, 833, px).y
		if full_height <= 252:
			break
		px -= 1
	var y := 625.0
	for i in paragraphs.size():
		draw_label(headings[i], 942, y, 24, YELLOW if i == 2 else CYAN, true, 830)
		draw_multiline_string(HUD_FONT, Vector2(942, y + 13 + HUD_FONT.get_ascent(px)), paragraphs[i],
				HORIZONTAL_ALIGNMENT_LEFT, 833, px, -1, PAPER)
		y += 39 + HUD_FONT.get_multiline_string_size(paragraphs[i], HORIZONTAL_ALIGNMENT_LEFT, 833, px).y
	draw_label("Luciole au départ • Débloque les %d autres modèles à l’usine." % (CityState.FACTORY_TOWERS.filter(_session.city.model_visible).size() - 1), 942, 987, 21, PALE, true, 836)

func _details() -> void:
	var species := entry.species
	if _areas.has("strategies"):
		draw_pill(_areas.strategies, 25, "selected", hover == "strategies")
		draw_label("Statistiques" if strategies else "Stratégies", 1675, 570, 27, CYAN, false, 181)
	if strategies:
		_strategies(species)
		return
	var spot := Vector2(1045, 632)
	for i in 4:
		draw_circle(spot, 101 - i * 14, Color(CYAN, 0.065), true, -1, true)
	draw_arc(spot, 101, 0, TAU, 96, Color(CYAN, 0.38), 3, true)
	draw_image(skin.images.etoile, 955, 575, 32)
	draw_image(skin.images.etoile, 1134, 689, 24)
	var portraits := current.theme.creatures[species.id].portraits
	if not portraits.is_empty():
		var preview: Texture2D = current.theme.creatures[species.id].right if portrait_index == 0 else portraits.values()[portrait_index - 1]
		_portrait(preview, spot - Vector2(0, 13), 169, 148)
		draw_pill(Rect2(984, 696, 122, 39), 19, "selected", hover == "portrait")
		draw_label("%d / %d" % [portrait_index + 1, portraits.size() + 1], 1031, 715, 22, PAPER)
		_symbol("chevronDroit", 1071, 703, 24)
	else:
		_show_species(species, spot, 184, 164)
	draw_label(species.display_name, 1184, 569, 43, PAPER, true, 369)
	var count := entry.total if wave_index < 0 else entry.counts[wave_index]
	var badge := "BOSS" if species.boss else "× %d" % count
	var tint := YELLOW if species.boss else CYAN
	var role := badge if species.role.is_empty() else badge + "   •   " + species.role
	if portrait_index > 0:
		role = "Visuel   •   " + portraits.keys()[portrait_index - 1]
	if species.strategic:
		_strategic_icon(Vector2(1199, 618), 0.66)
	draw_label(role, 1223 if species.strategic else 1186, 618, 25, tint, true, 544)
	var lines := species.guide.split("\n")
	for i in lines.size():
		draw_label(lines[i], 1186, 665 + 37 * i, 27, PALE, true, 583)
	var hp := str(entry.min_hp)
	if wave_index >= 0:
		hp = str(species.health_at(current.book.level.waves[wave_index].power))
	elif entry.min_hp != entry.max_hp:
		hp = "%d – %d" % [entry.min_hp, entry.max_hp]
	draw_rounded(Rect2(936, 750, 841, 115), 30, PANELS.card[0])
	_stat(1040, "Points de vie", hp)
	_stat(1250, "Vitesse", "%d px/s" % species.speed)
	_stat(1460, "Dégâts", str(species.hurt), true)
	draw_image(SYMBOLS.vie, 1426, 828, 41)
	_stat(1670, "Butin", str(species.loot), true)
	draw_coin(Vector2(1636, 828), 38)
	for x in [1145, 1355, 1565]:
		draw_hud_line(Vector2(x, 775), Vector2(x, 840), EDGE, 2)
	var caption := "Vagues d’apparition"
	if wave_index >= 0:
		caption = "Vague %d   •   %s" % [wave_index + 1, current.book.level.waves[wave_index].title]
		draw_rounded(_areas.all_waves, 23, Color(CYAN, 0.26 if hover == "all_waves" else 0.12))
		draw_label("Toutes les vagues", 1648, 901, 24, CYAN)
	draw_label(caption, 941, 901, 27, PAPER, true, 562)
	for i in entry.counts.size():
		var id := "wave_%d" % i
		var rect := _wave_rect(i)
		var present := entry.counts[i] > 0
		var active := i == wave_index
		var color := CYAN if active else (Color("125586") if present else Color("103563"))
		draw_rounded(rect, 18, color)
		if present:
			draw_rounded(rect, 18, PAPER if hover == id else CYAN, 2)
		draw_label(i + 1, rect.get_center().x, rect.get_center().y, 26, NAVY if active else (PAPER if present else Color("7ca2c8")))

func _stat(x: int, label: String, value: String, with_icon := false) -> void:
	draw_label(label, x, 785, 24, PALE)
	draw_label(value, x + (23 if with_icon else 0), 828, 31, PAPER, false, 192)
