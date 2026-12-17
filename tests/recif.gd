extends SceneTree
## Achats et mélange de trois collections sur une sauvegarde isolée.

const MAREES := preload("res://scenes/niveau_02.tscn")
const TOURS := ["luciole", "givre", "comete"]
const RECIF := ["luciole_recif", "givre_recif", "comete_recif"]
const NOMS := ["Perle du lagon", "Corail givré", "Nautile"]
var erreurs := 0
var fichier := "user://recif_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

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

func _jouer() -> void:
	var niveau := MAREES.instantiate()
	niveau._storage = stockage
	var s: GameSession = niveau.session
	s.wallet = GoldWallet.new(865)
	s.sound = false
	s.city.restore(PackedStringArray(["technologie", "usine"]), 0, PackedStringArray(["givre", "explosif"]),
			{"luciole": {"cap": 2}, "givre": {"cap": 2}, "comete": {"cap": 2}})
	var anciens := PackedStringArray(["luciole", "givre_minuit", "comete_minuit"])
	s.collection.restore(anciens, anciens)
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	await process_frame
	var theme: GameSkin = niveau.carte.skin
	var grille: HudLayout = niveau.hud.layout
	for i in TOURS.size():
		_verifier(s.game.build(i, TOURS[i]), "Construction • " + TOURS[i])
	_touche(KEY_S)
	_touche(KEY_UP)
	_verifier(grille.offers.keys() == RECIF and grille.tower_tabs[grille.tower_tab] == "Récif enchanté", "Navigation vers le récif")
	for i in 3:
		_verifier(niveau.hud.hit(grille.menu_buttons("skins")["collection_%d" % i].get_center()) == "collection_%d" % i, "Accès à chaque collection")
		_verifier(niveau.hud.hit(grille.menu_buttons("skins")["skin_" + RECIF[i]].get_center()) == "skin_" + RECIF[i], "Bouton • " + NOMS[i])
		_touche(KEY_1 + i)
		_verifier(s.modal == "purchase" and s.pending_skin == RECIF[i], "Confirmation • " + NOMS[i])
		_touche(KEY_ENTER)
		var style := theme.towers[TOURS[i]]
		var acteur: Node2D = niveau.carte._tours[i]
		_verifier(s.game.gold == [420, 240, 0][i] and s.collection.equipped.size() == 3, "Solde et exclusivité • " + NOMS[i])
		_verifier(style == theme.reef[RECIF[i]] and style.resource_name == NOMS[i] and style.icon.get_size() == Vector2(1024, 1024), "Ressource • " + NOMS[i])
		_verifier(acteur.base.texture == style.base(0) and acteur.tete.visible == (TOURS[i] != "givre"), "Remplacement sur la carte • " + NOMS[i])
		if TOURS[i] != "givre":
			_verifier(style.base(0) is AtlasTexture and style.base(0).atlas == style.icon, "Socle d’origine • " + NOMS[i])
			_verifier(style.head_material != null and acteur.tete.material == style.head_material, "Matériau • " + NOMS[i])
		else:
			_verifier(acteur.base.texture == style.icon, "Illustration de Corail givré")
	_touche(KEY_DOWN)
	_touche(KEY_1)
	_touche(KEY_DOWN)
	_touche(KEY_2)
	var profil := GameSession.new()
	stockage.read(profil, "niveau_2")
	_verifier(profil.collection.owned.size() == 6 and profil.wallet.balance == 0, "Six achats conservés sans double débit")
	_verifier(profil.collection.current("luciole") == "luciole" and profil.collection.current("givre") == "givre_minuit"
			and profil.collection.current("comete") == "comete_recif", "Trois collections actives ensemble")
	_touche(KEY_DOWN)
	_touche(KEY_3)
	_verifier(s.collection.current("comete").is_empty() and niveau.carte._tours[2].tete.visible, "Retour à Comète classique")
	_verifier(niveau.carte._tours[2].tete.material == null, "Retrait du matériau de Nautile")
	for i in TOURS.size():
		_touche(KEY_1 + i)
	_touche(KEY_S)
	s.wallet.credit(5000)
	for i in TOURS.size():
		var style := theme.reef[RECIF[i]]
		for rang in 5:
			if rang > 0:
				_verifier(s.game.improve(i), "Amélioration • " + NOMS[i])
			niveau.actualiser(0.0)
			_verifier(niveau.carte._tours[i].base.texture == style.base(rang), "Rang %d • %s" % [rang + 1, NOMS[i]])
			if TOURS[i] != "givre":
				var gauche := style.shot_origin(rang, Vector2.LEFT)
				var droite := style.shot_origin(rang, Vector2.RIGHT)
				_verifier(gauche.x < 0 and droite.x > 0 and gauche.y < 0 and droite.y < 0, "Point de tir • " + NOMS[i])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Récif enchanté • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
