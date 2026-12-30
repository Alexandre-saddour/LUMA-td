extends "res://distribution/medals.gd"
## Prépare les fichiers de l'onglet Bulk Import/Export, hors des builds du jeu.
## godot --script res://distribution/steam/catalogue.gd -- build/steamworks [AppID]

func _initialize() -> void:
	_export.call_deferred()

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or (args.size() > 1 and (not args[1].is_valid_int() or args[1].to_int() <= 0)):
		push_error("Indiquer le répertoire de sortie et éventuellement l'AppID.")
		quit(1)
		return
	var folder := ProjectSettings.globalize_path(args[0])
	var prefix := args[1] if args.size() > 1 else "LUMA"
	if DirAccess.make_dir_recursive_absolute(folder) != OK or not _tables(folder, prefix):
		push_error("Écriture du catalogue impossible.")
		quit(1)
		return
	if DisplayServer.get_name() == "headless":
		print("Deux CSV • %d succès • relancer avec affichage pour les icônes" % ids.size())
		quit()
		return
	var sheet := await render_icons()
	for i in ids.size():
		var icon := sheet.get_region(Rect2i(_corner(i), Vector2i.ONE * SIZE))
		if icon.save_png(folder.path_join(ids[i] + "_ACHIEVED.png")) != OK:
			push_error("Échec de l'icône " + ids[i])
			quit(1)
			return
	# Planche de contrôle à côté du répertoire réservé à l'import.
	quit(sheet.save_png(folder.trim_suffix("/") + "-apercu.png"))

func _tables(folder: String, prefix: String) -> bool:
	var definitions := FileAccess.open(folder.path_join(prefix + "-achievements-definitions.csv"), FileAccess.WRITE)
	var texts := FileAccess.open(folder.path_join(prefix + "-achievements-localization.csv"), FileAccess.WRITE)
	if not definitions or not texts:
		return false
	definitions.store_csv_line(["api_name", "setid", "permission", "spoiler", "archived",
		"progress_stat_name", "progress_stat_min", "progress_stat_max"])
	texts.store_csv_line(["api_name", "field", "french"])
	for id in ids:
		var entry: Dictionary = Achievements.CATALOG[id]
		definitions.store_csv_line([id, "", "Client", str(entry.hidden), "false", "", "", ""])
		texts.store_csv_line([id, "name", entry.name])
		texts.store_csv_line([id, "description", entry.desc])
	return definitions.get_error() == OK and texts.get_error() == OK
