class_name ResearchCanvas
extends RefCounted
## Les illustrations du Centre sont indépendantes des modèles de tours du thème.

const ResearchReveal := preload("res://scripts/presentation/hud/research_reveal.gd")
const MINT := Color("59f4bf")
const LIGHT := Color("bcdafa")
const ART := {
	"factory": preload("res://assets/recherche/hud/usine-icone.svg"),
	"rank_up": preload("res://assets/recherche/hud/niveau-max.svg"),
	"ARM_01": preload("res://assets/recherche/centre/ARM_01.svg"),
	"ARM_02": preload("res://assets/recherche/centre/ARM_02.svg"),
	"ARM_03": preload("res://assets/recherche/centre/ARM_03.svg"),
	"ARM_04": preload("res://assets/recherche/centre/ARM_04.svg"),
	"GEN_01": preload("res://assets/recherche/atelier/GEN_01.svg"),
	"GEN_02": preload("res://assets/recherche/atelier/GEN_02.svg"),
	"GEN_03": preload("res://assets/recherche/atelier/GEN_03.svg"),
	"GEN_04": preload("res://assets/recherche/atelier/GEN_04.svg"),
	"GEN_05": preload("res://assets/recherche/atelier/GEN_05.svg"),
	"GEN_06": preload("res://assets/recherche/atelier/GEN_06.svg"),
	"GEN_07": preload("res://assets/recherche/atelier/GEN_07.svg"),
	"GEN_08": preload("res://assets/recherche/atelier/GEN_08.svg"),
	"GEN_09": preload("res://assets/recherche/atelier/GEN_09.svg"),
	"GEN_10": preload("res://assets/recherche/atelier/GEN_10.svg"),
	"M001": preload("res://assets/recherche/atelier/M001.svg"),
	"M002": preload("res://assets/recherche/atelier/M002.svg"),
	"M003": preload("res://assets/recherche/atelier/M003.svg"),
	"M004": preload("res://assets/recherche/atelier/M004.svg"),
	"M005": preload("res://assets/recherche/atelier/M005.svg"),
	"M006": preload("res://assets/recherche/atelier/M006.svg"),
	"M007": preload("res://assets/recherche/atelier/M007.svg"),
	"M008": preload("res://assets/recherche/atelier/M008.svg"),
	"M009": preload("res://assets/recherche/atelier/M009.svg"),
	"M011": preload("res://assets/recherche/atelier/M011.svg"),
	"M013": preload("res://assets/recherche/atelier/M013.svg"),
	"M015": preload("res://assets/recherche/atelier/M015.svg"),
	"M016": preload("res://assets/recherche/atelier/M016.svg"),
	"M017": preload("res://assets/recherche/atelier/M017.svg"),
	"M020": preload("res://assets/recherche/atelier/M020.svg"),
	"M022": preload("res://assets/recherche/atelier/M022.svg"),
	"M024": preload("res://assets/recherche/atelier/M024.svg"),
	"M025": preload("res://assets/recherche/atelier/M025.svg"),
	"M026": preload("res://assets/recherche/atelier/M026.svg"),
	"M029": preload("res://assets/recherche/atelier/M029.svg"),
	"M030": preload("res://assets/recherche/atelier/M030.svg"),
	"M032": preload("res://assets/recherche/atelier/M032.svg"),
	"M033": preload("res://assets/recherche/atelier/M033.svg"),
	"M035": preload("res://assets/recherche/atelier/M035.svg"),
	"M040": preload("res://assets/recherche/atelier/M040.svg"),
	"M041": preload("res://assets/recherche/atelier/M041.svg"),
	"M044": preload("res://assets/recherche/atelier/M044.svg"),
	"M055": preload("res://assets/recherche/atelier/M055.svg"),
	"M068": preload("res://assets/recherche/atelier/M068.svg"),
	"M071": preload("res://assets/recherche/atelier/M071.svg"),
	"M073": preload("res://assets/recherche/atelier/M073.svg"),
	"M075": preload("res://assets/recherche/atelier/M075.svg"),
	"M076": preload("res://assets/recherche/atelier/M076.svg"),
	"M077": preload("res://assets/recherche/atelier/M077.svg"),
	"M078": preload("res://assets/recherche/atelier/M078.svg"),
	"M079": preload("res://assets/recherche/atelier/M079.svg"),
	"M080": preload("res://assets/recherche/atelier/M080.svg"),
	"M081": preload("res://assets/recherche/atelier/M081.svg"),
	"M082": preload("res://assets/recherche/atelier/M082.svg"),
	"M083": preload("res://assets/recherche/atelier/M083.svg"),
	"M085": preload("res://assets/recherche/atelier/M085.svg"),
	"M087": preload("res://assets/recherche/atelier/M087.svg"),
	"M089": preload("res://assets/recherche/atelier/M089.svg"),
	"M090": preload("res://assets/recherche/atelier/M090.svg"),
	"M091": preload("res://assets/recherche/atelier/M091.svg"),
	"M092": preload("res://assets/recherche/atelier/M092.svg"),
	"M093": preload("res://assets/recherche/atelier/M093.svg"),
	"M094": preload("res://assets/recherche/atelier/M094.svg"),
	"M100": preload("res://assets/recherche/atelier/M100.svg"),
	"M101": preload("res://assets/recherche/atelier/M101.svg"),
	"M102": preload("res://assets/recherche/atelier/M102.svg"),
	"M103": preload("res://assets/recherche/atelier/M103.svg"),
	"M104": preload("res://assets/recherche/atelier/M104.svg"),
	"M105": preload("res://assets/recherche/atelier/M105.svg"),
	"M106": preload("res://assets/recherche/atelier/M106.svg"),
	"M107": preload("res://assets/recherche/atelier/M107.svg"),
	"cat10": preload("res://assets/recherche/atelier/cat10.svg"),
	"ARM_05": preload("res://assets/recherche/atelier/ARM_05.svg"),
	"ARM_06": preload("res://assets/recherche/atelier/ARM_06.svg"),
	"ARM_07": preload("res://assets/recherche/atelier/ARM_07.svg"),
	"ARM_08": preload("res://assets/recherche/atelier/ARM_08.svg"),
	"CHI_06": preload("res://assets/recherche/atelier/CHI_06.svg"),
	"CHI_07": preload("res://assets/recherche/atelier/CHI_07.svg"),
	"CHI_08": preload("res://assets/recherche/atelier/CHI_08.svg"),
	"ENE_03": preload("res://assets/recherche/atelier/ENE_03.svg"),
	"ENE_04": preload("res://assets/recherche/atelier/ENE_04.svg"),
	"ENE_05": preload("res://assets/recherche/atelier/ENE_05.svg"),
	"pom": preload("res://assets/recherche/atelier/pom.svg"),
	"filou": preload("res://assets/recherche/atelier/filou.svg"),
	"carapace": preload("res://assets/recherche/atelier/carapace.svg"),
	"pogo": preload("res://assets/recherche/atelier/pogo.svg"),
	"bouchon": preload("res://assets/recherche/atelier/bouchon.svg"),
	"duvet": preload("res://assets/recherche/atelier/duvet.svg"),
	"vifollet": preload("res://assets/recherche/atelier/vifollet.svg"),
	"moussu": preload("res://assets/recherche/atelier/moussu.svg"),
	"figue": preload("res://assets/recherche/atelier/figue.svg"),
	"glissou": preload("res://assets/recherche/atelier/glissou.svg"),
	"boreole": preload("res://assets/recherche/atelier/boreole.svg"),
	"carillon": preload("res://assets/recherche/atelier/carillon.svg"),
	"frisson": preload("res://assets/recherche/atelier/frisson.svg"),
	"cat0": preload("res://assets/recherche/atelier/cat0.svg"),
	"cat1": preload("res://assets/recherche/atelier/cat1.svg"),
	"cat2": preload("res://assets/recherche/atelier/cat2.svg"),
	"cat3": preload("res://assets/recherche/atelier/cat3.svg"),
	"cat4": preload("res://assets/recherche/atelier/cat4.svg"),
	"cat6": preload("res://assets/recherche/atelier/cat6.svg"),
	"cat7": preload("res://assets/recherche/atelier/cat7.svg"),
	"cat8": preload("res://assets/recherche/atelier/cat8.svg"),
	"cat9": preload("res://assets/recherche/atelier/cat9.svg"),
	"terrarium": preload("res://assets/recherche/atelier/terrarium.svg"),
	"flore": preload("res://assets/recherche/atelier/flore.svg"),
	"helix": preload("res://assets/recherche/atelier/helix.svg"),
	"assemblage": preload("res://assets/recherche/hud/assemblage.png"),
	"wrench": preload("res://assets/recherche/atelier/wrench.svg"),

	"CHI_01": preload("res://assets/recherche/centre/CHI_01.svg"),
	"CHI_02": preload("res://assets/recherche/centre/CHI_02.svg"),
	"CHI_03": preload("res://assets/recherche/centre/CHI_03.svg"),
	"CHI_04": preload("res://assets/recherche/centre/CHI_04.svg"),
	"CHI_05": preload("res://assets/recherche/centre/CHI_05.svg"),
	"ENE_01": preload("res://assets/recherche/centre/ENE_01.svg"),
	"ENE_02": preload("res://assets/recherche/centre/ENE_02.svg"),
	"armement": preload("res://assets/recherche/centre/armement.svg"),
	"chimie": preload("res://assets/recherche/centre/chimie.svg"),
	"energie": preload("res://assets/recherche/centre/energie.svg"),
	"livre": preload("res://assets/recherche/centre/livre.svg"),
	"robot": preload("res://assets/recherche/centre/robot.svg"),
	"bravo": preload("res://assets/recherche/centre/bravo.svg"),

	"plan": preload("res://assets/recherche/centre/plan.svg"),
	"fiole": preload("res://assets/recherche/centre/fiole.svg"),

	"ok": preload("res://assets/recherche/centre/ok.svg"),
	"disponible": preload("res://assets/recherche/centre/disponible.svg"),
	"attente": preload("res://assets/recherche/centre/attente.svg"),
	"acquis": preload("res://assets/recherche/centre/acquis.svg"),


}
const STAGE_WIDTH := 1300.0
const STAGE_MARGIN := 36.0
const PANEL := Rect2(1300, 0, 620, 1080)
const SCENERY := {
	"tech": preload("res://assets/recherche/hud/centre.svg"),
	"lab": preload("res://assets/recherche/hud/laboratoire.svg"),
	"workshop": preload("res://assets/recherche/hud/atelier.svg"),
}
const PANEL_ART := preload("res://assets/recherche/hud/panneau.svg")
const ORBIT_ART := preload("res://assets/recherche/hud/orbite.svg")
const STUDY_GRID := preload("res://assets/recherche/hud/grille.svg")
const THUMBNAILS := preload("res://assets/boutique/vignettes.res")
const BODY_FONT: Font = preload("res://assets/recherche/hud/Nunito-Regular.woff")
const ACTION_COLOR := Color("5be9f9")
const BRANCH_ICONS := {"ARM": "armement", "CHI": "chimie", "ENE": "energie"}
const TABS := {
	"ARM": Rect2(36, 124, 452, 68), "CHI": Rect2(500, 124, 440, 68), "ENE": Rect2(952, 124, 312, 68),
}
const NODES := {
	"ARM_01": Vector2(262, 263),
	"ARM_02": Vector2(111, 451),
	"ARM_05": Vector2(262, 451),
	"ARM_06": Vector2(413, 451),
	"ARM_03": Vector2(111, 642),
	"ARM_04": Vector2(262, 642),
	"ARM_07": Vector2(413, 642),
	"ARM_08": Vector2(186, 833),
	"CHI_01": Vector2(573, 263),
	"CHI_02": Vector2(720, 263),
	"CHI_03": Vector2(867, 263),
	"CHI_06": Vector2(573, 534),
	"CHI_08": Vector2(720, 534),
	"CHI_07": Vector2(867, 534),
	"CHI_04": Vector2(610, 798),
	"CHI_05": Vector2(830, 798),
	"ENE_01": Vector2(1108, 263),
	"ENE_02": Vector2(1030, 534),
	"ENE_03": Vector2(1186, 534),
	"ENE_04": Vector2(1186, 798),
	"ENE_05": Vector2(1030, 798),
}
const INITIAL_NODES := {
	"ARM_01": Vector2(262, 303),
	"ARM_02": Vector2(111, 554),
	"ARM_05": Vector2(262, 554),
	"ARM_04": Vector2(413, 554),
	"ARM_03": Vector2(111, 799),
	"ARM_07": Vector2(413, 799),
	"CHI_01": Vector2(610, 303),
	"CHI_02": Vector2(830, 303),
	"CHI_04": Vector2(720, 554),
	"ENE_01": Vector2(1108, 303),
	"ENE_02": Vector2(1108, 554),
}
const SHORT_NAMES := {
	"ARM_01": "Mécanique d’armement",
	"ARM_02": "Balistique\nlourde",
	"ARM_03": "Calcul\nbalistique",
	"ARM_04": "Optique de\nprécision",
	"ARM_05": "Ciblage",
	"ARM_06": "Chargement\nautomatique",
	"ARM_07": "Assemblage\nmodulaire",
	"CHI_02": "Dispersion\ndes fluides",
	"CHI_05": "Inhibiteurs\ncellulaires",
	"CHI_06": "Composés\nincendiaires",
	"CHI_07": "Marqueurs\npersistants",
	"CHI_08": "Réactions\nen chaîne",
	"ENE_01": "Stockage haute puissance",
	"ENE_02": "Champs\nélectromagnétiques",
	"ENE_03": "Décharges\npulsées",
	"ENE_04": "Synchronisation\ndes tours",
	"ENE_05": "Récupération\nd’énergie",
}

