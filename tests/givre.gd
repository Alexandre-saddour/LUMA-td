extends SceneTree
## Vérifie l’animation d’une impulsion de Givre dans la scène réelle.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const SOCLE_ENTREE := 10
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
	s.profile.wallet = GoldWallet.new(20000)
	s.sound = false
	s.city.restore(PackedStringArray(["technologie", "usine"]), PackedStringArray(["givre"]),
			{"givre": {"specialization": 1, "range": 3, "speed": 3}})
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	var fx = niveau.carte.effets.givre
	_verifier(fx._sol.get_parent() == niveau.carte.portee and fx._sol.show_behind_parent, "Glace sous les acteurs et le repère de portée")
	_verifier(fx._sol.material.shader == preload("res://scripts/presentation/map/givre.gdshader"), "Shader du flocon")
	for famille in SkinCollection.FAMILIES:
		var id := "givre_" + famille
		var equipement := PackedStringArray([id]) if not SkinCollection.is_classic(id) else PackedStringArray()
		s.collection.restore(equipement, equipement)
		niveau.recommencer()
		var style: TowerSkin = niveau.carte.skin.towers.givre
		_verifier(style.resource_name == SkinCollection.FAMILIES[famille] and style.effect == "frost"
				and not style.combat_rig().piece(0, "emission"), "Givre garde le flocon et la neige du jeu • " + famille)
		_verifier(fx.souffles.is_empty(), "Aucun souffle au redémarrage")
		_verifier(s.game.build(SOCLE_ENTREE, "givre"), "Construction • " + id)
		_avancer(0.7)
		_verifier(fx.souffles.is_empty(), "Aucun déclenchement hors vague")
		s.launch()
		for i in 180:
			_avancer()
			if fx.souffles:
				break
		_verifier(fx.souffles.size() == 1, "Une impulsion au premier tir • " + id)
		if fx.souffles.is_empty():
			continue
		var souffle = fx.souffles[0]
		var tour := s.game.towers[SOCLE_ENTREE]
		var cible := s.game.mobs[0]
		_verifier(souffle.centre == tour.position and souffle.debut == tour.last_shot, "Départ à la base de la tour")
		var centre: Vector2 = style.shot_origin(tour.level, tour.aim) * niveau.carte.taille_tours
		_verifier(souffle.sommet.is_equal_approx(tour.position + centre), "Centre de Givre • " + famille)
		_verifier(is_equal_approx(souffle.rayon, tour.rank.radius * 1.18) and is_equal_approx(souffle.angle, tour.aim.angle()), "Portée et orientation du tir")
		_verifier(souffle.teinte == niveau.carte.skin.towers.givre.color, "Teinte de l’apparence équipée")
		_avancer(0.20)
		_verifier(cible.hp == cible.max_hp - tour.damage and cible.slow > 0.0, "Effets de combat conservés")
		var temps: float = fx._temps
		s.menu("pause")
		_avancer(2.0)
		_verifier(fx._temps == temps and fx.souffles.front() == souffle, "Arrêt du flocon et des particules")
		s.back()
		_verifier(s.game._shop.sell(SOCLE_ENTREE, true), "Retrait de la tour pendant l’effet")
		_avancer(0.18)
		_verifier(fx.souffles.size() == 1 and fx.souffles[0] == souffle, "L’impulsion en cours reste en place")
		_avancer(0.54)
		_verifier(fx.souffles.is_empty() and cible.slow > 0.0, "Extinction de l’animation indépendante de la durée du ralentissement")
	niveau.recommencer()
	for index in [7, 10, 14]:
		s.game.build(index, "givre")
		for i in 2:
			_verifier(s.game.improve(index), "Impulsion classique avant la spécialisation")
	s.speed = GameSession.MAX_SPEED
	s.launch()
	# Un Pom résistant dans le recouvrement des socles 10 et 14 garantit
	# deux ondes au même instant, quelle que soit la vie des premiers Pom.
	var renfort := s.game.reinforce(s.game.species_by_id.pom, 320)
	renfort.max_hp = 2000
	renfort.hp = renfort.max_hp
	var simultanes := 0
	var attenuation := false
	for i in 60:
		_avancer()
		simultanes = maxi(simultanes, fx.souffles.size())
		for souffle in fx.souffles:
			_verifier(is_equal_approx(souffle.rayon, s.game.level.tower("givre").ranks[2].radius * 1.18), "Portée réelle du rang 3")
			attenuation = attenuation or souffle.opacite < 1.0
		if attenuation:
			break
	_verifier(simultanes >= 2 and attenuation, "Lumière atténuée lors de tirs simultanés à ×5")
	for index in [7, 10, 14]:
		_verifier(s.game.improve(index, TowerRank.BLIZZARD), "Tempête au rang 3")
	_avancer(.3)
	var vent = fx.vent
	_verifier(fx.souffles.is_empty() and vent.sol._points.size() == 12, "Trois tempêtes persistantes sans impulsion")
	var etendue: Vector2 = vent.sol._points[2] - vent.sol._points[0]
	_verifier(etendue.is_equal_approx(Vector2(1, s.game.board.route.y_scale) * 2.04 * s.game.towers[7].radius),
			"Vent sur le rayon du rang 3, y compris les trois paliers de portée")
	var particules: PackedVector2Array = vent.avant._points.duplicate()
	s.menu("pause")
	_avancer(.6)
	_verifier(vent.avant._points == particules, "Rafales figées en pause")
	s.back()
	_avancer()
	_verifier(vent.avant._points != particules, "Reprise du vent")
	_verifier(s.game._shop.sell(7, true), "Vente de la tour pendant le vent")
	_avancer(0)
	_verifier(vent.sol._points.size() == 8, "Seul le vent de la tour vendue disparaît")
	niveau.recommencer()
	_verifier(fx.souffles.is_empty() and fx._temps == 0.0 and vent.sol._points.is_empty()
			and vent.avant._points.is_empty(), "Effets nettoyés à la relance")
	niveau.queue_free()
	await process_frame
	print("Givre • 7 apparences • %d tirs simultanés à ×5 • %d erreur(s)" % [simultanes, erreurs])
	quit(1 if erreurs else 0)
