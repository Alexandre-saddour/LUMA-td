class_name FactoryList
extends "res://scripts/presentation/hud/research_boards.gd"
## L'usine utilise les tarifs, les modèles et les paliers de la ville.

const FACTORY_SCENE := preload("res://assets/recherche/hud/usine_fond.svg")
const FactoryArms := preload("res://scripts/presentation/hud/factory_arms.gd")
# Centre de l’ellipse intérieure du socle dans le décor de l’usine.
const FACTORY_PLATFORM := Vector2(960, 573) / HudLayout.REFERENCE_SIZE
const FACTORY_PREVIEW_SIZE := 350.0
const ASSEMBLY_START := 0.05625
const ASSEMBLY_PIECE_TIME := 0.09
const ASSEMBLY_PIECE_GAP := 0.0196875
const ASSEMBLY_FINISH_TIME := 0.084375
const ASSEMBLY_SPARK_TIME := 0.084375
const ASSEMBLY_ENTRIES := {
	"socle": Vector2(0, 42), "affut": Vector2(-125, -92),
	"mobile": Vector2(135, -72), "avant": Vector2(-115, 24),
	"detail": Vector2(0, -115),
}
const FACTORY_STAT_LABELS := {"range": "Portée", "speed": "Vitesse de tir", "cap": "Niveau max."}
const FACTORY_STAT_ICONS := {"range": "ARM_05", "speed": "cat1", "cap": "rank_up"}
const FACTORY_STAT_ACTIONS := {"range": "Améliorer la portée", "speed": "Améliorer la vitesse de tir", "cap": "Augmenter le niveau max."}
var _factory_model := "luciole"
var _factory_stats := {}
var _factory_rows := {}
var _factory_cost_rect: Rect2
var _factory_req_y := 0.0
var _factory_note_y := 0.0
var _factory_preview_y := 0.0
var _assembly_style: TowerSkin
var _assembly_previous: TowerPicture
var _assembly_parts: Array[AtlasTexture] = []
var _assembly_order: Array[String] = []
var _assembly_bounds := Rect2()
var _assembly_elapsed := 0.0
var _assembly_duration := 0.0

func _factory_stat() -> String:
	return _factory_stats.get(_factory_model, "range")

func _factory_owned() -> bool:
	return _session.city.owns_model(_factory_model)

func _arrange_factory(layout: HudLayout) -> void:
	_current = _factory_model
	_prepare_factory_assembly()
	var right := _stage_width() - STAGE_MARGIN
	_tree.tech_prev = Rect2(right - 251, 834, 66, 66)
	_tree.tech_next_item = Rect2(right - 66, 834, 66, 66)
	layout.arrange_factory(_stage_width())
	for id in CityState.FACTORY_TOWERS:
		_tree["tech_model_" + id] = layout.factory_cards[id]
	if _wide:
		return
	var x := PANEL.position.x + STAGE_MARGIN
	var width := PANEL.size.x - STAGE_MARGIN * 2
	_button_rect = Rect2(x, 966, width, 78)
	var info: Dictionary = Research.TOWERS[_factory_model]
	_description_px = 24
	_description = _lines(info.desc, _description_px, width, BODY_FONT)
	_factory_rows.clear()
	_first_link = ""
	var y := maxf(420, 342 + _description.size() * 30 + 18)
	var city := _session.city
	if _factory_owned():
		for stat in CityState.UPGRADE_LIMITS:
			var action := "tech_stat_" + stat
			var rect := Rect2(x, y, width, 112)
			_factory_rows[stat] = rect
			_tree[action] = rect
			y += 124
		_factory_preview_y = y + 24
		var stat := _factory_stat()
		var price := city.upgrade_price(_factory_model, stat)
		if price > 0 and _session.wallet.can_afford(price) and _session.game.level.tower(_factory_model):
			_tree["improve_%s_%s" % [_factory_model, stat]] = _button_rect
	else:
		_factory_cost_rect = Rect2(x, y, width, 78)
		_factory_req_y = _factory_cost_rect.end.y + 32
		y = _factory_req_y + 38
		for id in info.req:
			_tree["tech_link_" + id] = Rect2(x, y, width, 72)
			y += 80
		_factory_note_y = y + 18
		var missing := _research.missing(_path(_factory_model))
		_first_link = missing[0] if not missing.is_empty() else ""
		if city.needs_research(_factory_model):
			if _first_link and CityState.STRATEGIC.technologie in city.built:
				_tree.tech_required = _button_rect
		elif _session.wallet.can_afford(CityState.MODEL_COST[_factory_model]):
			_tree["model_" + _factory_model] = _button_rect

