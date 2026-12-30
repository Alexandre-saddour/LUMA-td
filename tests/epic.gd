extends SceneTree
## Le SDK reste hors du projet de travail. Le faux client reproduit les
## opérations asynchrones du joueur connecté, y compris les réponses tardives.

const Store := preload("res://distribution/epic/achievements.gd")
const Launcher := preload("res://distribution/epic/launcher.gd")
const Definitions := preload("res://distribution/epic/definitions.gd")
const OPALE := preload("res://scenes/niveau_02.tscn")
const COMPTE := "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"

class Client:
	signal overlay_changed(exclusive: bool)
	signal disconnected
	signal retour

	var disponible := false
	var ferme := false
	var acquis := {}
	var totaux := {}
	var succes: Array[PackedStringArray] = []
	var envois: Array[Dictionary] = []
	var lecture := true
	var ecriture := true
	var attendre := false
	var appels := 0

	func start(_config: Dictionary, account: String, _code: String) -> bool:
		return account.length() == 32

	func stop() -> void:
		ferme = true

	func online() -> bool:
		return disponible

	func tick(_delta: float) -> void:
		appels += 1

	func achievements() -> Dictionary:
		return {"owned": acquis.duplicate()} if lecture else {}

	func unlock(ids: PackedStringArray) -> bool:
		succes.append(ids)
		if attendre:
			await retour
		if ecriture:
			for id in ids:
				acquis[id] = true
		return ecriture

	func stats() -> Dictionary:
		return {"values": totaux.duplicate()} if lecture else {}

	func ingest(values: Dictionary) -> bool:
		envois.append(values)
		if attendre:
			await retour
		if ecriture:
			for id in values:
				totaux[id] = maxi(totaux.get(id, 0), values[id])
		return ecriture

var erreurs := 0
var racine := "user://epic_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _ouvrir(client: Client, machine: String) -> Store:
	var service := Store.new()
	service.name = "PlatformAchievements"
	root.add_child(service)
	_verifier(not service.is_processing(), "Le projet de travail reste indépendant du SDK")
	Preferences.select_account(COMPTE, racine.path_join(machine))
	_verifier(service._start(client, {}, COMPTE, ""), "Client de test")
	return service

