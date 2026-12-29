extends SceneTree
## Perte du dernier cœur, sauvegarde immédiate et relance sur la même carte.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const DEPART := ["luciole_E", "usine_lagon", "serre_lagon"]
var erreurs := 0
var fichier := "user://checkpoint_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _vague(s: GameSession) -> void:
	if s.game.state == "ready":
		s.launch()
	for i in 2400:
		s.advance(0.25)
		if s.game.state != "wave":
			return
	_verifier(false, "Vague bloquée")

func _perdre(s: GameSession) -> void:
	if s.game.state == "wave":
		_vague(s)
	while s.game.state == "ready" and s.game.wave < s.game.waves.size():
		_vague(s)
	_verifier(s.modal == "lost" and s.game.life == 0, "Défaite à zéro cœur")

func _profil(s: GameSession) -> void:
	_verifier(s.wallet.balance == 5000 and s.best == 2, "Solde et record à l’entrée")
	_verifier(s.city.built.size() == 3 and "port-14" not in s.city.built and s.city.income_per_wave == 3 and s.city.islands.size() == 1, "Réparations et revenu de départ")
	_verifier(not s.city.chemistry_pending, "Aucune apparition de Chimie sans le Laboratoire")
	_verifier(s.city.research.completed() == ["luciole", "givre"] and not s.city.can_build_tower("comete"), "Technologies et modèles")
	_verifier(s.city.factory == {"luciole": {"range": 1}, "givre": {"speed": 1}}, "Paliers de l’usine")
	_verifier(s.collection.owned.size() == DEPART.size() and s.collection.equipped.size() == DEPART.size(), "Inventaire restauré")
	for id in DEPART:
		_verifier(id in s.collection.owned and id in s.collection.equipped, "Apparence restaurée • " + id)

