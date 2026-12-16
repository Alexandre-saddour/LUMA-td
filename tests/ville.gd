extends SceneTree
## Construction à la souris, au clavier et au toucher dans un profil temporaire.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const FACADES := [Vector2(590,210), Vector2(1066,255), Vector2(377,562), Vector2(1410,465)]
var fichier := "user://ville_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0
var etats := {}
var ordres := 0
var clics: Array[String] = []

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
	if current_scene:
		current_scene.actualiser(0.0)

func _pointer(point: Vector2, presse: bool, tactile := false, annule := false) -> void:
	var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
	if tactile:
		event.index = 3
		event.canceled = annule
	else:
		event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = presse
	root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _clic(point: Vector2, tactile := false) -> void:
	_pointer(point, true, tactile)
	_pointer(point, false, tactile)

func _relire() -> GameSession:
	var profil := GameSession.new()
	stockage.read(profil, "niveau_1")
	return profil

func _etat(vue: CityView) -> void:
	etats[vue._etat(0) + 4 * vue._etat(1)] = true

func _ordre(ordre: Array) -> void:
	if ordre.size() < 4:
		for i in 4:
			if i not in ordre:
				_ordre(ordre + [i])
		return
	ordres += 1
	var vue: CityView = current_scene.hud.city
	var s: GameSession = current_scene.session
	s.city.built.clear()
	clics.clear()
	_etat(vue)
	for n in ordre.size():
		var i: int = ordre[n]
		var cible: Vector2 = vue.CENTRES[i]
		var tactile := (n + ordres) % 2 == 0
		if tactile:
			cible.x += 0.78 * vue.RAYONS[i].x
		var avant := s.game.gold
		_clic(cible * vue.size / vue.FORMAT, tactile)
		_verifier(s.city.built.size() == n + 1 and CityState.IDS[i] in s.city.built, "Construction %s, étape %d" % [ordre, n])
		_verifier(s.game.gold == avant - 10, "Un seul débit de 10 pièces")
		_etat(vue)
		var sauvegarde := _relire()
		_verifier(sauvegarde.wallet.balance == s.game.gold and sauvegarde.city.built.size() == n + 1, "Solde et ville enregistrés ensemble")
		for id in s.city.built:
			_verifier(id in sauvegarde.city.built, "Sauvegarde du bâtiment " + id)
		_clic(FACADES[i] * vue.size / vue.FORMAT, not tactile)
		_verifier(s.game.gold == avant - 10 and clics.size() == n + 1 and clics.back() == CityState.IDS[i], "Bâtiment terminé cliquable sans débit")
		var menu: String = {"banque": "bank", "technologie": "tech", "usine": "factory", "genetique": "lab"}[CityState.IDS[i]]
		_verifier(s.modal == menu, "Ouverture du bâtiment après sa construction")
		_touche(KEY_ESCAPE)
		_verifier(s.modal == "city", "Retour à la ville")