var canvas: HudCanvas
var reveal: ResearchReveal
var session: GameSession
var research: Research:
	get:
		return session.city.research if session else null
var expanded := false
var active_page := ""
var selected_id := ""
var tech := "ARM_01"
var tower := ""
var specimen: Species
var buttons := {}
var highlight_elapsed := 0.0
var _hover_scale := 0.0
var _hover_tween: Tween

func is_highlighted(id: String) -> bool:
	return active_page == "tech" and session != null and not id.is_empty() \
		and session.highlight_tech == id and session.city.tech_visible(id) \
		and not session.city.tech_locked(id) and not research.owns(id)

func has_highlight() -> bool:
	return session != null and is_highlighted(session.highlight_tech)

func _init(surface: HudCanvas) -> void:
	canvas = surface

func focus(target: String) -> void:
	if canvas.hover != target and target.begins_with("tech_select_"):
		if _hover_tween:
			_hover_tween.kill()
		_hover_tween = canvas.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_hover_tween.tween_method(_zoom_medal, 0.0, 1.0, .13)
	canvas.hover = target

func _zoom_medal(amount: float) -> void:
	_hover_scale = amount
	canvas.queue_redraw()

func width(value: String, px: int) -> float:
	return HudCanvas.HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func lines(value: String, px: int, width: float, font: Font = HudCanvas.HUD_FONT) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in value.split(" "):
		var next := word if line.is_empty() else line + " " + word
		if font.get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width and not line.is_empty():
			lines.append(line)
			line = word
		else:
			line = next
	lines.append(line)
	return lines

