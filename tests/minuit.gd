extends SceneTree
## Achats du bois et de Jardin de minuit avec une ancienne sauvegarde isolée.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const THEME := preload("res://content/styles/orbital.tres")
const TOURS := ["luciole", "givre", "comete"]
const MINUIT := ["luciole_minuit", "givre_minuit", "comete_minuit"]
const NOMS := ["Belle-de-nuit", "Aurore boréale", "Éclipse"]
var erreurs := 0
var fichier := "user://minuit_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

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

func _clic(x: int, y: int) -> void:
	for presse in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = Vector2(x, y)
		event.pressed = presse
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _relire() -> GameSession:
	var session := GameSession.new()
	stockage.read(session, "niveau_1")
	return session

func _rangs() -> void:
	var s: GameSession = current_scene.session
	var carte: MapView = current_scene.carte
	s.city.restore(PackedStringArray(["technologie", "usine"]), 0, PackedStringArray(["givre", "explosif"]),
			{"luciole": {"cap": 2}, "givre": {"cap": 2}, "comete": {"cap": 2}})
	s.wallet.credit(5000)
	for i in TOURS.size():
		var id: String = TOURS[i]
		var style := carte.skin.towers[id]
		_verifier(style == THEME.midnight[MINUIT[i]] and style.resource_name == NOMS[i], "Apparence • " + id)
		_verifier(style.icon == style.base(0) and style.icon.get_size() == Vector2(1024, 1024), "PNG original • " + id)
		if i > 0:
			_verifier(s.game.build(i + 1, id), "Nouvelle tour • " + id)
		for rang in 5:
			if rang > 0:
				_verifier(s.game.improve(i + 1), "Amélioration • " + id)
			current_scene.actualiser(0.0)
			var tour := s.game.towers[i + 1]
			var acteur := carte._tours[i + 1]
			_verifier(tour.level == rang and acteur.base.texture == style.icon and not acteur.tete.visible, "Tour monobloc • %s %d" % [id, rang])
			_verifier(acteur.rang.visible == (rang > 0) and acteur.rang.get_child_count() > rang, "Étoiles • " + id)
			if id != "givre":
				var rect := style.base_rect(rang)
				var lentille := rect.position + rect.size * style.fixed_lens
				_verifier(lentille.x > 0 and lentille.y < 0 and style.shot_origin(rang, Vector2.LEFT).is_equal_approx(lentille)
						and style.shot_origin(rang, Vector2.RIGHT).is_equal_approx(lentille), "Tir depuis la lentille • " + id)

func _jouer() -> void:
	var ancien := ConfigFile.new()
	ancien.set_value("collection", "bois", PackedStringArray(["luciole"]))
	ancien.set_value("collection", "equipes", PackedStringArray(["luciole"]))
	ancien.set_value("collection", "or", 600)
	ancien.set_value("audio", "sons", false)
	_verifier(ancien.save(fichier) == OK, "Profil du bois")
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	var theme: GameSkin = jardin.carte.skin
	_verifier(theme.towers.luciole == THEME.forest.luciole and s.game.build(1, "luciole"), "Ancien skin conservé")
	_touche(KEY_S)
	_verifier(jardin.hud.layout.offers.keys() == TOURS, "Collection du bois en premier")
	_clic(960, 344)
	_verifier(jardin.hud.layout.offers.keys() == MINUIT, "Trois cartes de Jardin de minuit")
	_clic(540, 743)
	_verifier(s.modal == "purchase" and s.pending_skin == MINUIT[0] and s.game.gold == 525, "Choix avant débit")
	_touche(KEY_ESCAPE)
	_verifier(s.modal == "skins" and theme.towers.luciole == THEME.forest.luciole and s.game.gold == 525, "Annulation")
	_touche(KEY_1)
	_touche(KEY_ENTER)
	var acteur: Node2D = jardin.carte._tours[1]
	_verifier(s.game.gold == 405 and not acteur.tete.visible and acteur.base.texture == THEME.midnight.luciole_minuit.icon, "Belle-de-nuit sur la tour existante")
	_clic(960, 743)
	_clic(1100, 735)
	_verifier(s.game.gold == 225 and not s.game.build(2, "givre"), "Le skin Aurore boréale ne débloque pas Givre")
	_clic(1380, 743)
	_verifier(s.modal == "skins" and MINUIT[2] not in s.collection.owned and s.game.gold == 225, "Solde insuffisant")
	s.wallet.credit(15)
	_touche(KEY_3)
	_touche(KEY_ENTER)
	var achat := _relire()
	_verifier(achat.wallet.balance == 0 and achat.collection.owned.size() == 4 and achat.collection.equipped.size() == 3, "Trois achats, un skin actif par tour")
	_touche(KEY_UP)
	_clic(540, 743)
	_verifier(acteur.tete.visible and theme.towers.luciole == THEME.forest.luciole and theme.towers.givre == THEME.midnight.givre_minuit, "Mélange des deux collections")
	_touche(KEY_DOWN)
	_clic(540, 743)
	_clic(540, 743)
	_verifier(theme.towers.luciole == THEME.towers.luciole and _relire().collection.current("luciole").is_empty(), "Retour au classique")
	_clic(540, 743)
	_touche(KEY_S)
	_verifier(s.game.gold == 0 and _relire().collection.current("luciole") == MINUIT[0], "Rééquipement gratuit et sauvegardé")
	_rangs()
	var suite = load("res://scenes/niveau_03.tscn").instantiate()
	suite._storage = stockage
	change_scene_to_node(suite)
	await process_frame
	await process_frame
	suite.set_process(false)
	for i in TOURS.size():
		_verifier(suite.carte.skin.towers[TOURS[i]] == THEME.midnight[MINUIT[i]], "Rechargement sur une autre carte • " + TOURS[i])
	_verifier(suite.session.game.towers.count(null) == 9, "La carte reste vide")
	_verifier(stockage.reset_progress() == OK and _relire().collection.owned.is_empty(), "Nouvelle partie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Jardin de minuit • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
