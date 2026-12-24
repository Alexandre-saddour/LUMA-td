class_name FactoryList
extends RefCounted
## L’usine utilise les tarifs, les modèles et les paliers de la ville.

var ui: ResearchCanvas
var canvas: HudCanvas
var sheet: ResearchSheet

func _init(view: ResearchCanvas, details: ResearchSheet) -> void:
	ui = view
	canvas = view.canvas
	sheet = details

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
const FACTORY_STAT_LABELS := {
	"range": "Portée", "speed": "Vitesse de tir", "cap": "Niveau max.", "modules": "Modules",
}
const FACTORY_STAT_ICONS := {"range": "ARM_05", "speed": "cat1", "cap": "rank_up", "modules": "ARM_07"}
const FACTORY_STAT_ACTIONS := {
	"range": "Améliorer la portée", "speed": "Améliorer la vitesse de tir",
	"cap": "Augmenter le niveau max.", "modules": "Débloquer un emplacement",
}
var model := "luciole"
var stats := {}
var _factory_rows := {}
var _factory_cost_rect: Rect2
var _factory_req_y := 0.0
var _factory_note_y := 0.0
var _factory_preview_y := 0.0
var _assembly_style: TowerSkin
var _assembly_previous: HudCanvas.TowerPicture
var _assembly_parts: Array[AtlasTexture] = []
var _assembly_order: Array[String] = []
var _assembly_bounds := Rect2()
var _assembly_elapsed := 0.0
var _assembly_duration := 0.0

func stat_key() -> String:
	return stats.get(model, "range")

func owns_model() -> bool:
	return ui.session.city.owns_model(model)

func arrange(layout: HudLayout) -> void:
	ui.selected_id = model
	_prepare_factory_assembly()
	var right := ui.stage_width() - ResearchCanvas.STAGE_MARGIN
	ui.buttons.tech_prev = Rect2(right - 251, 834, 66, 66)
	ui.buttons.tech_next_item = Rect2(right - 66, 834, 66, 66)
	layout.arrange_factory(ui.stage_width())
	for id in CityState.FACTORY_TOWERS:
		ui.buttons["tech_model_" + id] = layout.factory_cards[id]
	if ui.expanded:
		return
	var x := ResearchCanvas.PANEL.position.x + ResearchCanvas.STAGE_MARGIN
	var width := ResearchCanvas.PANEL.size.x - ResearchCanvas.STAGE_MARGIN * 2
	sheet.button_rect = Rect2(x, 966, width, 78)
	var info: Dictionary = Research.TOWERS[model]
	sheet.description_px = 24
	sheet.description = ui.lines(info.desc, sheet.description_px, width, ResearchCanvas.BODY_FONT)
	_factory_rows.clear()
	sheet.first_link = ""
	var y := maxf(406, 332 + sheet.description.size() * 30 + 12)
	var city := ui.session.city
	if owns_model():
		for stat in CityState.UPGRADE_LIMITS:
			var action := "tech_stat_" + stat
			var rect := Rect2(x, y, width, 88)
			_factory_rows[stat] = rect
			ui.buttons[action] = rect
			y += 98
		_factory_preview_y = minf(y + 16, 838.0)
		var stat := stat_key()
		var price := city.upgrade_price(model, stat)
		if price > 0 and ui.session.wallet.can_afford(price) and ui.session.game.level.tower(model):
			ui.buttons["improve_%s_%s" % [model, stat]] = sheet.button_rect
	else:
		_factory_cost_rect = Rect2(x, y, width, 78)
		_factory_req_y = _factory_cost_rect.end.y + 32
		y = _factory_req_y + 38
		for id in info.req:
			ui.buttons["tech_link_" + id] = Rect2(x, y, width, 72)
			y += 80
		_factory_note_y = y + 18
		var missing := ui.research.missing(sheet.path(model))
		sheet.first_link = missing[0] if not missing.is_empty() else ""
		if city.needs_research(model):
			if sheet.first_link and CityState.STRATEGIC.technologie in city.built:
				ui.buttons.tech_required = sheet.button_rect
		elif ui.session.wallet.can_afford(CityState.MODEL_COST[model]):
			ui.buttons["model_" + model] = sheet.button_rect

