extends SceneTree
## Parcours, animation, ouverture progressive et répartition sur les trente îles.

const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
const PAS_MESURE := 4
const ENTREES := [
	1, 1, 2, 2, 3,  1, 2, 2, 3, 3,  2, 2, 3, 3, 3,
	2, 2, 3, 3, 4,  2, 3, 3, 3, 4,  3, 3, 4, 4, 4,
]

var erreurs := 0

func _initialize() -> void:
	_tester.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _tester() -> void:
	for numero in range(1, 31):
		var niveau = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
		niveau.preferences = false
		niveau.session.sound = false
		root.add_child(niveau)
		_carte(niveau)
		_parcours(niveau)
		niveau.free()
	print("Portail • 30 cartes • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

func _carte(niveau: Node) -> void:
	var session: GameSession = niveau.session
	var porte := niveau.carte.get_node("Acces/Entree/Portail_01") as Sprite2D
	var surface := porte.material as ShaderMaterial
	var titre: String = niveau.level.title + " • "
	_verifier(surface != null, titre + "Animation absente")
	if not surface:
		return
	var enfants := porte.get_child_count()
	session.advance(0.25)
	niveau.actualiser(0.25)
	var phase: float = surface.get_shader_parameter("phase")
	_verifier(phase > 0.0 and surface.get_shader_parameter("repos") == 1.0, titre + "Portail au repos")
	session.menu("pause")
	session.advance(0.5)
	niveau.actualiser(0.5)
	_verifier(surface.get_shader_parameter("phase") == phase, titre + "Animation en pause")
	session.menu("")
	session.speed = GameSession.MAX_SPEED
	session.launch()
	session.advance(0.25)
	niveau.actualiser(0.25)
	_verifier(is_equal_approx(surface.get_shader_parameter("phase"), 2.0 * phase), titre + "Rythme en combat")
	_verifier(surface.get_shader_parameter("repos") < 1.0 and not session.game.mobs.is_empty(), titre + "Atténuation à la sortie des créatures")
	# Il faut défendre la serre pour atteindre la prochaine phase de préparation.
	session.wallet.credit(6000)
	for i in session.game.towers.size():
		session.game.build(i, "luciole")
		session.game.improve(i)
		session.game.improve(i)
	for i in 200:
		if session.game.state != "wave":
			break
		session.advance(0.25)
	session.advance(1.0)
	niveau.actualiser(1.0)
	_verifier(session.game.state == "ready" and surface.get_shader_parameter("repos") == 1.0, titre + "Retour entre deux vagues")
	niveau.recommencer()
	_verifier(porte.material == surface and porte.get_child_count() == enfants, titre + "Réutilisation du portail")
	_verifier(surface.get_shader_parameter("phase") == 0.0, titre + "Réinitialisation")

func _parcours(niveau: Node) -> void:
	var jeu: Simulation = niveau.session.game
	var carte: MapView = niveau.carte
	var numero := jeu.level.number
	var nom := jeu.level.title + " • "
	var plateau := jeu.board
	_verifier(plateau.routes.size() == ENTREES[numero - 1], nom + "Nombre de portails")
	var sortie: Vector2 = carte.get_node("Acces/Sortie").position
	var portes: Array[Node2D] = []
	var rayon := jeu.level.tower("luciole").ranks[0].radius
	# Écarter les simples tangences au cercle de portée.
	var minimum := ceili(rayon * 0.5 / PAS_MESURE)
	var passages: Array[int] = []
	var couverture: Array[Array] = []
	for socle in plateau.slots:
		passages.append(0)
		couverture.append([])
	for route in plateau.routes:
		var id := route.portal
		var porte := carte.get_node("Acces/Entree" + (str(id + 1) if id else "")) as Node2D
		portes.append(porte)
		_verifier(route.sample(0).origin.is_equal_approx(porte.position), nom + "Départ du portail")
		_verifier(route.sample(route.length).origin.is_equal_approx(sortie), nom + "Serre commune")
		for i in plateau.slots.size():
			var marge := INF
			var suite := 0
			var troncons := 0
			for s in range(0, ceili(route.length), PAS_MESURE):
				var distance := route.distance(route.sample(s).origin, plateau.slots[i])
				marge = minf(marge, distance)
				suite = suite + 1 if distance <= rayon else 0
				if suite == minimum:
					troncons += 1
			# Sur une carte à plusieurs portails, les deux passages doivent
			# appartenir à deux voies différentes.
			passages[i] += troncons if plateau.routes.size() == 1 else mini(1, troncons)
			_verifier(marge > 94.0, nom + "Socles dégagés")
			if marge <= rayon:
				couverture[i].append(id)
	_verifier(passages.max() >= 2, nom + "Un socle à deux passages pour une Luciole de départ")
	# Les virages proches peuvent offrir des tirs sur deux voies. Chaque route
	# doit aussi laisser de la place pour une défense indépendante.
	for route in plateau.routes:
		_verifier(route.length >= 8000, nom + "Trajet long depuis le portail %d" % (route.portal + 1))
		var desservis := couverture.filter(func(voies: Array): return route.portal in voies).size()
		_verifier(couverture.count([route.portal]) * 2 > desservis, nom + "Majorité de socles dédiés au portail %d" % (route.portal + 1))
	for voies in couverture:
		_verifier(not voies.is_empty(), nom + "Une voie accessible avec une Luciole de départ")

	for v in range(1, jeu.waves.size() + 1):
		jeu.wave = v - 1
		niveau.actualiser(0.0)
		var actifs := 0
		for i in portes.size():
			var ouvert := plateau.routes[i].opens_at <= v
			var surface: ShaderMaterial = portes[i].get_node("Portail_01").material
			_verifier(surface.get_shader_parameter("ouvert") == ouvert, nom + "État avant la vague %d" % v)
			actifs += int(ouvert)
		_verifier(jeu.open_portals == actifs, nom + "Entrées actives")
		if numero == 26:
			_verifier(actifs == 2 + int(v >= 5), "Le portail du bas s’ouvre à la vague 5")
		if numero == 29:
			_verifier(actifs == 4, "Quatre portails dès le départ sur le Sceau")
		if numero == 30:
			_verifier(actifs == 2 + int(v >= 6) + int(v >= 11), "Renforts à la Dernière porte")
		var essai := Simulation.new(jeu.level, plateau, Luma.campaign())
		essai.wave = v - 1
		var departs: Array[int] = []
		essai.events.spawned.connect(func(mob: MobState):
			if not mob.summoned:
				departs.append(mob.route.portal))
		essai.launch()
		for tick in 160:
			essai.step(0.1)
			if departs.size() >= actifs:
				break
		_verifier(departs.slice(0, actifs) == range(actifs), nom + "Rotation à la vague %d" % v)
	if numero == 30:
		_reprendre(niveau.session)

func _reprendre(session: GameSession) -> void:
	var jeu := session.game
	jeu.launch()
	for i in 200:
		jeu.step(0.05)
		if jeu.mobs.size() >= 4:
			break
	var parent := jeu.mobs[1]
	var enfant := jeu.reinforce(Luma.campaign().species.pepin, parent.distance, parent)
	_verifier(parent.route.portal == 1 and enfant.route == parent.route, "Renfort issu de la deuxième entrée")
	var suite := Luma.new_session()
	suite.profile.wallet = GoldWallet.new(jeu.gold)
	var donnees := Snapshot.capture(session)
	if not Snapshot.resume(suite, jeu.level, jeu.board, donnees):
		_verifier(false, "Reprise du combat à quatre portails")
		return
	for i in 100:
		jeu.step(GameSession.STEP)
		suite.game.step(GameSession.STEP)
	_verifier(jeu.mobs.size() == suite.game.mobs.size(), "Même rotation après reprise")
	for i in mini(jeu.mobs.size(), suite.game.mobs.size()):
		var mob := jeu.mobs[i]
		var copie := suite.game.mobs[i]
		_verifier(mob.route == copie.route and mob.position.is_equal_approx(copie.position), "Même chemin après reprise")
	donnees.mobs[parent.id].portal = 4
	_verifier(not Snapshot.resume(suite, jeu.level, jeu.board, donnees), "Portail invalide refusé")
