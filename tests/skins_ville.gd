extends SceneTree
## Achats et apparences des bâtiments avec une sauvegarde temporaire.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var erreurs := 0
var fichier := "user://skins_ville_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		if erreurs <= 10:
			push_error(texte)

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _passer_transmission() -> void:
	if current_scene._prologue.dialogue_visible:
		_touche(KEY_ESCAPE)

func _clic(p: Vector2, tactile := false) -> void:
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = p
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _relire() -> GameSession:
	var profil := Luma.new_session()
	stockage.read(profil, "niveau_1")
	return profil

func _boutique(action: String) -> void:
	var menu: Dictionary = current_scene.hud.layout.menu_buttons(current_scene.session.modal)
	_verifier(action in menu, "Commande de boutique • " + action)
	if action in menu:
		_clic(menu[action].get_center(), true)

func _atelier(s: GameSession, vue: CityView) -> void:
	var lieu := CityState.STRATEGIC.atelier
	var site := vue.carte.sites[lieu]
	var dessins := {}
	for theme in ["classique"] + CityView.COLLECTIONS.keys():
		_touche(KEY_S)
		var cible: String = "atelier" if theme == "classique" else "atelier_" + theme
		_boutique("pick_" + cible)
		_boutique("skin_" + cible)
		_touche(KEY_ESCAPE)
		var cle: String = site.skins[theme]
		_verifier(not dessins.has(cle) and vue.carte._commandes.any(func(d): return d.id == lieu and d.cle == cle),
				"Dessin actualisé au retour en ville • " + theme)
		dessins[cle] = true
		var emplacement: Dictionary = vue.carte.lieux[lieu]
		var module := vue.carte.ecran(emplacement.pied - Vector2(0, emplacement.taille.y * 0.74))
		_clic(module, true)
		_verifier(s.modal == "workshop" and s.game.gold == 0, "Ouverture par le module • " + theme)
		_touche(KEY_ESCAPE)

func _combinaisons(s: GameSession, vue: CityView) -> void:
	var famille := ["classique"] + CityView.COLLECTIONS.keys()
	var categories := CityState.BUILDING_SKINS.keys()
	for n in 256:
		for i in categories.size():
			var categorie: String = categories[i]
			var style: String = famille[(n >> (2 * (i % 4))) & 3]
			var skin := categorie if style == "classique" else categorie + "_" + style
			s.collection.toggle(skin)
		vue.bind(s, vue.skin)
		for categorie in categories:
			var id := CityState.BUILDING_SKINS[categorie]
			var code := s.collection.current(categorie)
			var site := vue.carte.sites[id]
			var cle: String = site.skins.get(code.get_slice("_", 1), site.construit)
			_verifier(vue.carte.cle_batiment(id) == cle and vue.texture_apparence(code) == vue.carte.portrait(cle), "Même modèle sur la carte et la fiche")
			_verifier(not vue.carte._opaque(cle, Vector2.ZERO), "Marges transparentes • " + code)
			var centre := vue.carte.ecran(vue.carte.foyer(id))
			var trouve := false
			for i in range(-18, 19, 3):
				if vue.hit(centre + Vector2(0, i)) == "lieu_" + id:
					trouve = true
					break
			_verifier(trouve, "Silhouette accessible • " + code)
	_verifier(s.city.happiness.total == 8 and s.city.income_per_wave == 9, "Aucun cumul avec les skins")

