extends SceneTree
## Cibles réelles, commandes du HUD et réglages par modèle sur un profil isolé.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const NIVEAU := preload("res://content/levels/jardin.tres")
var erreurs := 0
var fichier := "user://ciblage_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _ennemi(point: Vector2, avance: int, vie: int, maximum: int) -> MobState:
	var espece := Species.new()
	espece.hp = maximum
	var mob := MobState.new(avance, espece, 1, 0, point)
	mob.hp = vie
	mob.distance = avance
	return mob

func _combat() -> void:
	var courbe := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	var combat := Combat.new(GroundPath.new(courbe, 0.8), MatchEvents.new())
	var ville := CityState.new(Luma.campaign())
	var luciole := TowerState.new(0, Vector2.ZERO, NIVEAU.tower("luciole"), ville)
	var comete := TowerState.new(1, Vector2.ZERO, NIVEAU.tower("comete"), ville)
	var givre := TowerState.new(2, Vector2.ZERO, NIVEAU.tower("givre"), ville)
	var premier := _ennemi(Vector2(158, 0), 690, 53, 200)
	var proche := _ennemi(Vector2(62, 0), 490, 60, 100)
	# En projection, 55 px verticaux sont plus loin au sol que 62 px horizontaux.
	# La cible avec le moins de PV est à pleine vie, celle avec le plus est très blessée.
	var faible := _ennemi(Vector2(0, 55), 550, 23, 23)
	var fort := _ennemi(Vector2(110, 0), 570, 125, 700)
	var elimine := _ennemi(Vector2(3, 0), 950, 0, 10)
	var loin := _ennemi(Vector2(500, 0), 980, 910, 910)
	var mobs: Array[MobState] = [premier, proche, faible, fort, elimine, loin, _ennemi(Vector2(540, 0), 995, 1, 50)]
	var choix := {TowerState.FIRST: premier, TowerState.NEAREST: proche, TowerState.LEAST_HP: faible, TowerState.MOST_HP: fort}
	_verifier(luciole.priority == TowerState.FIRST, "Priorité initiale")
	for mode in choix:
		var cible: MobState = choix[mode]
		luciole.priority = mode
		for sens in 2:
			var vie := cible.hp
			luciole.cooldown = 0.0
			combat.resolve(0, 1, mobs, [luciole])
			_verifier(luciole.target == cible and cible.hp == vie - luciole.rank.damage, "Tir de Luciole • " + mode)
			cible.hp = vie
			mobs.reverse()
		comete.priority = mode
		comete.cooldown = 0.0
		combat.resolve(0, 1, mobs, [comete])
		_verifier(combat.projectiles.back().target == cible, "Départ de Comète • " + mode)
		comete.priority = TowerState.FIRST
		combat.resolve(0, 1, mobs, [comete])
		_verifier(comete.target == premier and combat.projectiles.back().target == cible, "Cible conservée en vol • " + mode)
	var egal := _ennemi(Vector2(-158, 0), 440, 53, 200)
	for mode in choix:
		luciole.priority = mode
		combat.resolve(0, 1, [premier, egal], [luciole])
		_verifier(luciole.target == premier, "Départage par progression • " + mode)
	combat.resolve(0, 1, [elimine, loin], [luciole])
	_verifier(not luciole.target, "Aucune cible valide")
	combat.resolve(0, 1, mobs, [givre])
	_verifier(not givre.can_target and not givre.target and loin.hp == 910, "Givre ne vise personne en particulier")
	_verifier(premier.hp == 47 and proche.hp == 54 and faible.hp == 17 and fort.hp == 119, "Impulsion sur les quatre ennemis")

