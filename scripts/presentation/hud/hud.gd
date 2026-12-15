@tool
class_name GameHud
extends HudCanvas
## Bandeau de jeu. Aucun calcul de prix, de score ou de dégâts ici.

@export_group("Aperçu éditeur")
@export_file("*.tres") var preview_level: String
@export_file("*.tres") var preview_skin: String

var layout := HudLayout.new()
var in_full := false
var _session: GameSession
var _level: LevelDefinition
var _revision := []

func _ready() -> void:
	if Engine.is_editor_hint() and not owner and preview_level and preview_skin:
		preview(load(preview_level), load(preview_skin))

func preview(definition: LevelDefinition, theme_data: GameSkin) -> void:
	_level = definition
	skin = theme_data
	if _level:
		layout.arrange(_level.towers.size())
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
	layout.arrange(_level.towers.size())
	_revision.clear()

func refresh() -> void:
	in_full = get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	var g := _session.game
	var t := _session.selected
	var msg := _session.message
	var signature := [
		g.state, g.gold, g.life, g.wave, g.defeated, g.mobs.size(),
		_next_enemy() if g.state == "wave" else null,
		_session.modal, hover, _session.buy, _session.chosen, _session.confirm_sell,
		_session.speed, _session.sound, _session.music, in_full, _session.best,
		t, t.level if t else 0, layout.page, msg.label if msg else "",
		msg.bad if msg else false, minf(msg.time * 3.0, 1.0) if msg else 0.0,
	]
	if signature != _revision:
		_revision = signature
		$Menus.refresh(_session, skin, layout, hover, in_full)
		queue_redraw()

func hit(point: Vector2) -> String:
	return layout.hit(point, _session.modal, _session.game.state == "ready", _session.selected != null)

func next_page() -> bool:
	if layout.pages < 2:
		return false
	layout.arrange(_level.towers.size(), layout.page + 1)
	return true

func show_card(index: int) -> void:
	layout.arrange(_level.towers.size(), floori(float(index) / HudLayout.PAGE_SIZE))

func _next_enemy() -> Species:
	var g := _session.game
	for enemy in g.mobs:
		if enemy.species.boss:
			return enemy.species
	if not g.mobs.is_empty():
		return g.mobs[0].species
	return g.current_wave.next_species

func _draw() -> void:
	if not skin or not _level:
		return
	if Engine.is_editor_hint():
		if not _can_preview():
			return
		_header(1, _level.start_gold, _level.start_life, "ready", true, 1)
		_guide()
		_cards(_level.start_gold, "")
		_launch(1, _level.waves[0].groups[0].species)
		return
	var g := _session.game
	var n := clampi(g.wave + int(g.state == "ready"), 1, g.waves.size())
	var wave := g.waves[n - 1]
	_header(n, g.gold, g.life, g.state, _session.sound, _session.speed)
	_guide(wave)
	if _session.selected:
		_management(_session.selected)
	else:
		_cards(g.gold, _session.buy)
	if g.state == "wave":
		_wave_status(wave)
	else:
		_launch(n, wave.boss if wave.boss else wave.next_species)
	if _session.message:
		_toast(_session.message)


func _header(n: int, gold: int, life: int, state: String, sound: bool, speed: int) -> void:
	_pill(Rect2(32, 19, 205, 76), 38)
	_image(skin.images.monnaie, 80, 56, 52)
	_label(gold, 167, 59, 43, Color("#fff2c4"), false, 114)
	_pill(Rect2(258, 19, 162, 76), 38)
	_image(skin.images.coeur, 301, 57, 51)
	_label(life, 369, 59, 43, Color("#ffabab") if life <= 3 else skin.white)
	_pill(Rect2(636, 19, 648, 76), 38)
	_label("NIV. %d" % _level.number, 717, 57, 32, skin.mint, false, 132)
	_line(Vector2(792, 39), Vector2(792, 75), Color("#ad83ce"), 2.5)
	_label("VAGUE  %d / %d" % [n, _level.waves.size()], 930, 58, 33, skin.white, false, 242)
	var count := _level.waves.size()
	var start := clampi(n - 5, 0, maxi(0, count - 10))
	for i in range(start, mini(count, start + 10)):
		var p := Vector2(1071 + (i - start) * minf(24, 193.0 / mini(count, 10)), 57)
		draw_circle(p, 8.5, Color("#22123f"), true, -1, true)
		if i < n - 1 or state == "won":
			draw_circle(p, 7, skin.mint, true, -1, true)
		elif i == n - 1:
			_image(skin.images.etoile, p.x, p.y, 25)
		else:
			draw_circle(p, 6, Color("#8461a5"), true, -1, true)
	_round_button(HudLayout.HEADER.help, "help", "?")
	_round_button(HudLayout.HEADER.sound, "sound", "audio" if sound else "mute")
	_round_button(HudLayout.HEADER.speed, "speed", "×%d" % speed)
	_round_button(HudLayout.HEADER.pause, "pause", "pause")


