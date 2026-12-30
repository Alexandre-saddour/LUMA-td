extends SceneTree
## Cache GodotSteam simulé. Chaque machine et chaque compte ont un dossier
## temporaire, hors du dossier de la vraie partie.

const SteamStore := preload("res://distribution/steam/achievements.gd")
const Stats := preload("res://distribution/steam/stats.gd")
const ClientBase := preload("res://tests/succes_plateformes.gd").Client
const JARDIN := preload("res://scenes/niveau_01.tscn")
const PLAN_JARDIN := preload("res://tests/campagne.gd").PLAN_JARDIN

class Client extends ClientBase:
	var compte := 1 << 54
	var stats := {}
	var refus := ""
	var ecritures: Array[String] = []

	func getSteamID() -> int:
		return compte

	func getStatInt(id: String) -> int:
		return stats.get(id, 0)

	func setStatInt(id: String, valeur: int) -> bool:
		ecritures.append(id)
		if id == refus:
			return false
		stats[id] = valeur
		return true

	func confirmer(resultat := 1) -> void:
		user_stats_stored.emit(getAppID(), resultat)

var racine := "user://stats_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _ouvrir(client: Client, machine: String) -> SteamStore:
	var service := SteamStore.new()
	service.name = "PlatformAchievements"
	root.add_child(service)
	_verifier(service._start(client, racine.path_join(machine)), "Initialisation du compte simulé")
	return service

