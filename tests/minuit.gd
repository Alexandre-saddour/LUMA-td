extends SceneTree
## Ancien profil du bois, achats des Tisseurs de ciel et suivi du rayon à vitesse ×5.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const THEME := preload("res://content/styles/orbital.tres")
const TOURS := ["luciole", "givre", "comete"]
const CIEL := ["luciole_E", "givre_E", "comete_E"]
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
	var session := Luma.new_session()
	stockage.read(session, "niveau_1")
	return session

func _rayon() -> void:
	var s: GameSession = current_scene.session
	var carte: MapView = current_scene.carte
	var style := carte.skin.towers.luciole
	var tour := s.game.towers[1]
	s.advance(0.5)
	s.speed = 5
	s.launch()
	for frame in 240:
		s.advance(1.0 / 60)
		current_scene.actualiser(1.0 / 60)
		for effet in carte.effets.actifs:
			if effet.nom != "rayon":
				continue
			var visee := tour.shot_aim
			var tete: Sprite2D = carte._tours[1].tete
			var depart := tour.position + style.shot_origin(tour.level, visee) * carte.taille_tours
			_verifier(visee != Vector2.ZERO and effet.p.is_equal_approx(depart), "Départ du rayon à vitesse ×5")
			var rig := style.combat_rig()
			var vue := style.direction(visee)
			var lentille := style.origins[vue] - TowerSkin.CELL * .5
			if rig.mirrors[vue]:
				lentille.x *= -1
			var point := carte.to_local(tete.to_global(lentille))
			var recul: Vector2 = effet.recul * (TowerSkin.FLASH_TIME - (s.game.time - effet.debut))
			_verifier((effet.p + recul).is_equal_approx(point), "Le rayon suit le recul")
			tour.aim = -visee
			current_scene.actualiser(0.0)
			_verifier(carte._tours[1]._vue == vue and tete.texture == rig.piece(vue, "mobile"), "Maintien de la pose pendant le rayon")
			carte._tours[1].actualiser(tour, tour.last_shot + 0.2, false)
			_verifier(carte._tours[1]._vue == style.direction(-visee) and tete.texture == rig.piece(style.direction(-visee), "mobile"), "Suivi de la nouvelle cible après le tir")
			return
	_verifier(false, "La tour doit tirer sur la première vague")

func _rangs() -> void:
	var s: GameSession = current_scene.session
	var carte: MapView = current_scene.carte
	s.city.restore(PackedStringArray(["technologie", "usine", CityState.SKIN_SHOP]), PackedStringArray(["givre", "explosif"]),
			{"luciole": {"specialization": 1}, "givre": {"specialization": 1}, "comete": {"specialization": 1}})
	s.wallet.credit(5000)
	for i in TOURS.size():
		var id: String = TOURS[i]
		var style := carte.skin.towers[id]
		_verifier(style == THEME.tower_variant(CIEL[i]) and style.resource_name == "Les tisseurs de ciel", "Apparence • " + id)
		_verifier(style.is_valid() and is_equal_approx(style.preview_rect().size.x, style.width) and style.icon.get_width() <= 192, "Vignette recadrée • " + id)
		if i > 0:
			_verifier(s.game.build(i + 1, id), "Nouvelle tour • " + id)
		for etape in 4:
			var rang := mini(etape, 2)
			if rang > 0:
				var options := s.game.towers[i + 1].specialization_choices
				var choix := options[0] if options else ""
				_verifier(s.game.improve(i + 1, choix), "Amélioration • " + id)
			current_scene.actualiser(0.0)
			var acteur := carte._tours[i + 1]
			_verifier(s.game.towers[i + 1].level == rang and acteur.base.texture == style.base(rang, acteur._orientation), "Socle • %s %d" % [id, rang])
			_verifier(acteur.rang.visible == (rang > 0) and acteur.rang.get_child_count() > rang, "Étoiles • " + id)
			if id != "givre":
				_verifier(acteur.tete.visible and acteur.tete.texture == style.combat_rig().piece(acteur._orientation, "mobile"), "Tête • " + id)
			else:
				_verifier(acteur._vue == 0 and not style.tracks_target() and acteur.tete.visible, "Tour fixe • %s %d" % [id, rang])

