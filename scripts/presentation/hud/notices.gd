extends RefCounted
## Un bandeau par partie. Les textes, la durée et les alertes appartiennent au HUD.

const Refusal := GameSession.Refusal

var _session: GameSession
var game: Simulation
var label := ""
var alert := false
var remaining := 0.0
var opacity: float:
	get:
		return clampf(remaining * 3.0, 0.0, 1.0)

func _init(session: GameSession) -> void:
	_session = session
	game = session.game
	session.notice_cleared.connect(clear)
	session.refused.connect(_refused)
	session.empty_slot_selected.connect(_notify.bind("Sélectionne la tour à construire sur ce socle."))
	session.model_selected.connect(_selected)
	session.tower_placed.connect(_placed)
	session.tower_repaired.connect(_repaired)
	session.tower_improved.connect(_improved)
	session.tower_sold.connect(_sold)
	session.targeting_saved.connect(_targeting)
	session.purchases_unlocked.connect(_notify.bind("Toutes les cartes et tous les achats sont débloqués !"))
	game.events.launched.connect(_on_launch)
	game.events.spawned.connect(_on_spawn)
	game.events.charged.connect(_on_charge)
	game.events.robbed.connect(_on_theft)
	game.events.cleared.connect(_on_clear)

func clear() -> void:
	label = ""
	remaining = 0.0
	alert = false

func advance(dt: float) -> void:
	if remaining > 0.0:
		remaining -= dt
		if remaining <= 0.0:
			clear()

func _notify(text: String, bad := false, duration := 2.1) -> void:
	label = text
	alert = bad
	remaining = duration

func _refused(reason: GameSession.Refusal, model: TowerDefinition, missing: int) -> void:
	match reason:
		Refusal.MARKET_CLOSED:
			_notify("Répare la Maison du marché en ville entre deux vagues.", true)
		Refusal.RESEARCH_REQUIRED:
			_notify("Étudie %s au Centre technologique, puis achète le modèle à l’usine." % model.display_name, true)
		Refusal.MODEL_REQUIRED:
			_notify("Achète la tour %s à l’usine de ta ville." % model.display_name, true)
		Refusal.NO_FREE_SLOT:
			_notify("Tous les socles sont occupés. Sélectionne une tour.", true)
		Refusal.SLOT_OCCUPIED:
			_notify("Choisis un socle libre.", true)
		Refusal.SPECIALIZATION_LOCKED:
			_notify("Débloque les spécialisations de %s à l’usine." % model.display_name, true)
		Refusal.MAX_RANK:
			_notify("Cette tour est déjà au niveau maximal.", true)
		Refusal.MISSING_GOLD:
			_notify("Il manque %d pièce%s d’or." % [missing, "s" if missing > 1 else ""], true)
		Refusal.SELL_LOCKED:
			_notify("Revente possible uniquement entre deux vagues.", true)

func _selected(model: TowerDefinition, loan: int) -> void:
	if loan > 0:
		_notify("Prêt sans intérêt de %d or   •   %s" % [loan, model.summary], false, 3.5)
	else:
		_notify(model.summary, false, 2.6)

func _placed(model: TowerDefinition, loan: int) -> void:
	if loan > 0:
		_notify("%s en place !   •   Prêt de %d or sans intérêt. Tes gains le remboursent." % [model.display_name, loan], false, 4.0)
	else:
		_notify("%s en place !" % model.display_name, false, 1.3)

func _repaired(tower: TowerState) -> void:
	if _session.dialogue_active:
		clear()
		return
	var title := tower.definition.display_name
	if tower.definition.id != "comete" and not _session.city.owns_model(tower.definition.id) and _session.services_unlocked:
		_notify("%s réparée !   •   Débloque-la à l’usine pour en poser d’autres." % title, false, 3.6)
	else:
		_notify("%s réparée !" % title, false, 1.8)

func _improved(tower: TowerState) -> void:
	if tower.specialization:
		_notify("%s   •   Niveau %d   •   %s" % [tower.definition.display_name, tower.level + 1,
			TowerRank.SPECIALIZATION_NAMES[tower.specialization]], false, 2.0)
	else:
		_notify("%s     •     Niveau %d" % [tower.definition.display_name, tower.level + 1], false, 1.5)

func _targeting(model: TowerDefinition) -> void:
	_notify("Ciblage enregistré pour le modèle %s." % model.display_name, false, 1.8)

func _sold(refund: int) -> void:
	_notify("Tour vendue     •     +%d or" % refund if refund else "Tour offerte retirée.")

func _on_launch(number: int) -> void:
	var wave := game.current_wave.definition
	if not wave.hint.is_empty() and game.level.discovery:
		_notify("%s     •     %s" % [wave.title, wave.hint.replace("\n", " ")], false, 4.5)
	else:
		_notify("Vague %d / %d     •     %s" % [number, game.waves.size(), wave.title])

func _on_theft(mob: MobState) -> void:
	if mob.stolen > 0:
		_notify("Chapardeur   •   Intercepte le sac de %d pièces avant le portail." % mob.stolen, true)

func _on_spawn(mob: MobState) -> void:
	if mob.species.boss:
		_notify("%s est là !     •     %d cœurs en jeu." % [mob.species.display_name, mob.species.hurt], true, 3.0)

func _on_charge(mob: MobState) -> void:
	_notify("%s accélère !" % mob.species.display_name, true, 2.4)

func _on_clear(number: int, reward: int) -> void:
	if not game.wave_defended:
		_notify("Aucune élimination   •   Pas de bonus ni de revenu de la ville.", true, 3.5)
		return
	var city_gold := game.current_wave.city_income
	var loot := game.current_wave.income - reward - city_gold
	var summary := "Vague %d réussie     •     Butin %+d or     •     Bonus +%d or" % [number, loot, reward]
	if city_gold > 0:
		summary += "     •     Ville +%d or" % city_gold
	if game.open_portals > game.board.open_portals(number):
		summary += "     •     Nouveau portail ouvert !"
	_notify(summary, false, 2.4)
