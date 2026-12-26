extends SceneTree
## Parcours des 44 silhouettes avec les commandes du jeu et un profil temporaire.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var fichier := "user://ville_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var erreurs := 0
var vue: CityView
var s: GameSession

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
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _pointer(point: Vector2, presse: bool, tactile := false, annule := false, index := 3) -> void:
	var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
	if tactile:
		event.index = index
		event.canceled = annule
	else:
		event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = presse
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(point: Vector2, tactile := false) -> void:
	_pointer(point, true, tactile)
	_pointer(point, false, tactile)

func _relire() -> GameSession:
	var profil := Luma.new_session()
	stockage.read(profil, "niveau_1")
	return profil

func _regles() -> void:
	var debut := CityState.new(Luma.campaign(), false)
	_verifier(debut.next_repair() == CityState.STRATEGIC.technologie, "Premier objectif : Centre technologique")
	var fonds := GoldWallet.new(694)
	_verifier(not debut.site_visible("port-14") and not debut.build("genetique", fonds)
			and fonds.balance == 694, "Laboratoire masqué au départ, sans débit")
	_verifier(debut.build("technologie", fonds) and debut.next_repair() == CityState.STRATEGIC.usine, "Deuxième objectif : Usine après le Centre")
	_verifier(debut.research.learn("ARM_01", fonds)
			and debut.research.learn("ARM_07", fonds), "Assemblage modulaire sans Usine")
	_verifier(debut.next_repair() == CityState.STRATEGIC.usine, "Usine reste le deuxième objectif après Mécanique d’armement")
	var test_usine := CityState.new(Luma.campaign(), false)
	var bourse := GoldWallet.new(2000)
	_verifier(test_usine.build("port-1", bourse) and test_usine.build("technologie", bourse)
			and test_usine.research.learn("ARM_01", bourse) and test_usine.build("usine", bourse), "Phare, Centre et Usine réparés")
	_verifier(test_usine.next_repair() == "port-2", "Après le Centre et l’Usine, aucun objectif de traversée vers les autres îles")
	_verifier(not debut.repair_locked("genetique") and not debut.build("port-14", fonds)
			and fonds.balance == 234, "Laboratoire débloqué, sans découvert")
	fonds.credit(1)
	_verifier(debut.build("genetique", fonds) and fonds.balance == 0
			and debut.built == PackedStringArray(["port-13", "port-14"]), "Laboratoire sans Usine ni Atelier avec le solde exact")
	debut.restore(PackedStringArray(["port-14"]))
	_verifier(debut.site_visible("port-14") and not debut.repair_locked("genetique"),
			"Ancien Laboratoire conservé même sans Assemblage modulaire")
	var ville := CityState.new(Luma.campaign())
	var or_dispo := GoldWallet.new(105)
	_verifier(not ville.build("inconnu", or_dispo) and not ville.build("ecume-1", or_dispo), "Pas d’achat hors carte")
	_verifier(ville.build("port-4", or_dispo) and not ville.build("port-1", or_dispo), "Débit exact et refus sans or")
	_verifier(ville.islands.size() == 1 and ville.income_per_wave == 1, "La gare seule ne suffit pas")
	ville.restore(PackedStringArray(["inconnu", "veille-1", "port-1", "port-1", "ecume-6"]))
	_verifier(ville.built == PackedStringArray(["port-1"]) and ville.islands.size() == 1, "Sauvegarde avec doublons et îles cachées")
	ville.restore(PackedStringArray(["port-8"]))
	_verifier(CityState.STRATEGIC.atelier in ville.built and ville.happiness.total == 2 and ville.income_per_wave == 1,
			"Une résidence déjà réparée devient un atelier sans perte de bonheur ni de revenu")
	var ids := ville.sites.keys()
	for cas in [
		[ids.slice(0, 15), 24, 0], [ids.slice(0, 15) + ["port-18"], 25, 10],
		[ids.slice(0, 24) + ["ecume-6"], 49, 10], [ids.slice(0, 25), 50, 20],
		[ids.slice(0, 34), 74, 20], [ids.slice(0, 35), 75, 30],
		[ids.slice(0, 43), 94, 30], [ids, 100, 40],
	]:
		ville.restore(PackedStringArray(cas[0]))
		_verifier(ville.happiness.total == cas[1] and ville.happiness_income == cas[2] / 10 * CityState.GOLD_PER_THRESHOLD, "Revenu à %d de bonheur" % cas[1])
	var a79 := ids.slice(0, 32) + ["petales-1", "petales-2", "petales-3", "petales-5", "petales-6", "veille-4"]
	for cas in [
		[[], 0, "triste"], [ids.slice(0, 12), 19, "triste"], [ids.slice(0, 13), 20, "espoir"],
		[ids.slice(0, 19) + ["ecume-1", "ecume-2", "ecume-3"], 39, "espoir"], [ids.slice(0, 20), 40, "souriante"],
		[ids.slice(0, 28), 59, "souriante"], [ids.slice(0, 28) + ["alizes-4"], 60, "heureuse"],
		[a79, 79, "heureuse"], [a79 + ["veille-6"], 80, "rayonnante"],
		[ids.slice(0, 43), 94, "rayonnante"], [ids + ids, 100, "emerveillee"],
	]:
		ville.restore(PackedStringArray(cas[0]))
		_verifier(ville.happiness.total == cas[1] and CityView.CARTE.expression_bonheur(ville.happiness.total).slug == cas[2], "Palier %d" % cas[1])
	_verifier(ville.happiness.points == 75 and ville.happiness.bonus == 25 and ville.site_income == 369 and ville.income_per_wave == 469, "Plafond unique")
	# Une ancienne sauvegarde à 100 ne contient pas encore le nouveau module.
	ville.research.restore_collection({}, null, PackedStringArray())
	_verifier(ville.research.owns(Research.HARMONY), "Harmonie offerte à un archipel restauré avant la mise à jour")
	ville.restore(PackedStringArray(ids.slice(0, 43)))
	ville.research.restore_collection({}, null, PackedStringArray([Research.HARMONY]))
	_verifier(not ville.research.owns(Research.HARMONY) and not ville.research.can_learn(Research.HARMONY), "Harmonie inaccessible avant 100, même avec un ancien achat")
	var derniere: String = ids[-1]
	var solde := GoldWallet.new(ville.sites[derniere].coutOr)
	var skins := SkinCollection.new()
	var checkpoint := LevelCheckpoint.new(solde, ville, skins)
	_verifier(ville.build(derniere, solde) and solde.balance == 0 and ville.research.modules.count(Research.HARMONY) == 1, "Récompense offerte une seule fois après la dernière réparation")
	skins.unlock_city_rewards(ville.happiness.total)
	_verifier(skins.toggle("pilote_emerveillement"), "Récompense équipable après la dernière réparation")
	checkpoint.restore(solde, ville, skins)
	_verifier(not ville.research.owns(Research.HARMONY) and ville.happiness.total < 100, "La récompense suit le retour de la ville au point de départ")
	_verifier(skins.owned.is_empty() and skins.current("pilote") == "pilote", "Le retour au checkpoint retire aussi Émerveillement")