func art(id: String, p: Vector2, width: float, opacity := 1.0) -> void:
	if id == "verrouille":
		_draw_lock_badge(p, width, opacity)
		return
	canvas.draw_image(ART[id] if id in ART else HudCanvas.SYMBOLS[id], p.x, p.y, width, opacity)

func _draw_lock_badge(center: Vector2, diameter: float, alpha: float) -> void:
	var r := diameter * 0.5
	canvas.draw_circle(center, r, Color("051b42", alpha), true, -1, true)
	canvas.draw_circle(center, r * (20.0 / 23.0), Color("8daac7", alpha), true, -1, true)
	canvas.draw_circle(center, r * (18.0 / 23.0), Color("15375f", alpha), true, -1, true)
	var s := diameter / 48.0
	canvas.draw_arc(center + Vector2(0, -3.5) * s, 6.2 * s, PI, TAU, 18, Color("f8feff", alpha), 3.2 * s, true)
	canvas.draw_rounded(Rect2(center + Vector2(-9.0, -3.5) * s, Vector2(18.0, 14.5) * s), maxi(2, roundi(3.0 * s)), Color("f8feff", alpha))
	canvas.draw_circle(center + Vector2(0, 3.2) * s, 2.3 * s, Color("15375f", alpha), true, -1, true)