func _tester() -> void:
	_lanceur()
	_partie()
	_reessais()
	_catalogue()
	Preferences.select_account("")
	_nettoyer(ProjectSettings.globalize_path(racine))
	print("Epic • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _lanceur() -> void:
	var args := PackedStringArray(["-EpicUserId=" + COMPTE.to_upper(), "-AUTH_TYPE=exchangecode",
		'-AUTH_PASSWORD="valeur=test"', "-epicusername=Joueur"])
	var joueur := Launcher.arguments(args)
	_verifier(joueur.id == COMPTE and joueur.code == "valeur=test", "Paramètres Epic et guillemets")
	_verifier(Launcher.arguments(PackedStringArray(["-epicuserid=" + COMPTE])).code.is_empty(),
		"Identité hors ligne utilisable sans authentification réseau")
	args.append("-epicuserid=" + COMPTE)
	_verifier(Launcher.arguments(args).is_empty(), "Deux identités ambiguës")
	for id in ["", "0".repeat(32), "X".repeat(32), "../" + "0".repeat(29), "+1".repeat(16)]:
		_verifier(Launcher.arguments(PackedStringArray(["-epicuserid=" + id])).is_empty(), "Identité invalide")
	Preferences.select_account("../interdit", racine)
	_verifier(Preferences.account_directory.is_empty() and not Preferences.new()._account_stats,
		"Un argument ne peut pas sortir du dossier Epic")

func _partie() -> void:
	var client := Client.new()
	client.totaux = {"enemiesDefeated": 50, "maxGold": 400, "perfectMaps": 2}
	client.acquis.bossRoi = true
	var service := _ouvrir(client, "pc")
	var jeu := OPALE.instantiate()
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	var session: GameSession = jeu.session
	var stockage: Preferences = jeu._storage
	var stats := session.achievements.account_stats
	_verifier(stockage._path == racine + "/pc/" + COMPTE + "/citadelle.cfg", "Dossier Cloud du compte")
	session.wallet.balance = 250
	session.game.build(0, "luciole")
	session.launch()
	jeu._on_focus_entered()
	jeu._process(0.1)
	var temps := session.game.time
	client.overlay_changed.emit(true)
	jeu._process(0.1)
	_verifier(session.modal == "pause" and session.game.time == temps, "Pause pendant la capture des commandes")
	client.overlay_changed.emit(false)
	_verifier(session.modal.is_empty(), "Reprise de la vague au retour de l'overlay")
	session.menu("pause")
	client.overlay_changed.emit(true)
	client.overlay_changed.emit(false)
	_verifier(session.modal == "pause", "Préservation d'une pause manuelle")
	session.back()
	session.achievements._unlock("boss_roi")
	session.achievements._unlock("boss_floe")
	stats.increase("kills", 3)
	stats.keep_best("max_gold", 200)
	stats.perfect("niveau_1")
	service._process(0.1)
	_verifier(client.appels == 1 and client.succes.is_empty() and client.envois.is_empty(),
		"Aucun envoi avant la connexion")
	client.disponible = true
	service._process(0.1)
	_verifier(client.succes.size() == 1 and client.succes[0] == PackedStringArray(["bossFloe"]),
		"Rattrapage limité aux succès manquants")
	_verifier(client.totaux.enemiesDefeated == 53 and client.totaux.towersBuilt == 1
		and stats.totals.max_gold == 400 and stats.totals.perfect_maps == 2,
		"Jeu pendant la connexion, totaux cumulés et maxima distincts")
	stats.increase("kills")
	service._process(1.0)
	_verifier(client.envois.size() == 1, "Pas d'envoi après chaque élimination")
	stats.increase("losses")
	service._process(0.1)
	_verifier(client.envois.size() == 2 and client.envois.back() == {"enemiesDefeated": 54, "gamesLost": 1},
		"Envoi des seules modifications en fin de partie")
	_verifier(stockage.save(session, jeu.level.id) == OK, "Sauvegarde du compte")
	jeu.free()
	service.free()
	_verifier(client.ferme, "Arrêt et déconnexion du SDK")
	var second := _ouvrir(client, "mac")
	var cible := Preferences.new()
	_verifier(DirAccess.copy_absolute(ProjectSettings.globalize_path(stockage._path),
		ProjectSettings.globalize_path(cible._path)) == OK, "Copie du seul fichier Cloud")
	var reprise := Luma.new_session()
	cible.read(reprise, "niveau_2")
	second.follow(reprise.achievements)
	second._process(0.1)
	_verifier(reprise.achievements.account_stats.totals.kills == 54 and client.succes.size() == 1
		and client.envois.size() == 2, "Reprise sur une autre machine sans double comptage")
	_verifier(cible.reset_progress() == OK, "Nouvelle campagne")
	var neuve := Luma.new_session()
	Preferences.new().read(neuve, "niveau_1")
	second.follow(neuve.achievements)
	neuve.achievements._unlock("boss_roi")
	second._process(0.1)
	_verifier(neuve.achievements.counters.kills == 0 and neuve.achievements.account_stats.totals.kills == 54
		and client.succes.size() == 1, "Succès du compte et totaux préservés après réinitialisation")
	second.free()
	Preferences.select_account("b".repeat(32), racine.path_join("mac"))
	var autre := Luma.new_session()
	Preferences.new().read(autre, "niveau_1")
	_verifier(autre.achievements.account_stats.totals.kills == 0, "Second compte indépendant")

func _reessais() -> void:
	var client := Client.new()
	var service := _ouvrir(client, "reessais")
	var partie := Luma.new_session()
	Preferences.new().read(partie, "niveau_1")
	service.follow(partie.achievements)
	var stats := partie.achievements.account_stats
	stats.increase("kills", 7)
	partie.achievements._unlock("premiere_victoire")
	client.disponible = true
	client.lecture = false
	service._process(0.1)
	_verifier(client.succes.is_empty() and client.envois.is_empty(), "Attendre la lecture du compte")
	client.lecture = true
	client.ecriture = false
	service._process(Store.RETRY)
	service._process(0.1)
	_verifier(client.succes.size() == 1 and client.envois.size() == 1, "Refus temporisé")
	client.ecriture = true
	client.attendre = true
	service._process(Store.RETRY)
	partie.achievements._unlock("sans_vente")
	stats.increase("kills", 3)
	service._process(0.1)
	_verifier(client.envois.size() == 2 and client.succes.size() == 2, "Aucun lot concurrent")
	client.attendre = false
	client.retour.emit()
	service._process(0.1)
	_verifier(client.succes.back() == PackedStringArray(["sansVente"]) and client.totaux.enemiesDefeated == 10,
		"Les nouveaux événements survivent à la confirmation du lot précédent")
	client.attendre = true
	stats.increase("wins")
	service._process(0.1)
	service._process(Store.TIMEOUT)
	client.attendre = false
	client.retour.emit()
	service._process(Store.RETRY)
	_verifier(client.envois.size() == 5 and client.totaux.gamesWon == 1, "Réponse tardive puis réessai idempotent")
	client.disponible = false
	client.disconnected.emit()
	stats.increase("kills", 2)
	service._process(Store.INTERVAL)
	client.totaux.enemiesDefeated = 20
	client.disponible = true
	service._process(Store.INTERVAL)
	_verifier(client.totaux.enemiesDefeated == 22, "Rattrapage du compte à la reconnexion")
	stats.increase("kills")
	partie.achievements._unlock("boss_sirocco")
	service.free()
	_verifier(client.totaux.enemiesDefeated == 23 and client.acquis.has("bossSirocco"),
		"Derniers envois à la fermeture")

func _catalogue() -> void:
	var client := Client.new()
	var service := _ouvrir(client, "catalogue")
	var partie := Luma.new_session()
	Preferences.new().read(partie, "niveau_1")
	service.follow(partie.achievements)
	for id in Achievements.CATALOG:
		partie.achievements._unlock(id)
	service.unlock("inconnu")
	var stats := partie.achievements.account_stats
	for key in stats.totals:
		stats.keep_best(key, 1)
	client.disponible = true
	service._process(0.1)
	_verifier(client.acquis.size() == 72 and client.totaux.size() == 9
		and client.totaux.keys() == Definitions.STATS.values(), "Catalogue complet et identifiants uniques")
	service.free()

func _nettoyer(dossier: String) -> void:
	for enfant in DirAccess.get_directories_at(dossier):
		_nettoyer(dossier.path_join(enfant))
	for fichier in DirAccess.get_files_at(dossier):
		DirAccess.remove_absolute(dossier.path_join(fichier))
	DirAccess.remove_absolute(dossier)