func _gestes() -> void:
	for y in [465.0, 537.0, 609.0]:
		_verifier(vue.hit(Vector2(1845.0, y)) not in ["agrandir", "ensemble", "reduire"], "Boutons de zoom absents sur la carte de la ville")
	var p := Vector2(955, 548)
	var avant := vue.carte.monde(p)
	var roue := InputEventMouseButton.new()
	roue.button_index = MOUSE_BUTTON_WHEEL_UP
	roue.pressed = true
	roue.position = p
	root.push_input(roue, true)
	_verifier(vue.carte.zoom > 1 and vue.carte.monde(p).distance_to(avant) < 0.1, "Zoom sous le pointeur")
	_pointer(p, true)
	_pointer(p + Vector2(120, 0), false)
	_verifier(vue.carte.centre.x < vue.carte.cadre.get_center().x and vue.selection.is_empty(), "Glisser sans choisir")
	_clic(CityView.MINI.get_center(), true)
	_verifier(vue.carte.centre.distance_to(vue.carte.cadre.get_center()) < 1, "Mini-carte")
	_pointer(p, true, true)
	_pointer(p + Vector2(90, 0), true, true, false, 4)
	var glisse := InputEventScreenDrag.new()
	glisse.index = 4
	glisse.position = p + Vector2(240, 0)
	root.push_input(glisse, true)
	_pointer(p, false, true)
	_pointer(glisse.position, false, true, false, 4)
	_verifier(vue.carte.zoom > 2 and s.city.built.is_empty(), "Pincement sans réparation")
	_touche(KEY_0)
	_touche(KEY_2)
	_verifier(vue.carte.zoom == 1, "Aucune visite d’une île cachée")
	_pointer(p, true, true)
	_pointer(p, false, true, true)
	_verifier(vue.selection.is_empty(), "Annulation tactile")
	var or_avant := s.game.gold
	_clic(vue.REPERER.get_center())
	_verifier(vue.carte.zoom > 1 and vue.hit(vue.REPERER.get_center()) == "objectif", "Repérer sans proposer un achat au double-clic")
	_clic(vue.REPERER.get_center(), true)
	_verifier(vue.panneau == "fiche" and vue.selection == s.city.next_repair() and s.game.gold == or_avant, "Le deuxième appui ouvre la fiche sans débiter l’or")
	_touche(KEY_ESCAPE)
	_clic(vue.FERMER.get_center())
	_touche(KEY_0)