func can_purchase(id: String) -> bool:
	return (id not in Research.TECH or (session.city.tech_visible(id) and not session.city.tech_locked(id))) \
		and research.can_learn(id) and session.wallet.can_afford(Research.entry(id).gold)

func status(id: String) -> String:
	if research.owns(id):
		return "acquis"
	if id in Research.TECH and session.city.tech_locked(id):
		return "verrouille"
	return "disponible" if can_purchase(id) else "attente"

func box(rect: Rect2, key: String, fill := Color("103563"), edge := Color("28568b"), radius := 16) -> void:
	var lit := key != "" and canvas.hover == key
	canvas.draw_frame(rect.grow(-1), radius, fill.lightened(0.085) if lit else fill, HudCanvas.CYAN if lit else edge)

func pill_count(value: String, rect: Rect2, fill: Color, ink := LIGHT, px := 23) -> void:
	canvas.draw_rounded(rect, 12, fill)
	canvas.draw_label(value, rect.get_center().x, rect.get_center().y, px, ink, false, rect.size.x - 12)

const PAGES := {
	"tech": ["Technique", "ARM_01", "Centre technique"],
	"lab": ["Génétique", "helix", "Laboratoire génétique"],
	"workshop": ["Atelier", "ARM_07", "Atelier des modules"],
	"factory": ["Usine", "factory", "Usine"]
}

