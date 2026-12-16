extends SceneTree
## La présentation suit les projectiles de la simulation, y compris à vitesse maximale.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _avancer(dt := GameSession.STEP) -> void:
	current_scene.session.advance(dt)
	current_scene.actualiser(dt)

func _jouer() -> void:
	var niveau := JARDIN.instantiate()
	niveau.preferences = false
	var s: GameSession = niveau.session
	s.wallet = GoldWallet.new(10000)
	s.sound = false
	s.city.restore(PackedStringArray(["technologie", "usine"]), 0, PackedStringArray(["explosif", "givre"]),
			{"comete": {"cap": 2, "range": 3, "speed": 3}, "givre": {}})
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	var effets = niveau.carte.effets.cometes
	var skin: GameSkin = niveau.carte.skin
	var glace := skin.towers.givre
	_verifier(glace.icon is AtlasTexture and glace.base(0) == glace.icon and glace.base(4) == glace.icon, "Givre classique")
	_verifier(glace.icon.atlas == preload("res://assets/recherche/Tours.png") and glace.icon.region == Rect2(1123, 373, 278, 332), "Vignette cryogénique de la planche")
	for suffixe in ["", "_minuit", "_recif"]:
		var variante := skin.tower_variant("givre" + suffixe)
		_verifier(variante and variante != glace and skin.tower_variant("comete" + suffixe).effect == "comet", "Skins alternatifs et tir de Comète")
	var g := s.game
	_verifier(g.build(1, "comete"), "Construction de Comète")
	s.launch()
	for i in 150:
		_avancer()
		if effets.vols:
			break
	_verifier(effets.vols.size() == 1 and g.projectiles.size() == 1, "Premier tir")
	if effets.vols:
		var projectile: Projectile = g.projectiles[0]
		var vol = effets.vols[projectile]
		var canon := projectile.source.position + skin.towers.comete.shot_origin(0, projectile.aim)
		_verifier(vol.point(0.0).is_equal_approx(canon), "Départ depuis le canon")
		_avancer(0.12)
		var age: float = vol.age
		var point: Vector2 = vol.point(age)
		s.menu("pause")
		_avancer(1.0)
		_verifier(vol.age == age and vol.point(vol.age) == point, "Traînée figée en pause")
		s.back()
		_verifier(g.sell(1), "Source retirée en plein vol")
		for i in 30:
			_avancer()
			if effets.impacts:
				break
		_verifier(effets.vols.is_empty() and effets.impacts.size() == 1, "Déflagration unique")
		_verifier(vol.rayon == projectile.radius and vol.cible + Vector2(0, vol.hauteur) == projectile.position, "Centre et rayon de l’impact")
		_avancer(0.9)
		_verifier(effets.impacts.is_empty(), "Extinction des braises")
	var maximum := 0
	var simultanes := 0
	for collection in ["comete", "comete_minuit", "comete_recif"]:
		s.collection.restore(PackedStringArray([collection]), PackedStringArray([collection]))
		niveau.recommencer()
		_verifier(effets.vols.is_empty() and effets.impacts.is_empty(), "Réinitialisation")
		for index in [0, 1, 5]:
			s.game.build(index, "comete")
			for i in 4:
				s.game.improve(index)
		s.speed = GameSession.MAX_SPEED
		s.launch()
		for i in 170:
			_avancer()
			maximum = maxi(maximum, effets.vols.size())
			simultanes = maxi(simultanes, effets.impacts.size())
			_verifier(effets.vols.size() == s.game.projectiles.size(), "Aucun doublon à ×5")
			if effets.impacts.size() > 1:
				_verifier(effets.impacts[0].rayon == 164.0, "Rayon du niveau 5")
				break
	_verifier(maximum >= 2 and simultanes >= 2, "Tirs et déflagrations simultanés à ×5")
	niveau.recommencer()
	_verifier(effets.impacts.is_empty() and effets.vols.is_empty(), "Aucun résidu après relance")
	niveau.queue_free()
	await process_frame
	print("Comète • %d tirs • %d impacts simultanés à ×5 • %d erreur(s)" % [maximum, simultanes, erreurs])
	quit(1 if erreurs else 0)