func _navigation_lieux() -> void:
	var centre := vue.carte.centre
	var zoom := vue.carte.zoom
	_clic(CityView.LIEUX.get_center())
	_verifier(vue.panneau == "lieux" and vue.carte.zone_visible.end.x < HudCanvas.HUD_PANEL.position.x, "La liste laisse la carte visible")
	for y in [465.0, 537.0, 609.0]:
		_verifier(vue.hit(Vector2(1231.0, y)).is_empty(), "Boutons de zoom absents devant les panneaux de la ville")
	_clic(CityView.PAGE_NEXT.get_center(), true)
	_verifier(vue.hit(vue._ligne_lieu(0).get_center()) == "liste_port-9", "Deuxième page du port")
	_touche(KEY_PAGEUP)
	_clic(vue._ligne_lieu(0).get_center())
	_verifier(vue.panneau == "fiche" and vue.selection == "port-1", "Fiche accessible depuis les lieux")
	_clic(CityView.COMPARER.get_center())
	_clic(CityView.RETOUR_FICHE.get_center())
	_clic(vue._croix().get_center())
	_verifier(vue.panneau == "lieux", "Retour de la fiche vers la liste")
	_touche(KEY_ESCAPE)
	_verifier(vue.carte.centre.is_equal_approx(centre) and is_equal_approx(vue.carte.zoom, zoom), "Restauration du cadrage de la ville")
	_clic(CityView.FERMER.get_center())


func _point(id: String) -> Vector2:
	# La silhouette d’une ruine n’occupe pas nécessairement son centre.
	var centre := vue.carte.ecran(vue.carte.foyer(id))
	for rayon in range(0, 100, 4):
		for j in 16:
			var p := centre + Vector2.from_angle(j * TAU / 16) * rayon
			if vue.hit(p) == "lieu_" + id:
				return p
	_verifier(false, "Silhouette inaccessible • " + id)
	return centre

func _reparations_verrouillees() -> void:
	var solde := s.game.gold
	for id in [CityState.STRATEGIC.atelier, CityState.STRATEGIC.genetique, CityState.STRATEGIC.usine]:
		_clic(_point(id))
		_verifier(vue.selection == id and vue.hit(vue.ACTION.get_center()).is_empty(), "Réparation désactivée • " + id)
		_clic(vue.FICHE.get_center())
		_verifier(vue.hit(vue._bouton_fiche().get_center()).is_empty(), "Bouton inactif sur la fiche • " + id)
		_touche(KEY_ENTER)
		_verifier(vue.panneau == "fiche" and id not in s.city.built and s.game.gold == solde, "Aucun achat au clavier • " + id)
		_touche(KEY_ESCAPE)