func _limites() -> void:
	var courbe := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	var ville := CityState.new(Luma.campaign())
	var tour := TowerState.new(0, Vector2.ZERO, NIVEAU.tower("luciole"), ville)
	tour.cooldown = 1.0
	var cible := _ennemi(Vector2.ZERO, 210, 80, 80)
	for projection in [0.125, 0.8, 0.9, 1.0, 1.27]:
		var route := GroundPath.new(courbe, projection)
		var combat := Combat.new(route, MatchEvents.new())
		for angle in 16:
			var axe := Vector2.from_angle(angle * TAU / 16)
			for ecart in [-0.001, -0.00001, 0.0, 0.00001, 0.001]:
				cible.position = axe * (tour.radius + ecart) * Vector2(1, projection)
				var dedans := route.distance(tour.position, cible.position) <= tour.radius
				combat.resolve(0, 1, [cible], [tour])
				_verifier((tour.target == cible) == dedans, "Le bord projeté suit la distance au sol")

	var combat := Combat.new(GroundPath.new(courbe, 0.9), MatchEvents.new())
	tour.fitted = PackedStringArray(["M035"])
	cible.position = Vector2(tour.radius, 0)
	combat.resolve(0, 1, [cible], [tour])
	_verifier(tour.counters.visits[cible.id] == "inside", "Déjà-vu inclut le bord exact en recharge")
	cible.position = Vector2(0, -1000)
	cible.phase = "ghost"
	combat.resolve(0, 1, [cible], [tour])
	_verifier(tour.counters.visits[cible.id] == "inside", "La phase fantôme ne compte pas comme sortie")
	cible.phase = ""
	combat.resolve(0, 1, [cible], [tour])
	_verifier(tour.counters.visits[cible.id] == "left", "Déjà-vu voit la sortie lointaine en recharge")

	# Les deux corps partagent leurs PV. Une égalité parfaite garde le dernier candidat.
	tour.fitted.clear()
	tour.level = 2
	tour.specialization = TowerRank.DOUBLE_SHOT
	cible.position = Vector2(5, 0)
	var jumelle := _ennemi(Vector2(-5, 0), 211, 80, 80)
	jumelle.distance = cible.distance
	jumelle.leader = cible
	jumelle.twin = true
	var autre := _ennemi(Vector2(24, 0), 100, 80, 80)
	combat.resolve(0, 1, [autre, cible, jumelle], [tour])
	_verifier(tour.target == jumelle and tour.second_target == autre, "Tir double sépare les groupes de PV")
	combat.resolve(0, 1, [jumelle, autre, cible], [tour])
	_verifier(tour.target == cible and tour.second_target == autre, "Départage stable dans l’ordre inverse")
	var premiere := TowerState.new(1, Vector2.ZERO, NIVEAU.tower("luciole"), ville)
	var suivante := TowerState.new(2, Vector2.ZERO, NIVEAU.tower("luciole"), ville)
	cible.hp = 1
	combat.resolve(0, 1, [autre, cible, jumelle], [premiere, suivante])
	_verifier(premiere.target == jumelle and cible.hp == 0 and suivante.target == autre,
			"Une élimination retire les deux corps des choix de la tour suivante dans le même pas")

func _strategiques() -> void:
	# Espèces de test isolées. Les créatures de la campagne restent inchangées.
	var courbe := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	var combat := Combat.new(GroundPath.new(courbe, 1.0), MatchEvents.new())
	var ordinaire := _ennemi(Vector2(10, 0), 900, 1, 200)
	var grand := _ennemi(Vector2(20, 0), 850, 500, 500)
	var avance := _ennemi(Vector2(120, 0), 700, 50, 80)
	var proche := _ennemi(Vector2(70, 0), 650, 90, 100)
	var loin := _ennemi(Vector2(980, 0), 990, 900, 1000)
	var elimine := _ennemi(Vector2(2, 0), 970, 0, 100)
	for mob in [avance, proche, loin, elimine]:
		mob.species.strategic = true
	var mobs: Array[MobState] = [ordinaire, grand, avance, proche, loin, elimine]
	var avec := [avance, proche, avance, proche]
	var sans := [ordinaire, ordinaire, ordinaire, grand]
	for modele in ["luciole", "comete", "givre"]:
		var tour := TowerState.new(0, Vector2.ZERO, NIVEAU.tower(modele), CityState.new(Luma.campaign()))
		if modele == "givre":
			tour.level = 2
			tour.specialization = TowerRank.ICE_PRISON
			tour.ability_ready_at = 2.0
		tour.cooldown = 1.0
		for i in TowerState.PRIORITIES.size():
			tour.priority = TowerState.PRIORITIES[i]
			tour.prioritize_strategic = false
			combat.resolve(0, 1, mobs, [tour])
			if modele == "givre":
				_verifier(tour.prioritize_strategic and tour.target == avec[i], "Priorité native de la prison • " + tour.priority)
			else:
				_verifier(tour.target == sans[i], "Option désactivée • " + tour.priority)
			tour.prioritize_strategic = true
			for sens in 2:
				combat.resolve(0, 1, mobs, [tour])
				_verifier(tour.target == avec[i], "Combinaison stratégique • " + tour.priority)
				mobs.reverse()
			combat.resolve(0, 1, [loin, elimine, grand, ordinaire], [tour])
			_verifier(tour.target == sans[i], "Retour au mode de base • " + tour.priority)