func _factory_backdrop(margin: Vector2) -> Rect2:
	var stage := Vector2(_stage_width(), HudLayout.REFERENCE_SIZE.y)
	var extent := stage + margin * 2.0
	if not _wide:
		# Couvrir les coins arrondis du panneau sans décaler le socle.
		extent.x += 2.0 * 48.0
	var ratios := extent / FACTORY_SCENE.get_size()
	var size := FACTORY_SCENE.get_size() * maxf(ratios.x, ratios.y)
	return Rect2((stage - size) * 0.5, size)

func _factory_scale(style: TowerSkin) -> float:
	var bounds := style.preview_rect().size
	return FACTORY_PREVIEW_SIZE / maxf(bounds.x, bounds.y)

func _factory_assembly_active() -> bool:
	return _assembly_elapsed < _assembly_duration

func _assembly_piece_start(index: int) -> float:
	return ASSEMBLY_START + index * (ASSEMBLY_PIECE_TIME + ASSEMBLY_PIECE_GAP)

func _reset_factory_assembly() -> void:
	_assembly_elapsed = 0.0
	_assembly_duration = 0.0
	_assembly_style = null
	_assembly_previous = null
	_assembly_parts.clear()
	_assembly_order.clear()

func _prepare_factory_assembly() -> void:
	var style := _tower_skin(_factory_model)
	if style == _assembly_style:
		return
	# À l'ouverture de l'usine, le premier modèle est déjà assemblé.
	if not _assembly_style:
		_assembly_style = style
		return
	var previous: TowerPicture
	if not _factory_assembly_active() and _large_tower and _large_tower.style == _assembly_style:
		previous = _large_tower
	_reset_factory_assembly()
	_assembly_style = style
	if not style or not style.code:
		return
	var rig := style.combat_rig()
	if not rig or rig.poses.is_empty():
		return
	# La pose de profil correspond au portrait HD. Garder son ordre de
	# superposition et mélanger seulement l'ordre d'arrivée des pièces.
	for image: AtlasTexture in rig.poses[0]:
		if image.resource_name == "emission":
			continue
		var piece := Rect2(image.margin.position, image.region.size)
		_assembly_bounds = piece if _assembly_parts.is_empty() else _assembly_bounds.merge(piece)
		_assembly_parts.append(image)
	if _assembly_parts.is_empty():
		return
	for layer: String in ASSEMBLY_ENTRIES:
		if rig.piece(0, layer):
			_assembly_order.append(layer)
	_assembly_order.shuffle()
	_assembly_previous = previous
	_assembly_duration = _assembly_piece_start(_assembly_order.size() - 1) + ASSEMBLY_PIECE_TIME + ASSEMBLY_FINISH_TIME

func _advance_factory_assembly(dt: float) -> bool:
	if not _factory_assembly_active():
		return false
	_assembly_elapsed = minf(_assembly_elapsed + dt, _assembly_duration)
	if _assembly_elapsed >= ASSEMBLY_START:
		_assembly_previous = null
	if not _factory_assembly_active():
		_assembly_parts.clear()
		_assembly_order.clear()
	return true

func _factory_shadow(foot: Vector2, factor: float, opacity: float) -> void:
	draw_texture_rect(skin.images.ombre, Rect2(foot + Vector2(-83, -23) * factor,
		Vector2(166, 58) * factor), false, Color(1, 1, 1, opacity))

func _assembly_sparks(center: Vector2, age: float) -> void:
	var progress := age / ASSEMBLY_SPARK_TIME
	if progress < 0.0 or progress >= 1.0:
		return
	for i in 6:
		var direction := Vector2.from_angle(i * TAU / 6.0 + 0.35)
		var p := center + direction * lerpf(9.0, 37.0, progress)
		var ink := CYAN if i % 2 else YELLOW
		ink.a = 1.0 - progress
		draw_line(p, p + direction * lerpf(10.0, 2.0, progress), ink, 3.0, true)

func _assembly_ease(progress: float) -> float:
	const IMPACT := 0.70
	const OVERSHOOT := 0.12
	if progress <= IMPACT:
		return (1.0 + OVERSHOOT) * pow(progress / IMPACT, 3.0)
	# Le choc dépasse légèrement la cible avant que la pièce se stabilise.
	var settle := (progress - IMPACT) / (1.0 - IMPACT)
	return 1.0 + OVERSHOOT * pow(1.0 - settle, 2.0)

