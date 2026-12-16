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
	var look := "selected" if chosen else ("dim" if off else "card")
	_pill(rect, 31, look, hover == "buy%d" % index)
	var x := rect.position.x + 106
	var y := rect.get_center().y
	var width := rect.end.x - x - 13
	_image(style.icon, rect.position.x + 54, y, style.icon_width * 0.85, 0.62 if off else 1.0)
	_label(info.display_name, x, y - 37, 32, skin.mint if chosen else skin.white, true, width)
	_label(info.tag, x, y + 1, 23, Color("#e7d8ff"), true, width)
	if locked:
		_glyph("lock", Vector2(x + 11, y + 39), 0.70)
		var status := "Verrouillée" if _session.city.needs_research(info.id) else "À l’usine"
		_label(status, x + 29, y + 40, 23, skin.light, true, width - 29)
	elif price == 0:
		_label("Offerte", x, y + 40, 27, skin.mint, true, width)
	else:
		_coin(Vector2(x + 16, y + 39), 32)
		_label(price, x + 41, y + 40, 29, Color("#ffb5af") if off else Color("#ffeba0"), true, width - 41)