func _touche(code: int, maj := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	event.shift_pressed = maj
	root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _clic(rect: Rect2, tactile := false) -> void:
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = rect.get_center()
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _relire() -> GameSession:
	var session := Luma.new_session()
	stockage.read(session, NIVEAU.id)
	return session

func _ancien_profil() -> void:
	var profil := Luma.new_session()
	profil.profile.city = preload("res://tests/balance.gd").ville_equipee()
	profil.city.research.restore(PackedStringArray(["ARM_01", "ARM_03", "ARM_04", "CHI_01"]))
	profil.profile.wallet = GoldWallet.new(500)
	profil.profile.target_defaults["luciole"] = TowerState.MOST_HP
	profil.profile.strategic_models.append("luciole")
	_verifier(stockage.save(profil, NIVEAU.id) == OK, "Anciennes préférences enregistrées")
	var s := _relire()
	var courbe := PackedVector2Array([Vector2.ZERO, Vector2(1000, 0)])
	var board := BoardLayout.new(GroundPath.new(courbe, 1.0))
	board.add_slot(Vector2.ZERO, "luciole")
	board.add_slot(Vector2.ZERO)
	s.start(NIVEAU, board)
	var tour := s.game.towers[0]
	_verifier(not tour.can_configure_targeting and tour.can_target, "Optique déjà acquise, ciblage verrouillé")
	_verifier(s.game.build(1, "luciole") and s.game.towers[1].priority == TowerState.FIRST, "Nouveau socle sans priorité mémorisée")
	var premier := _ennemi(Vector2(100, 0), 100, 60, 60)
	var fort := _ennemi(Vector2(20, 0), 20, 200, 200)
	fort.species.strategic = true
	var combat := Combat.new(board.route, MatchEvents.new())
	combat.resolve(0, 1, [fort, premier], [tour])
	_verifier(tour.target == premier and premier.hp < 60 and not tour.prioritize_strategic, "Tir sur le plus avancé malgré les anciens réglages")
	s.menu("city")
	s.menu("tech")
	_verifier(s.research(Research.TARGETING) and not s.research(Research.TARGETING), "Un seul achat de Ciblage")
	for t in s.game.towers:
		_verifier(t.can_configure_targeting and t.priority == TowerState.MOST_HP and t.prioritize_strategic, "Réglages récupérés sur chaque tour")
	s.reset_research()
	_verifier(not tour.can_configure_targeting and tour.priority == TowerState.FIRST and not tour.prioritize_strategic, "Cadenas rétabli dès la réinitialisation")
	_verifier(s.research("ARM_01") and s.research(Research.TARGETING), "Mécanique d’armement à racheter après réinitialisation")
	_verifier(tour.priority == TowerState.MOST_HP and tour.prioritize_strategic, "Préférences conservées après réinitialisation du Centre")

func _deblocage() -> void:
	var s: GameSession = current_scene.session
	var hud: GameHud = current_scene.hud
	for index in [1, 6]:
		s.select_slot(index)
		current_scene.actualiser(0.0)
		_verifier("targeting" not in hud.combat_actions() and not hud.hit(HudLayout.MANAGE.targeting.get_center()), "Cadenas hors navigation")
		_clic(HudLayout.MANAGE.targeting)
		_clic(HudLayout.MANAGE.targeting, true)
		_touche(KEY_T)
		s.menu("targeting")
		_verifier(s.modal == "" and s.selected == s.game.towers[index], "Cadenas sans ouverture ni perte de sélection")
	var or_avant := s.game.gold
	s.menu("city")
	s.menu("tech")
	current_scene.actualiser(0.0)
	var boutons := hud.layout.menu_buttons("tech")
	_verifier("tech_tower_luciole" not in boutons, "Luciole indépendante de Mécanique d’armement")
	_clic(boutons["tech_select_" + Research.TARGETING])
	_verifier("tech_link_ARM_01" in boutons and "tech_study" in boutons, "Prérequis et achat de Ciblage")
	_verifier(not boutons.keys().any(func(key): return key.begins_with("tech_tower_")), "Aucun lien vers une tour sur la fiche Ciblage")
	_clic(boutons.tech_study, true)
	_verifier(s.game.gold == or_avant - Research.TECH.ARM_05.gold and _relire().city.targeting_unlocked, "Ciblage sauvegardé au prix annoncé")
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)
	_verifier(s.selected.can_configure_targeting and "targeting" in hud.combat_actions(), "Ciblage accessible sans reconstruire Comète")
	_verifier(s.game.towers[1].can_configure_targeting and not s.game.towers[3].can_configure_targeting, "Même achat pour Luciole, Givre reste en zone")

