extends SceneTree
## Les six pilotes partagent un emplacement et mémorisent leur tenue.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const BOIS := preload("res://scenes/niveau_03.tscn")
const PERSONNAGES := ["zelie", "tao", "alba", "nils", "mei"]
const TENUES := ["classique", "lunaire", "amanite"]
var erreurs := 0
var fichier := "user://pilotes_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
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

func _toucher(x: int, y: int) -> void:
	for presse in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = Vector2(x, y)
		event.pressed = presse
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(point: Vector2) -> void:
	for presse in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = presse
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _profil(id: String, solde: int) -> void:
	var lu := Luma.new_session()
	stockage.read(lu, current_scene.level.id)
	for s: GameSession in [current_scene.session, lu]:
		_verifier(s.wallet.balance == solde and s.collection.current("pilote") == id, "Choix et solde • " + id)
		_verifier(s.collection.current("serre") == "serre_canopee", "La serre reste équipée")

func _boutique(action: String) -> void:
	var layout: HudLayout = current_scene.hud.layout
	var rect: Rect2 = layout.menu_buttons(current_scene.session.modal)[action]
	_toucher(roundi(rect.get_center().x), roundi(rect.get_center().y))

func _jouer() -> void:
	var config := ConfigFile.new()
	var anciens := PackedStringArray(["pilote_lunaire", "serre_canopee"])
	config.set_value("collection", "skins", anciens)
	config.set_value("collection", "equipes", anciens)
	config.set_value("collection", "or", 0)
	config.set_value("collection", "ville", PackedStringArray([CityState.SKIN_SHOP]))
	config.set_value("audio", "sons", false)
	_verifier(config.save(fichier) == OK, "Profil antérieur au kit")
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	var theme: GameSkin = jardin.hud.skin
	_profil("pilote_lunaire", 0)
	_clic(Vector2(99, 967))
	var choix: Dictionary = jardin.hud.layout.menu_buttons("pilots")
	_verifier(s.modal == "pilots" and choix.size() == 8, "Six personnages, une croix et la confirmation, sans achat")
	for id in SkinCollection.PILOTS:
		_verifier(jardin.hud.hit(choix[id].get_center()) == id, "Portrait cliquable • " + id)
	s.select_pilot("pilote_zelie_amanite")
	_touche(KEY_S)
	_verifier(s.modal == "pilots" and s.pending_skin.is_empty(), "La sélection ne donne pas accès aux tenues")
	_clic(choix.pilote_zelie.get_center())
	_verifier(s.modal == "pilots" and s.collection.current("pilote") == "pilote_lunaire", "Le portrait prépare le choix")
	_clic(choix.apply_pilot.get_center())
	_verifier(s.modal.is_empty() and s.collection.owned.size() == 2, "Choix gratuit confirmé")
	_profil("pilote_zelie", 0)
	_toucher(154, 1034)
	_touche(KEY_LEFT)
	_touche(KEY_ENTER)
	_profil("pilote_lunaire", 0)
	_toucher(99, 967)
	_clic(choix.close.get_center())
	_verifier(s.modal.is_empty() and jardin.hud.layout.skin_tab == 0, "Fermeture sans ouvrir la boutique")
	_profil("pilote_lunaire", 0)
	_touche(KEY_C)
	_touche(KEY_S)
	_boutique("tab_1")
	_boutique("pilot_1")
	_touche(KEY_2)
	_verifier(s.modal == "skins" and s.collection.owned.size() == 2, "Pas de tenue payante sans or")
	_profil("pilote_lunaire", 0)
	_boutique("skin_pilote_zelie")
	_profil("pilote_zelie", 0)
	s.wallet.credit(2400)
	_verifier(stockage.save(s, jardin.level.id) == OK, "Budget des dix tenues")
	_touche(KEY_2)
	_touche(KEY_ESCAPE)
	_verifier(s.game.gold == 2400 and s.collection.current("pilote") == "pilote_zelie", "Annulation sans débit")
	var solde := 2400
	for i in PERSONNAGES.size():
		var base := "pilote_" + str(PERSONNAGES[i])
		var precedent := s.collection.current("pilote")
		_boutique("pilot_%d" % (i + 1))
		_verifier(s.collection.current("pilote") == precedent and jardin.hud.layout.pilot_tab == i + 1, "Parcourir sans équiper")
		for j in TENUES.size():
			var id := base if j == 0 else base + "_" + str(TENUES[j])
			_touche(KEY_1 + j)
			if j > 0:
				_verifier(s.modal == "purchase" and s.pending_skin == id and s.game.gold == solde, "Confirmation • " + id)
				_touche(KEY_ENTER)
				solde -= 240
			_profil(id, solde)
			var image := theme.pilot_texture(id)
			var chemin := "res://assets/pilotes/%s/%s.webp" % [PERSONNAGES[i], TENUES[j]]
			_verifier(image.resource_path == chemin and image.get_size() == Vector2(242, 280), "Portrait • " + id)
			_verifier(s.collection.equipped.size() == 2 and (id in s.collection.owned) == (j > 0), "Une seule tenue active")
	_verifier(solde == 0 and s.collection.owned.size() == 12, "Dix achats et deux anciens skins")
	_touche(KEY_DOWN)
	_touche(KEY_2)
	_profil("pilote_lunaire", 0)
	_touche(KEY_1)
	_profil("pilote", 0)
	_touche(KEY_UP)
	_touche(KEY_1)
	_profil("pilote_mei", 0)
	_touche(KEY_S)
	_touche(KEY_C)
	var suite := BOIS.instantiate()
	suite._storage = stockage
	change_scene_to_node(suite)
	await process_frame
	await process_frame
	suite.set_process(false)
	s = suite.session
	_profil("pilote_mei", 0)
	_touche(KEY_C)
	_touche(KEY_S)
	_touche(KEY_RIGHT)
	_verifier(suite.hud.layout.pilot_tab == 5, "L’onglet s’ouvre sur le pilote équipé")
	_touche(KEY_UP)
	_touche(KEY_2)
	_profil("pilote_nils_lunaire", 0)
	_touche(KEY_S)
	_touche(KEY_C)
	s.launch()
	s.advance(0.1)
	var temps := s.game.time
	_toucher(99, 967)
	s.advance(2.0)
	_verifier(s.modal == "pilots" and s.game.time == temps, "La vague reste en pause pendant le choix")
	_clic(choix.pilote_zelie.get_center())
	_clic(choix.apply_pilot.get_center())
	_verifier(s.modal.is_empty() and s.game.state == "wave" and s.game.time == temps, "Reprise de la même vague")
	_profil("pilote_zelie_amanite", 0)
	_clic(Vector2(99, 967))
	_touche(KEY_5)
	_touche(KEY_ENTER)
	_profil("pilote_nils_lunaire", 0)
	for i in 12:
		s.launch()
		for tick in 400:
			s.advance(0.25)
			if s.game.state != "wave":
				break
		if not s.game.ongoing:
			break
	_verifier(s.modal == "lost", "Défaite sans défense")
	_profil("pilote_mei", 0)
	s.advance(10.0)
	_verifier(s.modal == "lost", "Aucune relance automatique après la défaite")
	current_scene._relancer_niveau()
	_verifier(s.game.life == 12 and s.game.wave == 0 and s.collection.current("pilote") == "pilote_mei", "Restauration du pilote au point de départ")
	_toucher(99, 967)
	_touche(KEY_5)
	_touche(KEY_ENTER)
	_profil("pilote_nils_amanite", 0)
	# Printemps éternel utilise le même achat, avec un identifiant à deux mots.
	var solde_printemps := SkinCollection.PILOTS.size() * SkinCollection.PILOT_PRICE
	s.wallet.credit(solde_printemps)
	_touche(KEY_C)
	_touche(KEY_S)
	_boutique("tab_1")
	for i in SkinCollection.PILOTS.size():
		var pilote: String = SkinCollection.PILOTS.keys()[i]
		var id := pilote + "_printemps_eternel"
		_boutique("pilot_%d" % i)
		_touche(KEY_4)
		_verifier(s.pending_skin == id and s.modal == "purchase", "Confirmation • " + id)
		_touche(KEY_ENTER)
		solde_printemps -= SkinCollection.PILOT_PRICE
		_profil(id, solde_printemps)
		_verifier(s.collection.pilot_outfit(pilote) == id and SkinCollection.pilot_id(id) == pilote, "Tenue mémorisée • " + id)
		var portrait: Texture2D = suite.hud.skin.pilot_texture(id)
		_verifier(portrait.get_size() == Vector2(512, 512) and portrait.resource_path.ends_with("printemps_eternel.webp"), "Portrait en jeu • " + id)
	var printemps := Luma.new_session()
	stockage.read(printemps, suite.level.id)
	for pilote in SkinCollection.PILOTS:
		_verifier(printemps.collection.pilot_outfit(pilote) == pilote + "_printemps_eternel", "Tenue relue • " + pilote)
	_boutique("pilot_4")
	_touche(KEY_3)
	_touche(KEY_S)
	_touche(KEY_C)
	_profil("pilote_nils_amanite", 0)
	# Une tenue de récompense ne peut être achetée, même avec la gratuité Admin.
	var admin := GoldWallet.new(100000)
	admin.admin = true
	var recompenses := PackedStringArray(SkinCollection.CITY_REWARDS)
	for id in recompenses:
		_verifier(not s.collection.can_buy(id, admin) and not s.collection.toggle(id), "Émerveillement verrouillé • " + id)
	var collection := SkinCollection.new()
	collection.restore(recompenses, recompenses, {"pilote": "pilote_emerveillement"}, 99)
	_verifier(collection.owned.is_empty() and collection.pilot_outfits.is_empty() and collection.equipped.is_empty(), "Bonheur insuffisant au chargement")
	# Ancien profil : tous les lieux réparés, aucune tenue Émerveillement enregistrée.
	s.city.restore(PackedStringArray(s.city.sites.keys()))
	for skip in [false, true]:
		s.skip_story = skip
		_verifier(stockage.save(s, suite.level.id) == OK, "Ancienne sauvegarde à 100 bonheur")
		var lu := Luma.new_session()
		stockage.read(lu, suite.level.id)
		_verifier(lu.city.happiness.total == 100 and Array(recompenses).all(func(id): return id in lu.collection.owned) and lu.services_unlocked and lu.skip_story == skip, "Six récompenses offertes au chargement")
		_verifier(lu.collection.current("pilote") == "pilote_nils_amanite", "Tenue active préservée")
	s.start(s.game.level, s.game.board)
	_touche(KEY_C)
	_touche(KEY_S)
	_boutique("tab_1")
	for i in SkinCollection.PILOTS.size():
		var id: String = SkinCollection.PILOTS.keys()[i] + "_emerveillement"
		_boutique("pilot_%d" % i)
		_touche(KEY_5)
		_profil(id, 0)
		_verifier(suite.hud.skin.pilot_texture(id).get_size() == Vector2(512, 512), "Portrait en jeu • " + id)
		_verifier(s.collection.pilot_outfit(SkinCollection.pilot_id(id)) == id, "Tenue mémorisée • " + id)
	_touche(KEY_S)
	_touche(KEY_C)
	s.skip_story = true
	suite._changer_niveau(1)
	await process_frame
	await process_frame
	current_scene.set_process(false)
	s = current_scene.session
	_profil("pilote_mei_emerveillement", 0)
	_verifier(s.skip_story and s.services_unlocked and Array(recompenses).all(func(id): return id in s.collection.owned), "Récompenses conservées au changement de carte")
	_toucher(99, 967)
	_touche(KEY_1)
	_touche(KEY_ENTER)
	_profil("pilote_emerveillement", 0)
	var vide := Luma.new_session()
	_verifier(stockage.reset_progress() == OK, "Nouvelle partie")
	stockage.read(vide, "niveau_1")
	_verifier(vide.collection.current("pilote") == "pilote" and vide.collection.owned.is_empty()
			and vide.collection.pilot_outfits.is_empty(), "Guide d’origine, achats et tenues mémorisées effacés")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Six pilotes et trente tenues • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
