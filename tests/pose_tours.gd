extends SceneTree
## La pose consomme uniquement du temps de présentation. Les transformations
## de combat doivent être restituées au premier tir, même en miroir.
const CARTE := preload("res://scenes/jardin.tscn")
const JARDIN := preload("res://content/levels/jardin.tres")
const MODELES := CityState.PLAYABLE_TOWERS
const ANIMATIONS := {"A": "veilleurs", "E": "tisseurs", "I": "plis", "C": "jardin", "J": "ilots", "H": "fanfare"}
var erreurs := 0


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		if erreurs < 12:
			push_error(texte)


func _trame(carte: MapView, jeu: Simulation, delta: float) -> void:
	carte.actualiser(jeu, -1, -1, "", delta)


func _repli(theme: GameSkin, ville: CityState) -> void:
	var tour := TowerState.new(0, Vector2.ZERO, JARDIN.tower("luciole"), ville)
	var reference := []
	for code in ["D01", "Z99", "AA01"]:
		# Même planche, code de collection différent. Aucun fichier fictif à charger.
		var style := theme.tower_variant("luciole_D").duplicate() as TowerSkin
		var acteur := theme.tower_scene.instantiate()
		root.add_child(acteur)
		acteur.configure(style, 0, theme.images.etoile)
		style.code = code
		acteur.construire("luciole")
		var trajectoire := []
		for dt in [.09, .11, .15, .23]:
			acteur.actualiser(tour, 0., false, 0, dt)
			for p in acteur._montage._pieces:
				trajectoire.append([p.sprite.transform, p.sprite.modulate.a])
		_verifier(
			acteur._montage._scene == null and acteur._montage._matiere.shader == acteur._montage.PLAN,
			"Plan de base • " + code
		)
		if reference.is_empty():
			reference = trajectoire
		else:
			_verifier(trajectoire == reference, "Chorégraphie de base • " + code)
		acteur.free()


func _apparences(theme: GameSkin, ville: CityState) -> void:
	var mouvements := []
	for famille in SkinCollection.FAMILIES:
		for id in MODELES:
			var cle: String = id + "_" + famille
			var style := theme.tower_variant(cle)
			var tour := TowerState.new(0, Vector2.ZERO, JARDIN.tower(id), ville)
			var acteur := theme.tower_scene.instantiate()
			root.add_child(acteur)
			acteur.configure(style, 5, theme.images.etoile)
			acteur.construire(id)
			acteur.actualiser(tour, 0., false, 0, .24)
			if famille in ANIMATIONS:
				var scene: RefCounted = acteur._montage._scene
				_verifier(
					scene != null and scene.get_script().resource_path.get_file() == ANIMATIONS[famille] + ".gd",
					"Chorégraphie • " + cle
				)
				if id == "luciole":
					var geste: Transform2D = acteur.base.transform
					_verifier(geste not in mouvements, "Mouvement propre à " + famille)
					mouvements.append(geste)
					acteur.actualiser(tour, 0., false, 0, 0.)
					_verifier(acteur.base.transform == geste, "Pause • " + cle)
			var nombre := 0
			for image in acteur._rig.poses[acteur._vue]:
				if image.resource_name != "emission":
					nombre += 1
			_verifier(acteur._montage._pieces.size() == nombre, "Calques de la pose • " + cle)
			acteur.actualiser(tour, .6, false, 0, .36)
			for piece in acteur._montage._pieces:
				_verifier(
					piece.sprite.transform == piece.repos and piece.sprite.modulate.a == 1., "Verrouillage • " + cle
				)
			acteur.actualiser(tour, 1., false, 0, .4)
			_verifier(not acteur._montage, "Disparition des effets • " + cle)
			if id == "luciole":
				acteur.configure(style, 0, theme.images.etoile)
				acteur.construire(id)
				acteur.actualiser(tour, 0., false, 0, .12)
				var sens: float = acteur._montage._scene.sens if acteur._montage._scene else 0.
				tour.shot_aim = Vector2.LEFT
				tour.last_shot = 0.
				acteur.actualiser(tour, 0., false, 0, .016)
				if acteur._montage._scene:
					_verifier(acteur._montage._scene.sens == sens, "Décor stable au changement de cible • " + cle)
				var lentille := style.origins[4] - TowerSkin.CELL * .5
				if acteur._rig.mirrors[4]:
					lentille.x *= -1.
				var recul := style.recoil_vector(4) * TowerSkin.FLASH_TIME
				_verifier(
					(
						acteur.tete.modulate.a == 1.
						and (acteur.tete.transform * lentille).is_equal_approx(
							style.shot_origin(0, tour.shot_aim) + recul
						)
					),
					"Tir pendant la pose • " + cle
				)
			acteur.free()
	_verifier(mouvements.size() == ANIMATIONS.size(), "Les six familles ont joué")