func _parcours() -> void:
	var carte := vue.carte
	var nombre := 0
	var reste := 23085
	var production := 0
	var iles := 1
	var navettes := 0
	var ordre := s.city.sites.keys()
	ordre.erase(CityState.STRATEGIC.technologie)
	ordre.push_front(CityState.STRATEGIC.technologie)
	ordre.erase(CityState.STRATEGIC.genetique)
	ordre.insert(1, CityState.STRATEGIC.genetique)
	for id in ordre:
		var site := carte.sites[id]
		_verifier(vue.carte.cle_batiment(id) == site.ruine, "Ruine • " + id)
		_clic(_point(id), nombre % 2 == 0)
		_verifier(vue.selection == id and s.game.gold == reste, "Sélection sans achat • " + id)
		_clic(vue.FICHE.get_center())
		_verifier(vue.panneau == "fiche" and vue.hit(Vector2(960, 540)) == "", "Fiche sans clic à travers")
		_clic(Vector2(960, 565), nombre % 2 == 0)
		_verifier(vue.panneau == "fiche" and vue.selection == id, "Lecture sans désélection • " + id)
		_clic(vue.COMPARER.get_center())
		_verifier(vue.panneau == "details" and vue.hit(vue._bouton_fiche().get_center()) == "fiche", "Comparaison sans achat • " + id)
		_touche(KEY_ESCAPE)
		_verifier(vue.panneau == "fiche" and s.game.gold == reste, "Retour de la comparaison • " + id)
		if nombre % 2 == 0:
			_clic(vue._bouton_fiche().get_center(), true)
		else:
			_touche(KEY_ESCAPE)
			_clic(vue.ACTION.get_center())
		nombre += 1
		reste -= int(site.coutOr)
		production += int(site.orParVague)
		if id in ["port-4", "ecume-6", "alizes-6", "petales-6"]:
			iles += 1
		if id in ["port-4", "port-11", "alizes-4", "petales-5", "veille-6"]:
			navettes += 1
			_verifier(vue._bonus.begins_with("Navette "), "Annonce de la nouvelle navette • " + id)
		_verifier(carte._navettes.flotte.size() == navettes, "Flotte après la réparation • " + id)
		_verifier(id in s.city.built and s.city.islands.size() == iles and carte.lieux.size() == 20 + 6 * (iles - 1), "Découverte • " + id)
		var revenu := production + 25 * floori(s.city.happiness.total / 25.0)
		_verifier(s.city.income_per_wave == revenu and not s.build_in_city(id), "Revenu sans double débit • " + id)
		var lu := _relire()
		_verifier(lu.city.income_per_wave == revenu, "Revenu après relecture • " + id)
		_verifier(lu.city.built == s.city.built and lu.wallet.balance == reste and lu.city.happiness == s.city.happiness, "Sauvegarde • " + id)
		_verifier(s.city.research.owns(Research.HARMONY) == (s.city.happiness.total == 100) and lu.city.research.owns(Research.HARMONY) == s.city.research.owns(Research.HARMONY), "Récompense et sauvegarde • " + id)
		for tenue in SkinCollection.CITY_REWARDS:
			_verifier((tenue in s.collection.owned) == (s.city.happiness.total == 100) and (tenue in lu.collection.owned) == (tenue in s.collection.owned), "Émerveillement et sauvegarde • " + tenue)
		_verifier(carte._commandes[0].cle == CityView.CARTE.expression_bonheur(s.city.happiness.total).cle and carte.cle_batiment(id) == site.construit, "Apparence • " + id)
		_verifier(carte._commandes.filter(func(d): return d.id == id and d.cle.begins_with("details/")).size() == 1, "Accessoire unique • " + id)
		_verifier(carte._commandes.any(func(d): return d.id == id and d.cle.begins_with("decor/pilote-")), "Habitants • " + id)
		if id == CityState.STRATEGIC.technologie:
			_verifier(vue.hit(vue._raccourci(1).get_center()) == "lieu_port-10", "Usine visible dès la réparation du Centre")
			_reparations_verrouillees()
		_clic(_point(id), nombre % 2 == 1)
		if id == CityState.SKIN_SHOP:
			_verifier(s.modal == "skins" and lu.can_open_skin_shop, "Boutique accessible par sa silhouette réparée")
			_touche(KEY_ESCAPE)
		elif id in GameSession.CITY_MENUS.values():
			_verifier(s.modal == GameSession.CITY_MENUS.find_key(id), "Menu stratégique • " + id)
			if s.modal == "lab":
				_verifier(current_scene.hud.research_tree.ui.pages() == ["tech", "lab"]
						and lu.city.built == PackedStringArray(["port-13", id]) and lu.city.research.owns("ARM_07"),
						"Laboratoire ouvert et sauvegardé après Assemblage, avant l’Usine et l’Atelier")
			if s.modal == "tech":
				s.profile.record_stars("niveau_3", 1)
				s.wallet.credit(Research.TECH.ARM_01.gold + Research.TECH.ARM_07.gold)
				_verifier(s.research("ARM_01") and s.research("ARM_07"), "Préparation de l’Usine et de l’Atelier")
			_touche(KEY_C)
		_verifier(s.modal == "city" and s.game.gold == reste, "Aucun nouvel achat")
	_verifier(carte._commandes.filter(func(d): return d.cle.begins_with("decor/pilote-")).size() == 57, "57 habitants")
	_verifier(carte._commandes.filter(func(d): return d.cle.begins_with("decor/navette-")).size() == 5, "Cinq navettes")
	_verifier(s.city.happiness.total == 100 and s.city.next_repair() == "", "Archipel complet")
	_verifier(s.collection.current("pilote") == "pilote", "Récompenses offertes sans changer le pilote")

