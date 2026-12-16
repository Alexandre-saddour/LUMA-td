extends SceneTree
## Vérifie l’animation d’une impulsion de Givre dans la scène réelle.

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
	s.wallet = GoldWallet.new(20000)
	s.sound = false
	s.city.restore(PackedStringArray(["technologie", "usine"]), 0, PackedStringArray(["givre"]),
			{"givre": {"cap": 2, "range": 3, "speed": 3}})
	root.add_child(niveau)
	current_scene = niveau
	niveau.set_process(false)
	var fx = niveau.carte.effets.givre
	_verifier(fx._sol.get_parent() == niveau.carte.portee and fx._sol.show_behind_parent, "Glace sous les acteurs et le repère de portée")
	_verifier(fx._sol.material.shader == preload("res://scripts/presentation/map/givre.gdshader"), "Shader du flocon")
	for id in ["", "givre", "givre_minuit", "givre_recif"]:
		var equipement := PackedStringArray([id]) if id else PackedStringArray()
		s.collection.restore(equipement, equipement)
		niveau.recommencer()
		_verifier(fx.souffles.is_empty(), "Aucun souffle au redémarrage")
		_verifier(s.game.build(1, "givre"), "Construction • " + id)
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
		var tour := s.game.towers[1]
		var cible := s.game.mobs[0]
		_verifier(souffle.centre == tour.position and souffle.debut == tour.last_shot, "Départ à la base de la tour")
		_verifier(is_equal_approx(souffle.rayon, tour.rank.radius * 1.3) and is_equal_approx(souffle.angle, tour.aim.angle()), "Portée et orientation du tir")
		_verifier(souffle.teinte == niveau.carte.skin.towers.givre.color, "Teinte de l’apparence équipée")
		_avancer(0.20)
		_verifier(cible.hp == cible.max_hp - tour.rank.damage and cible.slow > 0.0, "Effets de combat conservés")
		var temps: float = fx._temps
		s.menu("pause")
		_avancer(2.0)
		_verifier(fx._temps == temps and fx.souffles.front() == souffle, "Arrêt du flocon et des particules")
		s.back()
		_verifier(s.game.sell(1), "Retrait de la tour pendant l’effet")
		_avancer(0.18)
		_verifier(fx.souffles.size() == 1 and fx.souffles[0] == souffle, "L’impulsion en cours reste en place")
		_avancer(0.54)
		_verifier(fx.souffles.is_empty() and cible.slow > 0.0, "Extinction de l’animation indépendante de la durée du ralentissement")
	niveau.recommencer()
	for index in [0, 1, 5]:
		s.game.build(index, "givre")
		for i in 4:
			s.game.improve(index)
	s.speed = GameSession.MAX_SPEED
	s.launch()
	var simultanes := 0
	var attenuation := false
	for i in 60:
		_avancer()
		simultanes = maxi(simultanes, fx.souffles.size())
		for souffle in fx.souffles:
			_verifier(is_equal_approx(souffle.rayon, 405.6), "Portée réelle du rang 5")
			attenuation = attenuation or souffle.opacite < 1.0
		if attenuation:
			break
	_verifier(simultanes >= 2 and attenuation, "Lumière atténuée lors de tirs simultanés à ×5")
	niveau.recommencer()
	_verifier(fx.souffles.is_empty() and fx._temps == 0.0, "Effets nettoyés à la relance")
	niveau.queue_free()
	await process_frame
	print("Givre • 4 apparences • %d tirs simultanés à ×5 • %d erreur(s)" % [simultanes, erreurs])
	quit(1 if erreurs else 0)