func nodes() -> Dictionary:
	var visible_nodes := {}
	for id in NODES:
		if session.city.tech_visible(id):
			visible_nodes[id] = NODES[id]
	return visible_nodes

func shown_nodes() -> Array:
	var ids := nodes().keys()
	return ids.filter(reveal.arrived) if reveal.visible else ids

func pages() -> Array:
	return PAGES.keys().filter(func(page): return GameSession.CITY_MENUS[page] in session.city.built)

func page_tab_rect(index: int) -> Rect2:
	var width := (PANEL.size.x - STAGE_MARGIN * 2) / pages().size()
	return Rect2(PANEL.position.x + STAGE_MARGIN + index * width, 123, width, 110)

func _building_icon(page: String, p: Vector2, width: float) -> void:
	art(PAGES[page][1], p, width)

func header(areas: Dictionary, gold: int, page: String, wide: bool) -> void:
	var margin := canvas.screen_margin()
	canvas.move_draw(Vector2(-margin.x, 0))
	var back: Rect2 = areas.back
	box(back, "back", Color("09245266"), Color("a8d7fc66"), 33)
	art("retour", back.get_center(), 34)
	_building_icon(page, Vector2(144, 69), 49)
	canvas.draw_label(PAGES[page][2], 184, 69, 42, HudCanvas.PAPER, true, 870)
	canvas.move_draw(Vector2(margin.x, 0))
	if areas.has("tech_expand"):
		var expand: Rect2 = areas.tech_expand
		box(expand, "tech_expand", Color("09245266"), Color("a8d7fc66"), 33)
		art("cadrer" if not wide else "moins", expand.get_center(), 32)
	if wide:
		return
	# Navigation et ressources communes aux quatre bâtiments.
	var balance := Rect2(1738, 36, 146, 66)
	canvas.draw_rounded(balance, 33, Color("071b40"))
	canvas.draw_coin(balance.position + Vector2(28, 33), 34)
	canvas.draw_label(canvas.format_money(gold), balance.position.x + 53, 69, 27, Color("ffe184"), true, 84)
	canvas.draw_line(Vector2(1336, 232), Vector2(1884, 232), Color("385781"), 1.5, true)
	var i := 0
	for name in pages():
		var action: String = "tech_page_" + name
		var rect := page_tab_rect(i)
		var selected: bool = name == page
		var available: bool = action in areas
		if canvas.hover == action and available:
			canvas.draw_rounded(rect.grow(-6), 15, Color("5cadff17"))
		_building_icon(name, rect.get_center() - Vector2(0, 16), 48)
		canvas.draw_label(PAGES[name][0], rect.get_center().x, 208, 23, HudCanvas.CYAN if selected else LIGHT)
		if selected:
			canvas.draw_rounded(Rect2(rect.position.x + 18, 232, rect.size.x - 36, 4), 2, ACTION_COLOR)
		i += 1

