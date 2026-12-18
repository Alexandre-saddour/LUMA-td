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
@onready var shop: SkinShop = $Boutique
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
	research_tree.city_view = city
	layout.pilot_tab = SkinCollection.PILOTS.keys().find(SkinCollection.pilot_id(session.collection.current("pilote")))
	shop.bind(session, skin, layout, city)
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
		_session.speed, _session.sound, _session.music, in_full, _session.best, _session.city.built.size(),
		_session.city.research.learned.size(), layout.can_scroll_left, layout.can_scroll_right,
		t, t.level if t else 0, t.priority if t else "", t.prioritize_strategic if t else false,
		msg.label if msg else "",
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
		if _session.modal in ["skins", "purchase"]:
			shop.refresh(hover)
		else:
			shop.hide()
		if _session.modal in ["tech", "lab", "workshop"]:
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
			city.actualiser()
		queue_redraw()

func hit(point: Vector2) -> String:
	if _session.modal in ["skins", "purchase"]:
		return shop.hit(point)
	if _session.modal == "city":
		return city.hit(point)
	if _session.modal in ["tech", "lab", "workshop"] and research_tree.outside_dialog(point):
		return "tech_close"
	if camera and _session.modal == "":
		for id in HudLayout.ZOOM:
			if HudLayout.ZOOM[id].has_point(point):
				return id
	var action := layout.hit(point, _session.modal, _session.game.state == "ready", _session.selected != null)
	if action == "targeting" and not _session.selected.can_configure_targeting:
		return ""
	return "" if action == "city" and not _session.can_visit_city else action

func combat_actions() -> Array:
	var actions := HudLayout.HEADER.keys()
	if not _session.can_visit_city:
		actions.erase("city")
	if camera:
		if camera.zoom < TerrainCamera.MAXIMUM:
			actions.append("zoom_in")
		if camera.zoom > 1:
			actions.append_array(["overview", "zoom_out"])
	actions.append("pilots")
	if _session.selected:
		actions.append_array(HudLayout.MANAGE.keys())
		if not _session.selected.can_configure_targeting:
			actions.erase("targeting")
	else:
		for slot in layout.cards:
			actions.append("buy%d" % slot)
	if _session.game.state == "ready":
		actions.append("start")
	return actions

func _wave_icon() -> Texture2D:
	var g := _session.game
	for enemy in g.mobs:
		if enemy.species.boss:
			var style := skin.creatures[enemy.species.id]
			return style.frame(enemy, g.time)
	if not g.mobs.is_empty():
		var mob := g.mobs[0]
		return skin.creatures[mob.species.id].frame(mob, g.time)
	return skin.creatures[g.current_wave.next_species.id].right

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
	_zoom_strip(Rect2(1809, 108, 84, 184), HudLayout.ZOOM, camera.zoom, TerrainCamera.MAXIMUM)

func _header(n: int, gold: int, life: int, state: String, sound: bool, speed: int) -> void:
	_top(gold)
	_symbol("vie", 318, 23, 50)
	_text_at(life, 380, 62, 40, Color("ffacaf") if life <= 3 else PAPER, 80)
	_rounded(Rect2(723, 19, 116, 39), 12, Color("155176"))
	_text_at("NIV. %d" % _level.number, 781, 47, 24, CYAN, 102, HORIZONTAL_ALIGNMENT_CENTER)
	var count := _level.waves.size()
	var caption := "Victoire !" if state == "won" else "Vague %d / %d" % [n, count]
	_text_at(caption, 997, 52, 37, PAPER, 282, HORIZONTAL_ALIGNMENT_CENTER)
	_symbol("drapeau", 1159, 19, 41)
	var start := clampi(n - 6, 0, maxi(0, count - 12))
	var visible_count := mini(count, 12)
	for i in visible_count:
		var step := 516.0 / visible_count
		var number := start + i + 1
		var color := YELLOW if number == n and state != "won" else CYAN
		_rounded(Rect2(704 + step * i, 76, step - 7, 11), 6, color if number <= n else Color("224c79"))
	_city_button(HudLayout.HEADER.city, state != "wave")
	_skins_button(HudLayout.HEADER.skins)
	_round_button(HudLayout.HEADER.sound, "sound", "son" if sound else "muet")
	_round_button(HudLayout.HEADER.speed, "speed", "×%d" % speed)
	_round_button(HudLayout.HEADER.pause, "pause", "pause")
	_symbol("bas", 0, 872, 1920, 208)