func _jouer() -> void:
	var niveau := JARDIN.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	s.profile.wallet = GoldWallet.new(5000)
	s.profile.record_stars("niveau_1", 2)
	s.sound = false
	s.city.restore(PackedStringArray(["technologie", "usine", "port-1"]), PackedStringArray(["givre"]),
			{"luciole": {"range": 1}, "givre": {"speed": 1}})
	s.collection.restore(PackedStringArray(DEPART), PackedStringArray(DEPART))
	_verifier(stockage.save(s, "niveau_1") == OK, "Profil isolé")
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	await process_frame
	var solde := s.wallet
	var ville := s.city
	var skins := s.collection
	s.menu("atlas")
	s.back()
	s.menu("city")
	s.profile.record_stars("niveau_3", 1)
	s.menu("tech")
	_verifier(s.research("ARM_07"), "Assemblage modulaire pendant la tentative")
	s.back()
	_verifier(s.build_in_city("genetique") and s.city.chemistry_pending, "Laboratoire réparé et Chimie en attente")
	_verifier(s.build_in_city(CityState.SKIN_SHOP), "Boutique reconstruite pendant la tentative")
	_verifier(s.build_in_city("port-4") and s.city.islands.size() == 2, "Découverte de la baie")
	s.menu("tech")
	_verifier(s.research("ARM_03") and s.research("CHI_01") and s.research("ARM_02"), "Recherche")
	s.back()
	s.menu("factory")
	_verifier(s.buy_model("comete") and s.upgrade_model("luciole", "range") and s.upgrade_model("givre", "specialization"), "Investissements à l’usine")
	_verifier(s.buy_model("canon") and s.city.can_build_tower("canon"), "Modèle acquis pendant la tentative")
	s.back()
	s.menu("skins")
	for id in ["luciole_I", "usine_eclipse", "serre_canopee"]:
		s.select_skin(id)
		s.confirm_skin()
	s.back()
	s.back()
	var avant := s.game.gold
	s.launch()
	for i in 1200:
		s.advance(0.1)
		if s.game.life <= 5:
			break
	_verifier(s.game.state == "wave" and s.game.life == 5 and s.game.gold == avant and s.city.income_per_wave == 9, "Une perte partielle conserve les achats, aucune rente sans élimination")
	_verifier(s.collection.current("luciole") == "luciole_I" and niveau.hud.city.carte.cle_batiment("port-10") == niveau.hud.city.carte.sites["port-10"].skins.eclipse, "Skins actifs pendant la tentative")
	_verifier(s.game.build(1, "givre"), "Construction pendant la tentative")
	niveau.actualiser(0.0)
	s.cycle_speed()
	s.cycle_speed()
	_perdre(s)
	_verifier(s.wallet == solde and s.city == ville and s.collection == skins, "Objets partagés conservés")
	_profil(s)
	_verifier(not s.can_open_skin_shop, "La défaite restaure la boutique en ruine")
	var relu := Luma.new_session()
	stockage.read(relu, "niveau_1")
	_profil(relu)
	_verifier(niveau.hud.city.carte.cle_batiment("port-10") == niveau.hud.city.carte.sites["port-10"].skins.lagon and niveau.hud.skin.towers.luciole == niveau.carte.skin.tower_variant("luciole_E"), "Apparences sur la carte et en ville")
	var page: MapAtlas.Page = niveau.hud.atlas.current
	var theme := page.view.skin if page.view else page.theme
	_verifier(theme.towers.luciole == niveau.carte.skin.towers.luciole, "Aperçu de l’atlas actualisé")
	_verifier(not s.city.modules_revealed, "La défaite referme aussi les modules révélés pendant la tentative")
	var partie := s.game
	s.advance(10.0)
	_verifier(s.modal == "lost" and s.game == partie, "Aucune relance automatique sur l’écran de défaite")
	s.menu("city")
	s.advance(10.0)
	_verifier(s.modal == "city", "Visite de la ville depuis la défaite")
	s.back()
	s.advance(10.0)
	_verifier(s.modal == "lost" and s.game == partie, "L’écran de défaite attend le choix du joueur après la visite")
	niveau._relancer_niveau()
	_verifier(s.game != partie and s.game.state == "ready" and s.modal == "" and s.speed == 1, "Relance sur choix du joueur")
	_verifier(s.game.wave == 0 and s.game.life == 12 and s.game.towers.count(null) == 15 and s.game.mobs.is_empty(), "Début de carte restauré")
	_verifier(niveau.carte.acteurs.get_child_count() == 0 and niveau.carte.effets.actifs.is_empty(), "Acteurs et effets nettoyés")
	_profil(s)
	_verifier(s.game.build(1, "luciole"), "La nouvelle simulation accepte les placements")
	s.menu("pause")
	niveau._relancer_niveau()
	_verifier(s.game.gold == 5000 and s.game.towers.count(null) == 15, "Recommencer depuis la pause restaure le checkpoint")
	_verifier(s.game.build(1, "luciole"), "Placement après relance depuis la pause")
	_perdre(s)
	_verifier(s.game.gold == 5000, "Point de départ conservé après défaite")
	niveau._relancer_niveau()
	s.menu("city")
	_verifier(s.build_in_city("port-4"), "Dépense avant de changer de niveau")
	s.back()
	s.profile.record_visit("niveau_croissant")
	niveau._changer_niveau(5)
	await process_frame
	await process_frame
	var suite := current_scene
	suite.set_process(false)
	s = suite.session
	_verifier(s.game.gold == 4895 and s.city.islands.size() == 2 and s.game.level.number == 5, "Transfert volontaire vers le croissant de lune")
	_verifier(s.game.build(0, "givre"), "Dépense sur la carte suivante")
	_perdre(s)
	_verifier(s.game.gold == 4895 and s.modal == "lost", "Point de départ propre au croissant de lune")
	suite._relancer_niveau()
	_verifier(s.game.gold == 4895 and s.city.islands.size() == 2 and s.game.life == 12 and s.game.level.number == 5, "Relance sur le croissant de lune avec l’or du checkpoint")
	var sans_or := Luma.new_session()
	sans_or.profile.wallet = GoldWallet.new(0)
	sans_or.start(partie.level, partie.board)
	_perdre(sans_or)
	sans_or.advance(10.0)
	_verifier(sans_or.modal == "lost", "Aucune relance automatique à zéro or")
	sans_or.start(partie.level, partie.board)
	_verifier(sans_or.game.gold == 0 and sans_or.game.build(0, "luciole"), "Retour à zéro or avec une Luciole gratuite")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Point de départ • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
