@tool
class_name GameHud
extends HudCanvas
## Bandeau de jeu. Aucun calcul de prix, de score ou de dégâts ici.

@export_group("Aperçu éditeur")
@export_file("*.tres") var preview_level: String
@export_file("*.tres") var preview_skin: String

var layout := HudLayout.new()
var camera: TerrainCamera
var in_full := false
var _session: GameSession
var _level: LevelDefinition
var _revision := []
@onready var towers: TowerList = $Tours/Cartes
@onready var factory: FactoryList = $Menus/Usine/Cartes
@onready var atlas: MapAtlas = $Atlas
@onready var city: CityView = $Ville
@onready var research_tree: ResearchTree = $Recherches

func _ready() -> void:
	if Engine.is_editor_hint() and not owner and preview_level and preview_skin:
		preview(load(preview_level), load(preview_skin))

func preview(definition: LevelDefinition, theme_data: GameSkin) -> void:
	_level = definition
	skin = theme_data
	towers.visible = _level != null and skin != null and _can_preview()
	if towers.visible:
		towers.setup(layout, _level, skin)
	queue_redraw()

func _can_preview() -> bool:
	if not skin.common_error().is_empty():
		return false
	if _level.waves.is_empty() or not _level.waves[0] or _level.waves[0].groups.is_empty():
		return false
	var group := _level.waves[0].groups[0]
	if not group or not group.species or not skin.creatures.get(group.species.id) or not skin.creatures[group.species.id].right:
		return false
	for definition in _level.towers:
		if not definition or definition.ranks.is_empty() or not definition.ranks[0]:
			return false
		if not skin.towers.get(definition.id) or not skin.towers[definition.id].icon:
			return false
	return true

func bind(session: GameSession, theme_data: GameSkin) -> void:
	_session = session
	_level = session.game.level
	skin = theme_data
	city.bind(session, theme_data)
	layout.pilot_tab = SkinCollection.PILOTS.keys().find(SkinCollection.pilot_id(session.collection.current("pilote")))
	layout.arrange_skins(_level, skin)
	towers.setup(layout, _level, skin, _session)
	_revision.clear()

func refresh() -> void:
	in_full = get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	var g := _session.game
	var t := _session.selected
	var msg := _session.message
	var signature := [
		g.state, g.gold, g.needs_gold, g.life, g.wave, g.defeated, g.mobs.size(), camera.zoom if camera else 1.0,
		_wave_icon() if g.state == "wave" else null,
		_session.modal, ceili(_session.retry_in), hover, _session.buy, _session.chosen, _session.confirm_sell,
		_session.speed, _session.sound, _session.music, in_full, _session.best, _session.city.shop_count,
		_session.city.research.learned.size(), layout.can_scroll_left, layout.can_scroll_right,
		t, t.level if t else 0, msg.label if msg else "",
		msg.bad if msg else false, minf(msg.time * 3.0, 1.0) if msg else 0.0,
	]
	if signature != _revision:
		_revision = signature
		towers.visible = t == null
		towers.hover = hover
		towers.queue_redraw()
		if _session.modal == "factory":
			factory.refresh(_session, skin, layout, hover)
		else:
			factory.hide()
		$Menus.refresh(_session, skin, layout, hover, in_full)
		if _session.modal == "tech":
			research_tree.refresh(_session, skin, layout, hover)
		else:
			research_tree.visible = false
		atlas.visible = _session.modal == "atlas"
		if atlas.visible:
			atlas.hover = hover
			atlas.queue_redraw()
		city.visible = _session.visiting_city
		if city.visible:
			city.hover = hover if _session.modal == "city" else ""
			city.queue_redraw()
		queue_redraw()

func hit(point: Vector2) -> String:
	if _session.modal == "city":
		return city.hit(point)
	if camera and _session.modal == "":
		for id in HudLayout.ZOOM:
			if HudLayout.ZOOM[id].has_point(point):
				return id
	var action := layout.hit(point, _session.modal, _session.game.state == "ready", _session.selected != null)
	return "" if action == "city" and not _session.can_visit_city else action

func shop_tab(index: int) -> void:
	layout.skin_tab = posmod(index, HudLayout.SKIN_TABS.size())
	layout.arrange_skins(_level, skin)
	_revision.clear()