func _tester() -> void:
	_jardin()
	_partie()
	_migration()
	_envois()
	_verifier(Preferences.account_directory.is_empty(), "Compte déconnecté à la fermeture")
	_nettoyer(ProjectSettings.globalize_path(racine))
	print("Statistiques plateformes • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _jardin() -> void:
	var client := Client.new()
	client.refus = "STAT_GOLD_EARNED"
	var service := _ouvrir(client, "jardin")
	var jeu := JARDIN.instantiate()
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	var partie: GameSession = jeu.session
	for actions in PLAN_JARDIN:
		for action in actions:
			var ok := partie.game.improve(action[0]) if action.size() == 1 else partie.game.build(action[0], action[1])
			_verifier(ok, "Défense du Jardin")
		partie.launch()
		for i in 1600:
			if partie.game.state != "wave":
				break
			partie.advance(0.1)
	var gains := 0
	for vague in partie.game.waves:
		gains += vague.income
	service._process(0.1)
	_verifier(partie.game.state == "won" and client.stats.STAT_KILLS == partie.game.defeated
		and client.stats.STAT_WAVES_DEFENDED == 6 and client.stats.STAT_TOWERS_BUILT == 3
		and client.stats.STAT_PERFECT_MAPS == 1 and client.cache.has("premiere_victoire"),
		"Six vagues jouées, les améliorations ne sont pas des constructions")
	_verifier(not client.stats.has("STAT_GOLD_EARNED"), "Une statistique refusée laisse passer les autres")
	client.confirmer()
	jeu.free()
	service.free()
	client.refus = ""
	var reprise := _ouvrir(client, "jardin")
	var relu := JARDIN.instantiate()
	root.add_child(relu)
	reprise._process(0.1)
	_verifier(client.stats.STAT_GOLD_EARNED == gains and client.lots == 2 and client.stats.STAT_WINS == 1,
		"Rattrapage des gains au redémarrage sans rejouer la victoire sauvegardée")
	client.confirmer()
	relu.free()
	reprise.free()

func _partie() -> void:
	var client := Client.new()
	var service := _ouvrir(client, "pc")
	var jeu := JARDIN.instantiate()
	jeu.session.sound = false
	root.add_child(jeu)
	var partie: GameSession = jeu.session
	var stockage: Preferences = jeu._storage
	var niveau: LevelDefinition = jeu.level
	var plateau: BoardLayout = partie.game.board
	var totaux := partie.achievements.account_stats.totals
	service._process(0.1)
	_verifier(client.lots == 0 and client.stats.is_empty(), "Aucune mise à zéro du compte")
	partie.wallet.balance = 2000
	_verifier(partie.game.build(1, "luciole") and partie.game.sell(1) and partie.game.build(1, "luciole"),
		"Deux constructions avec une revente")
	_verifier(totaux.towers == 2 and totaux.gold_earned == 0 and client.lots == 0,
		"Les tours offertes et les remboursements ne sont pas des gains")
	partie.game.launch()
	_verifier(stockage.save(partie, niveau.id) == OK, "Instantané de la vague")
	jeu.free()
	var suite := Luma.new_session()
	stockage.read(suite, niveau.id)
	service.follow(suite.achievements)
	_verifier(stockage.resume(suite, niveau, plateau, stockage.active_run()) and suite.game.towers[1]
		and totaux.towers == 2, "La reprise ne reconstruit pas les tours au compte")
	suite.city.restore(PackedStringArray(["port-1"]))
	var roi := suite.campaign.species.roi
	for i in 2:
		suite.game.events.killed.emit(MobState.new(i + 1, roi, 1.0, 0.0, Vector2.ZERO))
	var voleur := MobState.new(3, suite.campaign.species.chapardeur, 1.0, 0.0, Vector2.ZERO)
	voleur.returning = true
	voleur.stolen = 25
	suite.game.events.killed.emit(voleur)
	suite.game._end_wave()
	var vague := suite.game.current_wave
	var gains := roi.loot * 2 + vague.definition.reward + vague.city_income
	_verifier(totaux.kills == 3 and totaux.boss_kills == 2 and totaux.waves == 1
		and totaux.gold_earned == gains and totaux.max_gold == suite.wallet.balance,
		"Butin, prime et rente sans l'or dérobé, boss répété et solde maximal")
	_verifier(client.lots == 0, "Aucun appel réseau depuis la simulation")
	service._process(0.1)
	_verifier(client.lots == 1 and client.cache.has("boss_roi") and client.stats.STAT_BOSS_KILLS == 2,
		"Les succès et statistiques partagent le même lot")
	client.confirmer()
	suite.game.wave = suite.game.waves.size() - 1
	suite.game.launch()
	suite.game.events.killed.emit(MobState.new(4, roi, 1.0, 0.0, Vector2.ZERO))
	suite.game._end_wave()
	_verifier(totaux.wins == 1 and totaux.perfect_maps == 1 and totaux.waves == 2,
		"La dernière vague et la victoire complète comptent une fois")
	service._process(0.1)
	client.confirmer()
	_verifier(stockage.reset_progress() == OK, "Nouvelle campagne")
	var neuve := Luma.new_session()
	neuve.inherit_from(suite, true)
	service.follow(neuve.achievements)
	_verifier(neuve.achievements.account_stats.totals == totaux and neuve.achievements.counters.kills == 0,
		"Historique du compte indépendant des succès locaux")
	neuve.auto_victory = true
	neuve.start(niveau, plateau)
	neuve.game.launch()
	_verifier(totaux.wins == 1 and totaux.waves == 2, "La victoire automatique ne rapporte rien")
	neuve.auto_victory = false
	neuve.start(niveau, plateau)
	neuve.game.launch()
	neuve.game.life = 1
	neuve.game._arrive(MobState.new(1, roi, 1.0, 0.0, Vector2.ZERO))
	service._process(0.1)
	_verifier(totaux.losses == 1 and client.stats.STAT_LOSSES == 1 and client.lots == 3,
		"Envoi de la défaite seule sans attendre la prochaine synchronisation")
	client.confirmer()
	_verifier(stockage.save(neuve, niveau.id) == OK and client.stats.size() == Stats.NAMES.size(),
		"Les neuf statistiques individuelles ont été renseignées")
	service.free()
	var portable := _ouvrir(client, "portable")
	var cible := Preferences.new()
	_verifier(DirAccess.copy_absolute(ProjectSettings.globalize_path(stockage._path),
		ProjectSettings.globalize_path(cible._path)) == OK, "Transfert Auto-Cloud simulé")
	var copie := Luma.new_session()
	cible.read(copie, niveau.id)
	portable.follow(copie.achievements)
	portable._process(Stats.INTERVAL)
	var historique := copie.achievements.account_stats
	_verifier(client.lots == 3 and historique.totals == totaux and niveau.id in historique.perfect_ids,
		"Le changement de machine ne cumule pas deux fois les mêmes valeurs")
	copie.start(niveau, plateau)
	copie.game.wave = copie.game.waves.size() - 1
	copie.game.launch()
	copie.game.events.killed.emit(MobState.new(1, roi, 1.0, 0.0, Vector2.ZERO))
	copie.game._end_wave()
	_verifier(historique.totals.wins == 2 and historique.totals.perfect_maps == 1,
		"Une même carte parfaite compte une seule fois après réinitialisation")
	portable.free()
	_verifier(client.stats.STAT_WINS == 2 and client.stats.STAT_KILLS == 5,
		"Envoi des derniers changements à la fermeture")
	var autre := Client.new()
	autre.compte += 1
	var second := _ouvrir(autre, "portable")
	var profil := Luma.new_session()
	Preferences.new().read(profil, niveau.id)
	second.follow(profil.achievements)
	second._process(Stats.INTERVAL)
	_verifier(autre.lots == 0 and profil.achievements.account_stats.totals.kills == 0,
		"Un autre compte ne reprend aucun compteur")
	second.free()

func _migration() -> void:
	var client := Client.new()
	client.stats.STAT_KILLS = 400
	var service := _ouvrir(client, "ancien")
	var stockage := Preferences.new()
	var fichier := ConfigFile.new()
	fichier.set_value("succes", "compteurs", {"kills": 100, "waves": 30, "max_gold": 700,
		"bosses": PackedStringArray(["roi"])})
	fichier.set_value("niveau_1", "etoiles", 3)
	fichier.set_value("niveau_2", "etoiles", 3)
	fichier.set_value("succes", "etoiles_completes", {"niveau_1": 3})
	_verifier(fichier.save(stockage._path) == OK, "Ancien profil")
	var avant := Luma.new_session()
	stockage.read(avant, "niveau_1")
	_verifier(stockage.reset_progress() == OK, "Réinitialisation directement depuis l'accueil")
	var partie := Luma.new_session()
	Preferences.new().read(partie, "niveau_1")
	service.follow(partie.achievements)
	service._process(0.1)
	var stats := partie.achievements.account_stats
	_verifier(stats.totals.kills == 400 and not client.ecritures.has("STAT_KILLS")
		and client.stats.STAT_WAVES_DEFENDED == 30 and client.stats.STAT_MAX_GOLD == 700
		and client.stats.STAT_BOSS_KILLS == 1 and client.stats.STAT_WINS == 1
		and client.stats.STAT_PERFECT_MAPS == 1 and stats.totals.gold_earned == 0,
		"Récupération des valeurs prouvées et priorité au meilleur total connu")
	client.confirmer()
	var local := Preferences.new(racine.path_join("local.cfg"))
	_verifier(local.save(partie, "niveau_1") == OK and fichier.load(local._path) == OK
		and not fichier.has_section("statistiques"), "Aucun historique de compte dans un profil local")
	local.read(partie, "niveau_1")
	_verifier(not partie.achievements.account_stats, "Un profil local ne suit aucun compteur de compte")
	service.free()

func _envois() -> void:
	var client := Client.new()
	var service := _ouvrir(client, "echecs")
	var partie := Luma.new_session()
	Preferences.new().read(partie, "niveau_1")
	service.follow(partie.achievements)
	service._process(0.1)
	var stats := partie.achievements.account_stats
	stats.increase("kills", 5)
	service._process(1.0)
	_verifier(client.lots == 0, "Pas d'envoi par élimination")
	client.refus = "STAT_KILLS"
	service._process(Stats.INTERVAL)
	_verifier(client.ecritures.size() == 1 and client.lots == 0, "Pas de lot vide après un refus")
	client.refus = ""
	client.stocker = false
	service._process(Stats.INTERVAL)
	client.stocker = true
	service._process(service.RETRY_SECONDS)
	_verifier(client.lots == 2 and client.stats.STAT_KILLS == 5, "Réessai malgré le cache Steam")
	client.confirmer(2)
	service._process(service.RETRY_SECONDS)
	service._process(service.CALLBACK_TIMEOUT)
	service._process(service.RETRY_SECONDS)
	_verifier(client.lots == 4 and client.stats.STAT_KILLS == 5, "Refus asynchrone et expiration sans cumul")
	stats.increase("kills")
	client.user_stats_stored.emit(456, 1)
	service._process(0.1)
	_verifier(client.lots == 4, "Une autre application ne valide pas le lot en vol")
	client.confirmer()
	service._process(Stats.INTERVAL)
	_verifier(client.lots == 5 and client.stats.STAT_KILLS == 6, "Conserver la progression pendant un envoi")
	client.confirmer()
	service._process(Stats.INTERVAL)
	_verifier(client.lots == 5, "Un lot confirmé ne repart pas")
	client.stats.STAT_KILLS = 50
	stats.increase("kills")
	stats.increase("gold_earned", AccountStats.LIMIT)
	stats.increase("gold_earned")
	service._process(Stats.INTERVAL)
	_verifier(client.stats.STAT_KILLS == 50 and stats.totals.kills == 50
		and client.stats.STAT_GOLD_EARNED == AccountStats.LIMIT, "Pas de régression ni de dépassement INT32")
	client.confirmer()
	service.free()

func _nettoyer(dossier: String) -> void:
	for enfant in DirAccess.get_directories_at(dossier):
		_nettoyer(dossier.path_join(enfant))
	for fichier in DirAccess.get_files_at(dossier):
		DirAccess.remove_absolute(dossier.path_join(fichier))
	DirAccess.remove_absolute(dossier)
