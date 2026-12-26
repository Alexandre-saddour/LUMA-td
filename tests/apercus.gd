extends SceneTree
## Les aperçus ne doivent ouvrir aucune destination ni imposer d'attente.
## Contrôler le contenu du paquet et le repli sans modifier le projet.
const LEVEL := preload("res://scenes/niveau_01.tscn")
const Cache := preload("res://scripts/presentation/hud/preview_cache.gd")
var errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(valid: bool, message: String) -> void:
	if not valid:
		errors += 1
		push_error(message)

func _archive(destinations: Dictionary) -> void:
	var cache := Cache.new()
	var path := "user://apercus_%d.bin" % OS.get_process_id()
	cache.open(path)
	_check(cache.entry(1, destinations[1]).is_empty(), "Paquet absent")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer("LMA0".to_ascii_buffer())
	file.store_64(16)
	file.store_32(0)
	file.close()
	cache.open(path)
	_check(cache.entry(1, destinations[1]).is_empty(), "Ancien format d'archive")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	cache.open()
	_check(cache._entries.size() == 30, "Trente cartes préparées")
	_check(cache.entry(4, destinations[5]).is_empty(), "Scène remplacée")
	for number in destinations:
		var row := cache.entry(number, destinations[number])
		_check(not row.is_empty(), "Aperçu actuel • %d" % number)
		if row.is_empty():
			continue
		var game = load(destinations[number]).instantiate()
		var board: BoardLayout = game.carte.layout()
		_check(row.level == game.level.resource_path and row.map == game.carte.scene_file_path and row.id == game.level.id,
			"Niveau de l'aperçu • %d" % number)
		_check(row.count == board.slots.size() and row.starters == board.starters and row.wrecks == board.wrecks,
			"Socles libres, occupés et cassés • %d" % number)
		_check(row.slot == game.carte.slot_texture.resource_path, "Texture du biome • %d" % number)
		_check(row.variants.keys() == SkinCollection.VARIANTS.serre, "Les quatre serres • %d" % number)
		game.free()

func _run() -> void:
	var level := LEVEL.instantiate()
	level.preferences = false
	var session: GameSession = level.session
	session.profile.prologue = "complete"
	session.sound = false
	session.skip_story = true
	_archive(level.destinations)
	root.add_child(level)
	level.set_process(false)
	var atlas: MapAtlas = level.hud.atlas
	session.menu("atlas")
	level.actualiser(0.0)
	_check(atlas.current.preview is ImageTexture and atlas.current.view == null, "Sélection sans scène supplémentaire")
	_check(atlas.picture_rect(1).has_area(), "Rectangle de transition conservé")
	level._preparer_voisines()
	_check(atlas.pages[3] and not atlas.pages[3].card.visible, "Voisine prête hors champ")
	atlas.select_number(2)
	_check(atlas.current.wrecks.values() == ["comete"], "Comète à réparer")
	session.collection.unlock_all()
	var first := atlas.current.preview
	session.collection.toggle("serre_canopee")
	session.skins_changed.emit()
	_check(atlas.current.greenhouse == level.carte.skin.outfits.serre_canopee and atlas.current.preview != first,
		"Mise à jour de la serre")
	atlas.select_number(1)
	session.back()
	_check(atlas.pages.count(null) == 27 and not atlas.pages[3], "Éviction des voisines à la fermeture")
	session.menu("atlas")
	_check(atlas.current.preview and atlas.picture_rect(1).has_area(), "Réouverture avec sélection et aperçu")
	atlas._cache._entries[10].source[level.destinations[10]] = "périmé"
	atlas.select_number(10)
	_check(atlas.current.view != null and atlas.current.book.level.number == 10, "Repli si la scène a changé")
	atlas._cache._entries[13].base[1] ^= 1
	atlas.select_number(13)
	_check(atlas.current.view != null and atlas.current.preview, "Repli si un bloc est endommagé")
	atlas._cache.open("user://inexistant.bin")
	atlas.select_number(17)
	_check(atlas.current.view != null and atlas.current.book.level.number == 17, "Repli sans fichier")
	_check(not atlas._areas.has("visit") and not session.can_visit_map_number(17), "Carte verrouillée malgré l'image")
	session.request_level(17)
	_check(session.modal == "atlas" and session.pending_level == 0, "Aucune visite non autorisée")
	var destination = level._destination
	_check(not destination.en_cours and not destination.scene, "Aucun chargement du niveau interdit")
	session.profile.record_visit(atlas.current.book.level.id)
	atlas.refresh_record()
	_check(atlas._areas.has("visit") and session.can_visit_map_number(17), "Accès rétabli par le profil")
	session.request_level(17)
	_check(session.modal == "switch" and session.pending_level == 17, "Confirmation avec la vue de repli")
	_check(destination.chemin == level.destinations[17], "Préparation du niveau choisi")
	session.back()
	_check(session.modal == "atlas" and atlas.map_index == 16, "Annulation sans perdre la fiche")
	_check(destination.chemin.is_empty() and not destination.scene, "Abandon de la destination")
	atlas.select_number(2)
	session.profile.record_visit(atlas.current.book.level.id)
	session.request_level(2)
	var deadline := Time.get_ticks_msec() + 5000
	while destination.en_cours and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(destination.scene and destination.scene.resource_path == level.destinations[2], "Seul le nouveau choix est conservé")
	session.back()
	_check(not destination.scene, "Libération de la scène prête après annulation")
	session.request_level(17)
	await process_frame
	level.free()
	deadline = Time.get_ticks_msec() + 5000
	while destination.en_cours and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(not destination.en_cours and not destination.scene, "Sortie pendant la préparation")
	await process_frame
	# Il n'y aura aucune autre trame pour libérer cette dernière requête.
	level = LEVEL.instantiate()
	level.preferences = false
	session = level.session
	session.profile.prologue = "complete"
	session.sound = false
	session.skip_story = true
	session.profile.record_visit(session.campaign.level_ids[24])
	root.add_child(level)
	session.menu("atlas")
	level.hud.atlas.select_number(24)
	session.request_level(24)
	_check(level._destination.chemin == level.destinations[24], "Fermeture de l'application pendant une visite")
	level.free()
	print("Aperçus • %d erreur(s)" % errors)
	quit(int(errors > 0))
