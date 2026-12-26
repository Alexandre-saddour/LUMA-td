class_name LaboratoryPanel
extends RefCounted
## Espèces observées et études génétiques.

var ui: ResearchCanvas
var canvas: HudCanvas

func _init(view: ResearchCanvas) -> void:
	ui = view
	canvas = view.canvas

var _known: Array = []
var bestiary: Dictionary[String, Species] = {}
var specimen := ""
var studies_open := false

func arrange() -> void:
	_known = Research.GEN.keys().filter(ui.research.discovered)
	# Une même sélection depuis le bestiaire, une étude ou un prérequis de l’atelier.
	bestiary.clear()
	for species in ui.session.campaign.species.values():
		if not ui.research.discovered(species.id):
			continue
		var key: String = species.id
		for id in _known:
			if Research.GEN[id].mob_id == species.id:
				key = id
				break
		bestiary[key] = species
	if specimen not in bestiary:
		specimen = bestiary.keys()[0] if bestiary else ""
	ui.selected_id = specimen
	ui.specimen = bestiary.get(specimen)
	if not bestiary:
		studies_open = false
		return
	var right := ui.stage_width() - ResearchCanvas.STAGE_MARGIN
	if _known:
		ui.buttons.tech_studies = Rect2(right - 226, 966, 226, 78)
		right -= 240
	ui.buttons.tech_bestiary = Rect2(right - 260, 966, 260, 78)
	if bestiary.size() > 1:
		ui.buttons.tech_prev = Rect2(right - 498, 972, 66, 66)
		ui.buttons.tech_next_item = Rect2(right - 340, 972, 66, 66)
	if studies_open:
		var menu := _studies_rect()
		ui.buttons.tech_studies_close = Rect2(ui.stage_width() - 108, menu.position.y + 22, 52, 52)
		for i in _known.size():
			ui.buttons["tech_select_" + _known[i]] = Rect2(ui.stage_width() - 578, menu.position.y + 82 + i * 70, 526, 66)

func _studies_rect() -> Rect2:
	var menu_height := 96 + _known.size() * 70
	return Rect2(ui.stage_width() - 600, 938 - menu_height, 564, menu_height)

func pod_center() -> Vector2:
	return Vector2(ui.stage_width() * .266, 510) if studies_open else Vector2(ui.stage_width() * .5, 492)

func _pod_width() -> float:
	return 460.0 if studies_open else 600.0

func render() -> void:
	if not bestiary:
		ui.art("helix", Vector2(ui.stage_width() * .5, 422), 204)
		canvas.draw_label("Le laboratoire est prêt", ui.stage_width() * .5, 590, 44)
		canvas.draw_label("Rencontre un ennemi en combat pour ouvrir sa fiche dans le bestiaire.", ui.stage_width() * .5, 649, 27, ResearchCanvas.LIGHT)
		return
	if not studies_open:
		canvas.draw_image(ResearchCanvas.THUMBNAILS.planet, ui.stage_width() * .793, 232, 147)
	var center := pod_center()
	var width := _pod_width()
	ui.art("terrarium", center, width)
	ui.creature(ui.specimen, center, width * .537)
	ui.art("flore", center, width)
	if not studies_open and specimen in Research.GEN:
		var note := Rect2(center.x - 510, 842, 1020, 72)
		canvas.draw_rounded(note, 20, Color("08254bef"))
		canvas.draw_paragraph(Research.GEN[specimen].desc, note.get_center(), note.size.x - 48, 22, HudCanvas.PAPER)
	var title_x: float = ui.buttons.back.position.x - canvas.screen_margin().x
	canvas.draw_label("BOSS" if ui.specimen.boss else "ESPÈCE OBSERVÉE", title_x, 933, 22, Color("ffe184"), true)
	var book: Rect2 = ui.buttons.tech_bestiary
	var limit := book.position.x
	if bestiary.size() > 1:
		var prev: Rect2 = ui.buttons.tech_prev
		limit = prev.position.x
		canvas.draw_arrow(ui.buttons.tech_prev, "tech_prev", -1, true)
		canvas.draw_arrow(ui.buttons.tech_next_item, "tech_next_item", 1, true)
		canvas.draw_label("%d / %d" % [bestiary.keys().find(specimen) + 1, bestiary.size()], prev.end.x + 46, 1005, 22, Color("08254b"))
	canvas.draw_label(ui.specimen.display_name, title_x, 1000, 80, HudCanvas.PAPER, true, limit - title_x - 20)
	ui.box(book, "tech_bestiary", Color("0b2856d9"), Color("6c98cc99"), 21)
	ui.art("livre", book.position + Vector2(32, 39), 35)
	canvas.draw_label("Bestiaire", book.position.x + 111, 1005, 26)
	canvas.draw_label("%d / %d" % [bestiary.size(), ui.session.campaign.species.size()], book.end.x - 47, 1005, 21, ResearchCanvas.LIGHT)
	if not _known:
		return
	ui.box(ui.buttons.tech_studies, "tech_studies", Color("0b2856d9"), HudCanvas.CYAN if studies_open else Color("6c98cc99"), 21)
	canvas.draw_image(ResearchCanvas.STUDY_GRID, ui.stage_width() - 230, 1005, 30)
	canvas.draw_label("Études", ui.stage_width() - 167, 1005, 26)
	canvas.draw_label("%d / %d" % [ui.research.studies.size(), _known.size()], ui.stage_width() - 79, 1005, 21, ResearchCanvas.LIGHT)
	if not studies_open:
		return
	var menu := _studies_rect()
	ui.box(menu, "", Color("102754f7"), Color("436faa"), 28)
	canvas.draw_label("Études génétiques", ui.stage_width() - 573, menu.position.y + 43, 29, HudCanvas.PAPER, true)
	canvas.draw_close_button(ui.buttons.tech_studies_close, "tech_studies_close")
	for id in _known:
		var action: String = "tech_select_" + id
		var rect: Rect2 = ui.buttons[action]
		var info: Dictionary = Research.GEN[id]
		ui.box(rect, action, Color("12517e") if id == ui.selected_id else Color("193c6c99"), HudCanvas.CYAN if id == ui.selected_id else Color("193c6c99"), 15)
		var p := rect.position + Vector2(36, 33)
		ui.art(info.mob_id, p, 53)
		canvas.draw_label(info.mob, p.x + 45, p.y - 13, 24, HudCanvas.PAPER, true, 376)
		var active: bool = id == ui.research.active_study
		canvas.draw_label(info.name, p.x + 45, p.y + 15, 20, ResearchCanvas.LIGHT, true, 300 if active else 376)
		if active:
			var progress := "À valider" if ui.research.can_validate(id) else "%d / %d" % [ui.research.kills[info.mob_id], info.kills]
			ui.pill_count(progress, Rect2(rect.end.x - 128, p.y - 20, 116, 40), Color("10445a"), ResearchCanvas.MINT, 21)
		else:
			ui.art(ui.status(id), Vector2(rect.end.x - 31, p.y), 30)
