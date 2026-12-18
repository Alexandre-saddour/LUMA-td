extends HudCanvas
## Les illustrations du Centre sont indépendantes des modèles de tours du thème.

const MINT := Color("59f4bf")
const LIGHT := Color("bcdafa")
const RETICLE := preload("res://assets/recherche/centre/viseur.svg")
const ART := {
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
	"M018": preload("res://assets/recherche/atelier/M018.svg"),
	"M020": preload("res://assets/recherche/atelier/M020.svg"),
	"M022": preload("res://assets/recherche/atelier/M022.svg"),
	"M024": preload("res://assets/recherche/atelier/M024.svg"),
	"M025": preload("res://assets/recherche/atelier/M025.svg"),
	"M026": preload("res://assets/recherche/atelier/M026.svg"),
	"M027": preload("res://assets/recherche/atelier/M027.svg"),
	"M029": preload("res://assets/recherche/atelier/M029.svg"),
	"M030": preload("res://assets/recherche/atelier/M030.svg"),
	"M031": preload("res://assets/recherche/atelier/M031.svg"),
	"M032": preload("res://assets/recherche/atelier/M032.svg"),
	"M033": preload("res://assets/recherche/atelier/M033.svg"),
	"M034": preload("res://assets/recherche/atelier/M034.svg"),
	"M035": preload("res://assets/recherche/atelier/M035.svg"),
	"M039": preload("res://assets/recherche/atelier/M039.svg"),
	"M040": preload("res://assets/recherche/atelier/M040.svg"),
	"M041": preload("res://assets/recherche/atelier/M041.svg"),
	"M043": preload("res://assets/recherche/atelier/M043.svg"),
	"M044": preload("res://assets/recherche/atelier/M044.svg"),
	"M055": preload("res://assets/recherche/atelier/M055.svg"),
	"M056": preload("res://assets/recherche/atelier/M056.svg"),
	"M067": preload("res://assets/recherche/atelier/M067.svg"),
	"M068": preload("res://assets/recherche/atelier/M068.svg"),
	"M069": preload("res://assets/recherche/atelier/M069.svg"),
	"M070": preload("res://assets/recherche/atelier/M070.svg"),
	"M071": preload("res://assets/recherche/atelier/M071.svg"),
	"M072": preload("res://assets/recherche/atelier/M072.svg"),
	"M073": preload("res://assets/recherche/atelier/M073.svg"),
	"M074": preload("res://assets/recherche/atelier/M074.svg"),
	"M075": preload("res://assets/recherche/atelier/M075.svg"),
	"M076": preload("res://assets/recherche/atelier/M076.svg"),
	"M077": preload("res://assets/recherche/atelier/M077.svg"),
	"M078": preload("res://assets/recherche/atelier/M078.svg"),
	"M079": preload("res://assets/recherche/atelier/M079.svg"),
	"M080": preload("res://assets/recherche/atelier/M080.svg"),
	"M081": preload("res://assets/recherche/atelier/M081.svg"),
	"M082": preload("res://assets/recherche/atelier/M082.svg"),
	"M083": preload("res://assets/recherche/atelier/M083.svg"),
	"M084": preload("res://assets/recherche/atelier/M084.svg"),
	"M085": preload("res://assets/recherche/atelier/M085.svg"),
	"M087": preload("res://assets/recherche/atelier/M087.svg"),
	"M088": preload("res://assets/recherche/atelier/M088.svg"),
	"M089": preload("res://assets/recherche/atelier/M089.svg"),
	"M090": preload("res://assets/recherche/atelier/M090.svg"),
	"M091": preload("res://assets/recherche/atelier/M091.svg"),
	"M092": preload("res://assets/recherche/atelier/M092.svg"),
	"M093": preload("res://assets/recherche/atelier/M093.svg"),
	"M094": preload("res://assets/recherche/atelier/M094.svg"),
	"M100": preload("res://assets/recherche/atelier/M100.svg"),
	"M101": preload("res://assets/recherche/atelier/M101.svg"),
	"M102": preload("res://assets/recherche/atelier/M102.svg"),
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
	"cat5": preload("res://assets/recherche/atelier/cat5.svg"),
	"cat6": preload("res://assets/recherche/atelier/cat6.svg"),
	"cat7": preload("res://assets/recherche/atelier/cat7.svg"),
	"cat8": preload("res://assets/recherche/atelier/cat8.svg"),
	"cat9": preload("res://assets/recherche/atelier/cat9.svg"),
	"terrarium": preload("res://assets/recherche/atelier/terrarium.svg"),
	"flore": preload("res://assets/recherche/atelier/flore.svg"),
	"helix": preload("res://assets/recherche/atelier/helix.svg"),
	"assemblage": preload("res://assets/recherche/atelier/assemblage.svg"),
	"wrench": preload("res://assets/recherche/atelier/wrench.svg"),
	"worktable": preload("res://assets/recherche/atelier/worktable.svg"),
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
	"fiche": preload("res://assets/recherche/centre/fiche.svg"),
	"plan": preload("res://assets/recherche/centre/plan.svg"),
	"fiole": preload("res://assets/recherche/centre/fiole.svg"),
	"pre": preload("res://assets/recherche/centre/pre.svg"),
	"ok": preload("res://assets/recherche/centre/ok.svg"),
	"disponible": preload("res://assets/recherche/centre/disponible.svg"),
	"attente": preload("res://assets/recherche/centre/attente.svg"),
	"acquis": preload("res://assets/recherche/centre/acquis.svg"),
	"nuage": preload("res://assets/recherche/centre/nuage.svg"),
	"noeud-on": preload("res://assets/recherche/centre/noeud-on.svg"),
	"noeud-off": preload("res://assets/recherche/centre/noeud-off.svg"),
	"noeud-dispo": preload("res://assets/recherche/centre/noeud-dispo.svg"),
	"noeud-ok": preload("res://assets/recherche/centre/noeud-ok.svg"),
	"viseur": RETICLE,
	"decor": preload("res://assets/recherche/centre/decor.svg"),
}
const BRANCH_ICONS := {"ARM": "armement", "CHI": "chimie", "ENE": "energie"}
const TABS := {
	"ARM": Rect2(28, 130, 498, 70), "CHI": Rect2(562, 130, 468, 70), "ENE": Rect2(1066, 130, 320, 70),
}
const NODES := {
	"ARM_01": Vector2(277, 268),
	"ARM_02": Vector2(103, 446),
	"ARM_05": Vector2(277, 446),
	"ARM_06": Vector2(451, 446),
	"ARM_03": Vector2(103, 626),
	"ARM_04": Vector2(277, 626),
	"ARM_07": Vector2(451, 626),
	"ARM_08": Vector2(190, 806),
	"CHI_01": Vector2(632, 273),
	"CHI_02": Vector2(796, 273),
	"CHI_03": Vector2(960, 273),
	"CHI_06": Vector2(632, 518),
	"CHI_08": Vector2(796, 518),
	"CHI_07": Vector2(960, 518),
	"CHI_04": Vector2(694, 766),
	"CHI_05": Vector2(898, 766),
	"ENE_01": Vector2(1226, 277),
	"ENE_02": Vector2(1141, 518),
	"ENE_03": Vector2(1311, 518),
	"ENE_04": Vector2(1311, 766),
	"ENE_05": Vector2(1141, 766),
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

var _research: Research
var _hover_scale := 0.0
var _hover_tween: Tween

func _focus(target: String) -> void:
	if hover != target and target.begins_with("tech_select_"):
		if _hover_tween:
			_hover_tween.kill()
		_hover_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_hover_tween.tween_method(_zoom_medal, 0.0, 1.0, .13)
	hover = target

func _zoom_medal(amount: float) -> void:
	_hover_scale = amount
	queue_redraw()

func _width(value: String, px: int) -> float:
	return HUD_FONT.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _lines(value: String, px: int, width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in value.split(" "):
		var next := word if line.is_empty() else line + " " + word
		if _width(next, px) > width and not line.is_empty():
			lines.append(line)
			line = word
		else:
			line = next
	lines.append(line)
	return lines

func _art(id: String, p: Vector2, width: float, opacity := 1.0) -> void:
	_image(ART[id] if id in ART else SYMBOLS[id], p.x, p.y, width, opacity)

func _status(id: String) -> String:
	if _research.owns(id):
		return "acquis"
	return "disponible" if _research.can_learn(id) else "attente"

func _box(rect: Rect2, key: String, fill := Color("103563"), edge := Color("28568b"), radius := 16) -> void:
	var lit := key != "" and hover == key
	_frame(rect.grow(-1), radius, fill.lightened(0.085) if lit else fill, CYAN if lit else edge)

func _pill_count(value: String, rect: Rect2, fill: Color, ink := LIGHT, px := 23) -> void:
	_rounded(rect, 12, fill)
	_label(value, rect.get_center().x, rect.get_center().y, px, ink, false, rect.size.x - 12)

func _header(areas: Dictionary, gold: int, page: String) -> void:
	_symbol("haut", 0, 0, 1920, 120)
	for key in ["tech_previous", "tech_catalog"]:
		_box(areas[key], key)
	_art("retour", areas.tech_previous.get_center(), 34)
	for name in PAGES:
		var action: String = "tech_page_" + name
		if action in areas:
			var r: Rect2 = areas[action]
			_box(r, action)
			_art(PAGES[name][1], r.position + Vector2(32, 32), 39)
			_label(PAGES[name][0], r.get_center().x + 20, 50, 23)
	_art("astro", Vector2(678, 54), 28)
	_label(PAGES[page][2], 960, 54, 43, PAPER, false, 509)
	_art("astro", Vector2(1242, 54), 28)
	var amount := _money(gold)
	var width := minf(111.0, _width(amount, 36))
	_coin(Vector2(1438 - width, 50), 48)
	_text_at(amount, 1473, 62, 36, YELLOW, width, HORIZONTAL_ALIGNMENT_RIGHT)
	_label("or", 1499, 54, 26, YELLOW)
	_art("livre", Vector2(1588, 50), 44)
	_label("Tours", 1624, 50, 26, PAPER, true, 74)
	_pill_count("%d / %d" % [_research.completed().size(), Research.TOWERS.size()], Rect2(1701, 31, 91, 38), Color("061e44"))
	if "back" in areas:
		_box(areas.back, "back")
		_art("fermer", areas.back.get_center(), 34)

func _tab(id: String, rect: Rect2, selected: bool) -> void:
	var y := rect.get_center().y
	var compact := id == "ENE"
	var name: String = Research.DOMAINS[id]
	var px := 26 if compact else 28
	var size := 42 if compact else 50
	var counter := 61 if compact else 72
	var gap := 9 if compact else 15
	var w := _width(name, px)
	var x := rect.get_center().x - (size + w + gap * 2 + counter) * 0.5
	_rounded(Rect2(rect.position + Vector2(0, 5), rect.size), 20, Color("04163977"))
	_box(rect, "tech_tab_" + id, Color("0b3968") if selected else Color("082755"), CYAN if selected else Color("3475b4"), 20)
	if selected:
		draw_set_transform(Vector2(rect.get_center().x, rect.end.y - 2), PI / 4)
		_rounded(Rect2(-9, -9, 18, 18), 3, CYAN)
		draw_set_transform(Vector2.ZERO)
	_art(BRANCH_ICONS[id], Vector2(x + size * .5, y), size)
	x += size + gap
	_label(name, x, y, px, CYAN if selected else PAPER, true)
	var progress := _research.progress(id)
	var done := NODES.keys().all(func(key): return not key.begins_with(id) or key in _research.learned)
	var fill := Color("0d557f") if selected else Color("123d70")
	_pill_count(progress, Rect2(x + w + gap, y - 18, counter, 36), fill, MINT if done else PAPER, 21 if compact else 22)

const PAGES := {
	"tech": ["Technique", "ARM_01", "Centre technologique"],
	"lab": ["Génétique", "helix", "Laboratoire génétique"],
	"workshop": ["Atelier", "ARM_07", "Atelier des modules"]
}

func _links() -> void:
	var left_joint: float = NODES.ARM_08.x
	var right_joint: float = (NODES.ARM_05.x + NODES.ARM_06.x) * .5
	for x in [TABS.ARM.end.x + 18, TABS.CHI.end.x + 18]:
		draw_dashed_line(Vector2(x, 150), Vector2(x, 894), Color("80b5e8"), 2, 5)
	for id in NODES:
		for req in Research.TECH[id].req:
			var a: Vector2 = NODES[req]
			var b: Vector2 = NODES[id]
			var mid := b.y - 63
			var x := a.x
			var joint := minf(mid, a.y + 104)
			if req in ["ARM_01", "ENE_01"] and b.y < 600:
				mid = joint
			if req == "ARM_01" and b.y > 500:
				x = right_joint if id == "ARM_07" else left_joint
			if id == "ENE_04":
				x = NODES.ENE_01.x
			var path := PackedVector2Array([a, Vector2(a.x, joint), Vector2(x, joint),
				Vector2(x, mid), Vector2(b.x, mid), b])
			if req.begins_with("CHI") and a.x != b.x:
				# Distinguer les deux prérequis sans superposer leurs traits.
				path.clear()
				var start := Vector2(a.x, joint)
				for i in 25:
					path.append(start.bezier_interpolate(start + Vector2(0, 60), b - Vector2(52, 126), b, i / 24.0))
			draw_polyline(path, Color("092856"), 11, true)
			draw_polyline(path, MINT if _research.owns(req) else LIGHT, 4, true)

	for p in [Vector2(NODES.ARM_01.x, 372), Vector2(left_joint, 372), Vector2(right_joint, 372),
			Vector2(left_joint, 743), Vector2(NODES.ENE_01.x, 381)]:
		draw_set_transform(p, PI / 4)
		_frame(Rect2(-7, -7, 14, 14), 3, CYAN, NAVY, 2)
	draw_set_transform(Vector2.ZERO)

func _large(id: String) -> bool:
	return id in ["ENE_01", "CHI_04", "CHI_05"]

func _ribbon(id: String) -> Rect2:
	var width: int = {"ARM_01": 285, "ENE_01": 270, "CHI_04": 166, "CHI_05": 166}.get(id, 140 if id.begins_with("CHI") else 150)
	var p: Vector2 = NODES[id]
	return Rect2(p.x - width * .5, p.y + (55 if _large(id) else 46), width, 49 if "\n" in SHORT_NAMES.get(id, "") else 39)

func _node(id: String, selected: bool, direct: Array, path: Array) -> void:
	var lit := hover == "tech_select_" + id
	var state := _status(id)
	var ready := state == "acquis"
	var target := id in direct
	var relay := not target and id in path
	var muted := not path.is_empty() and not (lit or target or relay)
	var key: String = "on" if selected else {"acquis": "ok", "disponible": "dispo", "attente": "off"}[state]
	var p: Vector2 = NODES[id]
	var size := 1.055 if selected else 1.0
	if lit:
		size = lerpf(size, 1.08, _hover_scale)
		p.y -= 3 * _hover_scale
	var span := (116.0 if _large(id) else 102.0) * size
	var alpha := 0.6 if muted else 1.0
	_art("noeud-" + key, p, span, alpha)
	_art(id, p, span * 0.65, alpha)
	if target:
		draw_arc(p, span * .44, 0, TAU, 96, MINT if ready else YELLOW, 3, true)
	_art(state, p + Vector2(span * .5 - 10, span * .5 - 15), 33, alpha)
	var rect := _ribbon(id)
	var fill := Color("082755")
	var ink := MINT if ready else PAPER
	var edge := Color("27bda6") if ready else Color("3263a1")
	if target or selected:
		fill = (MINT if ready else YELLOW) if target else CYAN
		ink = NAVY
		edge = fill.lightened(.7)
	elif relay:
		fill = Color("0e325e")
		ink = Color("fff4ab")
		edge = YELLOW
	_rounded(Rect2(rect.position + Vector2(0, 4), rect.size), 15, Color("02163e55"))
	_box(rect, "tech_select_" + id, fill, edge, 15)
	var title: String = SHORT_NAMES.get(id, Research.TECH[id].name)
	var lines := title.split("\n")
	for i in lines.size():
		_label(lines[i], rect.get_center().x, rect.get_center().y + (i - (lines.size() - 1) * .5) * 21,
				21 if id == "ARM_01" else 20, ink, false, rect.size.x - 10)