func _guide(wave: WaveRun = null) -> void:
	var title := _level.title
	var hint := ["Choisis une tour,", "puis un socle +."]
	if _session and _session.buy:
		hint = ["Place " + _level.tower(_session.buy).display_name, "sur un socle libre."]
	elif _session and _session.game.needs_gold and _session.game.state == "ready":
		if _level.fallback_tower.is_empty():
			title = "À court d’or ?"
			hint = ["Rejoue le jardin", "pour en gagner."]
		else:
			var choice := "Choisis %s" % _level.tower(_level.fallback_tower).display_name
			if _session.chosen >= 0 and _level.fallback_tower == "luciole":
				title = "Portée de Luciole"
			hint = [choice + ",", "puis un socle +."] if _session.chosen < 0 else [choice, "pour la placer."]
	elif _session and _session.selected:
		var selected := _session.selected
		var reach := _session.city.bonus_percent(selected.definition.id, "range")
		var speed := _session.city.bonus_percent(selected.definition.id, "speed")
		title = "Tour sélectionnée"
		if not selected.can_target:
			hint = ["Ralentit tous les", "ennemis à portée."]
		elif not selected.can_configure_targeting:
			hint = ["Étudie le ciblage", "au Centre."]
		else:
			hint = ["Choisis sa cible", "ou améliore-la."]
		if reach > 0 or speed > 0:
			title = "Bonus de l’usine"
			hint = ["Portée   +%d %%" % reach, "Vitesse de tir   +%d %%" % speed]
		elif not selected.next_rank:
			hint = ["Niveau maximal", "atteint !"] if selected.max_level == selected.definition.ranks.size() else ["Monte la limite", "à l’usine."]
	elif _session and _session.chosen >= 0:
		title = "Portée de Luciole" if _level.tower("luciole") else "Socle choisi"
		hint = ["Choisis une tour", "ci-contre."]
	elif wave and wave.boss:
		title = wave.definition.title
		hint = ["%d cœurs en jeu." % wave.boss.hurt, wave.boss.role if wave.boss.role else "Arrête le boss !"]
	elif _level.discovery and _session and _session.game.wave == 0:
		var next := _level.discovery
		title = next.display_name
		hint = ["Boss • vague 12" if next.boss else "Nouvelle espèce", next.role]
	elif _session and _session.game.state == "ready" and _session.game.wave > 0:
		title = "Vague %d réussie" % _session.game.wave
		var previous := _session.game.current_wave
		hint = ["+%d or" % previous.income, "Bonus inclus"]
		if previous.city_income > 0:
			hint[1] = "dont %d de la ville" % previous.city_income
	elif _session and _session.game.state == "wave":
		title = wave.definition.title
		hint = ["En chemin", "%d sur %d" % [wave.size - wave.resolved, wave.size]]
	var pilot := _session.collection.current("pilote") if _session else "pilote"
	var tex := skin.pilot_texture(pilot)
	var span := 172.0 * minf(1, float(tex.get_width()) / tex.get_height())
	draw_circle(Vector2(102, 970), 84, Color("0d5295"), true, -1, true)
	draw_arc(Vector2(102, 970), 84, 0, TAU, 96, CYAN if hover == "pilots" else PALE, 3, true)
	_image(tex, 102, 970, span)
	_frame(Rect2(133, 1005, 55, 55), 25, NAVY, CYAN)
	_symbol("changer", 143, 1015, 35)
	var width := 203 if layout.scrollable else 254
	_text_at(title, 206, 944, 30, CYAN, width)
	_text_at(hint[0], 206, 989, 26, PAPER, width)
	_text_at(hint[1], 206, 1023, 26, PAPER, width)

func _tower_arrows() -> void:
	if layout.scrollable:
		_arrow(HudLayout.TOWER_ARROWS.tower_prev, "tower_prev", -1, layout.can_scroll_left)
		_arrow(HudLayout.TOWER_ARROWS.tower_next, "tower_next", 1, layout.can_scroll_right)

func _management(tower: TowerState) -> void:
	var info := tower.definition
	var style := skin.towers[info.id]
	var cost := tower.next_rank.cost if tower.next_rank else 0
	_pill(Rect2(460, 905, 1000, 151), 20, "card")
	_image(style.icon, 509, 978, 74)
	_label("%s  ·  %d/%d" % [info.display_name, tower.level + 1, tower.max_level], 557, 945, 28, CYAN, true, 179)
	var damage := "Dégâts  %d" % tower.rank.damage
	if tower.next_rank:
		damage += " → %d" % tower.next_rank.damage
	_label(damage, 557, 985, 24, PAPER, true, 179)
	var detail := info.tag
	if tower.rank.slow > 0:
		detail = "Ralentit de %d %%" % roundi(tower.rank.slow * 100)
	elif tower.rank.blast > 0:
		detail = "Dégâts de zone"
	_label(detail, 557, 1018, 23, PALE, true, 179)
	_target_button(tower)
	var disabled := not tower.next_rank or _session.game.gold < cost
	var x: float = HudLayout.MANAGE.upgrade.get_center().x
	_pill(HudLayout.MANAGE.upgrade, 29, "dim" if disabled else "primary", hover == "upgrade")
	if cost > 0:
		_label("Améliorer", x, 958, 29, PAPER if disabled else NAVY)
		_coin(Vector2(x - 31, 1001), 32)
		_label(cost, x + 7, 1002, 28, Color("#ffbcb4") if disabled else NAVY, true)
	elif tower.max_level < info.ranks.size():
		_label("Niv. %d à l’usine" % (tower.max_level + 1), x, 979, 26, PALE, false, 174)
	else:
		_label("Niveau max.", x, 979, 26, CYAN)
	_pill(HudLayout.MANAGE.sell, 29, "red" if _session.confirm_sell else "card", hover == "sell")
	var refund := _session.game.refund(tower.slot)
	x = HudLayout.MANAGE.sell.get_center().x
	_label("Confirmer" if _session.confirm_sell else ("Vendre" if refund else "Retirer"), x, 958, 28, PAPER, false, 150)
	if refund:
		_coin(Vector2(x - 37, 1001), 31)
		_label("+%d" % refund, x - 14, 1002, 27, Color("#ffe9a7"), true, 89)
	else:
		_label("Tour offerte", x, 1002, 23, PALE)
	_round_button(HudLayout.MANAGE.cancel, "cancel", "x")

