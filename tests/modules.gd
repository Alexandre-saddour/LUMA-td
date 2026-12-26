extends SceneTree
## Parcours laboratoire → atelier avec les événements de la simulation.

var errors := 0
var profile := "user://modules_%d.cfg" % OS.get_process_id()
var storage := Preferences.new(profile)

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func click(key: String) -> void:
	var hud: GameHud = current_scene.hud
	var areas := hud.layout.menu_buttons(current_scene.session.modal)
	check(key in areas, "Commande absente • " + key)
	if not key in areas:
		return
	var point: Vector2 = areas[key].get_center()
	check(hud.hit(point) == key, "Zone inaccessible • " + key)
	touch(point)

func touch(point: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = pressed
		root.push_input(event, true)
		current_scene.actualiser(0.0)

func migration() -> void:
	var old := ConfigFile.new()
	old.set_value("collection", "eliminations", {"pom": 20, "filou": 10, "carapace": 2, "inconnu": 7})
	old.set_value("collection", "genetique", PackedStringArray(["GEN_02"]))
	old.set_value("collection", "modules", PackedStringArray(["M073", "M067"]))
	check(old.save(profile) == OK, "Profil antérieur")
	var s := Luma.new_session()
	storage.read(s, "jardin")
	var r := s.city.research
	check(r.kills == {"pom": 0, "filou": 10, "carapace": 0} and not r.active_study, "Anciennes rencontres sans progression gratuite")
	check(r.owns("GEN_02") and r.owns("M073") and not r.owns("M067") and not r.can_validate("GEN_01"), "Études et modules acquis conservés")
	check(not r.learn("GEN_01", s.wallet) and not r.active_study, "Aucune étude sans or")
	s.wallet.credit(85)
	check(r.learn("GEN_01", s.wallet) and s.wallet.balance == 0, "Solde exact accepté")
	var paid := LevelCheckpoint.new(s.wallet, s.city, s.collection)
	r.observe("pom", true)
	paid.restore(s.wallet, s.city, s.collection)
	check(r.active_study == "GEN_01" and r.kills.pom == 1, "Progression d’une étude payée avant la carte")
	for i in 19:
		r.observe("pom", true)
	check(r.validate_study("GEN_01") and s.wallet.balance == 0, "Validation gratuite à zéro or")
	s.wallet.credit(125)
	check(r.learn("GEN_03", s.wallet), "Lancement suivant après validation")
	r.observe("carapace", true)
	paid.restore(s.wallet, s.city, s.collection)
	check(r.can_validate("GEN_01") and not r.owns("GEN_01") and r.kills.carapace == 0, "Seule l’étude payée à l’entrée garde son compteur")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))

func eliminate(game: Simulation, species: Species, count: int) -> void:
	for i in count:
		var mob := game.reinforce(species, 0)
		game._combat.hit(mob, mob.max_hp)

func prerequisites() -> void:
	# Les entrées sont dans l’ordre d’acquisition, y compris les modules
	# intervenant eux-mêmes dans la fabrication d’un autre module.
	var paths := {}
	var used := {}
	for id in Research.TECH.keys() + Research.GEN.keys() + Research.MODULES.keys():
		var path := {}
		var direct: Array = Research.entry(id).get("req", [])
		for req in direct:
			if req not in paths:
				check(false, "Prérequis absent ou dans le désordre • %s → %s" % [id, req])
				return
			for other in direct:
				check(other not in paths[req], "Prérequis déjà inclus dans %s • %s → %s" % [req, id, other])
			path.merge(paths[req])
			path[req] = true
		paths[id] = path
		if id not in Research.MODULES or id == Research.HARMONY:
			continue
		used.merge(path)
		# Essayer le chemin complet, puis retirer chaque étape à tour de rôle.
		for skip in [""] + path.keys():
			var skins := SkinCollection.new()
			if id in Research.CONSTELLATIONS:
				skins.unlock_all()
			var r := Research.new(Luma.campaign().species, skins)
			var wallet := GoldWallet.new(40000)
			for key in path:
				if key == skip:
					continue
				if key in Research.GEN:
					var study: Dictionary = Research.GEN[key]
					r.observe(study.mob_id)
					check(r.learn(key, wallet), "Lancement • " + key)
					for i in study.kills:
						r.observe(study.mob_id, true)
					check(not r.can_learn(id) and r.validate_study(key), "Validation requise • " + id)
				else:
					r.learn(key, wallet)
			if skip != "":
				check(not r.learn(id, wallet), "%s bloqué sans %s" % [id, skip])
				continue
			check(r.learn(id, wallet), "Prérequis suffisants • " + id)
			var models := r.completed()
			check(Research.MODULES[id].towers.any(func(model): return model in models),
				"Au moins un modèle compatible sans étude supplémentaire • " + id)
	for id in Research.TECH.keys() + Research.GEN.keys():
		check(id in used, "Recherche utile à l’Atelier • " + id)

