extends SceneTree
## Vérifie l’intégration des dialogues de la campagne 1 : catalogue, déclencheurs,
## ordre de fin de campagne (Citadelle / 5 îles), skip_story, reprise et nouvelle partie.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const PORTE := preload("res://scenes/niveau_30.tscn")
const CROISSANT := preload("res://scenes/niveau_05.tscn")

var fichier := "user://histoire_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	current_scene._input(event)
	if current_scene:
		current_scene.actualiser(0.0)

func _verifier_catalogue() -> void:
	var camp := Luma.campaign()
	var ids_niveaux := camp.level_ids.values()
	for id in StoryCatalog.MAP_INTROS:
		var scene_id: String = StoryCatalog.MAP_INTROS[id]
		_verifier(id in ids_niveaux, "Intro de carte connue • " + id)
		_verifier(StoryCatalog.has_scene(scene_id) and StoryCatalog.context_for(scene_id) == "map_intro", "Scène intro valide • " + scene_id)
	for id in StoryCatalog.MAP_VICTORIES:
		var scene_id: String = StoryCatalog.MAP_VICTORIES[id]
		_verifier(id in ids_niveaux, "Victoire de carte connue • " + id)
		_verifier(StoryCatalog.has_scene(scene_id) and StoryCatalog.context_for(scene_id) == "map_victory", "Scène victoire valide • " + scene_id)
	var sites := CityState.new(camp).sites
	for site_id in StoryCatalog.BUILDING_SCENES:
		var scene_id: String = StoryCatalog.BUILDING_SCENES[site_id]
		_verifier(sites.has(site_id), "Site de ville connu • " + site_id)
		_verifier(StoryCatalog.has_scene(scene_id) and StoryCatalog.context_for(scene_id) == "city", "Scène bâtiment valide • " + scene_id)
	_verifier(StoryCatalog.context_for(StoryCatalog.ASSEMBLY_UNLOCKED) == "city", "Contexte L1-MOD-01")
	_verifier(StoryCatalog.context_for(StoryCatalog.MODULES_BUILDINGS_UNLOCKED) == "city", "Contexte L1-MOD-02")
	_verifier(StoryCatalog.context_for(StoryCatalog.FIRST_MODULE_CRAFTED) == "workshop", "Contexte L1-MOD-03")
	_verifier(StoryCatalog.lines_for(StoryCatalog.ASSEMBLY_UNLOCKED)[0].text == "Tu viens de retrouver les plans d’assemblage modulaire…",
			"Ouverture attendue pour L1-MOD-01")
	var labo_text := " ".join(StoryCatalog.texts_for("L1-VILLE-06")).to_lower()
	_verifier("certaines créatures" in labo_text and "chaque créature" not in labo_text and "chimie" in labo_text,
			"L1-VILLE-06 précise certaines créatures et les recherches en Chimie")
	var atelier_text := " ".join(StoryCatalog.texts_for("L1-VILLE-07")).to_lower()
	var premier_mod_text := " ".join(StoryCatalog.texts_for(StoryCatalog.FIRST_MODULE_CRAFTED)).to_lower()
	_verifier("ouvre des emplacements" not in atelier_text and "{usine}" in atelier_text and "adapter tes tours" in atelier_text,
			"L1-VILLE-07 explique l’adaptation des tours à l’Usine")
	_verifier("ouvre des emplacements" not in premier_mod_text and "{usine}" in premier_mod_text,
			"L1-MOD-03 renvoie vers l’Usine pour intégrer les modules")
	for scene_id in StoryCatalog.SCENES:
		var lines := StoryCatalog.lines_for(scene_id)
		_verifier(not lines.is_empty(), "Lignes non vides • " + scene_id)
		for entry in lines:
			_verifier(not str(entry.get("speaker", "")).is_empty() and not str(entry.get("text", "")).is_empty(), "Locuteur et texte présents • " + scene_id)
			if entry.has("focus"):
				_verifier(sites.has(entry.focus), "Cible de caméra connue • %s (%s)" % [scene_id, entry.focus])
			if entry.has("if_built"):
				_verifier(sites.has(entry.if_built), "Condition if_built connue • %s (%s)" % [scene_id, entry.if_built])
			if entry.has("if_unbuilt"):
				_verifier(sites.has(entry.if_unbuilt), "Condition if_unbuilt connue • %s (%s)" % [scene_id, entry.if_unbuilt])
			if scene_id != StoryCatalog.CAMPAIGN_EPILOGUE and scene_id.begins_with("L1-"):
				_verifier("écho" not in str(entry.text).to_lower(), "Pas de mention d’écho avant l’épilogue • " + scene_id)
	var epi_text := " ".join(StoryCatalog.texts_for(StoryCatalog.CAMPAIGN_EPILOGUE)).to_lower()
	_verifier("écho" in epi_text, "L’écho est révélé en L1-C06-08")

