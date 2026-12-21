extends SceneTree
## L'atlas s'ouvre en cours de vague, avec les records d'un profil temporaire.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const BIOMES := [
	"Lune de nacre", "Nuit des lucioles", "Désert solaire",
	"Banquise céleste", "Jardins du couchant", "Citadelle de l’éclipse",
]
# Les enregistrements des 18 premiers terrains doivent rester associés aux mêmes cartes.
const RECORDS := [
	"1", "2", "3", "huit", "croissant",
	"4", "5", "6", "farandole", "chene",
	"7", "8", "9", "sablier", "eclair",
	"10", "11", "12", "cristaux", "fissure",
	"13", "14", "15", "coeur", "lotus",
	"16", "17", "herse", "sceau", "18",
]
const RENCONTRES := [
	["pom", "filou", "carapace", "sautille", "roi"],
	["meduse", "vifollet", "moussu", "lampion", "mycelios"],
	["galeo", "figue", "chapardeur", "sablot", "sirocco"],
	["perline", "moumoute", "glissou", "boreole", "floe"],
	["ruchou", "carillon", "duolys", "transporteur", "azalee"],
	["noctin", "frisson", "fourgon", "aimantin", "umbro"],
]
var erreurs := 0
var fichier := "user://atlas_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int, maj := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.shift_pressed = maj
	event.pressed = true
	root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _clic(x: int, y: int, tactile := false) -> void:
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = Vector2(x, y)
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _cartes(atlas: MapAtlas) -> void:
	_verifier(atlas.pages.size() == 30, "Les 30 niveaux")
	for i in atlas.pages.size():
		atlas.select_map(i)
		var page := atlas.current
		var livre := page.book
		_verifier(livre.level.number == i + 1 and page.preview != null, "Ordre et aperçu des cartes")
		_verifier(page.view.slot_texture.resource_path.get_base_dir() == MapAtlas.PLANETS[i / 5].resource_path.get_base_dir(), "Socle du biome • " + livre.level.title)
		_verifier(livre.level.biome == BIOMES[i / 5], "Cinq cartes par biome")
		_verifier(livre.level.id == "niveau_" + RECORDS[i] and page.stars == 3 - i % 4, "Record de chaque carte")
		_verifier(atlas._session.can_visit_map_number(i + 1) and atlas._areas.has("visit"), "Carte accessible grâce à son ancien record")
		var maximum := 0
		var noms := []
		for fiche in livre.entries:
			noms.append(fiche.species.id)
			maximum += fiche.total * fiche.species.loot
			_verifier(page.theme.creatures[fiche.species.id].right != null and not fiche.species.guide.is_empty(), "Portrait et conseil")
			_verifier(fiche.counts.size() == [8, 8, 12, 12, 15][i % 5], "Effectifs de toutes les vagues")
		var attendus: Array = RENCONTRES[i / 5].slice(0, i % 5 + 1)
		_verifier(atlas.entry.species.id == attendus.back() and not atlas.entry.species.strategy.is_empty(), "Découverte sélectionnée")
		_verifier(atlas.entry.species.boss == (i % 5 == 4), "Un boss par biome")
		_verifier(noms == attendus + livre.level.visitors.map(func(unit): return unit.id), "Espèces par ordre d’apparition • " + livre.level.title)
		for v in livre.level.waves.size():
			maximum += livre.level.waves[v].reward
			var total := 0
			for fiche in livre.entries:
				total += fiche.counts[v]
			_verifier(total == WaveRun.new(livre.level.waves[v]).size, "Effectif conforme au calendrier de jeu")
		_verifier(livre.total > 0 and livre.gold == maximum, "Créatures et or maximum de la carte")