func _atelier() -> void:
	var id := CityState.STRATEGIC.atelier
	var disposition: HudLayout = current_scene.hud.layout
	var boutons := disposition.menu_buttons("workshop")
	var lieu: Dictionary = vue.carte.lieux[id]
	var module := vue.carte.ecran(lieu.pied - Vector2(0, lieu.taille.y * 0.74))
	_verifier(vue.hit(module) == "lieu_" + id, "Le module doré fait partie de la zone cliquable")
	_clic(vue._raccourci(3).get_center(), true)
	_verifier(vue.selection == id and s.modal == "workshop" and "tech_filter_0" in boutons and "tech_find" not in boutons and "tech_family_0" in boutons and "back" in boutons, "Atelier avec familles et retour en ville")
	var arbre: ResearchTree = current_scene.hud.research_tree
	_clic(boutons["tech_family_%d" % arbre.workshop.families.find("Construction")].get_center())
	for touche in arbre.workshop.diagram:
		if arbre.workshop.diagram[touche].id == Research.HARMONY:
			_clic(boutons[touche].get_center())
			break
	_verifier(arbre.ui.selected_id == Research.HARMONY and "tech_slot_luciole_0" in boutons and "tech_fit_luciole_0" not in boutons, "Harmonie accessible mais emplacement verrouillé avant l’usine")
	_clic(boutons["tech_slot_luciole_0"].get_center())
	_verifier(s.modal == "factory" and arbre.factory.model == "luciole" and arbre.factory.stat_key() == "modules", "Raccourci vers les emplacements de Luciole à l’usine")
	s.wallet.credit(CityState.UPGRADE_COST.modules[0])
	current_scene.actualiser(0.0)
	_clic(disposition.menu_buttons("factory")["improve_luciole_modules"].get_center())
	_clic(disposition.menu_buttons("factory")["tech_page_workshop"].get_center())
	boutons = disposition.menu_buttons("workshop")
	_verifier(arbre.ui.selected_id == Research.HARMONY and "tech_fit_luciole_0" in boutons and "tech_slot_luciole_1" in boutons, "Premier emplacement de Luciole débloqué pour Harmonie")
	_clic(boutons["tech_fit_luciole_0"].get_center())
	_verifier(_relire().city.research.loadout("luciole")[0] == Research.HARMONY, "Montage de la récompense sauvegardé")
	_clic(boutons["tech_fit_luciole_0"].get_center())
	_clic(vue._raccourci(1).get_center())
	_verifier(s.modal == "workshop" and vue.selection == id, "Pas de clic à travers l’atelier")
	_clic(boutons.back.get_center(), true)
	_verifier(s.modal == "city" and vue.selection == id, "Retour tactile à l’atelier sélectionné")
	_touche(KEY_ENTER)
	_verifier(s.modal == "workshop", "Ouverture de l’atelier au clavier")
	_touche(KEY_ESCAPE)
	_touche(KEY_S)
	_verifier(s.modal == "skins" and disposition.shows_towers, "La boutique conserve son onglet précédent depuis la ville")
	_clic(disposition.menu_buttons("skins")["tab_3"].get_center(), true)
	_clic(disposition.menu_buttons("skins")["building_%d" % HudLayout.CITY_TABS.find("atelier")].get_center(), true)
	_verifier(disposition.shows_buildings and disposition.building_tab == HudLayout.CITY_TABS.find("atelier")
			and disposition.offers.keys() == ["atelier", "atelier_lagon", "atelier_canopee", "atelier_eclipse"], "Sélection des apparences de l’atelier")
	_touche(KEY_ESCAPE)
	_clic(vue._raccourci(1).get_center())
	_touche(KEY_ESCAPE)
	_touche(KEY_S)
	_verifier(s.modal == "skins" and disposition.shows_buildings and disposition.building_tab == HudLayout.CITY_TABS.find("atelier"),
			"La réouverture depuis la ville avec l’usine sélectionnée conserve l’onglet ouvert avant fermeture")
	_touche(KEY_ESCAPE)