func _verifier_boss_et_persistance() -> void:
	var jeu := CROISSANT.instantiate()
	jeu._storage = stockage
	jeu.session.sound = false
	jeu.session.profile.wallet = GoldWallet.new(5000)
	jeu.session.profile.prologue = "complete"
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	var s: GameSession = jeu.session
	_verifier(s.dialogue == "L1-C01-06" and jeu._prologue.dialogue_visible, "Intro du boss Roi Pom déclenchée sur la carte 05")
	# Avancer ligne par ligne avec Espace après le délai anti double-clic.
	for _i in 3:
		jeu.actualiser(0.1)
	_touche(KEY_SPACE)
	_verifier(jeu._prologue.dialogue_visible and jeu._prologue._dialogue_line == 1, "Passage à la deuxième ligne avec Espace")
	for _i in 3:
		jeu.actualiser(0.1)
	_touche(KEY_SPACE)
	_verifier(not jeu._prologue.dialogue_visible and not s.dialogue_active and s.profile.has_seen_story("L1-C01-06"), "Fin du dialogue enregistrée")
	# Relecture depuis la sauvegarde : ne doit jamais se rejouer.
	var lu := Luma.new_session()
	stockage.read(lu, jeu.level.id)
	_verifier(lu.profile.has_seen_story("L1-C01-06"), "collection/histoire sauvegardée")
	jeu.recommencer()
	jeu.actualiser(0.0)
	_verifier(not s.dialogue_active and not jeu._prologue.dialogue_visible, "Pas de répétition de l’intro au recommencement")
	# Victoire sur le boss Roi Pom -> L1-C01-07.
	s.auto_victory = true
	s.launch()
	jeu.actualiser(0.0)
	_verifier(s.modal == "won" and s.dialogue == "L1-C01-07" and jeu._prologue.dialogue_visible, "Dialogue de victoire sur Roi Pom")
	_touche(KEY_ESCAPE)
	_verifier(not s.dialogue_active and s.profile.has_seen_story("L1-C01-07"), "Passage rapide avec Échap")
	jeu.free()
	await process_frame