func shop_building(index: int) -> void:
	layout.building_tab = posmod(index, HudLayout.CITY_TABS.size())
	shop_tab(HudLayout.SKIN_TABS.find("ville"))

func shop_collection(index: int) -> void:
	layout.tower_tab = posmod(index, layout.tower_tabs.size())
	shop_tab(HudLayout.SKIN_TABS.find("tours"))

func shop_pilot(index: int) -> void:
	layout.pilot_tab = posmod(index, SkinCollection.PILOTS.size())
	shop_tab(HudLayout.SKIN_TABS.find("pilote"))

func _wave_icon() -> Texture2D:
	var g := _session.game
	for enemy in g.mobs:
		if enemy.species.boss:
			var style := skin.creatures[enemy.species.id]
			return style.charge if enemy.charging and style.charge else style.right
	var species := g.mobs[0].species if not g.mobs.is_empty() else g.current_wave.next_species
	return skin.creatures[species.id].right

func _draw() -> void:
	if not skin or not _level:
		return
	if Engine.is_editor_hint():
		if not _can_preview():
			return
		_header(1, _level.start_gold, _level.start_life, "ready", true, 1)
		_guide()
		_tower_arrows()
		_launch(1, _level.waves[0].groups[0].species)
		return
	var g := _session.game
	var n := clampi(g.wave + int(g.state == "ready"), 1, g.waves.size())
	var wave := g.waves[n - 1]
	_header(n, g.gold, g.life, g.state, _session.sound, _session.speed)
	if camera:
		_camera_buttons()
	_guide(wave)
	if _session.selected:
		_management(_session.selected)
	else:
		_tower_arrows()
	if g.state == "wave":
		_wave_status(wave)
	else:
		_launch(n, wave.boss if wave.boss else wave.next_species)
	if _session.message:
		_toast(_session.message)


func _camera_buttons() -> void:
	var zone: Rect2 = HudLayout.ZOOM.zoom_in.merge(HudLayout.ZOOM.zoom_out)
	_pill(zone, 36)
	for id in HudLayout.ZOOM:
		var center: Vector2 = HudLayout.ZOOM[id].get_center()
		var available := camera.zoom < TerrainCamera.MAXIMUM if id == "zoom_in" else camera.zoom > 1.0
		var ink := skin.white if available else Color("#ab94c4")
		if hover == id and available:
			draw_circle(center, 28, Color("#ffffff21"), true, -1, true)
			ink = skin.mint
		if id == "overview":
			for sign_xy in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				var corner: Vector2 = center + sign_xy * Vector2(16, 13)
				_line(corner, corner - sign_xy * Vector2(9, 0), ink, 4)
				_line(corner, corner - sign_xy * Vector2(0, 7), ink, 4)
			draw_circle(center, 3.5, ink, true, -1, true)
		else:
			_line(center - Vector2(13, 0), center + Vector2(13, 0), ink)
			if id == "zoom_in":
				_line(center - Vector2(0, 13), center + Vector2(0, 13), ink)

func _header(n: int, gold: int, life: int, state: String, sound: bool, speed: int) -> void:
	_gold_balance(Vector2(32, 19), gold)
	_pill(Rect2(335, 19, 166, 76), 38)
	_image(skin.images.coeur, 380, 57, 49)
	_label(life, 449, 59, 41, Color("#ffabab") if life <= 3 else skin.white)
	_pill(Rect2(522, 19, 604, 76), 38)
	_label("NIV. %d" % _level.number, 587, 57, 30, skin.mint, false, 103)
	_line(Vector2(650, 39), Vector2(650, 75), Color("#ad83ce"), 2.5)
	_label("VAGUE  %d / %d" % [n, _level.waves.size()], 765, 58, 30, skin.white, false, 206)
	var count := _level.waves.size()
	var start := clampi(n - 6, 0, maxi(0, count - 12))
	for i in range(start, mini(count, start + 12)):
		var p := Vector2(892 + (i - start) * 19, 57)
		draw_circle(p, 8, Color("#22123f"), true, -1, true)
		if i < n - 1 or state == "won":
			draw_circle(p, 7, skin.mint, true, -1, true)
		elif i == n - 1:
			_image(skin.images.etoile, p.x, p.y, 23)
		else:
			draw_circle(p, 6, Color("#8461a5"), true, -1, true)
	_city_button(HudLayout.HEADER.city, state != "wave")
	_skins_button(HudLayout.HEADER.skins)
	_round_button(HudLayout.HEADER.sound, "sound", "audio" if sound else "mute")
	_round_button(HudLayout.HEADER.speed, "speed", "×%d" % speed)
	_round_button(HudLayout.HEADER.pause, "pause", "pause")