func _factory_backdrop(margin: Vector2) -> Rect2:
	var stage := Vector2(ui.stage_width(), HudLayout.REFERENCE_SIZE.y)
	var extent := stage + margin * 2.0
	if not ui.expanded:
		# Couvrir les coins arrondis du panneau sans décaler le socle.
		extent.x += 2.0 * 48.0
	var ratios := extent / FACTORY_SCENE.get_size()
	var size := FACTORY_SCENE.get_size() * maxf(ratios.x, ratios.y)
	return Rect2((stage - size) * 0.5, size)

func _factory_scale(style: TowerSkin) -> float:
	var bounds := style.preview_rect().size
	return FACTORY_PREVIEW_SIZE / maxf(bounds.x, bounds.y)

func assembly_active() -> bool:
	return _assembly_elapsed < _assembly_duration

func _assembly_piece_start(index: int) -> float:
	return ASSEMBLY_START + index * (ASSEMBLY_PIECE_TIME + ASSEMBLY_PIECE_GAP)

func reset_assembly() -> void:
	_assembly_elapsed = 0.0
	_assembly_duration = 0.0
	_assembly_style = null
	_assembly_previous = null
	_assembly_parts.clear()
	_assembly_order.clear()

func _prepare_factory_assembly() -> void:
	var style := canvas.tower_skin(model)
	if style == _assembly_style:
		return
	# À l'ouverture de l'usine, le premier modèle est déjà assemblé.
	if not _assembly_style:
		_assembly_style = style
		return
	var previous: HudCanvas.TowerPicture
	if not assembly_active():
		previous = canvas.cached_portrait(_assembly_style)
	reset_assembly()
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

func advance_assembly(dt: float) -> bool:
	if not assembly_active():
		return false
	_assembly_elapsed = minf(_assembly_elapsed + dt, _assembly_duration)
	if _assembly_elapsed >= ASSEMBLY_START:
		_assembly_previous = null
	if not assembly_active():
		_assembly_parts.clear()
		_assembly_order.clear()
	return true

func _factory_shadow(foot: Vector2, factor: float, opacity: float) -> void:
	canvas.draw_texture_rect(canvas.skin.images.ombre, Rect2(foot + Vector2(-83, -23) * factor,
		Vector2(166, 58) * factor), false, Color(1, 1, 1, opacity))

func _assembly_sparks(center: Vector2, age: float) -> void:
	var progress := age / ASSEMBLY_SPARK_TIME
	if progress < 0.0 or progress >= 1.0:
		return
	for i in 6:
		var direction := Vector2.from_angle(i * TAU / 6.0 + 0.35)
		var p := center + direction * lerpf(9.0, 37.0, progress)
		var ink := HudCanvas.CYAN if i % 2 else HudCanvas.YELLOW
		ink.a = 1.0 - progress
		canvas.draw_line(p, p + direction * lerpf(10.0, 2.0, progress), ink, 3.0, true)

func _assembly_ease(progress: float) -> float:
	const IMPACT := 0.70
	const OVERSHOOT := 0.12
	if progress <= IMPACT:
		return (1.0 + OVERSHOOT) * pow(progress / IMPACT, 3.0)
	# Le choc dépasse légèrement la cible avant que la pièce se stabilise.
	var settle := (progress - IMPACT) / (1.0 - IMPACT)
	return 1.0 + OVERSHOOT * pow(1.0 - settle, 2.0)

func _factory_arm_motion() -> float:
	if not assembly_active():
		return 0.0
	# Trois allers-retours réguliers sur la durée totale de l'assemblage.
	var progress := _assembly_elapsed / _assembly_duration
	return pow(sin(progress * PI * 3.0), 2.0)