func _jouer() -> void:
	_regles()
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	jardin.session.skip_story = true
	jardin.session.profile.wallet = GoldWallet.new(23085)
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	s = jardin.session
	vue = jardin.hud.city
	var acces := HudLayout.HEADER.city.get_center()
	_verifier(not s.build_in_city("port-1"), "Aucun achat depuis la carte")
	_clic(acces)
	_verifier(vue._raccourcis == ["technologie"] and vue.carte.lieux.size() == 18 and "port-14" not in vue.carte.lieux,
			"Laboratoire et Atelier masqués avant la découverte des modules")
	_verifier(not vue.skins_button.has_area() and vue.hit(vue._raccourci(1).get_center()) != "skins", "Bouton Skins absent avant la carte 3")
	s.profile.record_stars("niveau_3", 1)
	jardin.actualiser(0.0)
	_verifier(vue.skins_button.has_area() and vue.hit(vue._raccourci(1).get_center()) == "skins", "Boutique proposée sous le Centre après la carte 3")
	s.profile.restore_module_access(true)
	jardin.actualiser(0.0)
	_verifier(vue.hit(vue._raccourci(1).get_center()) == "lieu_port-14" and vue.hit(vue._raccourci(2).get_center()) == "lieu_port-8", "Labo et Atelier accessibles après la découverte")
	_verifier(vue.hit(vue._raccourci(3).get_center()) == "skins", "Boutique en bas du volet sans Usine")
	s.menu("tech")
	s.menu("workshop")
	s.menu("skins")
	_verifier(s.modal == "city" and vue.visible and vue.carte.lieux.size() == 20, "Seul le port est accessible")
	_touche(KEY_M)
	_verifier(s.sound and s.modal == "city", "Son accessible dans la ville")
	_touche(KEY_M)
	_gestes()
	_navigation_lieux()
	_parcours()
	_atelier()
	_clic(vue.BILAN.get_center())
	_verifier(vue.panneau == "bilan", "Bonheur et îles")
	_clic(vue._ligne_ile(4).get_center(), true)
	_verifier(vue.carte.zoom > 1 and vue.panneau == "", "Visite du cap")
	_clic(vue.RETOUR.get_center(), true)
	_verifier(s.modal == "" and s.game.build(1, "luciole"), "Retour et défense à zéro or")
	s.city.research.equipment.luciole = PackedStringArray([Research.HARMONY, ""])
	current_scene.actualiser(0.0)
	var etoiles: Node2D = current_scene.carte._tours[1]._harmonie
	_verifier(etoiles.visible and etoiles.get_child_count() == 5 and etoiles.get_child(0).modulate.a > etoiles.get_child(1).modulate.a, "Une étoile allumée pour un modèle posé")
	s.city.research.equipment.erase("luciole")
	current_scene.actualiser(0.0)
	_verifier(not etoiles.visible, "Retrait des étoiles lorsque le module est retiré")
	_touche(KEY_SPACE)
	_clic(acces)
	_touche(KEY_C)
	_verifier(s.modal == "" and s.game.state == "wave", "Ville verrouillée")
	_touche(KEY_P)
	_touche(KEY_C)
	_verifier(s.modal == "pause", "Pause et vague en cours")
	_touche(KEY_ESCAPE)
	for i in 1000:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	_verifier(s.game.gold == 558 and s.game.current_wave.city_income == 469, "Butin, bonus et revenu maximal")
	_touche(KEY_C)
	var temps := s.game.time
	_touche(KEY_RIGHT)
	_touche(KEY_I)
	s.advance(5.0)
	_verifier(vue.panneau == "fiche" and s.game.time == temps, "Suspension entre deux vagues")
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	_verifier(s.game.time == temps and s.game.towers[1] != null, "Partie préservée")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Archipel • 44 lieux • 6 expressions • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