func _guide(wave: WaveRun = null) -> void:
	var title := _level.title
	var hint := ["Choisis une tour,", "puis un socle +."]
	if _session and _session.buy:
		title = _level.tower(_session.buy).display_name
		hint = ["Touche un + pour", "placer cette tour."]
	elif _session and _session.game.needs_gold and _session.game.state == "ready":
		if _level.fallback_tower.is_empty():
			title = "À court d’or ?"
			hint = ["Rejoue le jardin", "pour en gagner."]
		else:
			title = "Tour offerte"
			var choice := "Choisis %s" % _level.tower(_level.fallback_tower).display_name
			hint = [choice + ",", "puis un socle +."] if _session.chosen < 0 else [choice, "pour la placer."]
	elif _session and _session.selected:
		var selected := _session.selected
		var reach := _session.city.bonus_percent(selected.definition.id, "range")
		var speed := _session.city.bonus_percent(selected.definition.id, "speed")
		title = "Tour sélectionnée"
		hint = ["Améliore-la ou", "vends-la."]
		if reach > 0 or speed > 0:
			title = "Bonus de l’usine"
			hint = ["Portée   +%d %%" % reach, "Vitesse de tir   +%d %%" % speed]
		elif not selected.next_rank:
			hint = ["Niveau maximal", "atteint !"] if selected.max_level == selected.definition.ranks.size() else ["Monte la limite", "à l’usine."]
	elif _session and _session.chosen >= 0:
		title = "Socle choisi"
		hint = ["Choisis une tour", "ci-contre."]
	elif wave and wave.boss:
		title = wave.definition.title
		var warning := "Il accélère à mi-vie !" if wave.boss.charge_factor > 1.0 else "Arrête le boss !"
		hint = ["%d cœurs en jeu." % wave.boss.hurt, warning]
	elif _session and _session.game.state == "ready" and _session.game.wave > 0:
		title = "Vague %d réussie" % _session.game.wave
		var previous := _session.game.current_wave
		hint = ["+%d or" % previous.income, "Bonus inclus"]
		if previous.shop_income > 0:
			hint[1] = "dont %d de la banque" % previous.shop_income
	elif _session and _session.game.state == "wave":
		title = wave.definition.title
		hint = ["En chemin", "%d sur %d" % [_session.game.mobs.size(), wave.size]]
	_pill(Rect2(66, 902, 362, 140), 41)
	var pilot := _session.collection.current("pilote") if _session else "pilote"
	var portrait := HudLayout.PILOT_PORTRAIT
	var center := portrait.get_center()
	_image(skin.pilot_texture(pilot), center.x, center.y, portrait.size.x)
	var badge := portrait.end - Vector2(30, 31)
	draw_circle(badge, 24, skin.plum, true, -1, true)
	draw_circle(badge, 20, skin.white if hover == "pilots" else skin.mint, true, -1, true)
	for direction: int in [-1, 1]:
		var tip := badge + Vector2(10, -5) * direction
		_line(tip, tip - Vector2(20, 0) * direction, skin.plum, 3.5)
		_line(tip, tip - Vector2(5, 5) * direction, skin.plum, 3.5)
	_label(title, 188, 934, 27, skin.mint, true, 223)
	_label(hint[0], 188, 978, 25, skin.white, true, 222)
	_label(hint[1], 188, 1008, 25, skin.white, true, 222)


func _tower_arrows() -> void:
	if layout.scrollable:
		_arrow(HudLayout.TOWER_ARROWS.tower_prev, "tower_prev", -1, layout.can_scroll_left)
		_arrow(HudLayout.TOWER_ARROWS.tower_next, "tower_next", 1, layout.can_scroll_right)