func tab(id: String, rect: Rect2, selected: bool) -> void:
	var name: String = Research.DOMAINS[id]
	var px := 25
	var w := width(name, px)
	var stats := research.progress(id, shown_nodes())
	var progress := "%d / %d" % [stats.count, stats.total]
	var counter := width(progress, 21)
	var p := rect.get_center()
	var x := p.x - (36 + 12 + w + 12 + counter) * .5
	if canvas.hover == "tech_tab_" + id:
		canvas.draw_rounded(rect, 16, Color("5cadff17"))
	art(BRANCH_ICONS[id], Vector2(x + 18, p.y), 36)
	canvas.draw_label(name, x + 48, p.y, px, HudCanvas.CYAN if selected else HudCanvas.PAPER, true)
	canvas.draw_label(progress, x + 60 + w, p.y, 21, LIGHT, true)
	canvas.draw_line(Vector2(rect.position.x + 16, rect.end.y), Vector2(rect.end.x - 16, rect.end.y), Color("53dffd" if selected else "87b6e955"), 1.5, true)

func stage_width() -> float:
	return 1920.0 if expanded else STAGE_WIDTH

func tech_position(id: String) -> Vector2:
	var expanded_branch := session.city.modules_revealed
	if id.begins_with("CHI_"):
		expanded_branch = CityState.STRATEGIC.genetique in session.city.built
	var p: Vector2 = NODES[id] if expanded_branch else INITIAL_NODES[id]
	if reveal.visible and id in INITIAL_NODES:
		p = INITIAL_NODES[id].lerp(p, reveal.movement(id))
	p.x *= stage_width() / STAGE_WIDTH
	return p

func branch_rect(id: String) -> Rect2:
	var rect: Rect2 = TABS[id]
	var factor := stage_width() / STAGE_WIDTH
	rect.position.x *= factor
	rect.size.x *= factor
	return rect

func links(selected: String) -> void:
	var factor := stage_width() / STAGE_WIDTH
	for x in [494, 946]:
		canvas.draw_line(Vector2(x * factor, 151), Vector2(x * factor, 930), Color("98d6ff40"), 1.5, true)
	for id in nodes():
		for req in Research.TECH[id].req:
			var a := Vector2(tech_position(req).x, ribbon(req).end.y)
			var b: Vector2 = tech_position(id) - Vector2(0, 40)
			var mid := (a.y + b.y) * .5
			var path := PackedVector2Array()
			if req.begins_with("CHI"):
				for i in 25:
					path.append(a.bezier_interpolate(Vector2(a.x, mid), Vector2(b.x, mid), b, i / 24.0))
			else:
				if req == "ARM_01":
					var spread := reveal.spread if session.city.modules_revealed else 0.0
					if id in ["ARM_03", "ARM_07"] or (id == "ARM_04" and session.city.modules_revealed and reveal.movement(id) >= 0.5):
						mid = lerpf(441, 374, spread)
						var joint := (186.0 if id != "ARM_07" else lerpf(338, 337, spread)) * factor
						path = PackedVector2Array([a, Vector2(a.x, mid), Vector2(joint, mid), Vector2(joint, b.y - 36), Vector2(b.x, b.y - 36), b])
					else:
						mid = lerpf(mid, 374, spread)
				if id == "ENE_04":
					mid = b.y - 45
				if path.is_empty():
					path = PackedVector2Array([a, Vector2(a.x, mid), Vector2(b.x, mid), b])
			if not req.begins_with("CHI"):
				path = _round_corners(path)
			var locked_target := session.city.tech_locked(id)
			var color := Color("5f7da6", 0.65) if locked_target else (MINT if research.owns(req) else (Color("ffe184") if selected == id else Color("81aeda")))
			var width := 3.6 if selected == id else 2.8
			if reveal.visible and (id in reveal.arrivals or id == reveal.origin):
				reveal.draw_link(id, path, color, width)
			else:
				var opacity := 1.0
				if reveal.visible and id == "ARM_04":
					opacity = smoothstep(0.1, 0.46, absf(reveal.movement(id) - 0.5))
				color.a = opacity
				canvas.draw_polyline(path, Color("092952", opacity), 7, true)
				canvas.draw_polyline(path, color, width, true)

