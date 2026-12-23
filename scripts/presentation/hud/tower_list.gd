@tool
class_name TowerList
extends CardRow
## Le décalage de la rangée se mesure en largeurs de carte, espace compris.

var _layout: HudLayout
var _level: LevelDefinition
var _catalog: Array[TowerDefinition]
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
	_catalog = game.catalog if game else level.playable_towers()
	configure(HudLayout.TOWER_ROW, HudLayout.VISIBLE_TOWERS, _catalog.size(), reset)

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
	for slot in _layout.cards:
		_card(slot, _layout.cards[slot])

func _card(index: int, rect: Rect2) -> void:
	var info := _catalog[index]
	var style := skin.towers[info.id]
	var price := _game.build_cost(info) if _game else info.ranks[0].cost
	var locked := _session != null and not _session.city.can_build_tower(info.id)
	var off := not _game.can_build(info) if _game else _level.start_gold < price
	var chosen := _session != null and _session.buy == info.id
	var x := rect.position.x
	var y := rect.position.y
	_hud_card(rect, "buy%d" % index, chosen, false, off and not chosen)
	var tex := style.icon
	var width := 92.0 * minf(1, float(tex.get_width()) / tex.get_height())
	draw_image(tex, x + 57, y + 60, width, 0.72 if off else 1.0)
	draw_text_at(info.display_name, x + 114, y + 34, 25, HUD_INK, rect.size.x - 124)
	draw_text_at(info.tag, x + 114, y + 64, 21, HUD_MUTED, rect.size.x - 124)
	if locked:
		draw_glyph("lock", Vector2(x + 124, y + 92), 0.65)
		var status := "À étudier" if _session.city.needs_research(info.id) else "À l’usine"
		draw_text_at(status, x + 145, y + 100, 21, HUD_MUTED, rect.size.x - 184)
	elif price == 0:
		draw_text_at("Offerte", x + 114, y + 101, 24, HUD_SKY, rect.size.x - 153)
	else:
		draw_coin(Vector2(x + 126, y + 91), 28)
		if _game and not off and price > _game.gold:
			draw_text_at("%d · Prêt" % price, x + 149, y + 101, 24, HUD_SKY, rect.size.x - 190)
		else:
			draw_text_at(price, x + 149, y + 101, 25, Color("ffacaf") if off else HUD_GOLD, rect.size.x - 190)
	if index < 9:
		var key := Rect2(rect.end.x - 39, rect.end.y - 37, 27, 27)
		draw_rounded(key, 7, HUD_SKY if chosen else Color("0a2043b0"))
		draw_label(index + 1, key.get_center().x, key.get_center().y, 18, NAVY if chosen else HUD_MUTED)
