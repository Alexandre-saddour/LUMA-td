extends HudCanvas
## Commandes de la tour. Seuls les compteurs et jauges suivent le temps de jeu.

var _session: GameSession
var _revision := []
@onready var _activity := preload("tower_status.gd").new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_activity.name = "Activite"
	add_child(_activity)
	hide()

func bind(session: GameSession, theme_data: GameSkin) -> void:
	_session = session
	skin = theme_data
	_revision.clear()

func refresh(target: String, offset: float, alpha: float) -> void:
	var t := _session.selected
	var broken := _session.selected_broken
	visible = (t != null or broken != null) and alpha > 0.004
	if not visible:
		if not _revision.is_empty():
			_revision.clear()
			_activity.clear()
		return
	var g := _session.game
	var pair := t.modules if t else PackedStringArray()
	var signature := [
		t, broken, _session.chosen, _session.confirm_sell, target, offset, alpha,
		g.state, g.gold, _session.wallet.admin, _session.can_visit_city,
		_session.city.built.size(), _session.city.research.learned.size(),
	]
	if t:
		signature.append_array([t.level, t.specialization, t.priority, t.prioritize_strategic, t.kills,
			t.boosted_until > 0, t.discount, t.max_level, t.specialization_locked, t.damage, t.upgrade_cost, t.can_configure_targeting,
			pair[0], pair[1], _session.city.module_slots(t.definition.id)])
	else:
		signature.append(g.can_repair(_session.chosen))
	if signature != _revision:
		_revision = signature
		hover = target
		_draw_alpha = alpha
		_draw_offset = Vector2(0, offset)
		queue_redraw()
		_activity.clear()
	if t:
		_activity.refresh(_session, t, pair, _draw_offset, _draw_alpha)

func _draw() -> void:
	move_draw(_draw_offset)
	if _session.selected:
		_management(_session.selected)
	elif _session.selected_broken:
		_broken_management(_session.selected_broken)