func _factory_arm_motion() -> float:
	if not _factory_assembly_active():
		return 0.0
	# Trois allers-retours réguliers sur la durée totale de l'assemblage.
	var progress := _assembly_elapsed / _assembly_duration
	return pow(sin(progress * PI * 3.0), 2.0)

func _draw_factory_assembly(style: TowerSkin, foot: Vector2) -> void:
	var factor := _factory_scale(style)
	if not _factory_assembly_active():
		_preview_tower(style, foot, factor)
		return
	var time := _assembly_elapsed
	if _assembly_previous and time < ASSEMBLY_START:
		var old_scale := _factory_scale(_assembly_previous.style)
		var old_bounds := _assembly_previous.style.preview_rect()
		var opacity := 1.0 - time / ASSEMBLY_START
		_factory_shadow(foot, old_scale, opacity)
		_assembly_previous.draw(self, Rect2(foot + old_bounds.position * old_scale,
			old_bounds.size * old_scale), 1.0, true, Color(1, 1, 1, opacity))
		return
	var bounds := style.preview_rect()
	var dest := Rect2(foot + bounds.position * factor, bounds.size * factor)
	var scale := dest.size / _assembly_bounds.size
	_factory_shadow(foot, factor, clampf((time - ASSEMBLY_START) / ASSEMBLY_PIECE_TIME, 0.0, 1.0))
	var sparks: Array[Vector3] = []
	for image in _assembly_parts:
		var layer := image.resource_name
		var index := _assembly_order.find(layer)
		var start := _assembly_piece_start(index)
		var progress := clampf((time - start) / ASSEMBLY_PIECE_TIME, 0.0, 1.0)
		if progress <= 0.0:
			continue
		var piece := Rect2(dest.position + (image.margin.position - _assembly_bounds.position) * scale,
			image.region.size * scale)
		var offset: Vector2 = ASSEMBLY_ENTRIES[layer] * (1.0 - _assembly_ease(progress))
		var tint := Color(1.0, 1.0, 1.0, minf(progress * 4.0, 1.0))
		draw_texture_rect_region(image.atlas, Rect2(piece.position + offset, piece.size), image.region, tint)
		var age := time - start - ASSEMBLY_PIECE_TIME
		if age >= 0.0 and age < ASSEMBLY_SPARK_TIME:
			var center := piece.get_center()
			sparks.append(Vector3(center.x, center.y, age))
	var hd_start := _assembly_duration - ASSEMBLY_FINISH_TIME
	if time >= hd_start:
		if not _large_tower or _large_tower.style != style:
			_large_tower = TowerPicture.new(style)
		var progress := (time - hd_start) / ASSEMBLY_FINISH_TIME
		_large_tower.draw(self, dest, 1.0, false, Color(1, 1, 1, progress))
	for spark in sparks:
		_assembly_sparks(Vector2(spark.x, spark.y), spark.z)

func _factory() -> void:
	var scene_width := _stage_width()
	var backdrop := _factory_backdrop(_screen_margin())
	draw_texture_rect(FACTORY_SCENE, backdrop, false)
	FactoryArms.draw(self, backdrop, _factory_arm_motion())
	var foot := backdrop.position + backdrop.size * FACTORY_PLATFORM
	_image(PLANET, foot.x + 474, 169, 135)
	var style := _tower_skin(_factory_model)
	if style:
		_draw_factory_assembly(style, foot)
	else:
		_tower_portrait(_factory_model, foot - Vector2(0, 168), 390)
	var info: Dictionary = Research.TOWERS[_factory_model]
	var definition := _session.game.level.tower(_factory_model)
	_art("astro", Vector2(53, 810), 21)
	_label((definition.tag if definition else info.cat).to_upper(), 77, 810, 22, Color("ffe184"), true)
	_label(info.name, 40, 866, 67, PAPER, true, scene_width - 365)
	_factory_arrow("tech_prev", -1)
	_factory_arrow("tech_next_item", 1)
	var index := CityState.FACTORY_TOWERS.find(_factory_model)
	_label("%02d / %d" % [index + 1, CityState.FACTORY_TOWERS.size()], _tree.tech_prev.end.x + 59, 867, 25, LIGHT)
	for id in CityState.FACTORY_TOWERS:
		var action: String = "tech_model_" + id
		var rect: Rect2 = _tree[action]
		var selected: bool = id == _factory_model
		_box(rect, action, Color("13517e") if selected else Color("15335e"), CYAN if selected else Color("28507a"), 23)
		_tower_portrait(id, rect.get_center() - Vector2(0, 3), minf(110, rect.size.x - 12))
		var flag := "acquis" if _session.city.owns_model(id) else ("attente" if _session.city.needs_research(id) else "disponible")
		_art(flag, rect.end - Vector2(19, 19), 28)