func _round_corners(points: PackedVector2Array) -> PackedVector2Array:
	var curve := PackedVector2Array([points[0]])
	for i in range(1, points.size() - 1):
		var corner := points[i]
		var radius := minf(9, minf(corner.distance_to(points[i - 1]), corner.distance_to(points[i + 1])) * .5)
		var a := corner.move_toward(points[i - 1], radius)
		var b := corner.move_toward(points[i + 1], radius)
		for j in 7:
			var t := j / 6.0
			curve.append(a.lerp(corner, t).lerp(corner.lerp(b, t), t))
	curve.append(points[-1])
	return curve

func ribbon(id: String) -> Rect2:
	var width: int = {"ARM_01": 280, "ENE_01": 305, "CHI_04": 170, "CHI_05": 170, "ENE_02": 164, "ENE_03": 122, "ENE_04": 145, "ENE_05": 145}.get(id, 130)
	var p := tech_position(id)
	var title: String = SHORT_NAMES.get(id, Research.TECH[id].name)
	return Rect2(p.x - width * .5, p.y + 48, width, 54 if "\n" in title else 33)

func medal(id: String, p: Vector2, span: float, selected: bool, route := false, alpha := 1.0, highlighted := false) -> void:
	var state := status(id)
	var locked := state == "verrouille"
	var color := MINT if state == "acquis" else (HudCanvas.CYAN if state == "disponible" else Color("5f7da6") if locked else Color("8faed9"))
	if route and not locked:
		color = Color("ffe184")
	var radius := span * .5
	if highlighted and not locked:
		var pulse := 0.5 + 0.5 * sin(highlight_elapsed * 6.5)
		var wave := fposmod(highlight_elapsed * 0.95, 1.0)
		for i in range(4, 0, -1):
			canvas.draw_circle(p, radius + i * 6.0, Color(1.0, 0.88, 0.52, (0.045 + 0.05 * pulse) * alpha), true, -1, true)
		canvas.draw_arc(p, radius + 4.0 + 28.0 * wave, 0, TAU, 96,
			Color(Color("ffe184"), (1.0 - wave) * 0.85 * alpha), 3.2 * (1.0 - 0.45 * wave), true)
		var ring := Color("ffe184").lerp(Color.WHITE, pulse * 0.65)
		canvas.draw_arc(p, radius + 6.0, 0, TAU, 96, Color(ring, (0.45 + 0.55 * pulse) * alpha), 3.5, true)
		color = ring
	if selected and not locked:
		for i in range(4, 0, -1):
			canvas.draw_circle(p, radius + i * 5, Color(0.24, 0.87, 0.97, .035 * alpha), true, -1, true)
		canvas.draw_arc(p, radius + 7, 0, TAU, 96, Color(HudCanvas.CYAN, alpha), 3, true)
		color = HudCanvas.CYAN
	canvas.draw_circle(p, radius, Color("0c2752") if state != "acquis" else Color("0b3e60"), true, -1, true)
	canvas.draw_circle(p - Vector2(0, 3), radius - 4, Color("124d80") if (selected and not locked) else Color("102a4e") if locked else Color("163865"), true, -1, true)
	canvas.draw_arc(p, radius, 0, TAU, 96, Color(color, alpha), 2.6, true)
	art(id, p, span * .75, alpha * (0.45 if locked else 1.0))
	art(state, p + Vector2.ONE * span * .33, span * (0.35 if locked else 0.32), alpha)
	if highlighted and not locked:
		var gleam := 0.5 + 0.5 * sin(highlight_elapsed * 6.5)
		NueesScenery.draw_star_gleam(canvas, p + Vector2(-radius * 0.72, -radius * 0.72), 14.0 + 8.0 * gleam, Color("fff3a3", (0.55 + 0.45 * gleam) * alpha))

