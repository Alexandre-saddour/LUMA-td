extends SceneTree
## godot --headless --script res://tests/equilibrage.gd [-- tactique fortune ...]
## Un seul passage, zéro crédit de test, aucune technologie préchargée.
const Parcours := preload("res://tests/support/parcours.gd")
const PROFILS := ["parfait", "tactique", "fortune", "mixte", "quatuor", "prodigue", "sans"]
var erreurs := 0
var terrains: Array[BoardLayout] = []
var niveaux: Array[LevelDefinition] = []

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	var profils := OS.get_cmdline_user_args()
	if not profils:
		profils = PackedStringArray(PROFILS)
	for n in range(1, 31):
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		terrains.append(scene.carte.layout())
		niveaux.append(scene.level)
		scene.free()
	for profil in profils:
		if profil not in PROFILS:
			push_error("Profil inconnu • " + profil)
			quit(1)
			return
		_jouer(profil)
	quit(int(erreurs > 0))

func _jouer(profil: String) -> void:
	var joueur := Parcours.new(profil)
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(0)
	var total := 0
	var depenses := 0
	var achats := 0
	var ville := 0
	var victoires := 0
	var pertes := 0
	var tirs := {}
	var blocage := profil in ["sans", "prodigue"]
	for i in niveaux.size():
		s.start(niveaux[i], terrains[i])
		s.game.events.fired.connect(func(tour, _cible): tirs[tour.definition.id] = true)
		if not joueur.play(s):
			_verifier(blocage and s.game.state == "lost" and s.game.gold == joueur.initial, "Défaite imprévue ou tentative non restaurée • " + profil)
			break
		_verifier(s.game.wave == s.game.waves.size() and s.game.life > 0, "Toutes les vagues gagnées")
		victoires += 1
		if profil == "prodigue" and victoires == 5:
			_verifier(s.wallet.balance <= 500, "Une première planète sans rente laisse peu de marge")
		pertes += 12 - s.game.life
		if i == 28 and profil in ["fortune", "mixte", "quatuor"]:
			var avec_blessure := false
			for tour in s.game.towers:
				if tour and "M022" in tour.fitted:
					avec_blessure = true
			_verifier(not s.city.owns_model("inhibitrice") and not tirs.has("inhibitrice"), "Alternative sans Tour inhibitrice • " + profil)
			_verifier(avec_blessure == (profil != "fortune"), "Montage anti-soin ou renforts • " + profil)
			if profil == "fortune":
				_verifier(not s.city.research.owns("M022"), "La puissance de feu seule doit suffire")
		total += joueur.earned
		ville += joueur.bonus
		depenses += joueur.defense
		achats += joueur.purchases
		if not blocage:
			_verifier(joueur.defense < joueur.earned, "La défense dépasse le revenu • %s %d" % [profil, i + 1])
		if profil == "parfait":
			_verifier(joueur.defense <= joueur.earned * .75, "Quart du revenu préservé sur la carte %d" % (i + 1))
	_verifier(s.wallet.balance == total - achats - depenses, "Solde final • " + profil)
	if blocage:
		_verifier(victoires >= 5 and victoires < 30, "Blocage en cours de campagne • " + profil)
		if profil == "sans":
			var recompenses := PackedStringArray([Research.HARMONY]) if s.city.happiness.total == 100 else PackedStringArray()
			_verifier(s.city.built.size() >= 30 and s.city.research.modules == recompenses and s.wallet.balance > 2000, "La fortune seule ne suffit pas")
			for tour in s.game.towers:
				_verifier(tour and tour.level == 2 and tour.max_level == 3 and not tour.fitted, "Tous les socles au rang 3 sans module")
		else:
			_verifier(s.city.built.size() == 2, "Seuls le Centre et l’Usine ont été financés")
			_verifier(s.wallet.balance < 1000, "Réserve épuisée par les dépenses de défense")
	else:
		_verifier(victoires == 30 and depenses * 4 < total * 3, "Victoire et réserve de campagne • " + profil)
		_verifier(s.wallet.balance < 10000, "Réserve finale excessive • " + profil)
		_verifier(tirs.size() >= 4, "Chaque exemple gagnant combine au moins quatre modèles • " + profil)
		if profil == "quatuor":
			_verifier(tirs.size() == 4 and tirs.has_all(Parcours.QUATUOR), "Quatre modèles suffisent avec les bons choix")
		if profil == "parfait":
			_verifier(tirs.size() == CityState.PLAYABLE_TOWERS.size() and tirs.has_all(CityState.PLAYABLE_TOWERS), "Tous les modèles jouables ont participé à la campagne")
			_verifier(pertes == 0 and s.city.research.modules.size() == Research.MODULES.size(), "Tous les achats sans perte de cœur")
			var prix_skins := 0
			for id in SkinCollection.PRICES:
				if SkinCollection.is_visible(id):
					prix_skins += SkinCollection.PRICES[id]
			_verifier(s.wallet.balance >= prix_skins, "Toutes les apparences visibles restent finançables")
	print("%s • %d victoires • %d cœurs perdus • revenus %d dont ville %d • défense %d • achats %d • solde %d" % [
		profil, victoires, pertes, total, ville, depenses, achats, s.wallet.balance])