func _verifier_ville_et_epilogue_ordre_1() -> void:
	# Ordre 1 : vaincre Umbro AVANT d’avoir reconstruit les 5 îles, puis finir la 44e réparation.
	var jeu := PORTE.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.sound = false
	s.profile.wallet = GoldWallet.new(50000)
	s.profile.prologue = "complete"
	s.profile.mark_story_seen("L1-C06-04")
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	s.auto_victory = true
	s.launch()
	jeu.actualiser(0.0)
	_verifier(s.modal == "won" and s.dialogue == StoryCatalog.FINAL_VICTORY and jeu._prologue.dialogue_visible, "Victoire sur Umbro déclenche L1-C06-05")
	_touche(KEY_ESCAPE)
	_verifier(s.modal == "city" and s.dialogue == StoryCatalog.CITY_RETURN_AFTER_FINAL, "Retour automatique à Port-Croissant avec L1-C06-06")
	_verifier(StoryCatalog.ALL_BUILDINGS_RESTORED not in s.dialogue_queue, "Pas d’épilogue 5 îles avant la reconstruction complète")
	_touche(KEY_ESCAPE)
	_verifier(s.dialogue == StoryCatalog.CAMPAIGN_EPILOGUE, "Enchaînement vers la scène post-conclusion L1-C06-08")
	_touche(KEY_ESCAPE)
	_verifier(not s.dialogue_active and s.modal == "city", "Fin de conclusion : retour libre en ville")
	# Vérifier les déclencheurs de bâtiments (Boulangerie, Phare + Gare, première maison, première île, 44e lieu).
	_verifier(s.build_in_city("port-2") and s.dialogue == "L1-VILLE-02", "Boulangerie -> L1-VILLE-02")
	s.skip_dialogue()
	_verifier(s.build_in_city("port-4") and not s.dialogue_active, "Gare sans phare ne déclenche pas encore L1-VILLE-03")
	_verifier(s.build_in_city("port-1") and s.dialogue == StoryCatalog.SHUTTLE_STATION, "Phare + Gare déclenche L1-VILLE-03")
	s.skip_dialogue()
	_verifier(s.build_in_city("port-6") and s.dialogue == StoryCatalog.FIRST_HOUSE, "Première maison -> L1-VILLE-01")
	s.skip_dialogue()
	# Compléter toute la Baie d’Écume (première île achevée).
	for id in ["ecume-1", "ecume-2", "ecume-3", "ecume-4", "ecume-5", "ecume-6"]:
		_verifier(s.build_in_city(id), "Réparation " + id)
	_verifier(StoryCatalog.FIRST_ISLAND in s.dialogue_queue, "Première île reconstruite -> L1-VILLE-08")
	s.clear_dialogues(true)
	# Débloquer les recherches nécessaires pour Usine / Labo / Atelier puis finir les 44 lieux.
	s.city.modules_revealed = true
	s.build_in_city("port-13")
	_verifier(s.dialogue == "L1-VILLE-04", "Centre technologique -> L1-VILLE-04")
	s.skip_dialogue()
	s.city.research.learn("ARM_01", s.wallet)
	s.city.research.learn("ARM_07", s.wallet)
	s.build_in_city("port-10")
	_verifier(s.dialogue == "L1-VILLE-05", "Usine -> L1-VILLE-05")
	s.skip_dialogue()
	s.build_in_city("port-14")
	_verifier(s.dialogue == "L1-VILLE-06", "Laboratoire génétique -> L1-VILLE-06")
	s.skip_dialogue()
	s.build_in_city("port-8")
	_verifier(s.dialogue == "L1-VILLE-07", "Atelier des modules -> L1-VILLE-07")
	s.skip_dialogue()
	for id in s.city.sites.keys():
		if id not in s.city.built:
			s.build_in_city(id)
	_verifier(s.city.built.size() == s.city.sites.size() and StoryCatalog.ALL_BUILDINGS_RESTORED in s.dialogue_queue,
			"La 44e réparation après Umbro déclenche L1-C06-07")
	jeu.free()
	await process_frame

func _verifier_epilogue_ordre_2_et_skip() -> void:
	# Ordre 2 : les 5 îles (44 lieux) sont déjà reconstruites avant de vaincre Umbro.
	var jeu := PORTE.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.sound = false
	s.profile.wallet = GoldWallet.new(0)
	s.profile.prologue = "complete"
	s.profile.mark_story_seen("L1-C06-04")
	s.city.unlock_all()
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	s.auto_victory = true
	s.launch()
	jeu.actualiser(0.0)
	_touche(KEY_ESCAPE)
	_verifier(s.dialogue_queue == [
		StoryCatalog.CITY_RETURN_AFTER_FINAL,
		StoryCatalog.ALL_BUILDINGS_RESTORED,
		StoryCatalog.CAMPAIGN_EPILOGUE,
	], "Ville déjà achevée : L1-C06-06 -> L1-C06-07 -> L1-C06-08 dans l’ordre")
	# Activer skip_story en plein milieu vide la file et marque les scènes comme vues.
	s.toggle_skip_story()
	jeu.actualiser(0.0)
	_verifier(not s.dialogue_active and not jeu._prologue.dialogue_visible
		and s.profile.has_seen_story(StoryCatalog.CITY_RETURN_AFTER_FINAL)
		and s.profile.has_seen_story(StoryCatalog.ALL_BUILDINGS_RESTORED)
		and s.profile.has_seen_story(StoryCatalog.CAMPAIGN_EPILOGUE),
		"Skip story interrompt immédiatement la file et mémorise les scènes")
	jeu.free()
	await process_frame

