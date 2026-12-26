extends SceneTree
## De la recherche à la construction, avec les entrées du jeu et un ancien profil isolé.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const CENTRE := Vector2(96, 298)
const USINE := Vector2(96, 418)
var fichier := "user://technologies_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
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

func _toucher(debut: Vector2, fin := Vector2.ZERO) -> void:
	for presse in [true, false]:
		var event := InputEventScreenTouch.new()
		if not presse and fin != Vector2.ZERO:
			var glisse := InputEventScreenDrag.new()
			glisse.position = fin
			root.push_input(glisse, true)
			event.position = fin
		else:
			event.position = debut
		event.pressed = presse
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _passer_transmission() -> void:
	for _i in 4:
		if not current_scene or not current_scene._prologue.dialogue_visible:
			return
		_touche(KEY_ESCAPE)

func _activer(action: String) -> void:
	var boutons: Dictionary = current_scene.hud.layout.menu_buttons("tech")
	_verifier(action in boutons, "Commande du Centre • " + action)
	if action in boutons:
		_toucher(boutons[action].get_center())

func _profil(solde: int, recherches: Array) -> void:
	var lu := Luma.new_session()
	stockage.read(lu, "niveau_1")
	for s: GameSession in [lu, current_scene.session]:
		var acquis := s.city.research.learned
		_verifier(s.wallet.balance == solde and acquis.size() == recherches.size(), "Solde et recherches sauvegardés")
		for id in recherches:
			_verifier(id in acquis, "Recherche enregistrée • " + id)

func _migration() -> void:
	var config := ConfigFile.new()
	config.set_value("collection", "ville", PackedStringArray(["genetique", "usine"]))
	config.set_value("collection", "recherches", PackedStringArray(["CHI_02", "CHI_04", "CHI_03"]))
	config.set_value("collection", "or", 545)
	_verifier(config.save(fichier) == OK, "Création du profil précédent")
	var s := Luma.new_session()
	stockage.read(s, "niveau_1")
	_verifier(s.city.research.owns("CHI_03") and s.city.research.completed() == ["luciole", "givre"] and not s.city.buy_model("givre", s.wallet), "Anciennes études conservées en attendant la construction du Centre")
	_verifier(not s.city.modules_revealed and s.city.tech_visible("CHI_03"), "La Chimie d’un ancien profil reste accessible indépendamment d’Assemblage")
	_verifier(s.city.build("technologie", s.wallet) and s.city.buy_model("givre", s.wallet), "Études disponibles dès la construction du Centre")
	config.set_value("collection", "ville", s.city.built)
	config.set_value("collection", "technologies", PackedStringArray(["explosif", "explosif", "inconnue"]))
	config.set_value("collection", "usine", {"comete": {"speed": 2}, "inconnue": {"cap": 1}})
	config.set_value("collection", "modules", PackedStringArray(["M007"]))
	config.set_value("collection", "montage", {"inconnue": PackedStringArray(["M007", ""])})
	config.set_value("collection", "skins", PackedStringArray(["inconnue_A"]))
	_verifier(config.save(fichier) == OK, "Profil avec achat et études")
	stockage.read(s, "niveau_1")
	_verifier(s.wallet.balance == 545 and s.city.research.completed() == ["luciole", "comete", "givre"], "Fusion des deux progressions sans débit")
	_verifier(not s.city.owns_model("inconnue") and not s.city.upgrade_model("inconnue", "range", s.wallet) and s.wallet.balance == 545, "Modèle inconnu ignoré sans achat ni amélioration")
	_verifier(s.city.research.learned.size() == 6 and s.city.upgrade_level("comete", "speed") == 2, "Doublons ignorés, améliorations conservées")
	config.clear()
	_verifier(stockage.save(s, "niveau_1") == OK and config.load(fichier) == OK and not config.has_section_key("collection", "technologies"), "Conversion définitive")
	s.city.research.restore()
	_verifier(stockage.save(s, "niveau_1") == OK, "Enregistrement après réinitialisation")
	stockage.read(s, "niveau_1")
	_verifier(s.city.research.completed() == ["luciole"] and s.city.can_build_tower("comete") and s.city.needs_research("givre"), "Les anciens achats ne repeuplent pas l’arbre")
	_verifier(s.city.upgrade_level("inconnue", "cap") == 0 and s.city.research.loadout("inconnue")[0].is_empty() and "inconnue_A" not in s.collection.owned, "Données de modèles supprimés ignorées")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))