func _target_button(tower: TowerState) -> void:
	var rect: Rect2 = HudLayout.MANAGE.targeting
	var c := rect.get_center()
	if not tower.can_target:
		_label("Ciblage", c.x, c.y - 20, 24, PALE)
		_label("Toute la zone", c.x, c.y + 20, 27, CYAN)
		return
	if not tower.can_configure_targeting:
		_pill(rect, 17, "dim")
		_glyph("lock", c - Vector2(57, 21), 0.85)
		_label("Ciblage", c.x + 19, c.y - 21, 25, PALE)
		_label(HudLayout.PRIORITY_NAMES[TowerState.FIRST], c.x, c.y + 21, 28, PALE)
		return
	_pill(rect, 17, "selected", hover == "targeting")
	if tower.prioritize_strategic:
		_priority_icon(tower.priority, c - Vector2(77, 21), 0.56)
		_strategic_icon(c - Vector2(32, 21), 0.56)
		_label("Ciblage", c.x + 34, c.y - 21, 22, CYAN)
	else:
		_priority_icon(tower.priority, c - Vector2(67, 21), 0.66)
		_label("Ciblage", c.x + 11, c.y - 21, 25, CYAN)
	_symbol("chevronDroit", rect.end.x - 42, c.y - 38, 34)
	_label(HudLayout.PRIORITY_NAMES[tower.priority], c.x, c.y + 21, 28, PAPER, false, rect.size.x - 16)

func _enemy_badge(texture: Texture2D) -> void:
	var width := 130.0 * minf(1, float(texture.get_width()) / texture.get_height())
	_image(texture, 1815, 980, width)

func _wave_status(wave: WaveRun) -> void:
	# La vague progresse avec la simulation. Son bilan arrive à la dernière créature.
	var remaining := wave.size - wave.resolved
	_symbol("depart", 1494, 902, 395, 160)
	_text_at("En cours", 1524, 966, 40, NAVY, 218)
	_text_at("%d créature%s" % [remaining, "" if remaining == 1 else "s"], 1525, 1010, 26, NAVY, 215)
	_meter(Rect2(1525, 1031, 207, 9), float(wave.resolved) / wave.size, NAVY, Color("e1b436"))
	_enemy_badge(_wave_icon())

func _launch(n: int, enemy: Species) -> void:
	_symbol("depart", 1494, 902, 395, 160)
	_symbol("lancer", 1513, 931, 49)
	_text_at("Lancer", 1575, 971, 44, NAVY, 172)
	_text_at("Vague %d" % n, 1529, 1022, 26, NAVY, 118)
	var reward := _level.waves[n - 1].reward
	if _session:
		reward += _session.city.income_per_wave
	if reward > 0:
		_symbol("or", 1650, 995, 32)
		_text_at("+%d" % reward, 1690, 1022, 26, NAVY, 58)
	_enemy_badge(skin.creatures[enemy.id].right)
	_highlight(HudLayout.START, "start", 20)

func _toast(message: Dictionary) -> void:
	var fade := clampf(message.time * 3.0, 0.0, 1.0)
	var w := minf(1250.0, HUD_FONT.get_string_size(message.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 62)
	var rect := Rect2(960 - w * 0.5, 135, w, 55)
	var edge := Color("ff929f") if message.bad else Color("3185ad")
	_rounded(rect, 18, Color(NAVY, fade), 0, false)
	_rounded(rect.grow(1), 19, Color(edge, fade), 2, false)
	_text_at(message.label, 960, 171, 25, Color(Color("ffbec2") if message.bad else PAPER, fade), w - 42, HORIZONTAL_ALIGNMENT_CENTER)