func _verifier_legacy_et_reset() -> void:
	var legacy_path := "user://histoire_legacy_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
	var cfg := ConfigFile.new()
	cfg.set_value("collection", "prologue", "complete")
	cfg.set_value("collection", "ville", PackedStringArray(["port-1", "port-2"]))
	cfg.set_value("niveau_2", "etoiles", 3)
	_verifier(cfg.save(legacy_path) == OK, "Écriture ancienne sauvegarde sans clé histoire")
	var store := Preferences.new(legacy_path)
	var sess := Luma.new_session()
	store.read(sess, "niveau_3")
	_verifier(sess.profile.has_seen_story("L1-C01-01")
		and sess.profile.has_seen_story("L1-C01-03")
		and sess.profile.has_seen_story("L1-C01-04")
		and sess.profile.has_seen_story("L1-VILLE-02")
		and not sess.profile.has_seen_story("L1-C01-06")
		and not sess.profile.has_seen_story(StoryCatalog.ASSEMBLY_UNLOCKED)
		and not sess.profile.has_seen_story(StoryCatalog.MODULES_BUILDINGS_UNLOCKED)
		and not sess.profile.has_seen_story(StoryCatalog.FIRST_MODULE_CRAFTED),
		"Ancienne sauvegarde : jalons passés marqués vus, cartes futures et arc modules conservés")
	cfg.set_value("niveau_3", "etoiles", 2)
	cfg.set_value("collection", "assembly_discovered", true)
	cfg.set_value("collection", "modules", PackedStringArray(["M100"]))
	_verifier(cfg.save(legacy_path) == OK, "Écriture ancienne sauvegarde après la carte 3")
	var sess_mod := Luma.new_session()
	store.read(sess_mod, "niveau_4")
	_verifier(sess_mod.profile.has_seen_story(StoryCatalog.ASSEMBLY_UNLOCKED)
		and sess_mod.profile.has_seen_story(StoryCatalog.MODULES_BUILDINGS_UNLOCKED)
		and sess_mod.profile.has_seen_story(StoryCatalog.FIRST_MODULE_CRAFTED),
		"Ancienne sauvegarde avec modules : jalons modules marqués vus")
	_verifier(store.reset_progress() == OK, "Réinitialisation de la sauvegarde")
	var fresh := Luma.new_session()
	store.read(fresh, "niveau_1")
	_verifier(fresh.profile.seen_stories.is_empty() and fresh.profile.prologue == "intro",
		"Nouvelle partie : historique narratif remis à zéro")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy_path))

