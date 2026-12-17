extends SceneTree
## Achats et apparences des bâtiments avec une sauvegarde temporaire.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const MENUS := ["tech", "factory", "bank", "lab"]
const CLASSIQUES := [Vector2(590,210), Vector2(1066,255), Vector2(377,562), Vector2(1410,465)]
# Points du kit LUMA 2, en coordonnées relatives aux dessins transparents.
const POINTS := {
	"usine_lagon": [Vector2(0.23,0.70), Vector2(0.92,0.45)],
	"usine_canopee": [Vector2(0.43,0.31), Vector2(0.79,0.77)],
	"usine_eclipse": [Vector2(0.16,0.22), Vector2(0.28,0.34), Vector2(0.25,0.74),
		Vector2(0.68,0.52), Vector2(0.76,0.70), Vector2(0.72,0.83), Vector2(0.86,0.83)],
	"genetique_canopee": [Vector2(0.28,0.52), Vector2(0.77,0.61)],
}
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

func _clic(p: Vector2, tactile := false) -> void:
	for presse in [true, false]:
		var event = InputEventScreenTouch.new() if tactile else InputEventMouseButton.new()
		if not tactile:
			event.button_index = MOUSE_BUTTON_LEFT
		event.position = p
		event.pressed = presse
		root.push_input(event, true)
	current_scene.actualiser(0.0)

func _relire() -> GameSession:
	var profil := GameSession.new()
	stockage.read(profil, "niveau_1")
	return profil

func _points(vue: CityView, i: int, id: String) -> Array:
	if id in CityState.IDS:
		return [CLASSIQUES[i]]
	var zone := vue._zone_skin(i)
	var points := []
	for uv in POINTS.get(id, [Vector2(0.5, 0.5)]):
		points.append(zone.position + uv * zone.size)
	return points

func _combinaisons(s: GameSession, vue: CityView) -> void:
	var constructions := s.city.built.duplicate()
	var actifs := s.collection.equipped.duplicate()
	var echelle := vue.size / vue.FORMAT
	for combinaison in 256:
		var code := combinaison
		var points := []
		for i in 4:
			var categorie: String = CityState.IDS[i]
			var choix := code % 4
			code = floori(code / 4.0)
			var id: String = categorie if choix == 0 else SkinCollection.VARIANTS[categorie][choix - 1]
			s.collection.toggle(id)
			points.append(_points(vue, i, id))
		for etat in 16:
			s.city.built.clear()
			for i in 4:
				if etat & (1 << i):
					s.city.built.append(CityState.IDS[i])
			for i in 4:
				var cibles: Array = points[i] if etat & (1 << i) else [vue._centres[i]]
				for p in cibles:
					_verifier(vue.hit(p * echelle) == "lot_%d" % i, "Combinaison %d, état %d, terrain %d en %s" % [combinaison, etat, i, p])
			_verifier(vue.hit(Vector2(842,569) * echelle).is_empty(), "Fontaine libre")
	s.city.built = constructions
	s.collection.equipped = actifs

