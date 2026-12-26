extends SceneTree
## Parcours des fiches de la boutique avec les entrées réelles du jeu.

var erreurs := 0
var session: GameSession
var hud: GameHud

func _initialize() -> void:
	_parcourir.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _touche(code: int, majuscule := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.shift_pressed = majuscule
	event.pressed = true
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(p: Vector2) -> void:
	for presse in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = p
		event.pressed = presse
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _bouton(nom: String) -> void:
	var boutons := hud.layout.menu_buttons(session.modal)
	if not boutons.has(nom):
		_verifier(false, "Bouton absent • " + nom)
		return
	var cadre: Rect2 = boutons[nom]
	_verifier(Rect2(0, 0, 1920, 1080).encloses(cadre), "Bouton dans l’écran • " + nom)
	_verifier(hud.hit(cadre.get_center()) == ("back" if nom == "close" else nom), "Centre accessible • " + nom)
	_clic(cadre.get_center())

func _catalogue() -> void:
	var familles := ["D", "A", "E", "I", "C", "J", "H"]
	var noms := ["Les petits pilotes", "Les veilleurs du port", "Les tisseurs de ciel",
			"Les plis du vent", "Le jardin des sentinelles", "Les îlots vivants", "La fanfare du port"]
	_verifier(hud.layout.tower_tabs == familles and hud.layout.tower_tab == 0, "Les petits pilotes puis les six familles en vente")
	var boutons := hud.layout.menu_buttons("skins")
	var bas := 0.0
	for i in familles.size():
		var cadre: Rect2 = boutons["collection_%d" % i]
		var nom: String = hud.shop.gallery.display_name("luciole_" + familles[i])
		var largeur := cadre.size.x - ShopGallery.FAMILY_NAME_INSET - ShopGallery.FAMILY_END_INSET
		_verifier(nom == noms[i] and hud.shop.art.text_width(nom, ShopGallery.FAMILY_NAME_SIZE) <= largeur, "Nom complet sur une ligne • " + nom)
		_verifier(cadre.position.y >= bas and cadre.size.y >= 88 and cadre.end.x < boutons.preview_luciole_D.position.x,
				"Famille accessible sans recouvrir l’aperçu • " + nom)
		bas = cadre.end.y
	var vus := {}
	var prefixe := ["collection_", "pilot_", "building_"]
	for tab in 3:
		_bouton("tab_%d" % tab)
		for groupe in [7, 6, 7][tab]:
			_bouton(prefixe[tab] + str(groupe))
			var ids := hud.layout.offers.keys()
			_verifier(ids.size() == [9, 5, 4][tab], "Nombre d’offres")
			if tab == 1:
				_verifier(ids.back() in SkinCollection.CITY_REWARDS, "Émerveillement en dernière position")
			if tab == 0:
				_verifier(hud.shop.gallery.heading() == noms[groupe], "La famille sélectionnée porte son nom • " + noms[groupe])
				if groupe:
					_verifier(hud.shop.gallery.preview == "inhibitrice_" + familles[groupe], "La famille conserve le modèle sélectionné")
				for i in CityState.PLAYABLE_TOWERS.size():
					var attendu: String = CityState.PLAYABLE_TOWERS[i] + "_" + familles[groupe]
					_verifier(ids[i] == attendu and (attendu in SkinCollection.PRICES) == (groupe != 0), "Modèle et tarif • " + attendu)
					var cadre: Rect2 = hud.layout.offers[attendu]
					_verifier(cadre.end.y < 920 and cadre.end.x <= 1860, "Grille dans le panneau • " + attendu)
					for j in i:
						_verifier(not cadre.intersects(hud.layout.offers[ids[j]]), "Cartes distinctes • " + attendu)
			for id: String in ids:
				_verifier(not vus.has(id), "Apparence unique • " + id)
				vus[id] = true
				if hud.shop.gallery.preview != id:
					_bouton("pick_" + id)
				_verifier(hud.shop.gallery.preview == id and not hud.shop.gallery.layer, "Sélection sans achat • " + id)
				var zone: Rect2 = hud.layout.menu_buttons("skins")["skin_" + id]
				if id in SkinCollection.CITY_REWARDS:
					_verifier(hud.shop.gallery.status(id) == "locked" and hud.shop.gallery.display_name(id) == "Émerveillement" and hud.hit(zone.get_center()).is_empty(), "Récompense visible et verrouillée • " + id)
				if id.ends_with("_printemps_eternel"):
					_verifier(hud.shop.gallery.display_name(id) == "Printemps éternel" and SkinCollection.PRICES[id] == SkinCollection.PILOT_PRICE, "Nom et tarif • " + id)
					_verifier(hud.layout.offers[id].end.y <= 910, "Cinquième tenue dans le panneau • " + id)
				_bouton("preview_" + id)
				_verifier(hud.shop.gallery.preview == id and session.pending_skin.is_empty(), "Aperçu sans achat • " + id)
				_verifier(not hud.layout.menu_buttons("skins").has("tab_1"), "Les onglets sont masqués dans l’aperçu")
				_bouton("next")
				_verifier(hud.shop.gallery.preview == ids[(ids.find(id) + 1) % ids.size()], "Aperçu suivant • " + id)
				_touche(KEY_LEFT)
				_verifier(hud.shop.gallery.preview == id, "Retour par le clavier • " + id)
				_bouton("close")
				_verifier(hud.layout.menu_buttons("skins")["skin_" + id] == zone, "Même fiche au retour • " + id)
	_verifier(vus.size() == 121 and SkinCollection.PRICES.size() == 93, "121 fiches visibles et 93 tarifs")
	for id in ["serre", "serre_lagon", "serre_canopee", "serre_eclipse"]:
		_verifier(vus.has(id) and hud.skin.outfits[id].get_size() == Vector2(1312, 1104), "Serre HD • " + id)
		_verifier(id == "serre" or SkinCollection.PRICES[id] == 160, "Prix de la serre")
	_verifier(ShopArt.PORTRAITS.size() == 30, "30 portraits illustrés")
	for id in ShopArt.PORTRAITS:
		var texture: Texture2D = load(ShopArt.PORTRAITS[id])
		_verifier(vus.has(id) and texture != null and texture != hud.skin.pilot_texture(id), "Portrait de boutique distinct du sprite du jeu • " + id)

func _portraits() -> void:
	var boutique := hud.shop
	var initial := boutique.scale
	for resolution in [1024, 2048]:
		# Simuler une fenêtre Full HD puis 4K quelle que soit la fenêtre du test.
		boutique.scale = initial * (resolution / 1024.0) / boutique.get_viewport_transform().get_scale()
		boutique.queue_redraw()
		await process_frame
		await process_frame
		_verifier(boutique.art._tower_pictures.size() == 2, "Deux portraits en comparaison")
		for portrait in boutique.art._tower_pictures.values():
			_verifier(portrait.texture.get_width() == resolution, "Définition selon la taille à l'écran")
			_verifier(not ResourceLoader.has_cached(portrait.style.rig_path()), "Aucun chargement des poses en boutique")
	boutique.scale = initial

func _parcourir() -> void:
	var niveau := preload("res://scenes/niveau_01.tscn").instantiate()
	niveau.preferences = false
	session = niveau.session
	session.profile.wallet = GoldWallet.new(239)
	session.city.restore(PackedStringArray([CityState.SKIN_SHOP, "technologie"]), null, null, PackedStringArray(["ARM_01", "ARM_07"]))
	session.profile.restore_module_access(false)
	session.sound = false
	session.skip_story = true
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	hud = niveau.hud
	await process_frame
	_touche(KEY_S)
	_verifier(session.modal.is_empty(), "Boutique inaccessible depuis le terrain")
	_touche(KEY_C)
	_touche(KEY_S)
	_catalogue()
	_bouton("tab_0")
	_bouton("collection_1")
	_bouton("pick_luciole_A")
	_bouton("compare")
	await _portraits()
	_bouton("next")
	_verifier(hud.shop.gallery.layer == "compare" and hud.shop.gallery.preview == "luciole_E", "Même tour dans la collection suivante")
	_bouton("skin_luciole_E")
	_bouton("back")
	_verifier(hud.shop.gallery.layer == "compare" and session.game.gold == 239, "Retour à la comparaison sans débit")
	_bouton("enlarge")
	_bouton("close")
	_bouton("tab_2")
	_verifier(hud.shop.art._tower_pictures.is_empty(), "Libération des portraits hors de l’onglet Tours")
	_bouton("wallet")
	_verifier(hud.shop.gallery.layer == "wallet" and session.game.gold == 239, "Solde réel")
	_clic(Vector2(1706, 183))
	_verifier(hud.shop.gallery.layer.is_empty() and hud.layout.shows_buildings, "Clic extérieur absorbé")
	_bouton("tab_1")
	_bouton("pilot_3")
	_verifier(hud.shop.gallery.preview == "pilote_alba_emerveillement", "Sélection mémorisée par pilote")
	_bouton("pick_pilote_alba")
	_bouton("pick_pilote_alba_amanite")
	_bouton("pick_pilote_alba_amanite")
	_verifier(hud.shop.gallery.layer == "preview", "Second clic pour agrandir")
	_verifier(hud.hit(hud.layout.menu_buttons("skins").skin_pilote_alba_amanite.get_center()) == "", "Achat désactivé sans or")
	_verifier(hud.shop.gallery.missing("pilote_alba_amanite") == "Il manque 1 pièce", "Prix au singulier")
	_touche(KEY_ENTER)
	_verifier(session.game.gold == 239 and session.collection.equipped.is_empty(), "Aucune mutation en parcourant les aperçus")
	_touche(KEY_ESCAPE)
	session.wallet.credit(1)
	_touche(KEY_3, true)
	_verifier(hud.shop.gallery.preview == "pilote_alba_amanite", "Aperçu au clavier")
	_bouton("skin_pilote_alba_amanite")
	_verifier(session.modal == "purchase" and session.game.gold == 240, "Confirmation à solde exact")
	_bouton("back")
	_verifier(session.modal == "skins" and hud.shop.gallery.preview == "pilote_alba_amanite" and session.pending_skin.is_empty(), "Annulation vers la fiche")
	_touche(KEY_ENTER)
	_bouton("confirm_skin")
	_verifier(session.game.gold == 0 and session.collection.current("pilote") == "pilote_alba_amanite", "Débit exact et équipement")
	_verifier(hud.shop.gallery.layer.is_empty() and not hud.shop.gallery.notice.is_empty(), "Retour avec confirmation visible")
	_bouton("wardrobe")
	_verifier(ShopGallery.SLOTS.size() == 17 and "atelier" in ShopGallery.SLOTS and "phare" in ShopGallery.SLOTS and "marche" in ShopGallery.SLOTS, "Dix-sept raccourcis dans Mes skins")
	for slot in ShopGallery.SLOTS:
		if "slot_" + slot not in hud.layout.menu_buttons("skins"):
			_bouton("bag_next")
		_bouton("slot_" + slot)
		var attendu := session.collection.current(slot)
		_verifier(hud.layout.offers.has(attendu), "Accès direct • " + slot)
		_touche(KEY_I)
	_bouton("bag_1")
	_verifier(hud.shop.gallery.items.size() == 9 and hud.shop.gallery.items.back() == "inhibitrice_D", "Neuf apparences incluses")
	_bouton("bag_2")
	_verifier(hud.shop.gallery.items.size() == 7, "Six tenues incluses et un achat")
	_bouton("owned_pilote_alba_amanite")
	_verifier(hud.shop.gallery.preview == "pilote_alba_amanite" and not hud.shop.gallery.layer, "Retour au skin acheté")
	# Toutes les fiches de l’inventaire restent accessibles avec une collection complète.
	session.city.unlock_all()
	session.collection.restore(PackedStringArray(SkinCollection.PRICES.keys()), PackedStringArray(), {}, session.city.happiness.total)
	_bouton("wardrobe")
	for tab in 3:
		_bouton("bag_%d" % (tab + 1))
		_verifier(hud.shop.gallery.items.size() == [63, 30, 28][tab], "Collection complète • " + str(tab))
		var pages := ceili(float(hud.shop.gallery.items.size()) / ShopGallery.PAGE_SIZE)
		for page in pages:
			if page:
				_bouton("bag_next")
			_verifier(hud.shop.gallery.bag_page == page, "Page • " + str(page))
			for id in hud.shop.gallery.items.slice(page * ShopGallery.PAGE_SIZE, (page + 1) * ShopGallery.PAGE_SIZE):
				_verifier("owned_" + id in hud.layout.menu_buttons("skins"), "Fiche accessible • " + id)
		if pages > 1:
			_bouton("bag_next")
			_verifier(hud.shop.gallery.bag_page == 0, "Retour à la première page")
	for _p in 3:
		_bouton("bag_next")
	_bouton("owned_atelier_eclipse")
	_verifier(hud.shop.gallery.preview == "atelier_eclipse" and hud.layout.building_tab == HudLayout.CITY_TABS.find("atelier"), "Atelier sur la quatrième page")
	_touche(KEY_C)
	_verifier(hud.shop.gallery.layer == "compare", "Comparaison au clavier")
	_touche(KEY_RIGHT)
	_verifier(hud.shop.gallery.preview == "atelier_lagon", "Le classique équipé est ignoré")
	_touche(KEY_C)
	_verifier(hud.shop.gallery.layer == "preview", "Agrandissement depuis la comparaison")
	_bouton("close")
	_bouton("wardrobe")
	_bouton("back")
	_bouton("close")
	_verifier(session.modal == "city", "Retour à la ville depuis la boutique")
	_touche(KEY_C)
	_verifier(session.modal.is_empty(), "Retour sur le terrain")
	niveau.queue_free()
	await process_frame
	print("Boutique • 121 fiches, 30 portraits, 7 bâtiments, 17 emplacements • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
