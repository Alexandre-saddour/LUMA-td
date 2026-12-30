extends SceneTree
## Deux machines, deux comptes. Seul le fichier inclus par la règle Auto-Cloud
## passe d'une machine à l'autre. Aucun accès au profil réel ni au client Steam.

const Cloud := preload("res://distribution/steam/cloud.gd")
const OPALE := preload("res://scenes/niveau_02.tscn")
const ACCUEIL := preload("res://scenes/accueil.tscn")
const COMPTE := 1 << 54 # Deux identifiants fictifs consécutifs, au-delà de la précision d'un float.
var racine := "user://profils_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _ouvrir(machine: String, compte := COMPTE) -> Preferences:
	Cloud.select_account(compte, racine.path_join(machine))
	var stockage := Preferences.new()
	_verifier(stockage._path == "%s/%s/%d/citadelle.cfg" % [racine, machine, compte],
		"Chemin du compte conforme à la règle Steamworks")
	return stockage

func _transferer(depart: Preferences, arrivee: Preferences) -> void:
	var source := ProjectSettings.globalize_path(depart._path)
	var cible := ProjectSettings.globalize_path(arrivee._path)
	_verifier(DirAccess.copy_absolute(source, cible) == OK, "Copie entre deux machines")

func _tester() -> void:
	_verifier(Preferences.new()._path == Preferences.PROFILE, "Profil par défaut de la version standard")
	var source := _ouvrir("pc")
	var opale := OPALE.instantiate()
	var niveau: LevelDefinition = opale.level
	var plateau: BoardLayout = opale.carte.layout()
	opale.free()
	var partie := Luma.new_session()
	partie.profile.wallet = GoldWallet.new(2000)
	partie.profile.prologue = "complete"
	partie.city.restore(PackedStringArray(["port-1"]))
	partie.collection.restore(PackedStringArray(["luciole_A"]), PackedStringArray(["luciole_A"]))
	partie.profile.record_stars(niveau.id, 3, true)
	partie.achievements._unlock("premiere_victoire")
	partie.fullscreen = true
	partie.skip_story = true
	partie.mode_affichage = "eco"
	partie.set_sound_volume(0.25)
	partie.start(niveau, plateau)
	_verifier(partie.game.build(1, "luciole"), "Construction avant synchronisation")
	partie.launch()
	partie.advance(0.5)
	_verifier(source.save(partie, niveau.id) == OK, "Sauvegarde en pleine vague")
	var profil := ConfigFile.new()
	_verifier(profil.load(source._path) == OK and not profil.has_section("audio")
		and not profil.has_section("parametres") and not FileAccess.file_exists(source._path + ".tmp"),
		"Le fichier de progression ne contient aucun réglage local")
	var second := _ouvrir("pc", COMPTE + 1)
	_verifier(not second.has_progress() and second.active_run().is_empty(), "Deuxième compte indépendant")
	_verifier(second.reset_progress() == OK and source.has_progress(), "Aucun effacement du premier compte")
	var cible := _ouvrir("portable")
	var local := Luma.new_session()
	local.set_sound_volume(0.75)
	_verifier(cible.save_settings(local) == OK and not FileAccess.file_exists(cible._path),
		"Les réglages seuls ne publient pas une partie vide")
	_transferer(source, cible)
	var accueil := ACCUEIL.instantiate()
	root.add_child(accueil)
	_verifier(not accueil.continuer.disabled and accueil.stockage.active_run().number == 2,
		"Continuer disponible dès le premier affichage")
	accueil.free()
	var reprise := Luma.new_session()
	cible.read(reprise, niveau.id)
	_verifier(not reprise.fullscreen and not reprise.skip_story and reprise.mode_affichage == "auto"
		and is_equal_approx(reprise.sound_volume, 0.75), "Réglages propres au portable")
	_verifier(reprise.services_unlocked and reprise.best == 3 and reprise.achievements.is_unlocked("premiere_victoire"),
		"Progression, records et succès restaurés")
	_verifier("port-1" in reprise.city.built and "luciole_A" in reprise.collection.equipped,
		"Ville et apparences équipées restaurées")
	_verifier(cible.resume(reprise, niveau, plateau, cible.active_run()) and reprise.game.state == "wave"
		and reprise.game.towers[1] != null and reprise.game.gold == partie.game.gold
		and is_equal_approx(reprise.game.time, partie.game.time), "Reprise de la même vague et du même portefeuille")
	var avant := FileAccess.get_sha256(cible._path)
	reprise.fullscreen = true
	_verifier(cible.save_settings(reprise) == OK and avant == FileAccess.get_sha256(cible._path),
		"Modifier le plein écran laisse intacte la progression synchronisée")
	_importer(partie, niveau.id)
	_verifier(cible.reset_progress() == OK, "Nouvelle partie")
	_transferer(cible, source)
	var neuf := Luma.new_session()
	_ouvrir("pc").read(neuf, neuf.campaign.level_ids[1])
	_verifier(source.active_run().is_empty() and source.records().is_empty() and not neuf.services_unlocked
		and neuf.achievements.unlocked_count() == 0 and neuf.wallet.balance == 0, "Effacement propagé")
	_verifier(neuf.fullscreen and neuf.skip_story and neuf.mode_affichage == "eco"
		and is_equal_approx(neuf.sound_volume, 0.25), "Les réglages du PC survivent à la nouvelle partie")
	Cloud.select_account(0)
	_verifier(Preferences.new()._path == Preferences.PROFILE, "Sans identité, aucun accès au dernier compte")
	_nettoyer(ProjectSettings.globalize_path(racine))
	print("Sauvegardes plateformes • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))

func _importer(partie: GameSession, id: String) -> void:
	var compte := _ouvrir("migration")
	var copie := Preferences.account_directory.path_join("import.cfg")
	var ancien := Preferences.new(copie)
	_verifier(ancien.save(partie, id) == OK and not compte.has_progress(), "Un profil explicite reste local")
	compte = _ouvrir("migration")
	var fichier := ConfigFile.new()
	_verifier(fichier.load(compte._path) == OK and not fichier.has_section("parametres")
		and not fichier.has_section("audio") and compte.active_run().id == id, "Import de la progression seule")
	_verifier(compte.reset_progress() == OK and ancien.save(partie, id) == OK, "Copie plus ancienne")
	_verifier(compte.import_progress(copie) == ERR_ALREADY_EXISTS, "Une sauvegarde reçue a priorité sur la copie")
	_verifier(_ouvrir("migration").active_run().is_empty(), "Pas de résurrection après une nouvelle partie")

func _nettoyer(dossier: String) -> void:
	for enfant in DirAccess.get_directories_at(dossier):
		_nettoyer(dossier.path_join(enfant))
	for fichier in DirAccess.get_files_at(dossier):
		DirAccess.remove_absolute(dossier.path_join(fichier))
	DirAccess.remove_absolute(dossier)