func _factory_arrow(action: String, direction: int) -> void:
	var rect: Rect2 = _tree[action]
	_box(rect, action, Color("09245266"), Color("a8d7fc66"), 33)
	var point := rect.get_center()
	var ink := CYAN if hover == action else LIGHT
	var tip := point + Vector2(6 * direction, 0)
	_line(tip, point + Vector2(-4 * direction, -10), ink, 2.5)
	_line(tip, point + Vector2(-4 * direction, 10), ink, 2.5)

func _factory_body(text: String, y: float, px := 24) -> void:
	var lines := _lines(text, px, _button_rect.size.x, BODY_FONT)
	for i in lines.size():
		draw_string(BODY_FONT, Vector2(_button_rect.position.x, y + i * (px + 6) + px * .34), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("cfe2fa"))

func _factory_cta(text: String, action := "", price := -1, complete := false, tool := false) -> void:
	var rect := _button_rect
	var fill := Color("10445a") if complete else (ACTION_COLOR if action in _tree else Color("233f67"))
	var ink := MINT if complete else (NAVY if action in _tree else LIGHT)
	_box(rect, action, fill, fill, 21)
	var center := rect.get_center()
	if complete:
		_art("ok", Vector2(center.x - 145, center.y), 30)
		_label(text, center.x + 15, center.y, 26, ink, false, rect.size.x - 74)
	elif price >= 0:
		var label_width := _width(text, 26)
		var price_width := _width(_money(price), 26)
		var x := center.x - (label_width + price_width + 58) * .5
		_label(text, x, center.y, 26, ink, true, rect.size.x - 145)
		_coin(Vector2(x + label_width + 24, center.y), 31)
		_label(_money(price), x + label_width + 46, center.y, 26, ink, true)
	elif tool:
		_art("wrench", Vector2(center.x - _width(text, 26) * .5 - 24, center.y), 31)
		_label(text, center.x + 15, center.y, 26, ink, false, rect.size.x - 64)
	else:
		_label(text, center.x, center.y, 27, ink, false, rect.size.x - 24)

func _factory_upgrade_card(stat: String) -> void:
	var city := _session.city
	var rect: Rect2 = _factory_rows[stat]
	var selected := _factory_stat() == stat
	_box(rect, "tech_stat_" + stat, Color("114b75") if selected else Color("1a3b6b"), CYAN if selected else Color("1a3b6b"), 23)
	var x := rect.position.x + 110
	var y := rect.position.y
	_art(FACTORY_STAT_ICONS[stat], rect.position + Vector2(55, 56), 62)
	_label(FACTORY_STAT_LABELS[stat], x, y + 36, 26, PAPER, true)
	var n := city.upgrade_level(_factory_model, stat)
	var limit: int = CityState.UPGRADE_LIMITS[stat]
	for i in limit:
		var step := 126.0 / limit
		_rounded(Rect2(x + i * step, y + 73, step - 6, 10), 5, MINT if i < n else Color("071d40"))
	var value := "%d / %d" % [CityState.BASE_CAP + n, CityState.BASE_CAP + limit] if stat == "cap" else "+%d %%" % city.bonus_percent(_factory_model, stat)
	_label(value, x + 141, y + 78, 22, LIGHT, true)
	if n >= limit:
		_art("ok", Vector2(rect.end.x - 107, y + 56), 26)
		_label("Max.", rect.end.x - 61, y + 56, 23, MINT)
	else:
		var price := _session.wallet.price(city.upgrade_price(_factory_model, stat))
		_coin(Vector2(rect.end.x - 102, y + 56), 31)
		_label(_money(price), rect.end.x - 52, y + 56, 26, Color("ffe184") if _session.wallet.can_afford(price) else LIGHT, false, 82)