func _commandes() -> void:
	var session: GameSession = current_scene.session
	var g := session.game
	var hud: GameHud = current_scene.hud
	var menu := hud.layout.menu_buttons("targeting")
	_verifier(g.build(1, "luciole") and g.build(2, "luciole") and g.build(3, "givre") and g.build(6, "comete"), "Déploiement")
	_deblocage()
	_verifier(session.modal.is_empty() and not session.dialogue_active, "Retour sur la carte après l’achat")
	session.launch()
	session.advance(0.5)
	session.select_slot(1)
	var solde := g.gold
	var temps := g.time
	_clic(HudLayout.MANAGE.targeting)
	_verifier(session.modal == "targeting" and session.selected.priority == TowerState.FIRST, "Ouverture pendant la vague")
	_verifier(hud.hit(menu.target_all.get_center()) == "target_all" and hud.hit(menu.target_strategic.get_center()) == "target_strategic", "Option stratégique et bouton collectif")
	_verifier(not session.selected.prioritize_strategic, "Priorité stratégique désactivée par défaut")
	for mode in TowerState.PRIORITIES:
		_verifier(hud.hit(menu[mode].get_center()) == mode, "Bouton • " + mode)
	_clic(menu.target_strategic, true)
	_clic(menu.least_hp, true)
	session.advance(2.0)
	_verifier(session.modal == "targeting" and g.time == temps and g.gold == solde, "Menu ouvert et vague en pause")
	_verifier(session.selected.priority == TowerState.LEAST_HP and g.towers[2].priority == TowerState.FIRST, "Choix individuel immédiat au tactile")
	_verifier(session.selected.prioritize_strategic and not g.towers[2].prioritize_strategic, "Double sélection locale au tactile")
	_touche(KEY_ESCAPE)
	_verifier(session.modal == "" and session.selected.priority == TowerState.LEAST_HP, "Échap conserve la priorité")
	_clic(HudLayout.MANAGE.targeting, true)
	_clic(menu.nearest)
	_verifier(session.selected.priority == TowerState.NEAREST and session.modal == "targeting", "Changement immédiat à la souris")
	_clic(menu.least_hp)
	_clic(menu.close, true)
	_verifier(session.modal == "" and session.selected.priority == TowerState.LEAST_HP, "La croix conserve le dernier choix")
	_verifier(_relire().profile.target_defaults.is_empty() and g.gold == solde, "Aucun achat ni réglage de modèle")
	_verifier(g.improve(1) and session.selected.priority == TowerState.LEAST_HP, "Amélioration sans perte de préférence")
	_verifier(session.selected.prioritize_strategic and _relire().profile.strategic_models.is_empty(), "Option locale après amélioration")
	session.select_slot(2)
	_touche(KEY_T)
	_touche(KEY_4)
	_touche(KEY_5)
	_verifier(session.modal == "targeting" and session.selected.priority == TowerState.MOST_HP and g.towers[1].priority == TowerState.LEAST_HP, "Choix individuel immédiat au clavier")
	_touche(KEY_ENTER, true)
	_verifier(g.towers[1].priority == TowerState.MOST_HP and g.towers[2].priority == TowerState.MOST_HP, "Propagation y compris une exception locale")
	_verifier(g.towers[1].prioritize_strategic and g.towers[2].prioritize_strategic and not g.towers[6].prioritize_strategic, "Option par modèle")
	_verifier(g.towers[6].priority == TowerState.FIRST and g.towers[3].priority == TowerState.FIRST, "Modèles indépendants")
	_verifier(g.build(5, "luciole") and g.towers[5].priority == TowerState.MOST_HP, "Nouvelle tour du même modèle")
	_verifier(g.towers[5].prioritize_strategic, "Option sur les futures constructions")
	_touche(KEY_T)
	_touche(KEY_2)
	_touche(KEY_KP_5)
	_touche(KEY_ENTER)
	_verifier(not g.towers[2].prioritize_strategic and g.towers[1].prioritize_strategic, "Désactivation locale")
	_verifier(session.modal == "" and g.towers[2].priority == TowerState.NEAREST and g.towers[1].priority == TowerState.MOST_HP, "Exception après propagation")
	_verifier(not g.sell(5) and g._shop.sell(5, true) and g.build(5, "luciole") and g.towers[5].priority == TowerState.MOST_HP, "Reconstruction")
	session.select_slot(6)
	_clic(HudLayout.MANAGE.targeting)
	_clic(menu.nearest)
	_verifier(session.selected.priority == TowerState.NEAREST and session.profile.default_priority("comete") == TowerState.FIRST, "Comète seule avant propagation")
	_touche(KEY_T)
	_touche(KEY_T)
	_touche(KEY_DOWN)
	_touche(KEY_DOWN)
	_verifier(hud.hover == "target_strategic", "Navigation vers le réglage stratégique")
	_touche(KEY_ENTER)
	_verifier(session.selected.prioritize_strategic and session.selected.priority == TowerState.NEAREST, "Bascule sans changer la cible de base")
	_clic(menu.target_strategic)
	_touche(KEY_DOWN)
	_verifier(hud.hover == "target_all", "Le bouton collectif est accessible sous la colonne de droite")
	_clic(menu.target_all)
	_verifier(session.modal == "" and session.profile.default_priority("comete") == TowerState.NEAREST and g.towers[2].priority == TowerState.NEAREST, "Propagation de la priorité active après réouverture")
	session.select_slot(3)
	_touche(KEY_T)
	session.menu("targeting")
	_clic(HudLayout.MANAGE.targeting, true)
	_verifier(session.selected == g.towers[3], "Mention Toute la zone sans action")
	_verifier(not session.modal and "targeting" not in hud.combat_actions() and not hud.hit(HudLayout.MANAGE.targeting.get_center()), "Givre sans sélecteur")
	var relu := _relire()
	_verifier(relu.profile.target_defaults == {"luciole": TowerState.MOST_HP, "comete": TowerState.NEAREST}, "Préférences du profil relues depuis le disque")
	_verifier(relu.profile.strategic_models == PackedStringArray(["luciole"]), "Seule Luciole privilégie les stratégiques")
	session.city.factory.givre = {"specialization": 1}
	for rang in 2:
		_verifier(g.improve(3), "Amélioration de Givre")
	_verifier(g.improve(3, TowerRank.ICE_PRISON), "Spécialisation de Givre")
	_touche(KEY_T)
	_verifier(session.modal == "targeting" and not hud.hit(menu.target_strategic.get_center()), "Priorité fixe de Givre hors des boutons")
	_clic(menu.target_strategic, true)
	_touche(KEY_5)
	_touche(KEY_2)
	_touche(KEY_DOWN)
	_touche(KEY_DOWN)
	_verifier(hud.hover == "target_all" and session.selected.prioritize_strategic
			and session.selected.priority == TowerState.NEAREST, "Les commandes conservent la priorité stratégique et le départage")
	_touche(KEY_UP)
	_verifier(hud.hover == TowerState.MOST_HP, "Retour direct aux quatre modes de ciblage")
	_clic(menu.target_all)
	_verifier(session.profile.default_priority("givre") == TowerState.NEAREST and session.selected.prioritize_strategic
			and _relire().profile.strategic_models == PackedStringArray(["luciole"]), "Le mode est enregistré, la priorité appartient à la spécialisation")
	var board := BoardLayout.new(g.board.route)
	board.add_slot(Vector2.ZERO, "luciole")
	relu.start(NIVEAU, board)
	_verifier(relu.game.towers[0].priority == TowerState.MOST_HP and relu.game.towers[0].prioritize_strategic, "Tour déjà installée au lancement")
	session.advance(0.5)
	_verifier(g.time > temps, "Reprise de la vague")

