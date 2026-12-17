@tool
class_name TowerList
extends CardRow
## Le décalage de la rangée se mesure en largeurs de carte, espace compris.

var _layout: HudLayout
var _level: LevelDefinition
var _session: GameSession
var _game: Simulation

func setup(layout: HudLayout, level: LevelDefinition, theme_data: GameSkin, session: GameSession = null) -> void:
	_layout = layout
	_level = level
	_session = session
	skin = theme_data
	var game := session.game if session else null
	var reset := game != _game or not session
	_game = game
	configure(HudLayout.TOWER_ROW, HudLayout.VISIBLE_TOWERS, level.towers.size(), reset)

func _arrange() -> void:
	_layout.arrange(_level.towers.size(), offset)

func show_card(index: int) -> void:
	# Un raccourci conserve l’ordre visible si la tour est déjà dans le cadre.
	stop_scroll()
	if not _layout.cards.has(index):
		_target = index - floori(HudLayout.VISIBLE_TOWERS * 0.5)
		stop_scroll()

func _draw() -> void:
	if not skin or not _level:
		return
	var gold := _game.gold if _game else _level.start_gold
	for slot in _layout.cards:
		_card(slot, _layout.cards[slot], gold)

func _card(index: int, rect: Rect2, gold: int) -> void:
	var info := _level.towers[index]
	var style := skin.towers[info.id]
	var price := _game.build_cost(info) if _game else info.ranks[0].cost
	var locked := _session != null and not _session.city.can_build_tower(info.id)
	var off := locked or gold < price
	var chosen := _session != null and _session.buy == info.id
	var x := rect.position.x
	var y := rect.position.y
	var active := hover == "buy%d" % index
	var border := CYAN if chosen or active else EDGE
	var fill := Color("104d79") if chosen else Color("0e315f")
	_frame(rect, 20, fill.lightened(0.06) if active else fill, border, 4 if chosen else 2)
	_symbol("fond%d" % (index % 3), x + 3, y + 10, 131)
	var tex := style.icon
	var width := 117.0 * minf(1, float(tex.get_width()) / tex.get_height())
	_image(tex, x + 68.5, y + 75.5, width, 0.68 if off else 1.0)
	_text_at(info.display_name, x + 139, y + 42, 30, PAPER, 124)
	_text_at(info.tag, x + 139, y + 78, 23, PALE, 155)
	if locked:
		_glyph("lock", Vector2(x + 149, y + 115), 0.68)
		var status := "Verrouillée" if _session.city.needs_research(info.id) else "À l’usine"
		_text_at(status, x + 168, y + 123, 23, PALE, 134)
	elif price == 0:
		_text_at("Offerte", x + 139, y + 126, 29, CYAN, 155)
	else:
		_symbol("or", x + 136, y + 97, 34)
		_text_at(price, x + 180, y + 126, 31, Color("ffacaf") if off else YELLOW, 101)
	if index < 9:
		_frame(Rect2(x + 265, y + 12, 32, 32), 8, CYAN if chosen else Color("081f44"),
				CYAN if chosen else Color("3c6592"))
		_text_at(index + 1, x + 281, y + 36, 21, NAVY if chosen else PALE, 27, HORIZONTAL_ALIGNMENT_CENTER)