func _factory_upgrade_text(stat: String, n: int, limit: int) -> String:
	var bonus: int = CityState.BONUS_PERCENT[stat]
	var next := mini(n + 1, limit) * bonus
	if stat == "cap":
		var model := _session.game.level.tower(_factory_model)
		if model and n >= limit - 1 and model.ranks[-1].specializations:
			if n == limit:
				return "Dégâts +%d %% à tous les rangs. Choisis une spécialisation par tour au niveau 5." % next
			return "Débloque le choix de spécialisation au niveau 5 et ajoute %d %% de dégâts à tous les rangs." % bonus
		if n == limit:
			return "Le niveau %d est accessible en combat. Le bonus de dégâts atteint %d %% à tous les rangs." % [CityState.BASE_CAP + n, next]
		return "Débloque le niveau %d en combat et ajoute %d %% de dégâts à tous les rangs." % [CityState.BASE_CAP + n + 1, bonus]
	var label := "portée" if stat == "range" else "cadence de tir"
	if n == limit:
		return "Le bonus de %s atteint %d %% à tous les rangs." % [label, next]
	return "À tous les rangs, la %s augmente de %d %% par rapport à la base." % [label, next]

func _factory_sheet() -> void:
	var city := _session.city
	var info: Dictionary = Research.TOWERS[_factory_model]
	_label("Améliorations" if _factory_owned() else "Déblocage", _button_rect.position.x, 291, 39, PAPER, true)
	_factory_body(info.desc, 342)
	if _factory_owned():
		for stat in CityState.UPGRADE_LIMITS:
			_factory_upgrade_card(stat)
		var stat := _factory_stat()
		var n := city.upgrade_level(_factory_model, stat)
		var limit: int = CityState.UPGRADE_LIMITS[stat]
		var current := city.bonus_percent(_factory_model, stat)
		var after := current + int(CityState.BONUS_PERCENT[stat])
		var full := n == limit
		var delta := ("Dégâts  " if stat == "cap" else "") + "+%d %%" % current
		if not full:
			delta += "  ›  +%d %%" % after
		var delta_width := _width(delta, 22) + 10
		_section("Maximum atteint" if full else "Prochain palier", _factory_preview_y, delta_width + 5)
		_label(delta, _button_rect.end.x - delta_width * .5, _factory_preview_y + 15, 22, MINT)
		_factory_body(_factory_upgrade_text(stat, n, limit), _factory_preview_y + 56)
		var price := _session.wallet.price(city.upgrade_price(_factory_model, stat))
		if full:
			_factory_cta("Palier maximum", "", -1, true)
		elif not _session.game.level.tower(_factory_model):
			_factory_cta("Indisponible sur cette carte")
		elif not _session.wallet.can_afford(price):
			_factory_cta("Il manque %d or" % (price - _session.wallet.balance))
		else:
			_factory_cta(FACTORY_STAT_ACTIONS[stat], "improve_%s_%s" % [_factory_model, stat], -1, false, true)
		return
	_box(_factory_cost_rect, "", Color("163664"), Color("163664"), 17)
	_art("wrench", _factory_cost_rect.position + Vector2(35, 39), 34)
	var definition := _session.game.level.tower(_factory_model)
	_label("Construction en combat", _factory_cost_rect.position.x + 65, _factory_cost_rect.get_center().y, 24, PAPER, true, 355)
	if definition:
		_coin(Vector2(_factory_cost_rect.end.x - 95, _factory_cost_rect.get_center().y), 31)
		_label(_money(_session.game.build_cost(definition)), _factory_cost_rect.end.x - 46, _factory_cost_rect.get_center().y, 26, Color("ffe184"))
	else:
		_label("Autre carte", _factory_cost_rect.end.x - 70, _factory_cost_rect.get_center().y, 21, LIGHT)
	_section("Recherches requises", _factory_req_y, 0, 76)
	var remaining := _research.missing_for(_factory_model).size()
	var total: int = info.req.size()
	var count_x := _button_rect.position.x + _width("Recherches requises", 24) + 14
	_pill_count("%d / %d" % [total - remaining, total], Rect2(count_x, _factory_req_y + 1, 62, 28), Color("234877"), LIGHT, 19)
	for id in info.req:
		_row("tech_link_" + id, id)
	if city.needs_research(_factory_model):
		_factory_body("Termine les recherches requises pour pouvoir acheter et améliorer ce modèle.", _factory_note_y)
		if "tech_required" in _tree:
			_factory_cta("Voir les prérequis" if remaining > 1 else "Voir le prérequis", "tech_required")
		else:
			_factory_cta("Centre technique requis")
	else:
		_factory_body("Études terminées. Achète le modèle pour le construire en combat et l’améliorer ici.", _factory_note_y)
		var price := _session.wallet.price(CityState.MODEL_COST[_factory_model])
		if not _session.wallet.can_afford(price):
			_factory_cta("Il manque %d or" % (price - _session.wallet.balance))
		else:
			_factory_cta("Acheter le modèle", "model_" + _factory_model, price)