func _jouer() -> void:
	_migration()
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	jardin.session.profile.wallet = GoldWallet.new(2179 + SkinCollection.PRICES.comete_A)
	jardin.session.city.restore(PackedStringArray([CityState.SKIN_SHOP]))
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	var socle: Vector2 = jardin.carte.to_global(s.game.board.slots[1])
	var comete: Vector2 = jardin.hud.layout.cards[2].get_center()
	var givre: Vector2 = jardin.hud.layout.cards[1].get_center()
	_touche(KEY_C)
	_touche(KEY_S)
	_touche(KEY_DOWN)
	_touche(KEY_3)
	_touche(KEY_ENTER)
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	_verifier("comete_A" in s.collection.equipped and not s.game.build(1, "comete"), "Le skin ne débloque pas la tour")
	_touche(KEY_1)
	_touche(KEY_3)
	_verifier(s.buy.is_empty() and "Comète" in jardin.hud.notices.label and "Centre technologique" in jardin.hud.notices.label, "Raccourci verrouillé et conseil pour Comète")
	_toucher(comete, socle)
	_toucher(socle)
	_toucher(givre)
	_verifier(s.chosen == 1 and "Givre" in jardin.hud.notices.label and not s.game.build(1, "givre"), "Socle choisi avant la tour verrouillée")
	_verifier(s.game.gold == 2179 and s.game.towers.count(null) == 15, "Aucun débit ni placement")
	_touche(KEY_C)
	s.menu("tech")
	_verifier(s.modal == "city" and not s.research("CHI_02"), "Accès refusé avant la construction")
	_toucher(CENTRE)
	_toucher(CityView.ACTION.get_center())
	_profil(1994, [])
	_toucher(USINE)
	_passer_transmission()
	_verifier(jardin.hud.city.hit(CityView.ACTION.get_center()) == "", "Réparation de l’Usine verrouillée")
	_toucher(CENTRE)
	_verifier(s.modal == "tech" and jardin.hud.research_tree.visible and "port-14" not in s.city.built, "Arbre accessible sans laboratoire")
	var actions: Dictionary = jardin.hud.layout.menu_buttons("tech")
	_verifier("tech_explosif" not in actions and "tech_givre" not in actions, "Anciennes cartes retirées")
	_activer("tech_study")
	_touche(KEY_1)
	_touche(KEY_2)
	_profil(1899, ["ARM_01"])
	_verifier("tech_tab_CHI" in actions and not s.research("CHI_03"), "Chimie des tours accessible avant le Laboratoire")
	_activer("tech_tab_CHI")
	_activer("tech_study")
	_profil(1789, ["ARM_01", "CHI_04"])
	_verifier(s.city.needs_research("givre"), "Cryogénie seule ne suffit pas")
	_activer("tech_select_CHI_02")
	_activer("tech_study")
	var glace := ["ARM_01", "CHI_04", "CHI_02"]
	_profil(1694, glace)
	_activer("back")
	_toucher(USINE)
	_toucher(CityView.ACTION.get_center())
	_toucher(USINE)
	_passer_transmission()
	_toucher(jardin.hud.layout.menu_buttons("factory").tech_model_givre.get_center())
	_verifier(not s.game.build(1, "givre") and "model_givre" in jardin.hud.layout.menu_buttons("factory"), "Étude terminée, modèle à acheter")
	_verifier(not s.buy_model("comete"), "Comète verrouillée")
	_toucher(jardin.hud.layout.menu_buttons("factory").model_givre.get_center())
	_profil(1049, glace)
	_touche(KEY_ESCAPE)
	_passer_transmission()
	_touche(KEY_C)
	_verifier(s.game.towers.count(null) == 15 and not s.game.build(1, "comete"), "Givre seul, aucun placement automatique")
	_toucher(givre)
	_verifier(s.game.towers[1] and s.game.towers[1].definition.id == "givre", "Construction de Givre à son prix normal")
	_profil(949, glace)
	_touche(KEY_SPACE)
	_touche(KEY_P)
	_touche(KEY_C)
	s.menu("tech")
	_verifier(s.modal == "pause" and not s.research("CHI_01"), "Aucun achat pendant la vague en pause")
	jardin.recommencer()
	_verifier(s.city.can_build_tower("givre") and not s.research("CHI_01"), "Recommencer conserve Givre")
	_touche(KEY_C)
	_toucher(CENTRE)
	_activer("tech_select_CHI_01")
	_activer("tech_tower_comete")
	_activer("tech_link_CHI_01")
	_activer("tech_study")
	_verifier(s.city.needs_research("comete"), "Explosifs seul ne suffit pas")
	_activer("tech_tower_comete")
	_activer("tech_link_ARM_03")
	_activer("tech_link_ARM_01")
	_verifier("tech_study" not in actions, "Mécanique déjà étudiée")
	_activer("tech_select_ARM_03")
	_activer("tech_study")
	var deux_modeles := glace + ["CHI_01", "ARM_03"]
	_profil(669, deux_modeles)
	_touche(KEY_ESCAPE)
	_toucher(USINE)
	_toucher(jardin.hud.layout.menu_buttons("factory").tech_model_comete.get_center())
	_toucher(jardin.hud.layout.menu_buttons("factory").model_comete.get_center())
	_profil(184, deux_modeles)
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)
	_toucher(comete, socle)
	_verifier(s.game.towers[1] and s.game.towers[1].definition.id == "comete", "Comète débloquée, glissée sur le socle")
	_profil(34, deux_modeles)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Centre technologique • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