func _management(tower: TowerState) -> void:
	var info := tower.definition
	var style := skin.towers[info.id]
	var cost := _session.wallet.price(tower.upgrade_cost)
	_hud_glass(Rect2(406, 924, 1092, 120), 24)
	draw_image(style.icon, 463, 984, 78)
	draw_label("%s  ·  %d/%d" % [info.display_name, tower.level + 1, tower.max_level], 510, 947, 27, HUD_SKY, true, 220)
	var damage := "Dégâts  %d" % tower.damage
	if tower.specialization == TowerRank.FIRE_RING:
		damage = "%d dégâts/s" % tower.fire_dps
	elif tower.next_rank:
		damage += " → %d" % tower.next_damage
	draw_label(damage, 510, 985, 24, PAPER, true, 220)
	var detail := info.tag
	if tower.rank.slow > 0:
		detail = "Ralentit de %d %%" % roundi(tower.rank.slow * 100)
	elif is_inf(tower.rank.radius):
		detail = "Portée infinie"
	elif tower.rank.blast > 0:
		detail = "Dégâts de zone"
	match tower.specialization:
		TowerRank.BLAZE: detail = "Sol en feu · 2 s"
		TowerRank.FIRE_RING: detail = "Feu continu"
		TowerRank.SKY_EYE: detail = "Portée infinie"
		TowerRank.HEADHUNTER: detail = "%d élim.  ·  +%d %%" % [tower.kills, tower.kills * TowerRank.KILL_PERCENT]
		TowerRank.TRANSFER: detail = "+%d %% aux alliés" % TowerRank.TRANSFER_PERCENT
		TowerRank.INVERSION: detail = "Soins en dégâts"
		TowerRank.SHORT_CIRCUIT: detail = "Étourdit · 1 s"
		TowerRank.CRUSHER: detail = "Soins −75 % · 4 s"
		TowerRank.IMPALE: detail = "Explose au 3ᵉ obus"
		TowerRank.ROADBLOCK: detail = "Arrêt · %s" % HudCanvas.seconds_label(TowerRank.BLOCK_DURATION)
		TowerRank.WALL_BOUNCE: detail = "Un rebond par tir"
		TowerRank.GUIDED_SHOT: detail = "Suit le chemin"
	if tower.specialization not in TowerRank.AUTO_COOLDOWNS:
		if tower.boosted_until > 0:
			detail = "Transfert  ·  +%d %%" % TowerRank.TRANSFER_PERCENT
		draw_label(detail, 510, 1018, 22, PALE, true, 220)
	if _session.city.research.modules:
		var module_bar := Rect2(406, 862, 1092, 50)
		draw_pill(module_bar, 18, "card")
		var slots := _session.city.module_slots(tower.definition.id)
		var labels := PackedStringArray()
		var equipped := false
		for i in tower.modules.size():
			var id := tower.modules[i]
			if id:
				equipped = true
				labels.append(Research.MODULES[id].name)
			elif i < slots:
				labels.append("Libre")
			else:
				labels.append("Verrouillé")
		var modules := "Modules    ·    "
		if slots == 0 and not equipped:
			modules += "Aucun emplacement"
			if _session.can_visit_city:
				modules += "     ·     Ma ville → Usine"
		else:
			modules += "    /    ".join(labels)
			if _session.can_visit_city:
				modules += "     ·     Ma ville → Atelier"
		var center := module_bar.get_center()
		if not equipped or (_session.game.state != "wave" and not tower.discount and not tower.has_constellation):
			draw_label(modules, center.x, center.y, 22, CYAN, false, 962)
	_target_button(tower)
	var options := tower.specialization_choices
	var disabled := (not tower.next_rank and not options) or not _session.wallet.can_afford(cost)
	var x: float = HudLayout.MANAGE.upgrade.get_center().x
	_hud_card(HudLayout.MANAGE.upgrade, "upgrade", tower.specialization != "", not tower.specialization, disabled)
	if tower.specialization:
		var title: String = TowerRank.SPECIALIZATION_NAMES[tower.specialization]
		var ink := SpecializationFX.tint(tower.specialization)
		if tower.specialization in [TowerRank.BLIZZARD, TowerRank.ICE_PRISON, TowerRank.MAGNET, TowerRank.CRUSHER, TowerRank.CARPET]:
			var words := title.split(" ", false, 1)
			SpecializationFX.emblem(self, tower.specialization, Vector2(x, 951), 16)
			draw_label(words[0], x, 985, 23, ink, false, 198)
			draw_label(words[1], x, 1011, 23, ink, false, 198)
		else:
			SpecializationFX.emblem(self, tower.specialization, Vector2(x, 962), 20)
			draw_label(title, x, 1004, 25, ink, false, 198)
	elif tower.specialization_prepaid:
		draw_label("Spécialiser", x, 958, 29, NAVY)
		draw_label("Déjà payé", x, 1002, 24, NAVY)
	elif tower.next_rank or options:
		draw_label("Spécialiser" if options else "Améliorer", x, 958, 29, PAPER if disabled else NAVY)
		draw_coin(Vector2(x - 31, 1001), 32)
		draw_label(cost, x + 7, 1002, 28, Color("#ffbcb4") if disabled else NAVY, true)
	elif tower.specialization_locked:
		draw_glyph("lock", Vector2(x - 75, 958), 0.8)
		draw_label("Spécialiser", x + 17, 958, 24, PALE)
		draw_label("Via l’usine", x, 1002, 22, HUD_MUTED)
	else:
		draw_label("Niveau max.", x, 979, 26, CYAN)
	var refund := _session.game.refund(tower.slot)
	x = HudLayout.MANAGE.sell.get_center().x
	if not _session.game.can_sell:
		_hud_card(HudLayout.MANAGE.sell, "", false, false, true)
		draw_glyph("lock", Vector2(x - 50, 958), 0.78)
		draw_label("Vendre" if refund else "Retirer", x + 18, 958, 26, PALE, false, 124)
		draw_label("Hors vague", x, 1002, 22, HUD_MUTED, false, 175)
	else:
		if _session.confirm_sell:
			draw_pill(HudLayout.MANAGE.sell, 24, "red", hover == "sell")
		else:
			_hud_card(HudLayout.MANAGE.sell, "sell")
		draw_label("Confirmer" if _session.confirm_sell else ("Vendre" if refund else "Retirer"), x, 958, 28, PAPER, false, 150)
		if refund:
			draw_coin(Vector2(x - 37, 1001), 31)
			draw_label("+%d" % refund, x - 14, 1002, 27, Color("#ffe9a7"), true, 89)
		else:
			draw_label("Tour offerte", x, 1002, 23, PALE)
	_hud_close(HudLayout.MANAGE.cancel, "cancel")