func _jouer() -> void:
	var jardin := JARDIN.instantiate()
	jardin._storage = stockage
	jardin.session.sound = false
	root.add_child(jardin)
	current_scene = jardin
	jardin.set_process(false)
	await process_frame
	var vue: CityView = jardin.hud.city
	var s: GameSession = jardin.session
	var echelle := vue.size / vue.FORMAT
	_touche(KEY_S)
	_clic(jardin.hud.layout.menu_buttons("skins").tab_3.get_center())
	_touche(KEY_2)
	_verifier(s.pending_skin == "technologie_lagon" and s.game.gold == 150, "Aperçu avant achat")
	_touche(KEY_ESCAPE)
	_verifier(s.modal == "skins" and s.collection.owned.is_empty(), "Annulation sans débit")
	_touche(KEY_2)
	_touche(KEY_ENTER)
	_verifier(s.game.gold == 30 and s.city.built.is_empty(), "Un skin peut précéder la construction")
	_touche(KEY_3)
	_verifier(s.modal == "skins" and s.game.gold == 30, "Refus sans or")
	_touche(KEY_ESCAPE)
	_touche(KEY_C)
	s.wallet.credit(1330)
	for i in 4:
		_clic(vue.CENTRES[i] * echelle, i % 2 == 0)
	_verifier(s.city.built.size() == 4 and s.game.gold == 1320, "Les quatre bâtiments restent constructibles")
	_clic(vue.SKINS.get_center())
	_verifier(s.modal == "skins" and vue.visible and jardin.hud.layout.shows_buildings, "Accès direct depuis la ville")
	for theme in CityView.COLLECTIONS:
		for i in 4:
			var id: String = CityState.IDS[i] + "_" + theme
			var categorie := HudLayout.CITY_TABS.find(CityState.IDS[i])
			_clic(jardin.hud.layout.menu_buttons("skins")["building_%d" % categorie].get_center(), true)
			var bouton: Rect2 = jardin.hud.layout.menu_buttons("skins")["skin_" + id]
			var avant := s.game.gold
			var deja_achete := id in s.collection.owned
			_clic(bouton.get_center(), i % 2 == 0)
			if not deja_achete:
				_verifier(s.pending_skin == id and s.game.gold == avant, "Confirmation • " + id)
				_clic(jardin.hud.layout.menu_buttons("purchase").confirm_skin.get_center())
				_verifier(s.game.gold == avant - 120, "Prix • " + id)
			_clic(bouton.get_center())
			var lu := _relire()
			_verifier(lu.collection.current(CityState.IDS[i]) == id and lu.wallet.balance == s.game.gold, "Choix sauvegardé • " + id)
			_verifier(vue._texture_skin(i).resource_path == "res://ville/skins/%s/%s.png" % [theme, CityState.IDS[i]], "Illustration • " + id)
			_verifier(not vue._touche_skin(i, vue._zone_skin(i).position), "Angle transparent • " + id)
		_touche(KEY_ESCAPE)
		for i in 4:
			var id := s.collection.current(CityState.IDS[i])
			for p in _points(vue, i, id):
				for tactile in [false, true]:
					_clic(p * echelle, tactile)
					_verifier(s.modal == MENUS[i], "Menu préservé • " + id)
					_touche(KEY_ESCAPE)
		if theme == "canopee":
			_verifier(vue.hit(vue._zone_skin(3).get_center() * echelle).is_empty(), "Espace libre entre l’arbre et la cuve")
		if theme == "eclipse":
			var zone := vue._zone_skin(1)
			for uv in [Vector2(0.40,0.24), Vector2(0.59,0.34), Vector2(0.80,0.33)]:
				_verifier(vue.hit((zone.position + zone.size * uv) * echelle).is_empty(), "Ouvertures du toit")
		_touche(KEY_S)
	_verifier(s.game.gold == 0 and s.collection.owned.size() == 12 and s.collection.equipped.size() == 4, "Douze achats et quatre choix indépendants")
	_touche(KEY_1)
	_touche(KEY_UP)
	_touche(KEY_3)
	_touche(KEY_S)
	_verifier(s.modal == "city" and s.collection.current("genetique") == "genetique" and s.collection.current("banque") == "banque_canopee", "Retour au classique et mélange gratuit")
	_combinaisons(s, vue)
	_touche(KEY_S)
	_clic(jardin.hud.layout.menu_buttons("skins").building_2.get_center(), true)
	_touche(KEY_2)
	_verifier(s.modal == "skins" and s.collection.current("socle") == "socle", "Aucun achat de socle sans or")
	s.wallet.credit(360)
	for variante in 3:
		var id: String = SkinCollection.VARIANTS.socle[variante]
		_clic(jardin.hud.layout.menu_buttons("skins")["skin_" + id].get_center(), true)
		_verifier(s.pending_skin == id and s.game.gold == 360 - variante * 120, "Confirmation du socle")
		_touche(KEY_ENTER)
		var profil := _relire()
		_verifier(profil.collection.current("socle") == id and profil.wallet.balance == 240 - variante * 120, "Socle enregistré")
		_verifier(vue._socle == id and vue.texture_apparence(id).get_size() == vue.FORMAT, "Illustration du socle")
		_verifier(s.collection.current("banque") == "banque_canopee" and s.city.built.size() == 4, "Bâtiments conservés")
		_touche(KEY_S)
		_combinaisons(s, vue)
		for i in 4:
			_clic(vue._escaliers[i].get_center() * echelle, true)
			_verifier(s.modal == MENUS[i], "Escalier du bâtiment sur " + id)
			_touche(KEY_ESCAPE)
		_touche(KEY_S)
	_touche(KEY_1)
	_verifier(vue._socle == "socle" and vue._centres == vue.CENTRES, "Retour au socle classique")
	_touche(KEY_3)
	_touche(KEY_S)
	_touche(KEY_C)
	jardin._changer_niveau(9)
	await process_frame
	await process_frame
	var suite: GameSession = current_scene.session
	_verifier(suite.collection.current("banque") == "banque_canopee" and suite.city.built.size() == 4, "Ville conservée sur la dernière carte")
	_verifier(current_scene.hud.city._socle == "socle_canopee" and suite.game.gold == 0, "Socle conservé sur le volcan")
	_touche(KEY_C)
	_clic(Vector2(351,664))
	_verifier(suite.modal == "bank", "Banque Canopée sur le volcan")
	_touche(KEY_ESCAPE)
	_touche(KEY_ESCAPE)
	_touche(KEY_P)
	_clic(HudLayout.MENUS.pause.new_game.get_center())
	_verifier(suite.modal == "new_game", "Accès à Nouvelle partie")
	current_scene._nouvelle_partie()
	await process_frame
	await process_frame
	var vide := _relire()
	_verifier(vide.collection.owned.is_empty() and vide.collection.equipped.is_empty() and vide.city.built.is_empty(), "Effacement de la ville et des skins")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Skins de ville • 15 skins • 1 024 combinaisons × 16 états • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