func _verifier_arc_modules() -> void:
	# 1. Enchaîner carte 3 puis carte 4 sans revenir en ville -> retour en ville lance L1-MOD-01,
	# redirige au Centre technique et fait clignoter Assemblage modulaire (ARM_07).
	var jeu := JARDIN.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.sound = false
	s.profile.wallet = GoldWallet.new(5000)
	s.profile.prologue = "complete"
	s.city.restore(PackedStringArray(["port-1", "port-13"]), null, {}, PackedStringArray(["ARM_01"]))
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	await process_frame
	s.profile.record_stars("niveau_3", 2)
	s.profile.record_stars("niveau_huit", 3)
	s.menu("city")
	jeu.actualiser(0.0)
	_verifier(s.dialogue == StoryCatalog.ASSEMBLY_UNLOCKED and jeu._prologue.dialogue_visible,
			"L1-MOD-01 déclenchée au retour en ville même après enchaînement de cartes")
	_verifier(StoryCatalog.lines_for(StoryCatalog.ASSEMBLY_UNLOCKED, s.city).size() == 2
			and jeu._prologue._focus_site == CityState.STRATEGIC.technologie,
			"L1-MOD-01 filtre les lignes pour le Centre réparé et cadre port-13")
	for _i in 10:
		jeu.actualiser(0.1)
	_verifier(jeu.hud.city.carte.zoom > 1.3, "Zoom progressif sur le Centre pendant L1-MOD-01")
	_touche(KEY_SPACE)
	_verifier(jeu._prologue._dialogue_line == 1 and jeu._prologue.dialogue_visible, "Deuxième ligne de L1-MOD-01")
	for _i in 3:
		jeu.actualiser(0.1)
	_touche(KEY_SPACE)
	var centre: ResearchTree = jeu.hud.research_tree
	_verifier(s.modal == "tech" and s.highlight_tech == Research.WORKSHOP_UNLOCK
			and centre.ui.is_highlighted(Research.WORKSHOP_UNLOCK) and centre.is_processing(),
			"Fin de L1-MOD-01 redirige vers le Centre technique et fait clignoter ARM_07")
	centre._process(0.25)
	_verifier(centre.ui.highlight_elapsed > 0.2, "Horloge de clignotement active")
	centre.activate("tech_select_" + Research.WORKSHOP_UNLOCK)
	jeu.actualiser(0.0)
	_verifier(s.highlight_tech.is_empty() and not centre.ui.is_highlighted(Research.WORKSHOP_UNLOCK)
			and not centre.is_processing(),
			"Sélectionner ARM_07 arrête le clignotement")
	# Achat d’ARM_07 : l’animation d’agrandissement de l’arbre joue sans interruption.
	centre.activate("tech_study")
	jeu.actualiser(0.0)
	_verifier(centre.ui.reveal.visible and not jeu._prologue.dialogue_visible and not s.dialogue_active,
			"L’animation d’agrandissement de l’arbre joue librement après l’achat d’ARM_07")
	centre.ui.reveal.finish()
	# Retour en ville après l’animation -> L1-MOD-02 avec caméra sur Atelier puis Labo.
	s.back()
	jeu.actualiser(0.0)
	_verifier(s.modal == "city" and s.dialogue == StoryCatalog.MODULES_BUILDINGS_UNLOCKED
			and jeu._prologue.dialogue_visible and jeu._prologue._focus_site == CityState.STRATEGIC.atelier,
			"Retour en ville après ARM_07 lance L1-MOD-02 cadré sur l’Atelier aux Docks")
	for _i in 10:
		jeu.actualiser(0.1)
	var carte_ville = jeu.hud.city.carte
	_verifier(is_equal_approx(carte_ville.zoom, 1.55)
			and carte_ville.centre.distance_to(carte_ville.foyer(CityState.STRATEGIC.atelier)) < 6.0,
			"Caméra centrée sur l’Atelier (port-8)")
	_touche(KEY_SPACE)
	_verifier(jeu._prologue._dialogue_line == 1 and jeu._prologue._focus_site == CityState.STRATEGIC.genetique,
			"Deuxième ligne de L1-MOD-02 bascule la caméra vers le Laboratoire génétique")
	for _i in 10:
		jeu.actualiser(0.1)
	_verifier(carte_ville.centre.distance_to(carte_ville.foyer(CityState.STRATEGIC.genetique)) < 6.0,
			"Caméra centrée sur le Laboratoire génétique (port-14)")
	_touche(KEY_SPACE)
	_verifier(jeu._prologue._dialogue_line == 2 and jeu._prologue._focus_site == CityState.STRATEGIC.genetique,
			"Troisième ligne de L1-MOD-02 reste sur le Laboratoire")
	for _i in 3:
		jeu.actualiser(0.1)
	_touche(KEY_SPACE)
	_verifier(not s.dialogue_active and not jeu._prologue.dialogue_visible
			and s.profile.has_seen_story(StoryCatalog.MODULES_BUILDINGS_UNLOCKED)
			and is_equal_approx(carte_ville.zoom, 1.0),
			"Fin de L1-MOD-02 enregistre la scène et restaure le plan de la ville")
	# 2. Ordre A : réparer Atelier (sans Labo) -> 1er module fabriqué -> réparer Labo (avec Atelier).
	_verifier(s.build_in_city("atelier") and s.dialogue == "L1-VILLE-07", "Réparation Atelier -> L1-VILLE-07")
	var lignes_atelier := StoryCatalog.lines_for("L1-VILLE-07", s.city)
	_verifier(lignes_atelier.size() == 3 and "Laboratoire génétique" in lignes_atelier[2].text,
			"L1-VILLE-07 sans Labo mentionne le Laboratoire à réparer")
	s.skip_dialogue()
	s.menu("workshop")
	_verifier(s.research("M100"), "Fabrication du premier module sans Usine")
	jeu.actualiser(0.0)
	_verifier(s.dialogue == StoryCatalog.FIRST_MODULE_CRAFTED and jeu._prologue.dialogue_visible,
			"Mini-transmission L1-MOD-03 déclenchée dans l’Atelier au premier module fabriqué")
	var lignes_mod := StoryCatalog.lines_for(StoryCatalog.FIRST_MODULE_CRAFTED, s.city)
	_verifier(lignes_mod.size() == 2 and "Répare {usine} l’Usine" in lignes_mod[1].text,
			"L1-MOD-03 s’adapte quand l’Usine n’est pas encore réparée")
	_touche(KEY_ESCAPE)
	_verifier(not jeu._prologue.dialogue_visible and s.profile.has_seen_story(StoryCatalog.FIRST_MODULE_CRAFTED),
			"L1-MOD-03 mémorisée et fermée par Échap")
	s.back()
	_verifier(s.build_in_city("genetique") and s.dialogue == "L1-VILLE-06", "Réparation Labo après Atelier -> L1-VILLE-06")
	var lignes_labo := StoryCatalog.lines_for("L1-VILLE-06", s.city)
	_verifier(lignes_labo.size() == 3 and "Combine maintenant" in lignes_labo[2].text,
			"L1-VILLE-06 avec Atelier déjà réparé adapte sa conclusion")
	s.skip_dialogue()
	jeu.free()
	await process_frame
	# 3. Cas limite : retour en ville après carte 3 sans Centre construit + Ordre B (Labo avant Atelier + Usine déjà prête).
	var jeu2 := JARDIN.instantiate()
	jeu2.preferences = false
	var s2: GameSession = jeu2.session
	s2.sound = false
	s2.profile.wallet = GoldWallet.new(5000)
	s2.profile.prologue = "complete"
	s2.city.restore(PackedStringArray(["port-1"]))
	root.add_child(jeu2)
	current_scene = jeu2
	jeu2.set_process(false)
	await process_frame
	s2.profile.record_stars("niveau_3", 1)
	s2.menu("city")
	jeu2.actualiser(0.0)
	_verifier(s2.dialogue == StoryCatalog.ASSEMBLY_UNLOCKED
			and "Répare le Centre technologique" in StoryCatalog.lines_for(StoryCatalog.ASSEMBLY_UNLOCKED, s2.city)[1].text,
			"L1-MOD-01 invite à réparer le Centre s’il est encore en ruine")
	_touche(KEY_ESCAPE)
	_verifier(s2.modal == "city" and s2.highlight_tech == Research.WORKSHOP_UNLOCK,
			"Sans Centre réparé, L1-MOD-01 reste en ville et garde ARM_07 en attente de clignotement")
	_verifier(s2.build_in_city("technologie"), "Réparation du Centre")
	s2.skip_dialogue()
	s2.menu("tech")
	jeu2.actualiser(0.0)
	_verifier(jeu2.hud.research_tree.ui.is_highlighted(Research.WORKSHOP_UNLOCK),
			"ARM_07 clignote dès l’ouverture du Centre nouvellement réparé")
	_verifier(s2.research("ARM_01") and s2.research("ARM_07"), "Achat ARM_01 et ARM_07")
	_verifier(s2.highlight_tech.is_empty(), "L’achat d’ARM_07 coupe aussi le clignotement")
	s2.back()
	jeu2.actualiser(0.0)
	_verifier(s2.dialogue == StoryCatalog.MODULES_BUILDINGS_UNLOCKED, "L1-MOD-02 après retour en ville")
	_touche(KEY_ESCAPE)
	_verifier(s2.build_in_city("usine"), "Réparation Usine")
	s2.skip_dialogue()
	_verifier(s2.build_in_city("genetique") and s2.dialogue == "L1-VILLE-06", "Réparation Labo en premier -> L1-VILLE-06")
	_verifier("Répare aussi l’Atelier" in StoryCatalog.lines_for("L1-VILLE-06", s2.city)[2].text,
			"L1-VILLE-06 sans Atelier invite à réparer l’Atelier aux Docks")
	s2.skip_dialogue()
	_verifier(s2.build_in_city("atelier") and s2.dialogue == "L1-VILLE-07", "Réparation Atelier après Labo -> L1-VILLE-07")
	_verifier("toute la chaîne est prête" in StoryCatalog.lines_for("L1-VILLE-07", s2.city)[2].text,
			"L1-VILLE-07 avec Labo déjà réparé adapte sa conclusion")
	s2.skip_dialogue()
	s2.menu("workshop")
	_verifier(s2.research("M100") and s2.dialogue == StoryCatalog.FIRST_MODULE_CRAFTED
			and "Passe à {usine} l’Usine" in StoryCatalog.lines_for(StoryCatalog.FIRST_MODULE_CRAFTED, s2.city)[1].text,
			"L1-MOD-03 avec Usine déjà réparée invite à mettre à jour les tours")
	jeu2.free()
	await process_frame

func _jouer() -> void:
	_verifier_catalogue()
	await _verifier_boss_et_persistance()
	await _verifier_arc_modules()
	await _verifier_ville_et_epilogue_ordre_1()
	await _verifier_epilogue_ordre_2_et_skip()
	_verifier_legacy_et_reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Histoire campagne 1 • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