func _jouer() -> void:
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	jardin.session.wallet = GoldWallet.new(24 * 4 * 10)
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	var vue: CityView = jardin.hud.city
	vue.batiment_clique.connect(func(id: String): clics.append(id))
	var acces: Vector2 = HudLayout.HEADER.city.get_center()
	_verifier(not jardin.hud.layout.menu_buttons("pause").has("city"), "Accès à la ville retiré du menu de pause")
	_verifier(not s.build_in_city("banque"), "Aucun achat depuis la carte")
	_clic(acces)
	s.menu("lab")
	_verifier(s.modal == "city" and vue.visible and s.city.built.is_empty(), "Ville vide avant la première vague")
	_verifier(not s.build_in_city("inconnu") and s.game.gold == 960, "Bâtiment inconnu")
	_clic(Vector2(960, 659))
	_pointer(vue.CENTRES[0] * vue.size / vue.FORMAT, true)
	_pointer(vue.CENTRES[1] * vue.size / vue.FORMAT, false)
	_pointer(vue.CENTRES[2] * vue.size / vue.FORMAT, true, true)
	_pointer(vue.CENTRES[2] * vue.size / vue.FORMAT, false, true, true)
	_verifier(s.game.gold == 960 and s.city.built.is_empty(), "Place, glissement et annulation tactile")
	_ordre([])
	_verifier(ordres == 24 and etats.size() == 16 and s.game.gold == 0, "Toutes les combinaisons")
	s.city.built.clear()
	s.wallet.credit(9)
	_clic(vue.CENTRES[1] * vue.size / vue.FORMAT)
	_verifier(s.game.gold == 9 and s.city.built.is_empty(), "Fonds insuffisants")
	s.wallet.credit(1)
	for code in [KEY_RIGHT, KEY_DOWN, KEY_ENTER]:
		_touche(code)
	_verifier(s.game.gold == 0 and _relire().city.built == PackedStringArray(["banque"]), "Construction au clavier avec les 10 dernières pièces")
	_clic(vue.RETOUR.get_center(), true)
	_verifier(s.modal.is_empty() and not vue.visible and s.game.wave == 0, "Retour sur la carte initiale")
	_verifier(s.game.build(1, "luciole"), "Défense du jardin à zéro pièce")
	_touche(KEY_SPACE)
	s.advance(0.5)
	_clic(acces)
	_touche(KEY_C)
	s.menu("city")
	_verifier(s.modal.is_empty() and s.game.state == "wave" and not s.can_visit_city, "Ville inaccessible pendant la vague")
	_touche(KEY_P)
	_touche(KEY_C)
	s.menu("city")
	_verifier(s.modal == "pause" and not s.build_in_city("usine"), "Aucun accès depuis une vague en pause")
	_touche(KEY_ESCAPE)
	for tick in 800:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	_verifier(s.game.state == "ready" and s.game.gold == 80, "Fin de la première vague")
	var tour := s.game.towers[1]
	var temps := s.game.time
	_touche(KEY_C)
	_clic(vue.CENTRES[3] * vue.size / vue.FORMAT, true)
	s.launch()
	s.advance(5.0)
	_verifier(s.modal == "city" and s.game.gold == 70 and s.city.built.size() == 2, "Nouvelle construction entre deux vagues")
	var labo: Vector2 = FACADES[3] * vue.size / vue.FORMAT
	_clic(labo, true)
	_verifier(s.modal == "lab" and vue.visible and not jardin.hud.research_tree.visible, "Laboratoire vide sur la ville")
	_verifier(jardin.hud.layout.menu_buttons("lab").keys() == ["back"] and not s.research("CHI_02"), "Aucun bouton de recherche au laboratoire")
	_clic(Vector2(960, 540))
	_touche(KEY_ENTER)
	_touche(KEY_SPACE)
	_verifier(s.modal == "lab" and s.game.gold == 70 and s.game.time == temps, "Le laboratoire suspend la partie")
	_clic(HudLayout.MENUS.lab.back.get_center(), true)
	_verifier(s.modal == "city", "Retour tactile depuis le laboratoire")
	_clic(labo)
	_touche(KEY_C)
	_verifier(s.modal == "city", "Retour depuis le laboratoire avec C")
	_touche(KEY_ESCAPE)
	_verifier(s.game.towers[1] == tour and s.game.time == temps and s.game.wave == 1 and s.game.life == 12, "Partie préservée durant la visite")
	_verifier(not s.game.build(4, "luciole"), "La ville et les tours utilisent le même or")
	_touche(KEY_P)
	_touche(KEY_C)
	_verifier(s.modal == "city", "Raccourci clavier entre les vagues")
	_touche(KEY_C)
	_verifier(s.modal == "pause", "Retour au menu de pause")
	_clic(HudLayout.MENUS.pause.atlas.get_center())
	_clic(Vector2(960, 257))
	_clic(Vector2(490, 936))
	_clic(Vector2(1140, 626))
	await process_frame
	await process_frame
	current_scene.set_process(false)
	s = current_scene.session
	_verifier(s.game.level.number == 2 and s.game.gold == 70 and s.city.built.size() == 2, "Ville conservée sur la deuxième carte")
	_clic(acces, true)
	vue = current_scene.hud.city
	_clic(vue.CENTRES[0] * vue.size / vue.FORMAT)
	_touche(KEY_C)
	current_scene.recommencer()
	_verifier(s.game.gold == 60 and s.city.built.size() == 3, "Ville conservée après relance")
	var bois := preload("res://scenes/niveau_03.tscn").instantiate()
	bois._storage = stockage
	change_scene_to_node(bois)
	await process_frame
	await process_frame
	_touche(KEY_C)
	s = current_scene.session
	_verifier(s.modal == "city" and s.game.gold == 60 and s.city.built.size() == 3, "Ville rechargée sur la troisième carte")
	_touche(KEY_ESCAPE)
	_touche(KEY_P)
	_clic(HudLayout.MENUS.pause.new_game.get_center())
	_clic(Vector2(1160, 694))
	await process_frame
	await process_frame
	s = current_scene.session
	_verifier(s.game.level.number == 1 and s.city.built.is_empty() and _relire().city.built.is_empty() and s.game.gold == 0, "Nouvelle partie sans ville ni or")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Ville • %d ordres • %d états • %d erreur(s)" % [ordres, etats.size(), erreurs])
	quit(0 if erreurs == 0 else 1)
