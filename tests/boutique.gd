extends SceneTree
## Achats et changements de carte avec un fichier de progression isolé.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const CLASSIQUE := preload("res://content/styles/orbital.tres")
var erreurs := 0
var fichier := "user://boutique_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _relire() -> GameSession:
	var nouvelle := GameSession.new()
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
		_verifier(niveau.waves.size() == 12, "Douze vagues • " + nom)
		var boss := 0
		for i in niveau.waves.size():
			var vague := niveau.waves[i]
			_verifier(vague.reward > 0, "Bonus à chaque vague • " + nom)
			total += vague.reward
			for groupe in vague.groups:
				total += groupe.count * groupe.species.loot
				if groupe.species.boss:
					_verifier(i == 11, "Boss uniquement à la fin • " + nom)
					boss += groupe.count
		_verifier(boss == int(niveau.number % 5 == 0), "Un boss par cinquième carte • " + nom)
	_verifier(total == 64530, "Butin et bonus des 360 vagues")
	var collection := SkinCollection.new()
	var wallet := GoldWallet.new(4515)
	for id in SkinCollection.PRICES:
		_verifier(collection.purchase(id, wallet) and not collection.purchase(id, wallet), "Achat unique • " + id)
	_verifier(wallet.balance == 0 and collection.owned.size() == 36 and collection.equipped.size() == 9, "Trente-six skins pour neuf emplacements")
	collection.restore(PackedStringArray(["inconnu"]), PackedStringArray(["givre"]))
	_verifier(GoldWallet.new(-5).balance == 0 and collection.owned.is_empty() and collection.equipped.is_empty(), "Sauvegarde incohérente")

func _boutique(action: String) -> void:
	var layout: HudLayout = current_scene.hud.layout
	var rect: Rect2 = layout.menu_buttons(current_scene.session.modal)[action]
	_clic(roundi(rect.get_center().x), roundi(rect.get_center().y))

func _jouer() -> void:
	_economie()
	var ancien := ConfigFile.new()
	ancien.set_value("niveau_1", "etoiles", 2)
	ancien.set_value("audio", "sons", false)
	_verifier(ancien.save(fichier) == OK, "Création du profil antérieur à la boutique")
	var profil := _relire()
	_verifier(profil.wallet.balance == 0 and profil.collection.owned.is_empty() and profil.best == 2, "Ancienne sauvegarde compatible")
	ancien.set_value("collection", "or", 190)
	ancien.set_value("collection", "bois", PackedStringArray(["comete"]))
	_verifier(ancien.save(fichier) == OK, "Profil avec l’ancienne boutique")
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var s: GameSession = jardin.session
	_verifier(s.game.gold == 190 and "comete" in s.collection.owned and jardin.carte.skin.towers == CLASSIQUE.towers, "Ancien solde et achats conservés")
	_verifier(jardin.carte.acteurs.get_child_count() == 0, "Aucune tour au chargement du profil")
	_verifier(s.game.build(1, "luciole") and s.game.gold == 115, "Première tour achetée")
	jardin.actualiser(0.0)
	var luciole: Node2D = jardin.carte.acteurs.get_child(0)
	_verifier(s.game.build(2, "luciole") and _relire().wallet.balance == 40, "Construction immédiatement débitée")
	_verifier(s.game.sell(2) and _relire().wallet.balance == 115, "Vente immédiatement créditée")
	s.launch()
	s.advance(0.6)
	var temps := s.game.time
	_clic(HudLayout.HEADER.skins.get_center().x, HudLayout.HEADER.skins.get_center().y)
	s.advance(2)
	_verifier(s.modal == "skins" and s.game.time == temps, "La boutique suspend la vague")
	_verifier(jardin.hud.hit(Vector2(1032, 76)) == "", "Aucun bouton d’agrandissement dans le bandeau")
	_boutique("preview_luciole")
	_boutique("skin_luciole")
	_verifier(s.modal == "skins" and s.game.gold == 115 and "luciole" not in s.collection.owned, "Achat sans fonds refusé")
	_verifier(jardin.hud.shop._preview == "luciole", "Aperçu possible sans or")
	_boutique("close")
	_boutique("close")
	for i in 800:
		s.advance(0.1)
		if s.game.state != "wave":
			break
	_verifier(s.game.state == "ready" and s.game.gold == 195 and _relire().wallet.balance == 195, "Butin et bonus enregistrés une fois")
	_clic(1840, 57)
	_clic(1139, 647)
	_boutique("skin_luciole")
	_verifier(s.modal == "purchase" and s.game.gold == 195, "Choix avant débit")
	_boutique("back")
	_verifier(s.modal == "skins" and _relire().wallet.balance == 195, "Annulation sans débit")
	_touche(KEY_1)
	_touche(KEY_ENTER)
	var achat := _relire()
	_verifier(s.modal == "skins" and achat.wallet.balance == 75 and "luciole" in achat.collection.equipped, "Débit, équipement et sauvegarde")
	_verifier(s.game.gold == 75 and not s.game.build(4, "givre") and luciole.tete.texture in CLASSIQUE.forest.luciole.heads, "Le skin réduit le budget des tours")
	_verifier(jardin.hud.skin.towers.luciole == CLASSIQUE.forest.luciole and CLASSIQUE.towers.luciole != CLASSIQUE.forest.luciole, "Thèmes indépendants")
	_boutique("skin_luciole")
	_verifier(_relire().collection.equipped.is_empty() and luciole.tete.texture in CLASSIQUE.towers.luciole.heads, "Retour au classique enregistré")
	_boutique("skin_luciole")
	_verifier(s.game.gold == 75 and "luciole" in s.collection.equipped, "Rééquipement gratuit")
	_boutique("close")
	_verifier(s.modal == "pause", "Retour au menu précédent")
	_clic(810, 647)
	_clic(1546, 257)
	_clic(490, 936)
	_clic(1140, 626)
	await process_frame
	await process_frame
	var bois = current_scene
	_verifier(bois.level.number == 3 and bois.session.best == 0 and bois.session.game.gold == 75, "Changement avec l’or économisé")
	_verifier(bois.carte.skin.towers.luciole == CLASSIQUE.forest.luciole and bois.carte.skin.towers.givre == CLASSIQUE.towers.givre, "Choix indépendant par tour")
	_verifier(bois.session.game.build(2, "luciole"), "Construction sur une autre carte")
	bois.actualiser(0)
	_verifier(bois.carte.acteurs.get_child(0).tete.texture in CLASSIQUE.forest.luciole.heads, "Nouvelle tour avec skin")
	bois.recommencer()
	_verifier(bois.session.collection.owned.size() == 2 and bois.session.game.gold == 0 and _relire().best == 2, "Relance sans crédit supplémentaire")
	_verifier(bois.session.game.needs_gold and _relire().wallet.balance == 0, "Un solde nul est enregistré")
	var retour := JARDIN.instantiate()
	retour._storage = stockage
	change_scene_to_node(retour)
	await process_frame
	await process_frame
	retour.set_process(false)
	_verifier(retour.session.game.gold == 0 and retour.session.game.towers.count(null) == 9, "Retour au jardin sans prime ni tour")
	_clic(548, 407)
	_clic(600, 965)
	_verifier(retour.session.game.towers[1] != null and retour.session.game.gold == 0, "Placement gratuit sur le socle choisi")
	retour.session.launch()
	for i in 800:
		retour.session.advance(0.1)
		if retour.session.game.state != "wave":
			break
	_verifier(retour.session.game.gold == 80 and _relire().wallet.balance == 80, "Le jardin permet de repartir de zéro")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Boutique et or • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
