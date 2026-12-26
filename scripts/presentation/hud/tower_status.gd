extends HudCanvas
## Les jauges continues conservent leur précision. Les libellés de durée
## ne changent que lors du passage au dixième suivant.

const ModuleStatus := preload("../vfx/module_status.gd")
var _session: GameSession
var _revision := []
var _wait := 0.0
var _modules := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func clear() -> void:
	_revision.clear()
	hide()

func refresh(session: GameSession, tower: TowerState, pair: PackedStringArray, offset: Vector2, alpha: float) -> void:
	var auto := tower.specialization in TowerRank.AUTO_COOLDOWNS
	var game := session.game
	_modules = not session.city.research.modules.is_empty() and (game.state == "wave" or tower.discount or tower.has_constellation) and (pair[0] or pair[1])
	if not auto and not _modules:
		return
	_session = session
	_draw_offset = offset
	_draw_alpha = alpha
	_wait = _ability_wait(tower, game.time) if auto else 0.0
	var signature := [_wait]
	if _modules:
		for id in pair:
			if id.is_empty():
				signature.append(null)
				continue
			var value := ModuleStatus.fill(tower, id, game)
			signature.append([value, ModuleStatus.label(tower, id, game, value)])
	if signature != _revision:
		_revision = signature
		show()
		queue_redraw()

func _draw() -> void:
	move_draw(_draw_offset)
	var tower := _session.selected
	if not tower:
		return
	if tower.specialization in TowerRank.AUTO_COOLDOWNS:
		var detail := ("Auto dans %.1f s" % _wait).replace(".", ",") if _wait > 0 else "Auto · prête"
		if tower.specialization == TowerRank.ICE_PRISON:
			detail = "−%d %% · %s" % [roundi(tower.rank.slow * 100), _freeze_label(_wait)]
		draw_label(detail, 510, 1018, 22, PALE, true, 220)
	if _modules:
		_module_activity(tower)

func _module_activity(tower: TowerState) -> void:
	var pair := tower.modules
	var available := _session.city.module_slots(tower.definition.id)
	draw_label("Modules", 485, 887, 22, HUD_SKY)
	for i in pair.size():
		var id := pair[i]
		var x := 554 + i * 468
		if not id:
			draw_label("Libre" if i < available else "Verrouillé", x + 224, 887, 21, PALE)
			continue
		var value: float = _revision[i + 1][0]
		var ink := ModuleStatus.color(id)
		var status: String = _revision[i + 1][1]
		var cell := Rect2(x, 867, 458, 40)
		if value > 0:
			draw_rounded(cell, 14, Color(ink, .17))
			draw_hud_line(Vector2(x + 25, 906), Vector2(x + 25 + value * 408, 906), ink, 3)
		draw_image(ResearchCanvas.ART[id], x + 25, 887, 34, 1.0 if value else .7)
		draw_label(Research.MODULES[id].name, x + 52, 887, 22, PAPER if value else PALE, true, 276)
		draw_label(status, x + 389, 887, 20, ink if value else PALE, false, 122)
