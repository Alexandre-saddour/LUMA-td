extends SceneTree
## Retrait de la banque sans remboursement et revenu des lieux, dernière vague comprise.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const PLAN := preload("res://tests/balance.gd").LASER_FIRST
var fichier := "user://banque_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(p: Vector2, tactile := false) -> void:
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = p
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _profil(or_attendu: int, lieux: int) -> void:
	var lu := Luma.new_session()
	stockage.read(lu, "niveau_1")
	for s: GameSession in [lu, current_scene.session]:
		_verifier(s.wallet.balance == or_attendu and s.city.built.size() == lieux and s.city.income_per_wave == lieux,
				"Profil attendu • %d or et %d lieux" % [or_attendu, lieux])

func _fin_vague(s: GameSession) -> void:
	for i in 1500:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	current_scene.actualiser(0.0)

func _jouer() -> void:
	var profil := Luma.new_session()
	stockage.read(profil, "niveau_1")
	_verifier(profil.wallet.balance == 0 and profil.city.built.is_empty(), "Nouveau profil sans or ni bâtiment")
	var config := ConfigFile.new()
	config.set_value("collection", "ville", PackedStringArray(["banque"]))
	config.set_value("collection", "commerces", 15)
	config.set_value("collection", "skins", PackedStringArray(["socle_canopee", "banque_eclipse"]))
	config.set_value("collection", "equipes", PackedStringArray(["socle_canopee", "banque_eclipse"]))
	config.set_value("collection", "or", 4)
	_verifier(config.save(fichier) == OK, "Profil temporaire")
	stockage.read(profil, "niveau_1")
	_verifier(profil.wallet.balance == 4 and profil.city.income_per_wave == 0 and profil.city.built.is_empty(), "Aucun remboursement ni revenu résiduel")
	_verifier(profil.collection.owned.is_empty() and profil.collection.equipped.is_empty(), "Aucun skin retiré dans la collection")
	config.clear()
	_verifier(stockage.save(profil, "niveau_1") == OK and config.load(fichier) == OK and not config.has_section_key("collection", "commerces"), "Suppression des anciennes clés")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	jardin.session.skip_story = true
	jardin.session.profile.wallet = GoldWallet.new(340)
	jardin.session.profile.city = preload("res://tests/balance.gd").ville_equipee()
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	_touche(KEY_C)
	s.menu("bank")
	_verifier(s.modal == "city" and not s.build_in_city("banque"), "Ancien menu et construction retirés")
	_verifier(s.build_in_city("port-1"), "Première réparation")
	_profil(255, 3)
	_touche(KEY_ESCAPE)
	var verse := 0
	for i in PLAN.size():
		var a: Array = PLAN[i]
		var ok := s.game.improve(a[0]) if a.size() == 1 else s.game.build(a[0], a[1])
		_verifier(ok, "Construction de la défense")
		var avant := s.game.gold
		s.launch()
		if i == 0:
			_touche(KEY_P)
			s.menu("city")
			s.advance(5.0)
			_verifier(s.modal == "pause" and not s.build_in_city("port-4") and s.game.gold == avant, "Aucun versement ou achat pendant la pause")
			_touche(KEY_ESCAPE)
		_fin_vague(s)
		var vague := s.game.current_wave
		var revenu := 3 if i == 0 else (8 if i in [2, 5] else 4)
		_verifier(vague.city_income == revenu and s.game.gold == avant + vague.income, "Versement unique, vague %d" % (i + 1))
		verse += vague.city_income
		if i == 0:
			_verifier(vague.income == 84 + 5 + 3 and "Ville +3 or" in jardin.hud.notices.label, "Butin, bonus et lieux séparés")
			_profil(272, 3)
			_touche(KEY_C)
			_verifier(s.build_in_city("port-4"), "Seconde réparation")
			_touche(KEY_ESCAPE)
			s.advance(3.0)
			_verifier(vague.city_income == 3, "Pas de versement rétroactif")
			_profil(167, 4)
	_verifier(s.modal == "won" and verse == 31 and s.game.wave == 6, "Huit versements, dernière vague incluse")
	_profil(1221 + 31, 4)
	_clic(current_scene.hud.layout.menu_buttons("won")["continue"].get_center())
	await process_frame
	await process_frame
	current_scene.set_process(false)
	s = current_scene.session
	_verifier(s.game.level.number == 2 and s.game.gold == 1252 and s.city.income_per_wave == 4, "Transfert à la deuxième carte")
	_verifier(s.game.build(3, "comete"), "Défense des marées")
	s.launch()
	_fin_vague(s)
	_verifier(s.game.current_wave.city_income == 4, "Revenu sur la deuxième carte")
	current_scene._changer_niveau(1)
	await process_frame
	await process_frame
	var retour := current_scene
	retour.set_process(false)
	s = retour.session
	_verifier(s.city.income_per_wave == 4, "Relecture de la sauvegarde")
	var depart := s.game.gold
	s.launch()
	_fin_vague(s)
	_verifier(s.modal == "lost" and s.game.gold == depart and s.game.current_wave.city_income == 0, "Retour au solde d’entrée après la défaite")
	_profil(depart, 4)
	_clic(current_scene.hud.layout.menu_buttons("lost").restart.get_center())
	_touche(KEY_P)
	_clic(current_scene.hud.layout.menu_buttons("pause").main_menu.get_center())
	await scene_changed
	current_scene.nouvelle.pressed.emit()
	current_scene.effacer.pressed.emit()
	await scene_changed
	_profil(0, 0)
	_verifier(current_scene.session.city.built.is_empty(), "Lieux et progression effacés")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Revenu de la ville • %d pièces en 6 vagues • %d erreur(s)" % [verse, erreurs])
	quit(0 if erreurs == 0 else 1)
