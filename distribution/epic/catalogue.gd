extends "res://distribution/medals.gd"
## Archive Bulk Import EOS et proposition d'XP EGS, séparée de l'archive.
## godot --script res://distribution/epic/catalogue.gd -- build/epic

const Definitions := preload("definitions.gd")
const XP := {"bronze": 5, "argent": 10, "or": 35}
const TABLES := ["stats.csv", "achievementDefinitions.csv", "achievementLocalizations.csv"]

func _initialize() -> void:
	_export.call_deferred()

func _export() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Indiquer le répertoire de sortie du catalogue Epic.")
		quit(1)
		return
	var folder := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(folder) != OK or not _tables(folder):
		push_error("Écriture ou validation des tableaux Epic impossible.")
		quit(1)
		return
	if DisplayServer.get_name() == "headless":
		print("Tableaux Epic • %d succès • relancer avec affichage pour le ZIP et les icônes" % ids.size())
		quit()
		return
	var open := await render_icons()
	var locked := await render_icons(true)
	if not _archive(folder, open, locked):
		push_error("Échec du ZIP Epic.")
		quit(1)
		return
	# La planche montre les deux états. Seuls les PNG individuels vont dans le ZIP.
	for i in ids.size():
		var rect := Rect2i(_corner(i), Vector2i.ONE * SIZE)
		var inset := locked.get_region(rect)
		inset.resize(68, 68, Image.INTERPOLATE_LANCZOS)
		open.blit_rect(inset, Rect2i(0, 0, 68, 68), rect.position + Vector2i(0, SIZE - 68))
	quit(open.save_png(folder.path_join("LUMA-Epic-apercu.png")))

func _tables(folder: String) -> bool:
	var stats := FileAccess.open(folder.path_join(TABLES[0]), FileAccess.WRITE)
	var definitions := FileAccess.open(folder.path_join(TABLES[1]), FileAccess.WRITE)
	var texts := FileAccess.open(folder.path_join(TABLES[2]), FileAccess.WRITE)
	var xp := FileAccess.open(folder.path_join("LUMA-Epic-XP.csv"), FileAccess.WRITE)
	if not stats or not definitions or not texts or not xp:
		return false
	stats.store_csv_line(["name", "aggregationType"])
	for name_id in Definitions.STATS.values():
		stats.store_csv_line([name_id, "MAX"])
	definitions.store_csv_line(["name", "hidden", "statThresholds"])
	texts.store_csv_line(["name", "locale", "lockedTitle", "lockedDescription", "unlockedTitle",
		"unlockedDescription", "flavorText", "lockedIcon", "unlockedIcon"])
	xp.store_csv_line(["name", "title", "XP"])
	var seen := {}
	var total := 0
	for id in ids:
		var name_id := Definitions.achievement_id(id)
		var entry: Dictionary = Achievements.CATALOG[id]
		if seen.has(name_id) or entry.name.length() > 256 or entry.desc.length() > 256:
			return false
		seen[name_id] = true
		definitions.store_csv_line([name_id, "TRUE" if entry.hidden else "FALSE", ""])
		for locale in ["", "fr"]:
			texts.store_csv_line([name_id, locale, "Succès secret" if entry.hidden else entry.name,
				"À découvrir en jouant." if entry.hidden else entry.desc, entry.name, entry.desc, "",
				name_id + "Locked.png", name_id + ".png"])
		var points: int = 125 if id == "etoiles_90" else XP[entry.tier]
		total += points
		xp.store_csv_line([name_id, entry.name, str(points)])
	for file in [stats, definitions, texts, xp]:
		if file.get_error() != OK:
			return false
	return total == 1000

func _archive(folder: String, open: Image, locked: Image) -> bool:
	var zip := ZIPPacker.new()
	if zip.open(folder.path_join("LUMA-Epic.zip")) != OK:
		return false
	for name_id in TABLES:
		if not _add(zip, name_id, FileAccess.get_file_as_bytes(folder.path_join(name_id))):
			return false
	for i in ids.size():
		var name_id := Definitions.achievement_id(ids[i])
		var rect := Rect2i(_corner(i), Vector2i.ONE * SIZE)
		for state in [open, locked]:
			var png: PackedByteArray = state.get_region(rect).save_png_to_buffer()
			var suffix := ".png" if state == open else "Locked.png"
			if png.size() > 256 * 1024 or not _add(zip, name_id + suffix, png):
				return false
	return zip.close() == OK

func _add(zip: ZIPPacker, name_id: String, bytes: PackedByteArray) -> bool:
	return not bytes.is_empty() and zip.start_file(name_id) == OK and zip.write_file(bytes) == OK \
		and zip.close_file() == OK