func _draw_factory_assembly(style: TowerSkin, foot: Vector2) -> void:
	var factor := _factory_scale(style)
	if not assembly_active():
		canvas.draw_preview_tower(style, foot, factor)
		return
	var time := _assembly_elapsed
	if _assembly_previous and time < ASSEMBLY_START:
		var old_scale := _factory_scale(_assembly_previous.style)
		var old_bounds := _assembly_previous.style.preview_rect()
		var opacity := 1.0 - time / ASSEMBLY_START
		_factory_shadow(foot, old_scale, opacity)
		_assembly_previous.draw(canvas, Rect2(foot + old_bounds.position * old_scale,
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
		canvas.draw_texture_rect_region(image.atlas, Rect2(piece.position + offset, piece.size), image.region, tint)
		var age := time - start - ASSEMBLY_PIECE_TIME
		if age >= 0.0 and age < ASSEMBLY_SPARK_TIME:
			var center := piece.get_center()
			sparks.append(Vector3(center.x, center.y, age))
	var hd_start := _assembly_duration - ASSEMBLY_FINISH_TIME
	if time >= hd_start:
		var progress := (time - hd_start) / ASSEMBLY_FINISH_TIME
		canvas.tower_picture(style).draw(canvas, dest, 1.0, false, Color(1, 1, 1, progress))
	for spark in sparks:
		_assembly_sparks(Vector2(spark.x, spark.y), spark.z)

func render() -> void:
	var scene_width := ui.stage_width()
	var backdrop := _factory_backdrop(canvas.screen_margin())
	canvas.draw_texture_rect(FACTORY_SCENE, backdrop, false)
	FactoryArms.draw(canvas, backdrop, _factory_arm_motion())
	var foot := backdrop.position + backdrop.size * FACTORY_PLATFORM
	canvas.draw_image(ResearchCanvas.PLANET, foot.x + 474, 169, 135)
	var style := canvas.tower_skin(model)
	if style:
		_draw_factory_assembly(style, foot)
	else:
		canvas.draw_tower_portrait(model, foot - Vector2(0, 168), 390)
	var info: Dictionary = Research.TOWERS[model]
	var definition := ui.session.game.level.tower(model)
	ui.art("astro", Vector2(53, 810), 21)
	canvas.draw_label((definition.tag if definition else info.cat).to_upper(), 77, 810, 22, Color("ffe184"), true)
	canvas.draw_label(info.name, 40, 866, 67, HudCanvas.PAPER, true, scene_width - 365)
	_factory_arrow("tech_prev", -1)
	_factory_arrow("tech_next_item", 1)
	var index := CityState.FACTORY_TOWERS.find(model)
	canvas.draw_label("%02d / %d" % [index + 1, CityState.FACTORY_TOWERS.size()], ui.buttons.tech_prev.end.x + 59, 867, 25, ResearchCanvas.LIGHT)
	for id in CityState.FACTORY_TOWERS:
		var action: String = "tech_model_" + id
		var rect: Rect2 = ui.buttons[action]
		var selected: bool = id == model
		ui.box(rect, action, Color("13517e") if selected else Color("15335e"), HudCanvas.CYAN if selected else Color("28507a"), 23)
		canvas.draw_tower_portrait(id, rect.get_center() - Vector2(0, 3), minf(110, rect.size.x - 12))
		var flag := "acquis" if ui.session.city.owns_model(id) else ("attente" if ui.session.city.needs_research(id) else "disponible")
		ui.art(flag, rect.end - Vector2(19, 19), 28)

func _factory_arrow(action: String, direction: int) -> void:
	var rect: Rect2 = ui.buttons[action]
	ui.box(rect, action, Color("09245266"), Color("a8d7fc66"), 33)
	var point := rect.get_center()
	var ink := HudCanvas.CYAN if canvas.hover == action else ResearchCanvas.LIGHT
	var tip := point + Vector2(6 * direction, 0)
	canvas.draw_hud_line(tip, point + Vector2(-4 * direction, -10), ink, 2.5)
	canvas.draw_hud_line(tip, point + Vector2(-4 * direction, 10), ink, 2.5)

func _factory_body(text: String, y: float, px := 24) -> void:
	var lines := ui.lines(text, px, sheet.button_rect.size.x, ResearchCanvas.BODY_FONT)
	for i in lines.size():
		canvas.draw_string(ResearchCanvas.BODY_FONT, Vector2(sheet.button_rect.position.x, y + i * (px + 6) + px * .34), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("cfe2fa"))

func _factory_cta(text: String, action := "", price := -1, complete := false, tool := false) -> void:
	var rect := sheet.button_rect
	var fill := Color("10445a") if complete else (ResearchCanvas.ACTION_COLOR if action in ui.buttons else Color("233f67"))
	var ink := ResearchCanvas.MINT if complete else (HudCanvas.NAVY if action in ui.buttons else ResearchCanvas.LIGHT)
	ui.box(rect, action, fill, fill, 21)
	var center := rect.get_center()
	if complete:
		ui.art("ok", Vector2(center.x - 145, center.y), 30)
		canvas.draw_label(text, center.x + 15, center.y, 26, ink, false, rect.size.x - 74)
	elif price >= 0:
		var label_width := ui.width(text, 26)
		var price_width := ui.width(canvas.format_money(price), 26)
		var x := center.x - (label_width + price_width + 58) * .5
		canvas.draw_label(text, x, center.y, 26, ink, true, rect.size.x - 145)
		canvas.draw_coin(Vector2(x + label_width + 24, center.y), 31)
		canvas.draw_label(canvas.format_money(price), x + label_width + 46, center.y, 26, ink, true)
	elif tool:
		ui.art("wrench", Vector2(center.x - ui.width(text, 26) * .5 - 24, center.y), 31)
		canvas.draw_label(text, center.x + 15, center.y, 26, ink, false, rect.size.x - 64)
	else:
		canvas.draw_label(text, center.x, center.y, 27, ink, false, rect.size.x - 24)

func _factory_upgrade_card(stat: String) -> void:
	var city := ui.session.city
	var rect: Rect2 = _factory_rows[stat]
	var selected := stat_key() == stat
	ui.box(rect, "tech_stat_" + stat, Color("114b75") if selected else Color("1a3b6b"), HudCanvas.CYAN if selected else Color("1a3b6b"), 20)
	var x := rect.position.x + 104
	var y := rect.position.y
	var mid := y + rect.size.y * 0.5
	ui.art(FACTORY_STAT_ICONS[stat], rect.position + Vector2(52, rect.size.y * 0.5), 54)
	canvas.draw_label(FACTORY_STAT_LABELS[stat], x, y + 29, 25, HudCanvas.PAPER, true)
	var n := city.upgrade_level(model, stat)
	var limit: int = CityState.UPGRADE_LIMITS[stat]
	for i in limit:
		var step := 126.0 / limit
		canvas.draw_rounded(Rect2(x + i * step, y + 57, step - 6, 10), 5, ResearchCanvas.MINT if i < n else Color("071d40"))
	var value := "%d / %d" % [CityState.BASE_CAP + n, CityState.BASE_CAP + limit] if stat == "cap" else ("%d / %d" % [n, limit] if stat == "modules" else "+%d %%" % city.bonus_percent(model, stat))
	canvas.draw_label(value, x + 141, y + 62, 22, ResearchCanvas.LIGHT, true)
	if n >= limit:
		ui.art("ok", Vector2(rect.end.x - 107, mid), 26)
		canvas.draw_label("Max.", rect.end.x - 61, mid, 23, ResearchCanvas.MINT)
	else:
		var price := ui.session.wallet.price(city.upgrade_price(model, stat))
		canvas.draw_coin(Vector2(rect.end.x - 102, mid), 31)
		canvas.draw_label(canvas.format_money(price), rect.end.x - 52, mid, 26, Color("ffe184") if ui.session.wallet.can_afford(price) else ResearchCanvas.LIGHT, false, 82)

func _factory_upgrade_text(stat: String, n: int, limit: int) -> String:
	if stat == "modules":
		if n == limit:
			return "Les %d emplacements de modules sont débloqués pour cette tour à l’atelier." % limit
		if n == 0:
			return "Débloque un premier emplacement de module pour cette tour à l’atelier."
		return "Débloque un second emplacement de module pour cette tour à l’atelier."
	var bonus: int = CityState.BONUS_PERCENT[stat]
	var next := mini(n + 1, limit) * bonus
	if stat == "cap":
		var definition := ui.session.game.level.tower(model)
		if definition and n >= limit - 1 and definition.ranks[-1].specializations:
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

func render_sheet() -> void:
	var city := ui.session.city
	var info: Dictionary = Research.TOWERS[model]
	canvas.draw_label("Améliorations" if owns_model() else "Déblocage", sheet.button_rect.position.x, 285, 39, HudCanvas.PAPER, true)
	_factory_body(info.desc, 332)
	if owns_model():
		for stat in CityState.UPGRADE_LIMITS:
			_factory_upgrade_card(stat)
		var stat := stat_key()
		var n := city.upgrade_level(model, stat)
		var limit: int = CityState.UPGRADE_LIMITS[stat]
		var full := n == limit
		var delta: String
		if stat == "modules":
			delta = "%d / %d" % [n, limit] if full else "%d / %d  ›  %d / %d" % [n, limit, n + 1, limit]
		else:
			var current := city.bonus_percent(model, stat)
			var after := current + int(CityState.BONUS_PERCENT[stat])
			delta = ("Dégâts  " if stat == "cap" else "") + "+%d %%" % current
			if not full:
				delta += "  ›  +%d %%" % after
		var delta_width := ui.width(delta, 22) + 10
		sheet.section("Maximum atteint" if full else "Prochain palier", _factory_preview_y, delta_width + 5)
		canvas.draw_label(delta, sheet.button_rect.end.x - delta_width * .5, _factory_preview_y + 15, 22, ResearchCanvas.MINT)
		_factory_body(_factory_upgrade_text(stat, n, limit), _factory_preview_y + 48)
		var price := ui.session.wallet.price(city.upgrade_price(model, stat))
		if full:
			_factory_cta("Palier maximum", "", -1, true)
		elif not ui.session.game.level.tower(model):
			_factory_cta("Indisponible sur cette carte")
		elif not ui.session.wallet.can_afford(price):
			_factory_cta("Il manque %d or" % (price - ui.session.wallet.balance))
		else:
			_factory_cta(FACTORY_STAT_ACTIONS[stat], "improve_%s_%s" % [model, stat], -1, false, true)
		return
	ui.box(_factory_cost_rect, "", Color("163664"), Color("163664"), 17)
	ui.art("wrench", _factory_cost_rect.position + Vector2(35, 39), 34)
	var definition := ui.session.game.level.tower(model)
	canvas.draw_label("Construction en combat", _factory_cost_rect.position.x + 65, _factory_cost_rect.get_center().y, 24, HudCanvas.PAPER, true, 355)
	if definition:
		canvas.draw_coin(Vector2(_factory_cost_rect.end.x - 95, _factory_cost_rect.get_center().y), 31)
		canvas.draw_label(canvas.format_money(ui.session.game.build_cost(definition)), _factory_cost_rect.end.x - 46, _factory_cost_rect.get_center().y, 26, Color("ffe184"))
	else:
		canvas.draw_label("Autre carte", _factory_cost_rect.end.x - 70, _factory_cost_rect.get_center().y, 21, ResearchCanvas.LIGHT)
	sheet.section("Recherches requises", _factory_req_y, 0, 76)
	var remaining := ui.research.missing_for(model).size()
	var total: int = info.req.size()
	var count_x := sheet.button_rect.position.x + ui.width("Recherches requises", 24) + 14
	ui.pill_count("%d / %d" % [total - remaining, total], Rect2(count_x, _factory_req_y + 1, 62, 28), Color("234877"), ResearchCanvas.LIGHT, 19)
	for id in info.req:
		sheet.row("tech_link_" + id, id)
	if city.needs_research(model):
		_factory_body("Termine les recherches requises pour pouvoir acheter et améliorer ce modèle.", _factory_note_y)
		if "tech_required" in ui.buttons:
			_factory_cta("Voir les prérequis" if remaining > 1 else "Voir le prérequis", "tech_required")
		else:
			_factory_cta("Centre technique requis")
	else:
		_factory_body("Études terminées. Achète le modèle pour le construire en combat et l’améliorer ici.", _factory_note_y)
		var price := ui.session.wallet.price(CityState.MODEL_COST[model])
		if not ui.session.wallet.can_afford(price):
			_factory_cta("Il manque %d or" % (price - ui.session.wallet.balance))
		else:
			_factory_cta("Acheter le modèle", "model_" + model, price)
