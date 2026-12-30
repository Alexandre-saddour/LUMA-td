extends RefCounted
## Steam Auto-Cloud synchronise uniquement <SteamID64>/citadelle.cfg, avant le
## lancement et après la fermeture. Le client gère ses conflits et le mode hors
## ligne. Même avec le Cloud désactivé, le joueur conserve le même fichier.

static func select_account(steam_id: int, base := "user://") -> void:
	Preferences.account_directory = ""
	if steam_id <= 0:
		return
	var directory := base.path_join(str(steam_id))
	# Ne jamais basculer sur la partie d'un autre joueur en cas d'erreur disque.
	Preferences.account_directory = directory
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK:
		push_warning("Impossible de créer le dossier de sauvegarde du compte Steam.")
		return
	# Le joueur peut déposer une copie dans ce dossier pour récupérer un ancien
	# profil. Ne jamais collecter automatiquement la sauvegarde d'un autre magasin.
	var source := directory.path_join("import.cfg")
	var archive := directory.path_join("importe.cfg")
	if not FileAccess.file_exists(source) or FileAccess.file_exists(archive):
		return
	var result := Preferences.new().import_progress(source)
	if result == OK:
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(source), ProjectSettings.globalize_path(archive)) != OK:
			push_warning("Profil importé, mais la copie locale n’a pas pu être renommée.")
	elif result != ERR_ALREADY_EXISTS:
		push_warning("Impossible d’importer la sauvegarde locale (%s)." % error_string(result))