func check_tree(workshop: WorkshopPanel, id: String) -> void:
	var nodes := {}
	var expected := []
	for node in workshop.diagram.values():
		check(node.id not in nodes, "Étape en double • %s dans %s" % [node.id, id])
		nodes[node.id] = true
		for req in Research.entry(node.id).get("req", []):
			expected.append([req, node.id])
	for edge in workshop._edges:
		var pair := [edge[0].id, edge[1].id]
		check(pair in expected and edge[0].p.y < edge[1].p.y, "Lien de l’arbre • " + id)
		expected.erase(pair)
	check(id in nodes and expected.is_empty(), "Arbre complet • " + id)

func run() -> void:
	prerequisites()
	migration()
	var level := preload("res://scenes/niveau_01.tscn").instantiate()
	level._storage = storage
	var s: GameSession = level.session
	s.profile.wallet = GoldWallet.new(40000)
	s.sound = false
	root.add_child(level)
	current_scene = level
	level.set_process(false)
	await process_frame
	var research := s.city.research
	var tree: ResearchTree = level.hud.research_tree
	var badge := HudLayout.STUDY.get_center()
	check(level.hud.hit(badge).is_empty() and "lab" not in level.hud.combat_actions(), "Aucun raccourci sans étude")
	check(not research.discovered("pom") and not research.discovered("M020") and not research.learn("GEN_01", s.wallet), "Le Pom reste inconnu")
	s.launch()
	var game := s.game
	game.reinforce(preload("res://content/species/sautille.tres"), 0)
	game.reinforce(Luma.campaign().species.filou, 0)
	eliminate(game, Luma.campaign().species.pom, 22)
	check(research.kills.pom == 0 and research.can_learn("GEN_01") and not s.research("GEN_01"), "Les éliminations avant le lancement ne comptent pas")
	level.recommencer()
	s.menu("city")
	check(s.build_in_city("technologie"), "Construction du Centre")
	s.menu("tech")
	check(s.research("ARM_01"), "Mécanique d’armement")
	s.back()
	var balance := s.wallet.balance
	check(s.city.repair_requirement("atelier") == "ARM_07" and not s.build_in_city("port-8")
			and not s.build_in_city("atelier") and s.wallet.balance == balance, "Atelier verrouillé sans Assemblage modulaire")
	check(s.city.repair_requirement("genetique") == "ARM_07" and not s.build_in_city("port-14")
			and not s.build_in_city("genetique") and s.wallet.balance == balance, "Laboratoire verrouillé sans Assemblage modulaire")
	s.menu("tech")
	level.actualiser(0)
	check(s.city.tech_locked("ARM_07") and "tech_select_ARM_07" not in tree._areas and not s.research("ARM_07"),
			"Assemblage modulaire verrouillé avant la fin de la carte 3")
	s.profile.record_stars("niveau_3", 1)
	tree._arrange()
	click("tech_select_ARM_07")
	check("building" in tree.sheet.sections and tree.sheet._building_rects.has_all(["port-8", "port-14"]),
			"L’Atelier et le Laboratoire sont associés à Assemblage modulaire")
	click("tech_study")
	check(s.city.modules_revealed and tree.ui.nodes().size() == 16 and "tech_tab_CHI" in tree.ui.buttons,
			"Assemblage complète l’Armement et l’Énergétique, la Chimie garde ses trois recherches")
	check("tech_select_CHI_01" in tree.ui.buttons and not s.research("CHI_03"), "Corrosion réservée au Laboratoire")
	check(tree.ui.pages() == ["tech"], "Assemblage seul ne fait apparaître aucun onglet de bâtiment")
	# Sortir puis revenir entre deux images interrompt la cascade sans laisser de zone inactive.
	s.back()
	s.menu("tech")
	level.actualiser(0.0)
	check(not tree.ui.reveal.visible and tree.hit(tree.ui.tech_position("ENE_03")) == "tech_select_ENE_03",
			"Arbre complet dès la réouverture du Centre")
	click("back")
	check(s.build_in_city("atelier"), "Assemblage modulaire suffit pour réparer l’Atelier")
	s.menu("workshop")
	level.actualiser(0.0)
	check(tree.ui.pages() == ["tech", "workshop"] and "tech_page_lab" not in tree._areas, "Seul l’Atelier rejoint le Centre après sa réparation")
	tree.workshop.selected_module = "M001"
	tree.workshop.family = Research.MODULES.M001.family
	tree._arrange()
	check("tech_link_CHI_06" not in tree._areas and "tech_study" not in tree._areas and "tech_required" not in tree._areas,
			"Braises persistantes attend le Laboratoire sans révéler Composés incendiaires")
	for node in tree.workshop.diagram.values():
		check(node.id not in Research.TECH or s.city.tech_visible(node.id), "Schéma limité aux recherches visibles")
	s.back()
	var atelier_seul := LevelCheckpoint.new(s.wallet, s.city, s.collection)
	s.menu("tech")
	level.actualiser(0)
	click("tech_select_ARM_07")
	click("tech_link_M100")
	check(tree.sheet._mount_hint() == "Usine à réparer", "Prévenir avant fabrication si l’Usine manque")
	click("tech_study")
	check(StoryCatalog.FIRST_MODULE_CRAFTED in s.dialogue_queue
			and level._prologue._dialogue_id == StoryCatalog.FIRST_MODULE_CRAFTED
			and level._prologue.dialogue_visible,
			"Mini-transmission au premier module fabriqué")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	root.push_input(esc, true)
	current_scene.actualiser(0.0)
	click("tech_slot_luciole_0")
	check(s.modal == "workshop" and research.owns("M100"), "Module fabricable sans Usine, emplacement inaccessible")
	click("back")
	atelier_seul.restore(s.wallet, s.city, s.collection)
	balance = s.wallet.balance
	check(s.city.repair_requirement("genetique").is_empty() and s.build_in_city("port-14")
			and not s.build_in_city("genetique") and s.wallet.balance == balance - 235,
			"Laboratoire réparé une seule fois indépendamment de l’Usine")
	check(s.build_in_city("usine"), "Réparation de l’Usine après le Laboratoire")
	s.menu("factory")
	level.actualiser(0)
	click("tech_stat_modules")
	balance = s.wallet.balance
	check("improve_luciole_modules" not in tree._areas and not s.upgrade_model("luciole", "modules")
			and s.city.module_slots("luciole") == 0 and s.wallet.balance == balance, "L’Atelier sans module ne suffit pas")
	click("back")
	s.menu("workshop")
	level.actualiser(0)
	check(not s.research("M020") and not s.research("GEN_01"), "Étude obligatoire au laboratoire")
	click("tech_page_tech")
	check(tree.ui.reveal.visible and "tech_select_CHI_05" not in tree._areas, "Déploiement de la Chimie depuis l’onglet Technique")
	click("tech_page_lab")
	check(not tree.ui.reveal.visible and not s.city.chemistry_pending, "Changement d’onglet en pleine animation")
	check(level.hud.layout.menu_buttons("lab").back == Rect2(36, 36, 66, 66) and level.hud.hit(Vector2(1851, 69)).is_empty(), "Fermeture unique du laboratoire par la flèche à gauche")
	click("back")
	check(s.modal == "city", "Retour direct en ville malgré les changements de bâtiment")
	s.menu("lab")
	level.actualiser(0)
	click("tech_bestiary")
	check("tech_select_GEN_02" in tree._areas and "tech_select_GEN_03" not in tree._areas, "Le bestiaire ne révèle que les espèces rencontrées")
	click("tech_select_sautille")
	check(tree.ui.specimen.id == "sautille" and "tech_study" not in tree._areas and tree.sheet.description.size() > 0, "Capacité sans étude ni élimination")
	check("tech_zoom" not in tree._areas and "tech_specimen" not in tree._areas, "Pas d’agrandissement des espèces")
	touch(tree.sheet.hero.get_center())
	touch(tree.lab.pod_center())
	check(tree._dialog.is_empty() and tree.ui.specimen.id == "sautille", "Illustrations du laboratoire non interactives")
	click("tech_studies")
	click("tech_select_GEN_01")
	var before := s.wallet.balance
	click("tech_study")
	check(research.active_study == "GEN_01" and not research.owns("GEN_01") and research.kills.pom == 0, "Démarrage à zéro")
	check(not s.research("GEN_01") and not s.research("GEN_02") and not s.validate_study("GEN_01"), "Ni double paiement, ni cumul, ni validation anticipée")
	check(s.wallet.balance == before - Research.GEN.GEN_01.gold and not research.can_learn("M020"), "Un seul débit, module bloqué")
	click("tech_next_item")
	check(tree.ui.selected_id == "GEN_02" and "tech_study" not in tree._areas, "Autre étude bloquée")
	click("tech_active")
	check(tree.ui.selected_id == "GEN_01", "Retour à l’étude active")
	s.back()
	s.back()
	s.launch()
	eliminate(s.game, Luma.campaign().species.filou, 10)
	eliminate(s.game, Luma.campaign().species.pom, 7)
	level.recommencer()
	var partial := Luma.new_session()
	storage.read(partial, "jardin")
	var progress := partial.city.research
	check(progress.active_study == "GEN_01" and progress.kills.pom == 7 and progress.kills.filou == 0 and "sautille" in progress.kills, "Profil et compteur partiel de la bonne espèce")
	s.select_slot(1)
	touch(badge)
	check(s.chosen == 1, "Le compteur inactif conserve la sélection")
	check(s.modal.is_empty() and level.hud.hit(badge).is_empty() and "lab" not in level.hud.combat_actions(), "Compteur inactif avant le seuil")
	s.launch()
	eliminate(s.game, Luma.campaign().species.pom, 16)
	check(research.kills.pom == 20 and not s.validate_study("GEN_01") and not research.owns("GEN_01"), "Seuil plafonné, retour au laboratoire obligatoire")
	s.select_slot(2)
	touch(badge)
	check(s.chosen == 2, "Un toucher pendant la vague conserve le socle")
	s.menu("lab")
	check(s.modal.is_empty() and level.hud.hit(badge).is_empty() and "lab" not in level.hud.combat_actions(), "Étude terminée pendant une vague sans accès au laboratoire")
	level.recommencer()
	storage.read(partial, "jardin")
	check(progress.can_validate("GEN_01") and not progress.can_learn("GEN_02") and not progress.can_learn("M020"), "Validation en attente après relecture")
	var tower_price := s.game.build_cost(s.game.level.tower("luciole"))
	check(s.game.build(0, "luciole"), "Luciole du premier socle")
	before -= tower_price
	s.select_slot(0)
	level.actualiser(0)
	check("lab" in level.hud.combat_actions() and level.hud.hit(Vector2(500, 60)) == "lab" and level.hud.hit(Vector2(683, 74)) == "lab", "Portrait et compteur cliquables")
	touch(badge)
	check(s.modal == "lab" and tree.ui.selected_id == "GEN_01" and "tech_validate" in tree._areas and not research.owns("GEN_01"), "Raccourci vers la fiche sans validation automatique")
	click("back")
	check(s.modal.is_empty() and s.chosen == 0, "Fermeture sur la même carte et le même socle")
	touch(Vector2(683, 74))
	check(tree.ui.selected_id == "GEN_01" and not s.validate_study("GEN_02") and not s.research("GEN_02"), "Seule l’étude terminée peut être validée")
	click("tech_validate")
	check(research.owns("GEN_01") and not s.validate_study("GEN_01") and not s.research("GEN_01"), "Étude unique")
	click("tech_link_M020")
	check(s.modal == "workshop" and tree.ui.selected_id == "M020", "Lien vers le module")
	check(tree.sheet._mount_hint() == "Emplacement à ouvrir", "Luciole acquise sans emplacement")
	click("tech_study")
	check(not s.research("M020") and s.wallet.balance == before - Research.GEN.GEN_01.gold - Research.MODULES.M020.gold, "Un débit par achat")
	check("tech_fit_luciole_0" not in tree._areas and "tech_slot_luciole_0" in tree._areas and "tech_fit_local_0" not in tree._areas and not s.equip_module("luciole", 0, "M020"), "Le premier module ne donne pas d’emplacement gratuit")
	click("tech_slot_luciole_0")
	check(s.modal == "factory" and tree.factory.model == "luciole" and tree.factory.stat_key() == "modules", "Accès direct à la ligne Modules de l’Usine")
	click("improve_luciole_modules")
	check(s.city.module_slots("luciole") == 1, "Premier emplacement de Luciole débloqué")
	click("tech_page_workshop")
	check(tree.sheet._mount_hint().is_empty(), "Luciole peut recevoir le module")
	check("tech_fit_luciole_0" in tree._areas and "tech_slot_luciole_1" in tree._areas and "tech_fit_luciole_1" not in tree._areas, "Seul le premier emplacement est disponible")
	click("tech_fit_luciole_0")
	check(research.loadout("luciole")[0] == "M020", "Montage au toucher")
	click("tech_fit_local_0")
	check(s.selected.modules[0].is_empty() and research.loadout("luciole")[0] == "M020", "Retrait sur ce seul socle")
	click("tech_slot_local_1")
	check(s.modal == "factory" and tree.factory.model == "luciole" and tree.factory.stat_key() == "modules", "Accès depuis la deuxième case verrouillée")
	click("improve_luciole_modules")
	check(s.city.module_slots("luciole") == 2, "Second emplacement de Luciole débloqué")
	click("tech_page_workshop")
	click("tech_fit_local_1")
	check(s.selected.modules[1] == "M020", "Équipement individuel dans la deuxième case")
	var extra_factory: int = CityState.UPGRADE_COST.modules[0] + CityState.UPGRADE_COST.modules[1]
	click("tech_filter_2")
	check(tree.ui.selected_id == "M020" and tree.workshop.diagram.size() == 2, "Filtre des modules fabriqués")
	click("tech_detail")
	click("tech_zoom")
	click("tech_close")
	click("tech_filter_0")
	click("tech_family_0")
	for pin in tree.workshop.diagram:
		if tree.workshop.diagram[pin].id == "M001":
			click(pin)
			break
	click("tech_required")
	check(tree.ui.selected_id == "CHI_06" and s.modal == "tech", "Prérequis de Braises persistantes")
	var loaded := Luma.new_session()
	storage.read(loaded, "jardin")
	var saved := loaded.city.research
	check(saved.owns("GEN_01") and saved.owns("M020") and saved.kills.pom == 20 and loaded.wallet.balance == before - Research.GEN.GEN_01.gold - Research.MODULES.M020.gold - extra_factory, "Profil relu")
	check(saved.loadout("luciole")[0] == "M020", "Montage sauvegardé")
	var checkpoint := LevelCheckpoint.new(s.wallet, s.city, s.collection)
	for id in Research.TECH:
		if not research.owns(id):
			check(s.research(id), "Étude • " + id)
	for id in Research.GEN:
		research.observe(Research.GEN[id].mob_id)
	click("tech_page_lab")
	for id in Research.GEN:
		click("tech_studies")
		check(tree.lab.studies_open, "Sélecteur des espèces ouvert")
		click("tech_select_" + id)
		check(tree.ui.selected_id == id and not tree.lab.studies_open, "Espèce observée • " + id)
		var related := Research.MODULES.keys().filter(func(module): return id in Research.MODULES[module].req)
		check(not related.is_empty() and tree.sheet.related_ids == related, "Débouchés de l’étude • " + id)
		check("tech_zoom" not in tree._areas and "tech_specimen" not in tree._areas, "Pas d’agrandissement de l’étude • " + id)
		if id != "GEN_01":
			click("tech_study")
			var info: Dictionary = Research.GEN[id]
			for i in info.kills:
				research.observe(info.mob_id, true)
			tree.refresh(s, level.hud.skin, level.hud.layout, "")
			click("tech_validate")
	click("tech_page_workshop")
	check(s.modal == "workshop", "Accès direct à l’atelier depuis le laboratoire")
	click("tech_page_tech")
	check(not tree.ui.reveal.visible and "tech_select_CHI_05" in tree._areas, "Aucune reprise de l’animation interrompue")
	click("tech_select_ARM_02")
	click("tech_more")
	check(tree._dialog == "related", "Liste des modules associés")
	for id in tree.sheet.related_ids:
		check("tech_link_" + id in tree._areas, "Lien vers le module associé • " + id)
	click("tech_link_M005")
	check(s.modal == "workshop" and tree.ui.selected_id == "M005", "Accès à un module depuis la liste complète")
	var module_hero: Rect2 = tree.sheet.hero
	check("tech_family_9" not in tree._areas, "Constellations masquées sans achat de skin de tour")
	var purchases := PackedStringArray()
	for skin in SkinCollection.PRICES:
		if skin.get_slice("_", 0) not in SkinCollection.TOWER_PRICES:
			continue
		purchases.append(skin)
		if purchases.size() not in [4, 5, 14, 15, 24, 25, 34, 35]:
			continue
		s.collection.restore(purchases, null)
		tree.refresh(s, level.hud.skin, level.hud.layout, "")
		var count := floori((purchases.size() + 5) / 10.0)
		check(("tech_family_9" in tree._areas) == (count > 0), "Famille visible au premier palier")
		check(tree.workshop.members("Constellations") == Research.CONSTELLATIONS.keys().slice(0, count),
			"Uniquement les modules découverts à %d achats" % purchases.size())
		if count == 4:
			break
	s.collection.unlock_all()
	click("tech_filter_0")
	var seen := {}
	var arranged := {}
	for i in tree.workshop.families.size():
		click("tech_family_%d" % i)
		# Une référence obsolète dans le plan est masquée par le filtre du catalogue.
		for row in WorkshopPanel.GROUPS[i]:
			for number in row:
				var key := "M%03d" % number
				check(key in Research.MODULES and Research.MODULES[key].family == tree.workshop.family
						and key not in arranged, "Emplacement unique dans la bonne famille • " + key)
				arranged[key] = true
		for node in tree.workshop.diagram.values():
			if node.id in Research.MODULES and Research.MODULES[node.id].family == tree.workshop.family:
				seen[node.id] = true
	check(seen.size() == Research.MODULES.size(), "Les dix familles présentent tous les modules")
	var saved_balance := s.wallet.balance
	s.wallet.balance = 0
	click("tech_filter_1")
	check(tree.workshop._filter_counts[1] == Research.CONSTELLATIONS.size() and "tech_study" in tree._areas,
		"Les quatre Constellations sont fabricables sans or")
	for id in Research.CONSTELLATIONS:
		check(tree.workshop.matches(id), "Disponible à zéro or • " + id)
	s.wallet.balance = Research.MODULES.M001.gold
	tree.refresh(s, level.hud.skin, level.hud.layout, "")
	check(tree.workshop.matches("M001") and not tree.workshop.matches("M002"), "Filtre au solde exact")
	s.wallet.balance = saved_balance
	click("tech_filter_0")
	click("tech_family_%d" % tree.workshop.families.find(Research.MODULES.M083.family))
	for key in tree.workshop.diagram:
		if tree.workshop.diagram[key].id == "M083":
			click(key)
			break
	check(tree.ui.selected_id == "M083" and "tech_link_M001" in tree._areas and "tech_study" not in tree._areas
		and not s.research("M083") and s.wallet.balance == saved_balance, "Point de fusion exige Braises persistantes")
	click("tech_required")
	check(tree.ui.selected_id == "M001" and s.modal == "workshop", "Lien vers le module à fabriquer")
	var digit := RegEx.create_from_string("[0-9]")
	var pixel := RegEx.create_from_string("(?i)(\\bpx\\b|pixel)")
	for id in Research.MODULES:
		var info: Dictionary = Research.MODULES[id]
		var family: String = info.family
		if family != tree.workshop.family:
			click("tech_family_%d" % tree.workshop.families.find(family))
		for key in tree.workshop.diagram:
			if tree.workshop.diagram[key].id == id:
				click(key)
				break
		check(tree.ui.selected_id == id, "Sélection • " + id)
		if id == "M055":
			check(tree.sheet._mount_hint() == "Modèle à acquérir", "Les recherches seules ne donnent pas le Canon lourd")
		click("tech_detail")
		check_tree(tree.workshop, id)
		click("tech_detail")
		check(tree.sheet.description.size() <= 5, "Taille de la description • " + id)
		check(not info.effect.is_empty() and digit.search(info.effect) == null and "%" not in info.effect, "Description sans chiffre • " + id)
		check(not info.detail.is_empty() and digit.search(info.detail) != null, "Détails chiffrés dans la loupe • " + id)
		for field in ["effect", "detail", "example", "limit"]:
			check(pixel.search(info[field]) == null, "Aucune mention en px (%s) • %s" % [field, id])
		var sections := tree._zoom_sections(info)
		check(sections.size() == 3 and sections[0].top >= 260.0 and sections[-1].bottom <= 930.0, "Fenêtre de loupe cadrée • " + id)
		for s_idx in range(1, sections.size()):
			check(sections[s_idx].top >= sections[s_idx - 1].bottom + 16.0, "Espacement des blocs de loupe • " + id)
		check(tree.sheet.hero == module_hero, "Illustration de taille constante • " + id)
		if id == Research.HARMONY:
			check(not research.owns(id) and not research.can_learn(id) and "tech_study" not in tree._areas and not s.research(id), "Harmonie réservée à la ville complète")
			continue
		if id in Research.CONSTELLATIONS:
			var balance_before := s.wallet.balance
			click("tech_study")
			check(s.wallet.balance == balance_before, "Aucun débit à l’Atelier • " + id)
		elif id != "M020":
			click("tech_study")
		if id == "M001":
			check(research.can_learn("M083"), "Braises persistantes débloque Point de fusion après l’étude de Moussu")
		check(tree.sheet.hero == module_hero, "Illustration stable après fabrication • " + id)
		for model in Research.MODULES[id].towers:
			var tower_card: Rect2 = tree.ui.buttons["tech_tower_" + model]
			check(tower_card.end.y <= (908 if tree.sheet.mounts else tree.sheet.button_rect.position.y), "Espace pour l’équipement • " + id)
		if id == "M004":
			click("tech_fit_luciole_1")
		check(research.owns(id) and not s.research(id), "Achat unique • " + id)
	check(research.modules.size() == Research.MODULES.size() - 1, "Tous les modules fabricables")
	check(research.loadout("luciole") == PackedStringArray(["M020", "M004"]), "Deux emplacements accessibles")
	checkpoint.restore(s.wallet, s.city, s.collection)
	check(research.loadout("luciole") == saved.loadout("luciole"), "Montage restauré")
	check(research.modules == saved.modules and research.studies == saved.studies and research.kills.size() == 11, "Retour au point de départ")
	check(not research.active_study and research.kills.filou == 0 and research.kills.pom == 20, "Aucun compteur conservé pour un achat annulé")
	for species in Luma.campaign().species.values():
		research.observe(species.id)
		check(species.role != "" and species.rule != "" and species.strategy != "", "Fiche complète • " + species.id)
	click("tech_page_lab")
	click("tech_bestiary")
	check(tree.lab.bestiary.size() == 37, "Toutes les espèces, boss et renforts compris")
	for key in tree._areas:
		check(ResearchTree.DIALOG.encloses(tree._areas[key]), "Fiche dans le cadre du bestiaire • " + key)
		check(level.hud.hit(tree._areas[key].get_center()) == key, "Accès au bestiaire • " + key)
	click("tech_select_bourgeon")
	check(tree.ui.specimen == Luma.campaign().species.bourgeon and "tech_study" not in tree._areas, "Fiche d’un renfort")
	level.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("Génétique et modules • %d erreur(s)" % errors)
	quit(int(errors > 0))
