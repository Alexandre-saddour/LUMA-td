class_name FactoryList
extends CardRow
## Les fiches défilent dans leur cadre. Le solde et la navigation restent fixes.

signal moved

var _session: GameSession
var _layout: HudLayout

func refresh(session: GameSession, theme_data: GameSkin, layout: HudLayout, target: String) -> void:
	_session = session
	_layout = layout
	skin = theme_data
	hover = target
	if not visible:
		configure(HudLayout.FACTORY_ROW, HudLayout.FACTORY_VISIBLE, CityState.FACTORY_TOWERS.size(), true)
		show()
	else:
		_arrange()
		queue_redraw()

func _arrange() -> void:
	_layout.arrange_factory(_session.city, offset)
	moved.emit()

func can_drag(point: Vector2) -> bool:
	return last_offset > 0 and (HudLayout.FACTORY_ROW.has_point(point) or HudLayout.FACTORY_SCROLLBAR.grow(4).has_point(point))

func thumb() -> Rect2:
	var track := HudLayout.FACTORY_SCROLLBAR
	var unit := track.size.x / _layout.factory_cards.size()
	return Rect2(track.position.x + offset * unit, track.get_center().y - 7, unit * HudLayout.FACTORY_VISIBLE, 14)

func begin_drag(point: Vector2) -> float:
	super(point)
	var track := HudLayout.FACTORY_SCROLLBAR
	if track.grow(4).has_point(point):
		var handle := thumb()
		if point.x < handle.position.x or point.x > handle.end.x:
			_move((point.x - track.position.x) * _layout.factory_cards.size() / track.size.x - HudLayout.FACTORY_VISIBLE * 0.5)
	return offset

func drag(origin: float, distance: float, scrollbar: bool) -> void:
	if scrollbar:
		_move(origin + distance * _layout.factory_cards.size() / HudLayout.FACTORY_SCROLLBAR.size.x)
	else:
		super(origin, distance, false)

func _draw() -> void:
	if not _layout:
		return
	for id in _layout.factory_cards:
		if HudLayout.FACTORY_ROW.intersects(_layout.factory_cards[id]):
			_factory_card(_session.game, id)

func _factory_card(g: Simulation, id: String) -> void:
	var city := _session.city
	var info: Dictionary = Research.TOWERS[id]
	var tower := g.level.tower(id)
	var style := _tower_skin(id)
	var tint := style.color if style else Color("#ffcf72")
	var rect := _layout.factory_cards[id]
	var x := rect.get_center().x
	var owned := city.owns_model(id)
	var locked := city.needs_research(id)
	_pill(rect, 41, "dim" if locked else "card")
	_label(info.name, x, 311, 39, skin.white, false, rect.size.x - 42)
	var center := Vector2(x, 411)
	for i in 4:
		draw_circle(center, 67 - i * 11, Color(tint, 0.1), true, -1, true)
	draw_arc(center, 67, 0, TAU, 96, Color(tint, 0.4), 3, true)
	_image(skin.images.etoile, x - 100, 378, 23)
	_image(skin.images.etoile, x + 96, 446, 18)
	if tower and style:
		_preview_tower(style, center + Vector2(0, 42), 0.90)
	else:
		_tower_portrait(id, center - Vector2(0, 5), 148)
	_label(tower.tag if tower and id != "comete" else info.cat, x, 493, 25, skin.light)
	if owned and id in CityState.PLAYABLE_TOWERS:
		for stat in CityState.UPGRADE_LIMITS:
			_upgrade_row(g, id, stat)
		return
	_line(Vector2(x - 164, 529), Vector2(x + 164, 529), Color("#ffffff35"), 2)
	if tower and id in CityState.PLAYABLE_TOWERS:
		_label("Construction  •  %d or" % g.build_cost(tower), x, 572, 27, skin.light)
	else:
		_rounded(Rect2(x - 156, 547, 312, 50), 25, Color("#36204f"))
		_label("Pas encore jouable", x, 572, 26, Color("#ffdf99"))
	if owned:
		_glyph("check", Vector2(x - 119, 645))
		_label("Modèle acquis", x + 21, 645, 31, skin.mint)
		_paragraph(info.desc, Vector2(x, 742), rect.size.x - 66)
		return
	if locked:
		_glyph("lock", Vector2(x, 634), 1.14)
		if CityState.STRATEGIC.technologie not in city.built:
			_label("Répare le", x, 704, 27, skin.light)
			_label("Centre technologique", x, 750, 30, Color("#ffdf99"))
		else:
			_label("Au Centre technologique", x, 679, 26, skin.light)
			var missing := city.research.missing_for(id)
			for i in missing.size():
				var y := 757 + (i - (missing.size() - 1) * 0.5) * 38
				_label(Research.TECH[missing[i]].name, x, y, 28, Color("#ffdf99"), false, 380)
		return
	var action := "model_" + id
	var button := _layout.model_rect(id)
	var affordable := g.gold >= CityState.MODEL_COST
	var ink := skin.plum if affordable else skin.light
	_label("Étude terminée", x, 635, 29, skin.mint)
	_pill(button, 30, "mint" if affordable else "dim", affordable and hover == action)
	_label("Acheter", x - 61, 735, 32, ink)
	_line(Vector2(x + 28, 714), Vector2(x + 28, 754), Color("#35225c45"), 3)
	_coin(Vector2(x + 65, 733), 42)
	_label(CityState.MODEL_COST, x + 115, 735, 32, ink)

func _upgrade_row(g: Simulation, id: String, stat: String) -> void:
	var label: String = {"range": "Portée", "speed": "Vitesse de tir", "cap": "Niveau max."}[stat]
	var button := _layout.upgrade_rect(id, stat)
	var center := button.get_center()
	var x := _layout.factory_cards[id].position.x + 39
	var y := center.y
	var count := _session.city.upgrade_level(id, stat)
	var limit := CityState.UPGRADE_LIMITS[stat]
	_line(Vector2(x, y - 51), Vector2(button.end.x, y - 51), Color("#ffffff30"), 2)
	_label(label, x, y - 19, 28, skin.white, true, 217)
	for i in limit:
		var bar := Rect2(x + i * (130.0 / limit), y + 13, 130.0 / limit - 5, 14)
		_rounded(bar, 7, skin.mint if i < count else Color("#301d50"))
	var value := "+%d %%" % _session.city.bonus_percent(id, stat)
	if stat == "cap":
		value = "%d / %d" % [CityState.BASE_CAP + count, CityState.BASE_CAP + limit]
	_label(value, x + 144, y + 19, 24, skin.mint if count else skin.light, true)
	if count >= limit:
		_glyph("check", center - Vector2(39, 0), 0.86)
		_label("Max.", center.x + 19, y, 27, skin.mint)
		return
	var affordable := g.gold >= CityState.UPGRADE_COST
	var ink := skin.plum if affordable else skin.light
	_pill(button, 27, "mint" if affordable else "dim", affordable and hover == "improve_%s_%s" % [id, stat])
	_label("+", center.x - 51, y + 1, 34, ink)
	_coin(center - Vector2(9, 1), 37)
	_label(CityState.UPGRADE_COST, center.x + 41, y + 1, 30, ink)
