extends SceneTree
## Vérifie le contrat GodotSteam sans client, compte ni accès au profil du joueur.

const SteamStore := preload("res://distribution/steam/achievements.gd")
const JARDIN := preload("res://scenes/niveau_01.tscn")

class Client:
	signal user_stats_stored(game_id: int, result: int)
	signal overlay_toggled(active: bool, user_initiated: bool, app_id: int)
	const POSITION_BOTTOM_LEFT := 2
	var coin := -1
	var marge := Vector2i.ZERO
	var disponible := true
	var connu := true
	var accepter := true
	var stocker := true
	var cache := {}
	var envois: Array[String] = []
	var lots := 0
	var rappels := 0
	var ferme := false

	func steamInitEx(app_id: int, embed: bool) -> Dictionary:
		return {"status": 0 if disponible and app_id == 0 and not embed else 2}

	func getAppID() -> int:
		return 123

	func getSteamID() -> int:
		return 0

	func setOverlayNotificationPosition(position: int) -> void:
		coin = position

	func setOverlayNotificationInset(horizontal: int, vertical: int) -> void:
		marge = Vector2i(horizontal, vertical)

	func getAchievement(id: String) -> Dictionary:
		return {"ret": connu, "achieved": cache.has(id)}

	func setAchievement(id: String) -> bool:
		envois.append(id)
		if accepter:
			cache[id] = true
		return accepter

	func storeStats() -> bool:
		lots += 1
		return stocker

	func run_callbacks() -> void:
		rappels += 1

	func steamShutdown() -> void:
		ferme = true

var erreurs := 0

func _verifier(ok: bool, message: String) -> void:
	if not ok:
		erreurs += 1
		push_error(message)

func _initialize() -> void:
	_tester.call_deferred()

func _tester() -> void:
	_verifier(not root.has_node("PlatformAchievements"), "Pas de service dans le projet standard")
	_profil()
	_echecs()
	_catalogue()
	print("Succès plateformes • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _profil() -> void:
	var store := SteamStore.new()
	store.name = "PlatformAchievements"
	root.add_child(store)
	_verifier(not store.is_processing(), "Le service reste inerte sans la balise Steam")
	var client := Client.new()
	client.cache.sans_faute = true
	_verifier(store._start(client), "Initialisation du client de test")

	# Le niveau doit rattraper les succès restaurés sans signal et ignorer les clés inconnues.
	var chemin := "user://plateformes_%d.cfg" % OS.get_process_id()
	var config := ConfigFile.new()
	config.set_value("succes", "debloques", {"premiere_victoire": 1, "sans_faute": 2, "inconnu": 3})
	_verifier(config.save(chemin) == OK, "Profil temporaire")
	var jeu := JARDIN.instantiate()
	jeu._storage = Preferences.new(chemin)
	root.add_child(jeu)
	var session: GameSession = jeu.session
	_verifier(client.lots == 0, "Aucun appel réseau dans la simulation")
	session.achievements._unlock("sans_vente")
	store._process(0.1)
	_verifier(client.envois == ["premiere_victoire", "sans_vente"] and client.lots == 1,
		"Rattrapage et déblocage direct groupés, sans doublon du compte")
	var suivante := Luma.new_session()
	suivante.inherit_from(session)
	store.follow(suivante.achievements)
	suivante.achievements._unlock("sur_le_fil")
	client.user_stats_stored.emit(456, 1)
	store._process(0.1)
	_verifier(client.lots == 1, "Une autre application ne confirme pas notre lot")
	client.user_stats_stored.emit(123, 1)
	store._process(0.1)
	_verifier(client.envois.size() == 3 and client.envois.back() == "sur_le_fil" and client.lots == 2,
		"Changement de carte et déblocage pendant un envoi")
	client.user_stats_stored.emit(123, 1)
	var nouvelle := Luma.new_session()
	nouvelle.inherit_from(suivante, true)
	store.follow(nouvelle.achievements)
	suivante.achievements._unlock("boss_roi")
	nouvelle.achievements._unlock("sans_vente")
	store._process(0.1)
	_verifier(client.lots == 2 and client.cache.size() == 4 and nouvelle.achievements.unlocked_count() == 1,
		"Nouvelle partie indépendante, ancien profil débranché, succès Steam préservés")
	nouvelle.achievements._unlock("boss_floe")
	jeu.free()
	store.free()
	_verifier(client.ferme and client.lots == 3 and client.envois.back() == "boss_floe",
		"Dernier envoi et arrêt du client")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin))

func _echecs() -> void:
	var client := Client.new()
	var store := SteamStore.new()
	var source := Luma.new_session().achievements
	client.disponible = false
	_verifier(not store._start(client), "Client indisponible")
	store.follow(source)
	source._unlock("premiere_victoire")
	_verifier(client.lots == 0 and source.is_unlocked("premiere_victoire"), "Succès local hors ligne")
	store.free()
	store = SteamStore.new()
	client.disponible = true
	store._start(client)
	store.follow(source)
	client.connu = false
	store._process(0.1)
	_verifier(client.envois.is_empty(), "Ne pas écrire si la lecture échoue")
	client.connu = true
	client.accepter = false
	store._process(store.RETRY_SECONDS)
	_verifier(client.envois.size() == 1 and client.lots == 0, "Échec de setAchievement")
	client.accepter = true
	client.stocker = false
	store._process(store.RETRY_SECONDS)
	store._process(1.0)
	_verifier(client.lots == 1 and client.rappels == 4, "Temporisation après échec de storeStats")
	client.stocker = true
	store._process(store.RETRY_SECONDS)
	_verifier(client.lots == 2, "Réessai malgré la mise à jour du cache Steam")
	client.user_stats_stored.emit(123, 2)
	store._process(store.RETRY_SECONDS)
	_verifier(client.lots == 3, "Réessai après refus asynchrone")
	store._process(store.CALLBACK_TIMEOUT)
	store._process(store.RETRY_SECONDS)
	_verifier(client.lots == 4, "Réessai en l'absence de réponse")
	client.user_stats_stored.emit(123, 1)
	store._process(store.RETRY_SECONDS)
	_verifier(client.lots == 4, "Lot confirmé une seule fois")
	store.free()

func _catalogue() -> void:
	var client := Client.new()
	var store := SteamStore.new()
	store._start(client)
	var source := Luma.new_session().achievements
	store.follow(source)
	for id in Achievements.CATALOG:
		source._unlock(id)
	store.unlock("inconnu")
	store._process(0.1)
	_verifier(client.envois == Achievements.CATALOG.keys() and client.lots == 1,
		"Tous les API Names correspondent exactement au catalogue")
	store.free()