func _guide(wave: WaveRun = null) -> void:
	var title := _level.title
	var hint := ["Choisis une tour,", "puis un socle +."]
	if _session and _session.buy:
		title = _level.tower(_session.buy).display_name
		hint = ["Touche un + pour", "placer cette tour."]
	elif _session and _session.selected:
		title = "Tour sélectionnée"
		hint = ["Améliore-la ou", "vends-la."]
	elif _session and _session.chosen >= 0:
		title = "Socle choisi"
		hint = ["Choisis une tour", "ci-contre."]
	elif wave and wave.boss:
		title = wave.definition.title
		hint = ["%d cœurs en jeu." % wave.boss.hurt, "Arrête le boss !"]
	elif _session and _session.game.state == "ready" and _session.game.wave > 0:
		title = "Vague %d réussie" % _session.game.wave
		hint = ["+%d cristaux" % _session.game.current_wave.income, "Prépare la suite."]
	elif _session and _session.game.state == "wave":
		title = wave.definition.title
		hint = ["En chemin", "%d sur %d" % [_session.game.mobs.size(), wave.size]]
	_pill(Rect2(66, 902, 362, 140), 41)
	_image(skin.images.pilote, 99, 967, 170)
	_label(title, 188, 934, 27, skin.mint, true, 223)
	_label(hint[0], 188, 978, 25, skin.white, true, 222)
	_label(hint[1], 188, 1008, 25, skin.white, true, 222)


func _cards(gold: int, buy: String) -> void:
	for index in layout.cards:
		var info := _level.towers[index]
		var style := skin.towers[info.id]
		var rect := layout.cards[index]
		var x := rect.position.x
		var price := info.ranks[0].cost
		var off := gold < price
		var chosen := buy == info.id
		var look := "selected" if chosen else ("dim" if off else "card")
		_pill(rect, 35, look, hover == "buy%d" % index)
		_image(style.icon, x + 64, 970, style.icon_width, 0.62 if off else 1.0)
		_label(info.display_name, x + 127, 935, 34, skin.mint if chosen else skin.white, true, rect.size.x - 143)
		_label(info.tag, x + 127, 974, 24, Color("#e7d8ff"), true, rect.size.x - 143)
		_image(skin.images.monnaie, x + 144, 1011, 34)
		_label(price, x + 171, 1013, 30, Color("#ffb5af") if off else Color("#ffeba0"), true, rect.size.x - 183)
	if layout.pages > 1:
		_pill(HudLayout.NEXT_PAGE, 30, "card", hover == "page")
		_label("%d/%d  ›" % [layout.page + 1, layout.pages], 1375, 970, 31, skin.white, false, 108)


func _management(tower: TowerState) -> void:
	var info := tower.definition
	var style := skin.towers[info.id]
	var cost := tower.next_rank.cost if tower.next_rank else 0
	_pill(Rect2(451, 902, 994, 140), 39)
	_image(style.icon, 513, 970, 87)
	_label("%s  ·  Niv. %d" % [info.display_name, tower.level + 1], 578, 940, 32, style.color, true, 244)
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
		_image(skin.images.monnaie, 937, 995, 32)
		_label(cost, 962, 997, 28, Color("#ffbcb4") if disabled else skin.plum, true)
	else:
		_label("Niveau max.", 966, 971, 31, skin.mint)
	_pill(HudLayout.MANAGE.sell, 29, "red" if _session.confirm_sell else "card", hover == "sell")
	_label("Confirmer" if _session.confirm_sell else "Vendre", 1218, 952, 29)
	_image(skin.images.monnaie, 1184, 996, 31)
	_label("+%d" % _session.game.refund(tower.slot), 1206, 997, 27, Color("#ffe9a7"), true)
	_round_button(HudLayout.MANAGE.cancel, "cancel", "x")


func _wave_status(wave: WaveRun) -> void:
	var remaining := wave.size - wave.resolved
	_pill(HudLayout.START, 42)
	_image(skin.creatures[_next_enemy().id].right, 1538, 963, 80)
	_label("%d créature%s" % [remaining, "" if remaining == 1 else "s"], 1598, 944, 32, skin.white, true, 256)
	_label("restante" if remaining == 1 else "restantes", 1598, 979, 25, skin.light, true)
	_rounded(Rect2(1505, 1008, 344, 12), 6, Color("#231643"))
	var progress := maxf(9.0, 344.0 * wave.resolved / wave.size)
	_rounded(Rect2(1505, 1008, progress, 12), 6, skin.mint)


func _launch(n: int, enemy: Species) -> void:
	_pill(HudLayout.START, 42, "mint", hover == "start")
	_glyph("play", Vector2(1525, 971), 1.08)
	_label("LANCER", 1566, 948, 40, skin.plum, true)
	_label("Vague %d" % n, 1566, 997, 31, Color("#33446a"), true)
	_image(skin.creatures[enemy.id].right, 1815, 968, 99)


func _toast(message: Dictionary) -> void:
	var fade := clampf(message.time * 3.0, 0.0, 1.0)
	var w := minf(1250.0, skin.font.get_string_size(message.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x + 108)
	var rect := Rect2(960 - w * 0.5, 794, w, 66)
	var edge := Color("#ffa195") if message.bad else Color("#93f1cf")
	var ink := Color("#ffc2ad") if message.bad else Color("#f4fcdf")
	_rounded(rect, 33, Color(Color("#28184a"), fade * 0.94), 0, false)
	_rounded(rect.grow(1.5), 35, Color(edge, fade), 3, false)
	_label(message.label, 960, 828, 29, Color(ink, fade), false, w - 40)