func _jouer() -> void:
	var profil := ConfigFile.new()
	for i in RECORDS.size():
		profil.set_value("niveau_" + RECORDS[i], "etoiles", 3 - i % 4)
	profil.set_value("audio", "sons", false)
	profil.set_value("collection", "or", 80)
	_verifier(profil.save(fichier) == OK, "Création du profil")
	var jardin := JARDIN.instantiate()
	jardin._storage = Preferences.new(fichier)
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var atlas: MapAtlas = jardin.hud.atlas
	var s: GameSession = jardin.session
	_verifier(atlas.pages.is_empty(), "Aucun aperçu avant la première consultation")
	s.launch()
	s.advance(0.5)
	var temps := s.game.time
	_clic(1840, 57)
	_clic(roundi(HudLayout.MENUS.pause.atlas.get_center().x), roundi(HudLayout.MENUS.pause.atlas.get_center().y))
	await process_frame
	_verifier(s.modal == "atlas" and atlas.visible, "Ouverture depuis la pause")
	_verifier(atlas.pages.count(null) == 27, "Seules les trois cartes visibles sont chargées")
	for biome in 6:
		var action := "biome_%d" % biome
		var point: Vector2 = jardin.hud.layout.menu_buttons("atlas")[action].get_center()
		_verifier(jardin.hud.hit(point) == action, "Accès au biome")
		_clic(int(point.x), int(point.y))
		_verifier(atlas.map_index == biome * 5 and atlas.current.book.level.biome == BIOMES[biome], "Première carte du biome")
		for i in 3:
			_verifier(jardin.hud.hit(Vector2(374 + 586 * i, 257)) == "map_%d" % (biome * 5 + i), "Trois cartes du même biome")
		await process_frame
	_touche(KEY_4)
	_clic(1045, 632, true)
	_verifier(atlas.portrait_index == 1 and atlas.entry.species.id == "sautille", "Pose d’élan sans changer d’espèce")
	_touche(KEY_V)
	_verifier(atlas.portrait_index == 0, "Retour au portrait normal")
	_touche(KEY_5)
	_verifier(atlas.map_index == 4, "Sélection directe du croissant")
	_clic(1510, 267)
	_verifier(atlas.map_index == 5, "Accès à la clairière")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 6 and atlas.pages.count(null) >= 25, "Passage au bois, mémoire limitée aux cartes proches")
	_touche(KEY_8, true)
	_verifier(atlas.map_index == 16, "Accès au niveau 17 avec Maj + 8")
	_touche(KEY_RIGHT, true)
	_verifier(atlas.map_index == 20, "Biome suivant depuis le milieu de la banquise")
	_touche(KEY_HOME)
	_touche(KEY_LEFT, true)
	_verifier(atlas.map_index == 25, "Dernier biome depuis la lune")
	_touche(KEY_END)
	_clic(1510, 267, true)
	_verifier(atlas.map_index == 29 and atlas.pages.count(null) >= 25, "Accès à la dernière porte")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 0, "Retour à la première carte")
	_cartes(atlas)
	_touche(KEY_1)
	_verifier(atlas.current.book.level == s.game.level and atlas.entry.species.id == "pom", "Première rencontre au jardin")
	_clic(1675, 570, true)
	_verifier(atlas.strategies and not jardin.hud.layout.menu_buttons("atlas").has("wave_0"), "Conseils sans zones de clic masquées")
	_touche(KEY_S)
	_verifier(not atlas.strategies and jardin.hud.layout.menu_buttons("atlas").has("wave_0"), "Retour aux statistiques")
	_clic(495, 684, true)
	_verifier(atlas.entry.species.id == "pom" and atlas.entry.min_hp == s.game.mobs[0].max_hp, "PV identiques au jeu")
	_clic(1242, 965)
	_verifier(atlas.wave_index == 2 and atlas.entry.counts[2] == 45, "Les 45 Pom de la troisième vague")
	_verifier(atlas.entry.species.health_at(s.game.level.waves[2].power) == 51, "Puissance de la troisième vague")
	_clic(1648, 901)
	_verifier(atlas.wave_index == -1, "Retour à toutes les vagues")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 1 and atlas.entry.species.id == "filou" and atlas.entry.min_hp == 33, "Filou sur le sillon")
	_touche(KEY_DOWN)
	_verifier(atlas.entry.species.id == "pom", "Navigation par espèce")
	_clic(1500, 210, true)
	_verifier(atlas.entry.species.id == "carapace" and atlas.entry.min_hp == 106, "Carapace dans les cratères")
	_touche(KEY_5)
	_verifier(atlas.entry.species.id == "roi" and atlas.entry.total == 1 and atlas.entry.max_hp == 2650, "Roi Pom au croissant")
	_clic(970, 966)
	_verifier(atlas.wave_index == -1, "Vague sans boss désactivée")
	_touche(KEY_PAGEDOWN)
	_verifier(atlas.wave_index == 14 and atlas.entry.counts[14] == 1, "Accès direct à la vague du boss")
	_touche(KEY_3)
	_touche(KEY_PAGEUP)
	_clic(490, 936)
	_verifier(s.modal == "switch" and jardin.hud.layout.pending_level == 3, "Changement soumis à confirmation")
	_clic(775, 620)
	_verifier(s.modal == "atlas" and atlas.map_index == 2 and atlas.wave_index == 11, "Annulation sans perdre la fiche")
	s.advance(2.0)
	_verifier(s.game.time == temps and s.game.gold == 80, "Consultation sans avancer la partie ni toucher à l’or")
	_clic(1710, 69)
	_verifier(s.modal == "pause", "Retour au menu précédent")
	_touche(KEY_SPACE)
	_touche(KEY_B)
	_verifier(atlas.pages.size() == 30 and s.modal == "atlas", "Réouverture directe sans dupliquer les cartes")
	_touche(KEY_ENTER)
	_clic(1140, 626)
	await process_frame
	await process_frame
	_touche(KEY_B)
	_verifier(current_scene.level.number == 3 and current_scene.hud.atlas.map_index == 2, "Sélection initiale depuis les cratères")
	_clic(490, 936)
	_verifier(current_scene.session.modal.is_empty() and current_scene.session.game.gold == 80, "Reprise de la partie")
	for numero in range(4, 31):
		_touche(KEY_B)
		_verifier(current_scene.hud.hit(Vector2(960, 257)) == "map_%d" % (numero - 2), "Carte en cours au centre de la rangée")
		_clic(1546, 257, true)
		_clic(490, 936, true)
		_verifier(current_scene.session.modal == "switch" and current_scene.hud.layout.pending_level == numero, "Choix du niveau %d depuis l’atlas" % numero)
		_touche(KEY_ENTER)
		await process_frame
		await process_frame
		_verifier(current_scene.level.number == numero and current_scene.session.game.gold == 80, "Accès au niveau %d avec le solde d’origine" % numero)
		_verifier(current_scene.session.best == 3 - (numero - 1) % 4, "Record de la carte choisie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Cartes et bestiaire • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