func _jouer() -> void:
	_combat()
	_limites()
	_strategiques()
	_ancien_profil()
	var profil := Luma.new_session()
	profil.profile.wallet = GoldWallet.new(3000)
	profil.profile.record_visit("niveau_2")
	profil.profile.city = preload("res://tests/balance.gd").ville_equipee()
	profil.sound = false
	# La ville équipée annonce les modules à la visite. Garder les deux Échap pour les menus.
	profil.skip_story = true
	_verifier(stockage.save(profil, NIVEAU.id) == OK, "Profil de test isolé")
	var debut := JARDIN.instantiate()
	debut._storage = stockage
	root.add_child(debut)
	current_scene = debut
	debut.set_process(false)
	await process_frame
	_commandes()
	_touche(KEY_B)
	_touche(KEY_2)
	_touche(KEY_ENTER)
	_touche(KEY_ENTER)
	await process_frame
	await process_frame
	current_scene.set_process(false)
	var session: GameSession = current_scene.session
	var g := session.game
	_verifier(g.level.number == 2, "Changement de carte depuis l’atlas")
	_verifier(g.build(1, "luciole") and g.towers[1].priority == TowerState.MOST_HP, "Modèle Luciole sur la carte suivante")
	_verifier(g.build(3, "comete") and g.towers[3].priority == TowerState.NEAREST, "Modèle Comète sur la carte suivante")
	_verifier(g.towers[1].prioritize_strategic and not g.towers[3].prioritize_strategic, "Double sélection sur la carte suivante")
	current_scene.recommencer()
	_verifier(session.game.build(0, "luciole") and session.game.towers[0].priority == TowerState.MOST_HP, "Relance du niveau")
	session.select_slot(0)
	_touche(KEY_T)
	_touche(KEY_5)
	_clic(current_scene.hud.layout.menu_buttons("targeting").target_all, true)
	_verifier(_relire().profile.strategic_models.is_empty() and not session.selected.prioritize_strategic, "Désactivation collective enregistrée")
	_touche(KEY_T)
	_touche(KEY_5)
	_touche(KEY_ENTER, true)
	_verifier(_relire().profile.strategic_models == PackedStringArray(["luciole"]), "Réactivation avant remise à zéro")
	_touche(KEY_P)
	_clic(HudLayout.MENUS.pause.main_menu)
	await scene_changed
	current_scene.nouvelle.pressed.emit()
	current_scene.effacer.pressed.emit()
	await scene_changed
	_verifier(current_scene.session.profile.target_defaults.is_empty() and _relire().profile.target_defaults.is_empty(), "Nouvelle partie sans préférences de modèle")
	_verifier(current_scene.session.profile.strategic_models.is_empty() and _relire().profile.strategic_models.is_empty(), "Nouvelle partie sans priorité stratégique")
	_verifier(not current_scene.session.city.targeting_unlocked and not _relire().city.targeting_unlocked, "Nouvelle partie avec cadenas")
	var config := ConfigFile.new()
	config.set_value("collection", "ciblage", {"luciole": "invalide", "comete": 5, "aurore": TowerState.NEAREST})
	config.save(fichier)
	var ancien := _relire()
	_verifier(ancien.profile.target_defaults == {"aurore": TowerState.NEAREST} and ancien.profile.strategic_models.is_empty(), "Compatibilité des anciens profils et priorités valides")
	config.set_value("collection", "ciblage_strategique", PackedStringArray(["luciole", "aurore", "aurore"]))
	config.save(fichier)
	_verifier(_relire().profile.strategic_models == PackedStringArray(["aurore"]), "Ignorer doublons et modèles sans priorité valide")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Ciblage • quatre priorités, réglages par tour et par modèle, deux cartes • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
