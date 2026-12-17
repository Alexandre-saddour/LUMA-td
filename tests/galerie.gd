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
	var vus := {}
	var prefixe := ["collection_", "pilot_", "", "building_"]
	for tab in 4:
		_bouton("tab_%d" % tab)
		for groupe in [3, 6, 1, 5][tab]:
			if tab != 2:
				_bouton(prefixe[tab] + str(groupe))
			var ids := hud.layout.offers.keys()
			_verifier(ids.size() == (4 if tab == 3 else 3), "Nombre d’offres")
			for id: String in ids:
				_verifier(not vus.has(id), "Apparence unique • " + id)
				vus[id] = true
				var zone: Rect2 = hud.layout.menu_buttons("skins")["skin_" + id]
				_bouton("preview_" + id)
				_verifier(hud.shop._preview == id and session.pending_skin.is_empty(), "Aperçu sans achat • " + id)
				_verifier(not hud.layout.menu_buttons("skins").has("tab_1"), "Les onglets sont masqués dans l’aperçu")
				_bouton("next")
				_verifier(hud.shop._preview == ids[(ids.find(id) + 1) % ids.size()], "Aperçu suivant • " + id)
				_touche(KEY_LEFT)
				_verifier(hud.shop._preview == id, "Retour par le clavier • " + id)
				_bouton("close")
				_verifier(hud.layout.menu_buttons("skins")["skin_" + id] == zone, "Même fiche au retour • " + id)
	_verifier(vus.size() == 50 and vus.has_all(SkinCollection.PRICES.keys()), "50 fiches dont 38 achats")
	_verifier(hud.shop.ILLUSTRATIONS.size() == 6, "Six illustrations partagées avec le jeu")
	for id in ["luciole", "givre", "comete", "serre", "serre_lunaire", "serre_amanite"]:
		_verifier(vus.has(id) and hud.shop.ILLUSTRATIONS.has(id), "Illustration de boutique • " + id)
		if id.begins_with("serre"):
			_silhouette(hud.skin.outfits[id], id)
			continue
		var style := hud.skin.forest[id]
		_silhouette(style.icon, id)
		for base in style.bases:
			_silhouette(base, id)
		if id != "givre":
			for face in [1, 3]:
				_silhouette(style.heads[face], id)
				_verifier(style.material_for(face) == null, "Couleurs de la fiche • " + id)
			_verifier(style.material_for(0) != null, "Raccord des vues de profil • " + id)
	_verifier(hud.shop.PORTRAITS.size() == 18, "18 portraits illustrés")
	for id in hud.shop.PORTRAITS:
		var texture: Texture2D = hud.shop.PORTRAITS[id]
		_verifier(vus.has(id) and texture != hud.skin.pilot_texture(id), "Portrait de boutique distinct du sprite du jeu • " + id)

func _silhouette(texture: Texture2D, id: String) -> void:
	var sprite := texture as MeshTexture
	_verifier(sprite != null and sprite.base_texture == hud.shop.ILLUSTRATIONS.get(id)
			and sprite.mesh != null and sprite.mesh.get_surface_count() == 1, "Découpe en jeu • " + id)

func _parcourir() -> void:
	var niveau := preload("res://scenes/niveau_01.tscn").instantiate()
	niveau.preferences = false
	session = niveau.session
	session.wallet = GoldWallet.new(239)
	session.sound = false
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	hud = niveau.hud
	await process_frame
	session.launch()
	session.advance(.5)
	var temps := session.game.time
	_touche(KEY_S)
	_catalogue()
	_bouton("wallet")
	_verifier(hud.shop._layer == "wallet" and session.game.gold == 239, "Solde réel")
	_clic(Vector2(1706, 183))
	_verifier(hud.shop._layer.is_empty() and hud.layout.shows_buildings, "Clic extérieur absorbé")
	_bouton("tab_1")
	_bouton("pilot_3")
	_bouton("skin_pilote_alba_amanite")
	_verifier(hud.shop._missing("pilote_alba_amanite") == "Il manque 1 pièce", "Prix au singulier")
	_touche(KEY_ENTER)
	_verifier(session.game.gold == 239 and session.collection.equipped.is_empty(), "Aucune mutation en parcourant les aperçus")
	session.wallet.credit(1)
	_touche(KEY_3, true)
	_verifier(hud.shop._preview == "pilote_alba_amanite", "Aperçu au clavier")
	_bouton("skin_pilote_alba_amanite")
	_verifier(session.modal == "purchase" and session.game.gold == 240, "Confirmation à solde exact")
	_bouton("back")
	_verifier(session.modal == "skins" and hud.shop._preview == "pilote_alba_amanite" and session.pending_skin.is_empty(), "Annulation vers la fiche")
	_touche(KEY_ENTER)
	_bouton("confirm_skin")
	_verifier(session.game.gold == 0 and session.collection.current("pilote") == "pilote_alba_amanite", "Débit exact et équipement")
	_verifier(hud.shop._layer.is_empty() and not hud.shop._notice.is_empty(), "Retour avec confirmation visible")
	_bouton("wardrobe")
	for slot in SkinShop.SLOTS:
		_bouton("slot_" + slot)
		var attendu := session.collection.current(slot)
		_verifier(hud.layout.offers.has(attendu if attendu else slot), "Accès direct • " + slot)
		_touche(KEY_I)
	_bouton("back")
	_bouton("close")
	_verifier(session.modal.is_empty() and session.game.time == temps, "Retour à la même vague")
	niveau.queue_free()
	await process_frame
	print("Boutique • 50 fiches, 18 portraits, 6 illustrations partagées, 10 emplacements • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