func _management(tower: TowerState) -> void:
	var info := tower.definition
	var style := skin.towers[info.id]
	var cost := tower.next_rank.cost if tower.next_rank else 0
	_pill(Rect2(451, 902, 994, 140), 39)
	_image(style.icon, 513, 970, 87)
	_label("%s  ·  Niv. %d/%d" % [info.display_name, tower.level + 1, tower.max_level], 578, 940, 32, style.color, true, 244)
	var damage := "Dégâts  %d" % tower.rank.damage
	if tower.next_rank:
		damage += " → %d" % tower.next_rank.damage
	_label(damage, 578, 980, 24, skin.white, true, 244)
	var detail := info.tag
	if tower.rank.slow > 0:
		detail = "Ralentit de %d %%" % roundi(tower.rank.slow * 100)
	elif tower.rank.blast > 0:
		detail = "Dégâts de zone"
	_label(detail, 578, 1011, 23, skin.light, true, 244)
	var disabled := not tower.next_rank or _session.game.gold < cost
	_pill(HudLayout.MANAGE.upgrade, 29, "dim" if disabled else "mint", hover == "upgrade")
	if cost > 0:
		_label("Améliorer", 966, 952, 31, skin.white if disabled else skin.plum)
		_coin(Vector2(937, 995), 32)
		_label(cost, 962, 997, 28, Color("#ffbcb4") if disabled else skin.plum, true)
	elif tower.max_level < info.ranks.size():
		_label("Niv. %d à l’usine" % (tower.max_level + 1), 966, 971, 28, skin.light)
	else:
		_label("Niveau max.", 966, 971, 31, skin.mint)
	_pill(HudLayout.MANAGE.sell, 29, "red" if _session.confirm_sell else "card", hover == "sell")
	var refund := _session.game.refund(tower.slot)
	_label("Confirmer" if _session.confirm_sell else ("Vendre" if refund else "Retirer"), 1218, 952, 29)
	if refund:
		_coin(Vector2(1184, 996), 31)
		_label("+%d" % refund, 1206, 997, 27, Color("#ffe9a7"), true)
	else:
		_label("Tour offerte", 1218, 997, 24, skin.light)
	_round_button(HudLayout.MANAGE.cancel, "cancel", "x")


func _wave_status(wave: WaveRun) -> void:
	var remaining := wave.size - wave.resolved
	_pill(HudLayout.START, 42)
	_image(_wave_icon(), 1538, 963, 80)
	_label("%d créature%s" % [remaining, "" if remaining == 1 else "s"], 1598, 944, 32, skin.white, true, 256)
	_label("restante" if remaining == 1 else "restantes", 1598, 979, 25, skin.light, true)
	_rounded(Rect2(1505, 1008, 344, 12), 6, Color("#231643"))
	var progress := maxf(9.0, 344.0 * wave.resolved / wave.size)
	_rounded(Rect2(1505, 1008, progress, 12), 6, skin.mint)


func _launch(n: int, enemy: Species) -> void:
	_pill(HudLayout.START, 42, "mint", hover == "start")
	_glyph("play", Vector2(1513, 971), 1.05)
	_label("LANCER", 1552, 948, 40, skin.plum, true)
	_label("Vague %d" % n, 1552, 997, 28, Color("#33446a"), true, 119)
	var reward := _level.waves[n - 1].reward
	if _session:
		reward += _session.city.income_per_wave
	if reward > 0:
		_coin(Vector2(1694, 996), 34)
		_label("+%d" % reward, 1717, 997, 26, skin.plum, true, 50)
	_image(skin.creatures[enemy.id].right, 1820, 968, 98)


func _toast(message: Dictionary) -> void:
	var fade := clampf(message.time * 3.0, 0.0, 1.0)
	var w := minf(1250.0, skin.font.get_string_size(message.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x + 108)
	var rect := Rect2(960 - w * 0.5, 794, w, 66)
	var edge := Color("#ffa195") if message.bad else Color("#93f1cf")
	var ink := Color("#ffc2ad") if message.bad else Color("#f4fcdf")
	_rounded(rect, 33, Color(Color("#28184a"), fade * 0.94), 0, false)
	_rounded(rect.grow(1.5), 35, Color(edge, fade), 3, false)
	_label(message.label, 960, 828, 29, Color(ink, fade), false, w - 40)
