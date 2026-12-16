extends SceneTree
## Achats dans la banque, versement par vague et persistance avec une sauvegarde isolée.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const PLAN := preload("res://tests/balance.gd").LASER_FIRST
const BANQUE := Vector2(351, 664)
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

func _profil(or_attendu: int, commerces: int) -> void:
	var lu := GameSession.new()
	stockage.read(lu, "niveau_1")
	for s: GameSession in [lu, current_scene.session]:
		_verifier(s.wallet.balance == or_attendu and s.city.shop_count == commerces and s.city.income_per_wave == commerces,
				"Profil attendu • %d or et %d commerces" % [or_attendu, commerces])

func _fin_vague(s: GameSession) -> void:
	for i in 1500:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	current_scene.actualiser(0.0)

func _jouer() -> void:
	var ville := CityState.new()
	var solde := GoldWallet.new(19)
	ville.restore(PackedStringArray(), 3)
	_verifier(ville.shop_count == 0 and not ville.buy_shop(solde), "Pas de commerce sans banque")
	ville.restore(PackedStringArray(["banque"]))
	_verifier(ville.income_per_wave == 0, "Compatibilité avec les villes antérieures")
	_verifier(ville.buy_shop(solde) and not ville.buy_shop(solde) and solde.balance == 9 and ville.shop_count == 1, "Refus à 9 pièces")
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	jardin.session.wallet = GoldWallet.new(200)
	jardin.session.city = preload("res://tests/balance.gd").ville_equipee()
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	var vue: CityView = jardin.hud.city
	var acheter: Vector2 = HudLayout.MENUS.bank.buy_shop.get_center()
	_touche(KEY_C)
	s.menu("bank")
	_verifier(s.modal == "city" and not s.buy_shop(), "Banque encore à construire")
	_clic(BANQUE)
	_profil(190, 0)
	var etat := [vue._etat(0), vue._etat(1)]
	_clic(BANQUE, true)
	_verifier(s.modal == "bank" and vue.visible, "Ouverture de la banque")
	_clic(acheter)
	_clic(acheter, true)
	_touche(KEY_ENTER)
	_profil(160, 3)
	_clic(HudLayout.MENUS.bank.back.get_center())
	_verifier(s.modal == "city" and etat == [vue._etat(0), vue._etat(1)], "Même illustration après achat")
	_touche(KEY_ESCAPE)
	_verifier(s.modal.is_empty() and not s.buy_shop(), "Aucun achat depuis la carte")
	var verse := 0
	for i in PLAN.size():
		var a: Array = PLAN[i]
		var ok := s.game.improve(a[0]) if a.size() == 1 else s.game.build(a[0], a[1])
		_verifier(ok, "Construction de la défense")
		var avant := s.game.gold
		s.launch()
		if i == 0:
			_touche(KEY_P)
			s.menu("bank")
			s.advance(5.0)
			_verifier(s.modal == "pause" and not s.buy_shop() and s.game.gold == avant, "Aucun versement ou achat pendant la pause")
			_touche(KEY_ESCAPE)
		_fin_vague(s)
		var vague := s.game.current_wave
		var revenu := 3 if i == 0 else 4
		_verifier(vague.shop_income == revenu and s.game.gold == avant + vague.income, "Versement unique, vague %d" % (i + 1))
		verse += vague.shop_income
		if i == 0:
			_verifier(vague.income == 28 + 52 + 3 and "Commerces +3 or" in s.message.label, "Butin, bonus et commerces séparés")
			_profil(168, 3)
			_touche(KEY_C)
			_clic(BANQUE)
			_clic(acheter)
			_touche(KEY_ESCAPE)
			_touche(KEY_ESCAPE)
			s.advance(3.0)
			_verifier(vague.shop_income == 3, "Pas de versement rétroactif")
			_profil(158, 4)
	_verifier(s.modal == "won" and verse == 47 and s.game.wave == 12, "Douze versements, boss inclus")
	_profil(831 + 47, 4)
	_clic(Vector2(990, 790))
	await process_frame
	await process_frame
	current_scene.set_process(false)
	s = current_scene.session
	_verifier(s.game.level.number == 2 and s.game.gold == 878 and s.city.shop_count == 4, "Transfert à la deuxième carte")
	_verifier(s.game.build(3, "comete"), "Défense des marées")
	s.launch()
	_fin_vague(s)
	_verifier(s.game.current_wave.shop_income == 4, "Revenu sur la deuxième carte")
	var retour := JARDIN.instantiate()
	retour._storage = stockage
	change_scene_to_node(retour)
	await process_frame
	await process_frame
	retour.set_process(false)
	s = retour.session
	_verifier(s.city.shop_count == 4, "Relecture de la sauvegarde")
	var depart := s.game.gold
	s.launch()
	_fin_vague(s)
	_verifier(s.game.gold > depart, "Versement avant la défaite")
	s.launch()
	_fin_vague(s)
	_verifier(s.modal == "lost" and s.game.gold == depart and s.game.current_wave.shop_income == 0, "Retour au solde d’entrée après la défaite")
	_profil(depart, 4)
	_clic(Vector2(1160, 892))
	_clic(Vector2(1160, 694))
	await process_frame
	await process_frame
	_profil(0, 0)
	_verifier(current_scene.session.city.built.is_empty(), "Banque et commerces effacés")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Banque • %d pièces en 12 vagues • %d erreur(s)" % [verse, erreurs])
	quit(0 if erreurs == 0 else 1)
