extends SceneTree
## Migration des trois anciennes familles et achats sur les modèles jouables.

const MAREES := preload("res://scenes/niveau_02.tscn")
var TOURS := CityState.PLAYABLE_TOWERS
var erreurs := 0
var fichier := "user://recif_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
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

func _jouer() -> void:
	var niveau := MAREES.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	s.profile.wallet = GoldWallet.new(50000)
	s.sound = false
	var usine := {}
	for id in TOURS:
		usine[id] = {"specialization": 1}
	s.city.restore(PackedStringArray(["technologie", "usine", CityState.SKIN_SHOP]), null, usine)
	var anciens := PackedStringArray(["luciole", "givre_minuit", "comete_recif", "comete_I", "inconnu"])
	s.collection.restore(anciens, anciens)
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	await process_frame
	var theme: GameSkin = niveau.carte.skin
	var grille: HudLayout = niveau.hud.layout
	var reprise := PackedStringArray(["luciole_A", "givre_E", "comete_I"])
	_verifier(s.collection.owned == reprise and s.collection.equipped == reprise, "Migration sans doublon")
	for i in TOURS.size():
		_verifier(s.game.build(i, TOURS[i]), "Construction • " + TOURS[i])
	_touche(KEY_C)
	_touche(KEY_S)
	_touche(KEY_UP)
	_verifier(grille.offers.size() == TOURS.size() and grille.tower_tabs[grille.tower_tab] == "H", "Navigation vers la Fanfare")
	for i in grille.tower_tabs.size():
		var action := "collection_%d" % i
		_verifier(niveau.hud.hit(grille.menu_buttons("skins")[action].get_center()) == action, "Accès à chaque collection")
	var solde := s.game.gold
	for i in TOURS.size():
		var id: String = TOURS[i] + "_H"
		var action := "pick_" + id
		_verifier(niveau.hud.hit(grille.menu_buttons("skins")[action].get_center()) == action, "Bouton • " + id)
		_touche(KEY_1 + i if i < 9 else KEY_0)
		_verifier(s.modal == "purchase" and s.pending_skin == id, "Confirmation • " + id)
		var avant := s.game.gold
		_touche(KEY_ENTER)
		var style := theme.towers[TOURS[i]]
		var acteur: Node2D = niveau.carte._tours[i]
		_verifier(s.game.gold == avant - SkinCollection.PRICES[id] and s.collection.current(TOURS[i]) == id, "Débit et sélection • " + id)
		_verifier(style == theme.tower_variant(id) and style.resource_name == "La fanfare du port", "Ressource • " + id)
		_verifier(acteur.base.texture == style.base(0, acteur._orientation)
				and acteur.tete.visible and style.tracks_target() == (TOURS[i] not in ["givre", "iem", "inhibitrice"]), "Remplacement sur la carte • " + id)
	_verifier(s.collection.equipped.size() == TOURS.size() and s.game.gold == solde - 250, "Neuf skins actifs sans double débit")
	_touche(KEY_DOWN)
	_touche(KEY_KP_9)
	_verifier(s.collection.current("inhibitrice") == "inhibitrice_D", "Retour aux petits pilotes depuis le pavé numérique")
	for i in 3:
		_touche(KEY_DOWN)
		_touche(KEY_1 + i)
	var profil := Luma.new_session()
	stockage.read(profil, "niveau_2")
	_verifier(profil.collection.owned.size() == 12 and profil.wallet.balance == solde - 250, "Achats conservés")
	for i in TOURS.size():
		var attendu: String = reprise[i] if i < 3 else TOURS[i] + ("_D" if i == 8 else "_H")
		_verifier(profil.collection.current(TOURS[i]) == attendu, "Mélange de familles • " + attendu)
	_touche(KEY_S)
	_touche(KEY_C)
	for i in TOURS.size():
		var style := theme.towers[TOURS[i]]
		var acteur: Node2D = niveau.carte._tours[i]
		for etape in 4:
			var rang := mini(etape, 2)
			if rang > 0:
				var options := s.game.towers[i].specialization_choices
				var choix := options[1] if options else ""
				_verifier(s.game.improve(i, choix), "Amélioration • " + TOURS[i])
			niveau.actualiser(0.0)
			_verifier(acteur.base.texture == style.base(rang, acteur._orientation), "Rang %d • %s" % [rang + 1, TOURS[i]])
			if style.tracks_target():
				var gauche := style.shot_origin(rang, Vector2.LEFT)
				var droite := style.shot_origin(rang, Vector2.RIGHT)
				_verifier(gauche.x < 0 and droite.x > 0 and gauche.y < 0 and droite.y < 0, "Point de tir • " + TOURS[i])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Migration et mélange des familles • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
