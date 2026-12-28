extends SceneTree
## Achats et changements de carte avec un fichier de progression isolé.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const CLASSIQUE := preload("res://content/styles/orbital.tres")
var erreurs := 0
var fichier := "user://boutique_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)
var plein_ecran := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _relire() -> GameSession:
	var nouvelle := Luma.new_session()
	stockage.read(nouvelle, "niveau_1")
	return nouvelle

func _touche(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	current_scene.actualiser(0.0)

func _clic(x: int, y: int) -> void:
	for presse in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = Vector2(x, y)
		event.pressed = presse
		root.push_input(event, true)
	if current_scene:
		current_scene.actualiser(0.0)

func _economie() -> void:
	var total := 0
	for fichier in DirAccess.get_files_at("res://content/levels"):
		if not fichier.ends_with(".tres"):
			continue
		var nom := fichier.get_basename()
		var niveau := load("res://content/levels/%s" % fichier) as LevelDefinition
		_verifier(niveau.waves.size() == (6 if niveau.number == 1 else [8, 8, 12, 12, 15][(niveau.number - 1) % 5]), "Calendrier • " + nom)
		var boss := 0
		for i in niveau.waves.size():
			var vague := niveau.waves[i]
			_verifier(vague.reward > 0, "Bonus à chaque vague • " + nom)
			total += vague.reward
			for groupe in vague.groups:
				total += groupe.count * groupe.species.loot
				if groupe.species.boss:
					_verifier(i == niveau.waves.size() - 1, "Boss uniquement à la fin • " + nom)
					boss += groupe.count
		_verifier(boss == int(niveau.number % 5 == 0), "Un boss par cinquième carte • " + nom)
	_verifier(total == 120381, "Plafond de campagne hors revenus de la ville")
	var collection := SkinCollection.new()
	var wallet := GoldWallet.new(9180)
	for id in SkinCollection.PRICES:
		_verifier(collection.purchase(id, wallet) and not collection.purchase(id, wallet), "Achat unique • " + id)
	_verifier(wallet.balance == 0 and collection.owned.size() == 93 and collection.equipped.size() == 17, "93 skins pour dix-sept emplacements")
	collection.restore(PackedStringArray(["inconnu"]), PackedStringArray(["givre"]))
	_verifier(GoldWallet.new(-5).balance == 0 and collection.owned.is_empty() and collection.equipped.is_empty(), "Sauvegarde incohérente")

func _boutique(action: String) -> void:
	var layout: HudLayout = current_scene.hud.layout
	var rect: Rect2 = layout.menu_buttons(current_scene.session.modal)[action]
	_clic(roundi(rect.get_center().x), roundi(rect.get_center().y))

func _raccourcis_ignores(focus: String) -> void:
	var s: GameSession = current_scene.session
	var son := s.sound
	var menu := s.modal
	current_scene.hud.hover = focus
	_touche(KEY_M)
	_touche(KEY_F)
	_verifier(s.sound == son and plein_ecran == 0 and s.modal == menu and current_scene.hud.hover == focus,
		"M et F ne modifient ni les réglages ni la sélection dans " + menu)

func _jouer() -> void:
	_economie()
	var ancien := ConfigFile.new()
	ancien.set_value("niveau_1", "etoiles", 2)
	ancien.set_value("audio", "sons", false)
	_verifier(ancien.save(fichier) == OK, "Création du profil antérieur à la boutique")
	var profil := _relire()
	_verifier(profil.wallet.balance == 0 and profil.collection.owned.is_empty() and profil.best == 2, "Ancienne sauvegarde compatible")
	ancien.set_value("collection", "or", 77)
	ancien.set_value("collection", "cartes_visitees", PackedStringArray(["niveau_1", "niveau_3"]))
	ancien.set_value("collection", "bois", PackedStringArray(["comete"]))
	_verifier(ancien.save(fichier) == OK, "Profil avec l’ancienne boutique")
	profil = _relire()
	_verifier("comete_A" in profil.collection.owned and not profil.can_open_skin_shop, "Les anciens skins sont conservés avant la réparation de la boutique")
	ancien.set_value("collection", "ville", PackedStringArray([CityState.SKIN_SHOP]))
	_verifier(ancien.save(fichier) == OK, "Profil avec maison du marché déjà réparée")
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	jardin.controls.fullscreen_requested.disconnect(jardin._toggle_fullscreen)
	jardin.controls.fullscreen_requested.connect(func(): plein_ecran += 1)
	_verifier(s.game.gold == 77 and "comete_A" in s.collection.owned and jardin.carte.skin.towers == CLASSIQUE.towers and s.can_open_skin_shop, "Ancien solde, achats et boutique conservés")
	_verifier(jardin.carte.acteurs.get_child_count() == 0, "Aucune tour au chargement du profil")
	_verifier(s.game.build(1, "luciole") and s.game.gold == 2, "Première tour achetée")
	jardin.actualiser(0.0)
	var luciole: Node2D = jardin.carte.acteurs.get_child(0)
	s.wallet.credit(75)
	_verifier(s.game.build(2, "luciole") and _relire().wallet.balance == 2, "Construction immédiatement débitée")
	_verifier(s.game.sell(2) and _relire().wallet.balance == 77, "Vente immédiatement créditée")
	_verifier(s.wallet.spend(75), "Préparer un solde inférieur au prix du skin")
	_verifier(not HudLayout.HEADER.has("skins") and "skins" not in jardin.hud.combat_actions(), "Aucun bouton Skins dans le bandeau de combat")
	_touche(KEY_S)
	_verifier(s.modal.is_empty(), "Le raccourci S n’ouvre plus la boutique depuis le terrain")
	_clic(HudLayout.HEADER.city.get_center().x, HudLayout.HEADER.city.get_center().y)
	_clic(roundi(jardin.hud.city.skins_button.get_center().x), roundi(jardin.hud.city.skins_button.get_center().y))
	_verifier(s.modal == "skins", "Ouverture de la boutique depuis la ville")
	_raccourcis_ignores("wardrobe")
	_verifier(jardin.hud.hit(Vector2(1032, 76)) == "", "Aucun bouton d’agrandissement dans le bandeau")
	_boutique("collection_1")
	_boutique("preview_luciole_A")
	_boutique("skin_luciole_A")
	_verifier(s.modal == "skins" and s.game.gold == 2 and "luciole_A" not in s.collection.owned, "Achat sans fonds refusé")
	_verifier(jardin.hud.shop.gallery.preview == "luciole_A", "Aperçu possible sans or")
	_boutique("close")
	_boutique("close")
	_verifier(s.modal == "city", "Fermeture de la boutique vers la ville")
	_touche(KEY_C)
	s.launch()
	s.advance(0.6)
	var temps := s.game.time
	_touche(KEY_S)
	s.menu("skins")
	_verifier(s.modal.is_empty() and s.game.time == temps, "Boutique inaccessible pendant une vague")
	for i in 1400:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	_verifier(s.game.state == "ready" and s.game.gold == 95 and _relire().wallet.balance == 95, "Butin et bonus enregistrés une fois")
	_clic(1840, 57)
	_touche(KEY_S)
	_verifier(s.modal == "pause", "Le raccourci S reste inactif en pause")
	_touche(KEY_C)
	_touche(KEY_S)
	_verifier(s.modal == "skins", "Boutique accessible depuis la ville après la pause")
	_boutique("skin_luciole_A")
	_verifier(s.modal == "purchase" and s.game.gold == 95, "Choix avant débit")
	_raccourcis_ignores("back")
	_boutique("back")
	_verifier(s.modal == "skins" and _relire().wallet.balance == 95, "Annulation sans débit")
	_touche(KEY_1)
	_touche(KEY_ENTER)
	var achat := _relire()
	_verifier(s.modal == "skins" and achat.wallet.balance == 75 and "luciole_A" in achat.collection.equipped, "Débit, équipement et sauvegarde")
	_verifier(s.game.gold == 75 and not s.game.build(4, "givre") and luciole.tete.texture == CLASSIQUE.tower_variant("luciole_A").combat_rig().piece(luciole._vue, "mobile"), "Le skin réduit le budget des tours")
	_verifier(jardin.hud.skin.towers.luciole == CLASSIQUE.tower_variant("luciole_A") and CLASSIQUE.towers.luciole != CLASSIQUE.tower_variant("luciole_A"), "Thèmes indépendants")
	_boutique("skin_luciole_A")
	_verifier(_relire().collection.equipped.is_empty() and luciole.tete.texture == CLASSIQUE.towers.luciole.combat_rig().piece(luciole._vue, "mobile"), "Retour au classique enregistré")
	_boutique("skin_luciole_A")
	_verifier(s.game.gold == 75 and "luciole_A" in s.collection.equipped, "Rééquipement gratuit")
	_boutique("close")
	_verifier(s.modal == "city", "Retour à la ville depuis la boutique")
	_touche(KEY_C)
	_verifier(s.modal == "pause", "Retour au menu précédent")
	s.back()
	_touche(KEY_M)
	_touche(KEY_F)
	_verifier(s.sound and plein_ecran == 1, "M et F restent disponibles sur le terrain")
	_touche(KEY_M)
	s.menu("pause")
	_clic(roundi(HudLayout.MENUS.pause.atlas.get_center().x), roundi(HudLayout.MENUS.pause.atlas.get_center().y))
	_clic(1546, 257)
	_clic(490, 936)
	_clic(1140, 626)
	await process_frame
	await process_frame
	var bois = current_scene
	_verifier(bois.level.number == 3 and bois.session.best == 0 and bois.session.game.gold == 75, "Changement avec l’or économisé")
	_verifier(bois.carte.skin.towers.luciole == CLASSIQUE.tower_variant("luciole_A") and bois.carte.skin.towers.givre == CLASSIQUE.towers.givre, "Choix indépendant par tour")
	_verifier(bois.session.game.build(2, "luciole"), "Construction sur une autre carte")
	bois.actualiser(0)
	_verifier(bois.carte.acteurs.get_child(0).tete.texture.atlas == CLASSIQUE.tower_variant("luciole_A").base(0).atlas, "Nouvelle tour avec skin")
	bois.recommencer()
	_verifier(bois.session.collection.owned.size() == 2 and bois.session.game.gold == 0 and _relire().best == 2, "Relance sans crédit supplémentaire")
	_verifier(bois.session.game.needs_gold and _relire().wallet.balance == 0, "Un solde nul est enregistré")
	current_scene._changer_niveau(1)
	await process_frame
	await process_frame
	var retour := current_scene
	retour.set_process(false)
	_verifier(retour.session.game.gold == 0 and retour.session.game.towers.count(null) == 15, "Retour au jardin sans prime ni tour")
	var socle: Vector2 = retour.carte.to_global(retour.session.game.board.slots[1])
	_clic(roundi(socle.x), roundi(socle.y))
	var bouton_luciole: Vector2 = retour.hud.layout.cards[0].get_center()
	_clic(roundi(bouton_luciole.x), roundi(bouton_luciole.y))
	_verifier(retour.session.game.towers[1] != null and retour.session.game.gold == 0, "Placement gratuit sur le socle choisi")
	retour.session.launch()
	for i in 1400:
		retour.session.advance(0.1)
		if retour.session.game.state != "wave":
			break
	_verifier(retour.session.game.gold == 93 and _relire().wallet.balance == 93, "Le jardin permet de repartir de zéro")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Boutique et or • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