func _broken_management(info: TowerDefinition) -> void:
	var style := skin.towers[info.id]
	var normal_cost := info.ranks[0].cost
	var cost := _session.game.repair_cost(_session.chosen)
	var disabled := not _session.game.can_repair(_session.chosen)
	_hud_glass(Rect2(406, 924, 1092, 120), 24)
	var broken_tex := skin.broken_texture(info.id)
	if broken_tex:
		draw_image(broken_tex, 463, 976, 92)
	else:
		draw_image(style.icon, 463, 984, 78, 0.65)
	draw_label("%s  ·  Cassée" % info.display_name, 516, 947, 27, HUD_GOLD, true, 240)
	draw_label("Dégâts  %d" % _session.city.damage(info, 0), 516, 985, 24, PAPER, true, 240)
	var rank := info.ranks[0]
	var detail := info.tag
	if rank.slow > 0:
		detail = "Ralentit de %d %%" % roundi(rank.slow * 100)
	elif is_inf(rank.radius):
		detail = "Portée infinie"
	elif rank.blast > 0:
		detail = "Dégâts de zone"
	draw_label(detail, 516, 1018, 22, PALE, true, 240)
	draw_rect(Rect2(762, 944, 1, 80), _alpha(HUD_LINE))
	if not _session.city.owns_model(info.id):
		draw_label("Répare pour l’essayer !", 782, 956, 24, HUD_SKY, true, 344)
		draw_label("−25 %% sur le prix normal (%d or)" % normal_cost, 782, 990, 21, PAPER, true, 344)
		draw_label("Débloque-la ensuite à l’usine.", 782, 1019, 20, PALE, true, 344)
	else:
		draw_label("Remise de 25 %", 782, 964, 25, HUD_SKY, true, 344)
		draw_label("Prix normal %d or → %d or" % [normal_cost, cost], 782, 1002, 22, PALE, true, 344)
	var rect: Rect2 = HudLayout.MANAGE_BROKEN.repair
	var x := rect.get_center().x
	_hud_card(rect, "repair", false, true, disabled)
	draw_label("Réparer", x, 958, 29, PAPER if disabled else NAVY)
	if cost > 0:
		draw_coin(Vector2(x - 31, 1001), 32)
		draw_label(cost, x + 7, 1002, 28, Color("#ffbcb4") if disabled else NAVY, true)
	else:
		draw_label("Gratuit", x, 1002, 26, NAVY)
	_hud_close(HudLayout.MANAGE_BROKEN.cancel, "cancel")

func _target_button(tower: TowerState) -> void:
	var rect: Rect2 = HudLayout.MANAGE.targeting
	var c := rect.get_center()
	if not tower.can_target:
		draw_label("Ciblage", c.x, c.y - 20, 24, PALE)
		draw_label("Toute la zone", c.x, c.y + 20, 27, CYAN)
		return
	if not tower.can_configure_targeting:
		_hud_card(rect, "", false, false, true)
		draw_glyph("lock", c - Vector2(57, 21), 0.85)
		draw_label("Ciblage", c.x + 19, c.y - 21, 25, PALE)
		var mode := "Stratégiques" if tower.strategic_priority_fixed else HudLayout.PRIORITY_NAMES[TowerState.FIRST]
		draw_label(mode, c.x, c.y + 21, 28, CYAN if tower.strategic_priority_fixed else PALE)
		return
	_hud_card(rect, "targeting", true)
	if tower.prioritize_strategic:
		_priority_icon(tower.priority, c - Vector2(77, 21), 0.56)
		_strategic_icon(c - Vector2(32, 21), 0.56)
		draw_label("Ciblage", c.x + 34, c.y - 21, 22, CYAN)
	else:
		_priority_icon(tower.priority, c - Vector2(67, 21), 0.66)
		draw_label("Ciblage", c.x + 11, c.y - 21, 25, CYAN)
	_symbol("chevronDroit", rect.end.x - 42, c.y - 38, 34)
	draw_label(HudLayout.PRIORITY_NAMES[tower.priority], c.x, c.y + 21, 28, PAPER, false, rect.size.x - 16)
