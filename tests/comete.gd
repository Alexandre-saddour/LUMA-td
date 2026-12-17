extends SceneTree
## La présentation suit les projectiles de la simulation, y compris à vitesse maximale.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const Comete := preload("res://scripts/presentation/map/comete.gd")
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

func _trajectoires(original: Projectile, skin: GameSkin, projection: float) -> void:
	# Cibles fictives pour isoler la trace du calcul des dégâts.
	for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var tir := Projectile.new(original.source, original.target, 0.4)
		tir.aim = direction * 270.0
		tir.position = tir.source.position + tir.aim * Vector2(1.0, projection)
		var vol := Comete.Vol.new(tir, skin, projection)
		var but := vol.cible
		tir.elapsed = 0.2
		vol.suivre(tir)
		var milieu := vol.point(tir.elapsed)
		var ecart := milieu.distance_to(Geometry2D.get_closest_point_to_segment(milieu, vol.depart, but))
		_verifier(ecart > 25.0, "Arc visible même sur un tir vertical")
		var chemin := vol.points.duplicate()
		var longueurs := vol.distances.duplicate()
		tir.position += Vector2(48, -32)
		tir.elapsed = 0.3
		vol.suivre(tir)
		tir.position += Vector2(-14, 53)
		tir.elapsed = 0.42
		vol.suivre(tir)
		_verifier(vol.points.slice(0, chemin.size()) == chemin and vol.distances.slice(0, chemin.size()) == longueurs,
				"Un virage de la cible laisse les points et les coordonnées de la flamme en place")
		_verifier(vol.point(0.2) == milieu and vol.point(vol.duree).is_equal_approx(vol.cible), "Trace conservée jusqu’à la cible finale")
		_verifier(vol.points.size() == 49, "Trajectoire continue sur trois grandes avancées")
		for i in range(1, vol.points.size()):
			_verifier(vol.points[i].is_finite() and vol.dates[i] > vol.dates[i - 1] and vol.distances[i] >= vol.distances[i - 1], "Échantillons ordonnés")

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
		_trajectoires(projectile, skin, g.board.route.y_scale)
		var vol = effets.vols[projectile]
		var canon := projectile.source.position + skin.towers.comete.shot_origin(0, projectile.aim)
		_verifier(vol.point(0.0).is_equal_approx(canon), "Départ depuis le canon")
		_avancer(0.12)
		var age: float = vol.age
		var point: Vector2 = vol.point(age)
		var trace: PackedVector2Array = vol.points.duplicate()
		s.menu("pause")
		_avancer(1.0)
		_verifier(vol.age == age and vol.point(vol.age) == point and vol.points == trace, "Traînée figée en pause")
		s.back()
		_verifier(g.sell(1), "Source retirée en plein vol")
		for i in 30:
			_avancer()
			if effets.impacts:
				break
		_verifier(effets.vols.is_empty() and effets.impacts.size() == 1, "Déflagration unique")
		_verifier(vol.points.slice(0, trace.size()) == trace and vol.points[-1].is_equal_approx(vol.cible), "Arc conservé après revente et impact")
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
			for actif in effets.vols.values():
				_verifier(actif.points.size() >= floori(actif.age * Comete.PAS_PAR_SECONDE), "Pas de trou dans la trace à ×5")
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