func _boutique(action: String) -> void:
	var layout: HudLayout = current_scene.hud.layout
	var rect: Rect2 = layout.menu_buttons(current_scene.session.modal)[action]
	_clic(roundi(rect.get_center().x), roundi(rect.get_center().y))

func _jouer() -> void:
	var ancien := ConfigFile.new()
	ancien.set_value("collection", "bois", PackedStringArray(["luciole"]))
	ancien.set_value("collection", "equipes", PackedStringArray(["luciole"]))
	ancien.set_value("collection", "or", 160)
	ancien.set_value("collection", "ville", PackedStringArray([CityState.SKIN_SHOP]))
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
	_verifier(theme.towers.luciole == THEME.tower_variant("luciole_A") and s.game.build(1, "luciole"), "Ancien skin conservé")
	_touche(KEY_C)
	_touche(KEY_S)
	_verifier(jardin.hud.layout.offers.keys()[0] == "luciole_D", "Les petits pilotes en premier")
	_boutique("collection_2")
	_verifier(jardin.hud.layout.offers.keys().slice(0, 3) == CIEL, "Trois premiers modèles des Tisseurs de ciel")
	_boutique("pick_luciole_E")
	_boutique("skin_" + CIEL[0])
	_verifier(s.modal == "purchase" and s.pending_skin == CIEL[0] and s.game.gold == 85, "Choix avant débit")
	_touche(KEY_ESCAPE)
	_verifier(s.modal == "skins" and theme.towers.luciole == THEME.tower_variant("luciole_A") and s.game.gold == 85, "Annulation")
	_touche(KEY_1)
	_touche(KEY_ENTER)
	var acteur: Node2D = jardin.carte._tours[1]
	_verifier(s.game.gold == 65 and acteur.tete.visible and acteur.base.texture == THEME.tower_variant("luciole_E").base(0, acteur._orientation), "Tisseurs de ciel sur la tour existante")
	_boutique("pick_" + CIEL[1])
	_boutique("skin_" + CIEL[1])
	_boutique("confirm_skin")
	_verifier(s.game.gold == 35 and not s.game.build(2, "givre"), "Le skin de Givre ne débloque pas Givre")
	_boutique("pick_" + CIEL[2])
	_boutique("preview_" + CIEL[2])
	_boutique("skin_" + CIEL[2])
	_verifier(s.modal == "skins" and CIEL[2] not in s.collection.owned and s.game.gold == 35, "Solde insuffisant")
	_touche(KEY_ESCAPE)
	s.wallet.credit(5)
	_touche(KEY_3)
	_touche(KEY_ENTER)
	var achat := _relire()
	_verifier(achat.wallet.balance == 0 and achat.collection.owned.size() == 4 and achat.collection.equipped.size() == 3, "Trois achats, un skin actif par tour")
	_touche(KEY_UP)
	_touche(KEY_1)
	_verifier(acteur.tete.material == null, "Pas de recoloration de la tête")
	_verifier(acteur.tete.visible and theme.towers.luciole == THEME.tower_variant("luciole_A") and theme.towers.givre == THEME.tower_variant("givre_E"), "Mélange des deux collections")
	_touche(KEY_DOWN)
	_boutique("skin_" + CIEL[0])
	_boutique("skin_" + CIEL[0])
	_verifier(theme.towers.luciole == THEME.towers.luciole and _relire().collection.current("luciole") == "luciole_D", "Retour au classique")
	_boutique("skin_" + CIEL[0])
	_touche(KEY_S)
	_touche(KEY_C)
	_verifier(s.game.gold == 0 and _relire().collection.current("luciole") == CIEL[0], "Rééquipement gratuit et sauvegardé")
	_rangs()
	_rayon()
	var suite = load("res://scenes/niveau_03.tscn").instantiate()
	suite._storage = stockage
	change_scene_to_node(suite)
	await process_frame
	await process_frame
	suite.set_process(false)
	for i in TOURS.size():
		_verifier(suite.carte.skin.towers[TOURS[i]] == THEME.tower_variant(CIEL[i]), "Rechargement sur une autre carte • " + TOURS[i])
	_verifier(suite.session.game.towers.count(null) == 30, "La carte reste vide")
	_verifier(stockage.reset_progress() == OK and _relire().collection.owned.is_empty(), "Nouvelle partie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Tisseurs de ciel • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