func _jouer() -> void:
	var carte: MapView = CARTE.instantiate()
	root.add_child(carte)
	var ville := CityState.new(Luma.campaign())
	ville.unlock_all()
	var collection := SkinCollection.new()
	_repli(carte.skin, ville)
	_apparences(carte.skin, ville)
	var plateau := carte.layout()
	plateau.starters[0] = "luciole"
	plateau.wrecks[1] = "comete"
	var jeu := Simulation.new(JARDIN, plateau, Luma.campaign(), GoldWallet.new(100000), ville)
	carte.bind(jeu, collection)
	_trame(carte, jeu, 0.)
	_verifier(not carte._tours[0]._montage, "Aucune pose pour une tour déjà installée")
	_verifier(not jeu.build(1, "luciole") and carte._poses.is_empty(), "Aucun effet en cas de refus")
	_verifier(jeu.repair(1), "Réparation d'une tour cassée")
	_trame(carte, jeu, .08)
	_verifier(carte._tours[1]._montage != null and not carte._ruines[1], "Assemblage après réparation")
	for i in MODELES.size():
		_verifier(jeu.build(i + 2, MODELES[i]), "Achat • " + MODELES[i])
	_trame(carte, jeu, .11)
	for i in MODELES.size():
		var acteur := carte._tours[i + 2]
		_verifier(
			acteur._montage and acteur.base.modulate.a > .95 and acteur.tete.modulate.a == 0.,
			"Socle avant le canon • " + MODELES[i]
		)
	var a := carte._tours[2]
	var instant: float = a._montage.temps
	var base: Transform2D = a.base.transform
	_trame(carte, jeu, 0.)
	_verifier(instant == a._montage.temps and base == a.base.transform, "Pause sans dérive")
	var t := jeu.towers[2]
	t.shot_aim = Vector2.LEFT
	t.aim = Vector2.RIGHT
	t.last_shot = jeu.time
	_trame(carte, jeu, .015)
	var style: TowerSkin = carte.skin.towers.luciole
	var recul := style.recoil_vector(4) * TowerSkin.FLASH_TIME
	var lentille := style.origins[4] - TowerSkin.CELL * .5
	lentille.x *= -1
	_verifier(
		(a.tete.transform * lentille).is_equal_approx(style.shot_origin(0, t.shot_aim) + recul),
		"Lentille calée sur le rayon dès le premier tir"
	)
	_verifier(
		a.emission.visible and a.tete.modulate.a == 1. and a.emission.transform == a.tete.transform,
		"Canon actif pendant la pose"
	)
	_verifier(jeu.improve(3), "Amélioration pendant la pose")
	_verifier(jeu.sell(4) and jeu.build(4, "canon"), "Rachat immédiat")
	_trame(carte, jeu, .06)
	_verifier(not carte._tours[3]._montage and carte._tours[3].rang.visible, "L'amélioration prend la main")
	_verifier(carte._tours[4]._montage._id == "canon", "Aucun montage périmé")
	jeu.step(.5)
	_trame(carte, jeu, .94)
	for acteur in carte._tours:
		if not acteur:
			continue
		_verifier(not acteur._montage, "Fin du montage")
		for sprite in acteur._sprites.values():
			if sprite.visible:
				_verifier(
					sprite.transform == acteur.base.transform and sprite.modulate.a == 1., "Pose finale fidèle au dessin"
				)
	_verifier(jeu.build(11, "sniper") and jeu.sell(11), "Vente avant le premier dessin")
	_verifier(carte._poses.is_empty(), "Aucun achat en attente")
	_verifier(jeu.build(11, "sniper"), "Construction avant changement d'apparence")
	_trame(carte, jeu, .15)
	collection.unlock_all()
	collection.toggle("sniper_A")
	carte.equip(collection, jeu)
	_trame(carte, jeu, .06)
	_verifier(
		not carte._tours[11]._montage and carte._tours[11].tete.modulate.a == 1., "Nouveau dessin immédiatement visible"
	)
	_verifier(jeu.build(12, "sniper"), "Construction avec le skin équipé")
	_trame(carte, jeu, .18)
	_verifier(
		carte._tours[12]._montage._scene != null and carte._tours[12]._style.code == "A03", "Veilleurs après équipement"
	)
	var reprise := Simulation.new(JARDIN, plateau, Luma.campaign(), GoldWallet.new(500), ville)
	_verifier(reprise.build(2, "givre"), "Tour déjà construite au chargement")
	carte.bind(reprise, collection)
	_trame(carte, reprise, 0.)
	_verifier(
		not carte._tours[2]._montage and carte._tours[2].scale == Vector2.ONE * carte.taille_tours,
		"Reprise sans rejouer la pose"
	)
	carte.free()
	print(
		(
			"Pose des tours • neuf modèles, six collections, repli, pause, tir, réparation, revente et reprise • %d erreur(s)"
			% erreurs
		)
	)
	quit(1 if erreurs else 0)