func node(id: String, selected: bool, direct: Array, path: Array) -> void:
	var locked := session.city.tech_locked(id)
	var lit := not locked and canvas.hover == "tech_select_" + id
	var highlighted := is_highlighted(id)
	var route := not locked and id in direct
	var target := route and not path.is_empty()
	var relay := not locked and id in path
	var p := tech_position(id)
	var alpha := .62 if not path.is_empty() and not (lit or target or relay) else 1.0
	var pulse := 0.5 + 0.5 * sin(highlight_elapsed * 6.5) if highlighted else 0.0
	var span := 82.0 + (3.0 * _hover_scale if lit else 0.0)
	if highlighted:
		span *= 1.0 + 0.06 * pulse
	if reveal.visible:
		span *= reveal.medal_scale(id)
		p += reveal.recoil(id)
	medal(id, p, span, (selected and not locked) or lit, route or relay, alpha, highlighted)
	var rect := ribbon(id)
	var previous_alpha := canvas._draw_alpha
	if reveal.visible:
		var opacity := reveal.label_alpha(id)
		canvas._draw_alpha *= opacity
		rect.position.y -= 12.0 * (1.0 - opacity)
	var fill := Color("071e47ac")
	var ink := Color("8faed9") if locked else HudCanvas.PAPER
	if selected:
		fill = ACTION_COLOR
		ink = HudCanvas.NAVY
	elif target or relay:
		fill = Color("ffe184") if target else Color("193c6c")
		ink = HudCanvas.NAVY if target else Color("ffe184")
	elif highlighted:
		fill = Color("193c6c").lerp(Color("ffe184"), 0.25 + 0.35 * pulse)
		ink = Color("fff3a3") if pulse < 0.65 else HudCanvas.NAVY
	if selected or target or relay or highlighted or id in ["ARM_08", "CHI_04", "CHI_05", "ENE_04", "ENE_05"]:
		canvas.draw_rounded(rect.grow(-2), 11, fill)
		if highlighted and not selected:
			canvas.draw_rounded(rect.grow(-2), 11, Color("ffe184", 0.55 + 0.45 * pulse), 2)
	elif reveal.visible and id == "ARM_04":
		# Le libellé de l'Optique passe devant le câble lumineux de l'Assemblage.
		var crossing := 1.0 - smoothstep(0.25, 0.5, absf(reveal.movement(id) - 0.5))
		if crossing > 0.0:
			canvas.draw_rounded(rect.grow(-2), 11, Color("0d3d76", crossing), 0, false)
	var title: String = SHORT_NAMES.get(id, Research.TECH[id].name)
	var lines := title.split("\n")
	for i in lines.size():
		var y := rect.get_center().y + (i - (lines.size() - 1) * .5) * 23
		if not selected and not target:
			canvas.draw_label(lines[i], rect.get_center().x + 1, y + 2, 21, Color("051637"), false, rect.size.x - 10)
		canvas.draw_label(lines[i], rect.get_center().x, y, 21, ink, false, rect.size.x - 10)
	canvas._draw_alpha = previous_alpha

func creature(species: Species, center: Vector2, width: float) -> void:
	if species.id in ART:
		art(species.id, center, width)
		return
	var style := canvas.skin.creatures[species.id]
	if species.id == "duolys":
		canvas.draw_image(style.right, center.x - width * .21, center.y, width * .58)
		canvas.draw_image(style.variants.duolys_lilas, center.x + width * .21, center.y, width * .58)
	else:
		canvas.draw_image(style.right, center.x, center.y, minf(width, width * style.right.get_width() / style.right.get_height()))
