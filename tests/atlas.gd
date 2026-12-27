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
	["pom", "filou", "pogo", "sautille", "roi"],
	["meduse", "vifollet", "moussu", "lampion", "mycelios"],
	["galeo", "figue", "chapardeur", "sablot", "sirocco"],
	["perline", "moumoute", "glissou", "boreole", "floe"],
	["ruchou", "carillon", "duolys", "transporteur", "azalee"],
	["noctin", "frisson", "fourgon", "aimantin", "umbro"],
]
const DUOS := {0: "carapace", 1: "bouchon", 3: "duvet"}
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
		_verifier(page.preview.get_size() == Vector2(832, 468), "Définition de chaque aperçu")
		var slot_path := page.view.slot_texture.resource_path if page.view else page.slot_texture_path
		_verifier(slot_path.begins_with(MapAtlas.PLANETS[i / 5].resource_path.get_base_dir() + "/"), "Socle du biome • " + livre.level.title)
		_verifier(page.slot_count > 0 and page.starters.is_empty(), "Socles et départ • " + livre.level.title)
		_verifier(page.wrecks.values() == (["comete"] if i == 1 else []), "Ruines visibles • " + livre.level.title)
		_verifier(livre.level.biome == BIOMES[i / 5], "Cinq cartes par biome")
		_verifier(livre.level.id == "niveau_" + RECORDS[i] and page.stars == 3 - i % 4, "Record de chaque carte")
		_verifier(atlas._session.can_visit_map_number(i + 1) and atlas._areas.has("visit"), "Carte accessible grâce à son ancien record")
		var maximum := 0
		var noms := []
		for fiche in livre.entries:
			noms.append(fiche.species.id)
			maximum += fiche.total * fiche.species.loot
			_verifier(page.theme.creatures[fiche.species.id].right != null and not fiche.species.guide.is_empty(), "Portrait et conseil")
			_verifier(fiche.counts.size() == (6 if i == 0 else [8, 8, 12, 12, 15][i % 5]), "Effectifs de toutes les vagues")
		var attendus: Array = RENCONTRES[i / 5].slice(0, i % 5 + 1)
		_verifier(atlas.entry.species.id == attendus.back() and not atlas.entry.species.strategy.is_empty(), "Découverte sélectionnée")
		if i / 5 in DUOS:
			attendus.insert(1, DUOS[i / 5])
			if i % 5 == 0:
				_verifier(livre.entries[1].counts[0] == 0 and livre.entries[1].counts[1] > 0, "Deuxième espèce dès la deuxième vague")
		_verifier(atlas.entry.species.boss == (i % 5 == 4), "Un boss par biome")
		_verifier(noms == attendus + livre.level.visitors.map(func(unit): return unit.id), "Espèces par ordre d’apparition • " + livre.level.title)
		for espece in livre.level.discoveries:
			var index := noms.find(espece.id)
			var tag := atlas._discovery_tag(atlas._areas["mob_%d" % index])
			for j in noms.size():
				_verifier(tag.intersects(atlas._areas["mob_%d" % j]) == (j == index), "Étiquette sur la bonne fiche • " + espece.id)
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
	var zones: Dictionary = jardin.hud.layout.menu_buttons("atlas")
	_clic(int(zones.mob_1.get_center().x), 684, true)
	_verifier(atlas.entry.species.id == "carapace" and atlas.entry.min_hp == 118, "Carapace au jardin dès la vague 2")
	_clic(int(zones.mob_0.get_center().x), 684, true)
	_verifier(atlas.entry.species.id == "pom" and atlas.entry.min_hp == s.game.mobs[0].max_hp, "PV identiques au jeu")
	_clic(int(atlas._areas["wave_2"].get_center().x), 965)
	_verifier(atlas.wave_index == 2 and atlas.entry.counts[2] == 41, "Les 41 Pom de la troisième vague")
	_verifier(atlas.entry.species.health_at(s.game.level.waves[2].power) == 51, "Puissance de la troisième vague")
	_clic(1648, 901)
	_verifier(atlas.wave_index == -1, "Retour à toutes les vagues")
	_touche(KEY_RIGHT)
	_verifier(atlas.map_index == 1 and atlas.entry.species.id == "filou" and atlas.entry.min_hp == 33, "Filou sur le sillon")
	_touche(KEY_DOWN)
	_verifier(atlas.entry.species.id == "pom", "Navigation par espèce")
	_clic(1500, 210, true)
	_verifier(atlas.entry.species.id == "pogo" and atlas.entry.min_hp == 78, "Pogo dans les cratères")
	_touche(KEY_5)
	_verifier(atlas.entry.species.id == "roi" and atlas.entry.total == 1 and atlas.entry.max_hp == 2650, "Roi Pom au croissant")
	_clic(970, 966)
	_verifier(atlas.wave_index == -1, "Vague sans boss désactivée")
	_touche(KEY_PAGEDOWN)
	_verifier(atlas.wave_index == 14 and atlas.entry.counts[14] == 1, "Accès direct à la vague du boss")
	_touche(KEY_3)
	_touche(KEY_PAGEUP)
	_clic(490, 936)
	_verifier(s.modal == "switch" and jardin.session.pending_level == 3, "Changement soumis à confirmation")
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
		# Les cartes 16 et 20 ont zéro étoile dans cet ancien profil.
		# Leur transmission d'arrivée réserve les entrées jusqu'à Échap.
		if numero in [17, 21]:
			var actif: GameSession = current_scene.session
			var intro := StoryCatalog.map_intro_for(actif.game.level.id)
			_verifier(not actif.skip_story and not intro.is_empty() and actif.dialogue == intro, "Introduction de la banquise")
			_touche(KEY_B)
			_verifier(actif.modal.is_empty() and actif.dialogue == intro, "Pas d'atlas pendant le dialogue")
			_touche(KEY_ESCAPE)
			_verifier(not actif.dialogue_active and actif.profile.has_seen_story(intro), "Entrées rendues après la transmission")
		_touche(KEY_B)
		_verifier(current_scene.hud.hit(Vector2(960, 257)) == "map_%d" % (numero - 2), "Carte en cours au centre de la rangée")
		if numero == 6:
			# Annuler une autre destination pendant son chargement, puis
			# confirmer une carte dont le thème est différent des deux autres.
			var livre: MapAtlas = current_scene.hud.atlas
			livre.select_number(16)
			current_scene.session.request_level(16)
			_verifier(current_scene._destination.fichiers_audio.size() == 2, "Thème de la banquise prévu")
			await process_frame
			current_scene.session.back()
			_verifier(current_scene._destination.pistes.is_empty(), "Aucune piste retenue après annulation")
			livre.select_number(5)
			current_scene.actualiser(0.0)
		_clic(1546, 257, true)
		_clic(490, 936, true)
		_verifier(current_scene.session.modal == "switch" and current_scene.session.pending_level == numero, "Choix du niveau %d depuis l’atlas" % numero)
		var pistes: Array[WeakRef] = []
		if numero == 6:
			var limite := Time.get_ticks_msec() + 10000
			while current_scene._destination.en_cours and Time.get_ticks_msec() < limite:
				await process_frame
			_verifier(current_scene._destination.pistes.size() == 2, "Boucle et fanfare prêtes pour les lucioles")
			for i in current_scene._destination.pistes.size():
				pistes.append(weakref(current_scene._destination.pistes[i]))
		elif numero == 7:
			_verifier(current_scene._destination.fichiers_audio.is_empty(), "Aucune préparation dans le même biome")
		_touche(KEY_ENTER)
		await process_frame
		await process_frame
		if numero == 6 and pistes.size() == 2:
			var son = current_scene.audio
			_verifier(son._score.stream == pistes[0].get_ref() and son._effects.win.stream == pistes[1].get_ref(),
				"Le nouveau niveau reprend les pistes de la dernière sélection")
			_verifier(current_scene._pistes_arrivee.is_empty(), "Seul le lecteur conserve les pistes après l’arrivée")
		_verifier(current_scene.level.number == numero and current_scene.session.game.gold == 80, "Accès au niveau %d avec le solde d’origine" % numero)
		_verifier(current_scene.session.best == 3 - (numero - 1) % 4, "Record de la carte choisie")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Cartes et bestiaire • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