func _jouer() -> void:
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	jardin.session.profile.wallet = GoldWallet.new(18 * SkinCollection.BUILDING_PRICE + 1110 + 180 + 85 + Research.TECH.ARM_07.gold)
	jardin.session.profile.restore_module_access(true)
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	var vue: CityView = jardin.hud.city
	_touche(KEY_C)
	_passer_transmission()
	_verifier(not vue.skins_button.has_area(), "Bouton boutique masqué dans le volet gauche avant la carte 3")
	s.profile.record_stars("niveau_3", 1)
	jardin.actualiser(0.0)
	_verifier(vue.skins_button.has_area(), "Bouton boutique proposé dans le volet gauche après la carte 3")
	_clic(vue.skins_button.get_center())
	_verifier(s.modal == "city" and vue.panneau == "fiche" and vue.selection == CityState.SKIN_SHOP, "Le raccourci indique la boutique à reconstruire")
	var maison := vue.carte.sites[CityState.SKIN_SHOP]
	_verifier(maison.name == "Maison du marché" and maison.fonction == "Reloge les commerçants à quelques pas de leurs étals.", "La fiche avant réparation conserve la surprise")
	var avant_reparation := s.game.gold
	_clic(vue._bouton_fiche().get_center(), true)
	_verifier(s.can_open_skin_shop and s.game.gold == avant_reparation - 180 and _relire().can_open_skin_shop, "Boutique reconstruite et sauvegardée")
	_clic(vue.skins_button.get_center())
	_verifier(s.modal == "skins" and jardin.hud.layout.shows_towers, "Boutique ouverte depuis la ville sur son onglet courant")
	_boutique("tab_2")
	_verifier(jardin.hud.layout.shows_buildings, "Passage sur l’onglet Ville dans la boutique")
	var categories := CityState.BUILDING_SKINS.keys()
	for theme in CityView.COLLECTIONS:
		for categorie: String in categories:
			var id: String = categorie + "_" + theme
			var lieu := CityState.BUILDING_SKINS[categorie]
			_boutique("building_%d" % HudLayout.CITY_TABS.find(categorie))
			_boutique("pick_" + id)
			_boutique("preview_" + id)
			_boutique("skin_" + id)
			var avant := s.game.gold
			_verifier(s.pending_skin == id and id not in s.collection.owned, "Confirmation • " + id)
			_boutique("confirm_skin")
			_verifier(not jardin.audio._effects.purchase.playing, "Achat en mode silencieux • " + id)
			var profil := _relire()
			_verifier(profil.collection.current(categorie) == id and profil.wallet.balance == avant - SkinCollection.BUILDING_PRICE, "Achat enregistré • " + id)
			var attendu_carte: String = vue.carte.sites[lieu].skins[theme] if lieu in s.city.built else vue.carte.sites[lieu].ruine
			_verifier(vue.carte.cle_batiment(lieu) == attendu_carte, "État sur la carte • " + id)
			_verifier(vue.carte.cle_batiment(lieu, true) == vue.carte.sites[lieu].skins[theme], "Aperçu • " + id)
	_touche(KEY_ESCAPE)
	_passer_transmission()
	_verifier(s.game.gold == 1110 + 85 + Research.TECH.ARM_07.gold and s.collection.owned.size() == 18, "Dix-huit skins de ville")
	vue.activer("lieu_" + CityState.LIGHTHOUSE)
	vue.activer("valider")
	_verifier(vue.carte.cle_batiment(CityState.LIGHTHOUSE) == vue.carte.sites[CityState.LIGHTHOUSE].skins.eclipse, "Phare habillé après réparation")
	var strategiques := CityState.STRATEGIC.keys()
	for i in strategiques.size():
		var categorie: String = strategiques[i]
		var id := CityState.STRATEGIC[categorie]
		var tab_index := HudLayout.CITY_TABS.find(categorie)
		_clic(vue._raccourci(i).get_center(), true)
		_clic(vue.ACTION.get_center())
		_verifier(vue.carte.cle_batiment(id) == vue.carte.sites[id].skins.eclipse, "Skin affiché après réparation")
		_clic(vue.ACTION.get_center(), true)
		_verifier(s.modal == GameSession.CITY_MENUS.find_key(id), "Ouverture du lieu réparé")
		if s.modal == "tech":
			_verifier(s.research("ARM_01") and s.research("ARM_07"), "Préparation de l’Usine et de l’Atelier")
		_touche(KEY_C)
		_passer_transmission()
		_touche(KEY_S)
		_boutique("building_%d" % tab_index)
		_verifier(jardin.hud.layout.building_tab == tab_index, "Sélection de la catégorie de bâtiment")
		_touche(KEY_1 + i)
		_touche(KEY_S)
	_touche(KEY_S)
	_boutique("tab_0")
	_boutique("collection_1")
	_touche(KEY_ESCAPE)
	_clic(vue._raccourci(1).get_center(), true)
	_touche(KEY_ESCAPE)
	_touche(KEY_S)
	_verifier(jardin.hud.layout.shows_towers and jardin.hud.layout.tower_tab == 1, "Réouverture depuis la ville conserve l’onglet et la famille")
	_boutique("tab_2")
	_boutique("building_%d" % HudLayout.CITY_TABS.find("atelier"))
	_touche(KEY_ESCAPE)
	_verifier(s.game.gold == 0 and s.collection.current("technologie") == "technologie"
			and s.collection.current("usine") == "usine_lagon" and s.collection.current("genetique") == "genetique_canopee"
			and s.collection.current("atelier") == "atelier_eclipse"
			and s.collection.current("phare") == "phare_eclipse" and s.collection.current("marche") == "marche_eclipse", "Mélange gratuit et classique")
	_atelier(s, vue)
	_combinaisons(s, vue)
	_touche(KEY_C)
	s.profile.record_visit("niveau_farandole")
	jardin._changer_niveau(9)
	await process_frame
	await process_frame
	s = current_scene.session
	_passer_transmission()
	_verifier(s.collection.current("usine") == "usine_eclipse" and s.collection.current("atelier") == "atelier_eclipse"
			and s.collection.current("phare") == "phare_eclipse" and s.collection.current("marche") == "marche_eclipse"
			and s.city.built.size() == 6 and s.can_open_skin_shop and s.game.gold == 0, "Ville sur le volcan")
	_touche(KEY_C)
	_clic(current_scene.hud.city._raccourci(1).get_center())
	_verifier(s.modal == "factory", "Usine sur la dernière carte")
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)
	_touche(KEY_P)
	_clic(HudLayout.MENUS.pause.main_menu.get_center())
	await scene_changed
	current_scene.nouvelle.pressed.emit()
	current_scene.effacer.pressed.emit()
	await scene_changed
	var vide := _relire()
	_verifier(vide.collection.owned.is_empty() and vide.collection.equipped.is_empty() and vide.city.built.is_empty(), "Effacement de la ville et des skins")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Skins de l’archipel • 18 achats • 256 combinaisons • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
