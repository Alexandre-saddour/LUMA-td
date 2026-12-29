extends SceneTree
## Réouverture du jeu depuis le Jardin, en cours de campagne et de combat.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const OPALE := preload("res://scenes/niveau_02.tscn")
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0
var fichier := "user://reprise_%d_%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()]
var stockage := Preferences.new(fichier)

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _fin_vague(s: GameSession) -> void:
	for i in 1600:
		if s.game.state != "wave":
			return
		s.advance(0.1)
	_verifier(false, "Vague bloquée")

func _reouvrir() -> Node:
	current_scene.free()
	var jeu := JARDIN.instantiate()
	jeu._storage = stockage
	root.add_child(jeu)
	current_scene = jeu
	await process_frame
	await process_frame
	current_scene.set_process(false)
	return current_scene

func _ancien_jardin() -> void:
	var scene := JARDIN.instantiate()
	var niveau: LevelDefinition = scene.level
	var plateau: BoardLayout = scene.carte.layout()
	scene.free()
	var ancien := niveau.duplicate() as LevelDefinition
	ancien.waves = ancien.roster.make_waves(1, ancien.visitors, ancien.final_power, true)
	var s := Luma.new_session()
	s.start(ancien, plateau)
	s.game.wave = 6
	s.game.launch()
	s.game.step(0.5)
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(s.game.gold)
	_verifier(Snapshot.resume(copie, niveau, plateau, Snapshot.capture(s))
			and copie.game.wave == 7 and copie.game.waves.size() == 8
			and copie.game.current_wave.spawned == 1 and niveau.waves.size() == 6,
			"Reprise de la septième vague de l’ancien Jardin")

func _ancienne_campagne() -> void:
	for numero in [2, 5]:
		var niveau = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
		var s := Luma.new_session()
		s.start(niveau.level, niveau.carte.layout())
		niveau.free()
		var jeu := s.game
		jeu.build(1, "luciole")
		jeu.wave = 5 if numero == 2 else jeu.waves.size() - 1
		jeu.launch()
		jeu.step(0.4)
		# L’ancienne vague 9 d’Opale et la vague 12 du Croissant étaient sur une seule piste.
		var donnees := Snapshot.capture(s)
		var en_cours: Dictionary = donnees.waves[jeu.wave - 1]
		donnees.slots.resize(11 if numero == 2 else 13)
		donnees.version = 1
		donnees.wave = 9 if numero == 2 else 12
		donnees.waves.clear()
		for i in 12:
			donnees.waves.append({"income": 83, "city_income": 3})
		donnees.waves[donnees.wave - 1] = en_cours
		for mob in donnees.mobs.values():
			mob.erase("portal")
		var copie := Luma.new_session()
		copie.profile.wallet = GoldWallet.new(jeu.gold)
		if not Snapshot.resume(copie, jeu.level, jeu.board, donnees):
			_verifier(false, "Ancienne campagne à douze vagues")
			continue
		var reprise := copie.game
		_verifier(reprise.wave == (6 if numero == 2 else 15), "Formation retrouvée sur la nouvelle carte")
		_verifier(reprise.towers[1] != null and reprise.mobs[0].route == jeu.board.route, "Tour et ennemi en place")
		var gains := 0
		for vague in reprise.waves:
			gains += vague.income
		_verifier(gains == (donnees.wave - 1) * 83, "Bilan conservé après changement du nombre de vagues")
		if numero == 5:
			var vague := reprise.current_wave
			_verifier(vague._species.slice(vague._next).count(vague.boss) == 1, "Le boss à venir apparaît une fois")
			_verifier(vague._elapsed == vague._times[vague._next - 1], "Reprise à la dernière apparition")
			# Dans la dernière vague d’origine du Croissant, le Roi sortait en neuvième.
			en_cours._next = 9
			en_cours.resolved = 8
			var apres := Luma.new_session()
			apres.profile.wallet = GoldWallet.new(jeu.gold)
			if not Snapshot.resume(apres, jeu.level, jeu.board, donnees):
				_verifier(false, "Reprise après la défaite du Roi")
				continue
			vague = apres.game.current_wave
			_verifier(vague.boss not in vague._species.slice(vague._next), "Le Roi éliminé ne réapparaît pas")
			_verifier(vague.resolved + apres.game.mobs.size() == vague._next, "Décompte après le Roi")

func _anciennes_voies() -> void:
	var niveau := preload("res://scenes/niveau_07.tscn").instantiate()
	var session := Luma.new_session()
	session.start(niveau.level, niveau.carte.layout())
	niveau.free()
	var jeu := session.game
	jeu.wave = 3
	jeu.launch()
	for i in 600:
		if jeu.mobs.size() >= 2:
			break
		jeu.step(GameSession.STEP)
	if jeu.mobs.size() < 2:
		_verifier(false, "Départs depuis les deux portails du bois")
		return
	var donnees := Snapshot.capture(session)
	donnees.slots.resize(9)
	donnees.version = 2
	var second: Dictionary = donnees.mobs[jeu.mobs[1].id]
	second.distance = 6957.91 * 0.6
	donnees.waves[3]._elapsed = 60.0
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.gold)
	if not Snapshot.resume(copie, jeu.level, jeu.board, donnees):
		_verifier(false, "Reprise des anciennes pistes du bois")
		return
	var mob := copie.game.mobs[1]
	var voie := jeu.board.routes[1]
	_verifier(mob.route == voie and mob.position.is_equal_approx(voie.sample(voie.length * 0.6).origin),
			"Même progression sur la deuxième voie redessinée")
	copie.game.step(GameSession.STEP)
	_verifier(copie.game.current_wave._next == 2, "La reprise ne provoque pas de départs en retard")

func _ancien_trace(numero: int, nombre: int, longueur: float) -> void:
	var niveau = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
	var session := Luma.new_session()
	# La sauvegarde v3 précède les nouvelles escortes. Le premier départ
	# et l'espèce en piste doivent provenir du calendrier historique.
	var actuel: LevelDefinition = niveau.level
	var ancien := actuel.duplicate() as LevelDefinition
	ancien.waves = ancien.roster.make_waves(numero, ancien.visitors, ancien.final_power, false, true)
	session.start(ancien, niveau.carte.layout())
	niveau.free()
	var jeu := session.game
	jeu.build(nombre - 1, "luciole")
	var portail := jeu.board.routes.size() - 1
	jeu.wave = jeu.board.routes[portail].opens_at - 1
	jeu.launch()
	jeu.step(0.4)
	var donnees := Snapshot.capture(session)
	donnees.version = 3
	donnees.erase("layout")
	donnees.slots.resize(nombre)
	var ennemi: Dictionary = donnees.mobs[jeu.mobs[0].id]
	ennemi.portal = portail
	ennemi.distance = longueur * 0.4
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.gold)
	if not Snapshot.resume(copie, actuel, jeu.board, donnees):
		_verifier(false, "Reprise de la carte %d à %d socles" % [numero, nombre])
		return
	var reprise := copie.game
	var total := jeu.board.slots.size()
	_verifier(reprise.towers.size() == total and reprise.towers.count(null) == total - 1 and reprise.towers[nombre - 1] != null,
			"Tour conservée et nouveaux socles libres depuis le tracé à %d socles" % nombre)
	var voie := reprise.board.routes[portail]
	_verifier(reprise.mobs[0].route == voie and is_equal_approx(reprise.mobs[0].distance, voie.length * 0.4),
			"Même progression sur le dernier parcours de la carte %d" % numero)
	_verifier(reprise.current_wave._elapsed == jeu.current_wave._elapsed, "Horloge de la vague conservée")
	donnees.slots.resize(nombre + 1)
	_verifier(not Snapshot.resume(copie, actuel, jeu.board, donnees), "Nombre de socles inconnu refusé")

func _succes_sniper() -> void:
	var profil := Preferences.new(fichier + ".sniper")
	var scene := JARDIN.instantiate()
	scene._storage = profil
	var s: GameSession = scene.session
	s.profile.wallet = GoldWallet.new(5000)
	s.city.unlock_all()
	s.skip_story = true
	s.sound = false
	root.add_child(scene)
	scene.set_process(false)
	var jeu := s.game
	_verifier(jeu.build(1, "sniper"), "Construction du Sniper")
	for i in 2:
		_verifier(jeu.improve(1), "Amélioration du Sniper")
	_verifier(jeu.improve(1, TowerRank.HEADHUNTER), "Spécialisation Tableau de chasse")
	# Reconstituer l'ancien fichier écrit entre les signaux scored et killed.
	var ancien := {}
	var capturer := func(id: String):
		if id == "chasseur_tetes":
			ancien.merge(Snapshot.capture(s))
	s.achievements.unlocked.connect(capturer)
	for i in 2:
		s.launch()
		for j in 1600:
			scene._process(0.1)
			if jeu.state != "wave" or not ancien.is_empty():
				break
		if not ancien.is_empty():
			break
	s.achievements.unlocked.disconnect(capturer)
	if ancien.is_empty() or jeu.state != "wave":
		_verifier(false, "Cinquantième élimination pendant une vague")
	else:
		var sauvegarde := profil.active_run()
		var copie := Luma.new_session()
		profil.read(copie, jeu.level.id)
		_verifier(copie.achievements.is_unlocked("chasseur_tetes") and copie.wallet.balance == jeu.gold
			and copie.achievements.counters.kills == jeu.defeated, "Le succès, le butin et l’élimination sont sauvegardés ensemble")
		_verifier(sauvegarde.data.waves[jeu.wave - 1].resolved == jeu.current_wave.resolved,
			"La sauvegarde du succès compte la dernière élimination")
		# L'ancienne version pouvait sauvegarder à nouveau après avoir retiré
		# le dernier ennemi, avec le compteur resté à 29 sur 30.
		var bloquee := ancien.duplicate(true)
		var vague: Dictionary = bloquee.waves[jeu.wave - 1]
		vague._next = jeu.current_wave._species.size()
		vague.resolved = jeu.current_wave.size - 1
		bloquee.active_mobs.clear()
		for donnees in [sauvegarde.data, ancien, bloquee]:
			var relu := Luma.new_session()
			profil.read(relu, jeu.level.id)
			if not Snapshot.resume(relu, jeu.level, jeu.board, donnees):
				_verifier(false, "Reprise du succès du Sniper")
				continue
			_verifier(relu.game.gold == jeu.gold, "La reprise ne verse pas de butin supplémentaire")
			relu.back()
			_fin_vague(relu)
			_verifier(relu.game.state == "ready" and relu.game.current_wave.resolved == relu.game.current_wave.size,
				"La vague du Sniper se termine après reprise, y compris avec l’ancien fichier")
	scene.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profil._path))

## Fichier produit avant l’encapsulation des états, avec les identifiants Godot.
## La lecture seule évite que le code testé régénère sa propre référence.
func _opale_v4() -> void:
	var archive := Preferences.new("res://tests/fixtures/opale_v4.cfg")
	var s := Luma.new_session()
	var scene := OPALE.instantiate()
	var niveau: LevelDefinition = scene.level
	var plateau: BoardLayout = scene.carte.layout()
	scene.free()
	archive.read(s, niveau.id)
	if not archive.resume(s, niveau, plateau, archive.active_run()):
		_verifier(false, "Lecture du fichier de référence d’Opale")
		return
	var jeu := s.game
	_verifier(jeu.gold == 1792 and jeu.towers[8] == null and jeu.projectiles.size() == 1
		and jeu.projectiles[0].target.id == 1, "Tour vendue pendant le vol de son projectile")
	var etat := Snapshot.capture(s)
	var relu := Luma.new_session()
	archive.read(relu, niveau.id)
	_verifier(Snapshot.resume(relu, niveau, plateau, etat), "Seconde lecture au format courant")
	if not relu.game:
		return
	var source := relu.game.projectiles[0].source
	_verifier(relu.game.build(8, "luciole") and source.build_id != relu.game.towers[8].build_id,
		"La reconstruction sur le même socle reçoit un identifiant distinct")
	s.back()
	_fin_vague(s)
	_verifier(jeu.state == "ready" and jeu.gold == 1883 and jeu.life == 12 and jeu.defeated == 21,
		"Opale conserve le résultat obtenu avant la refonte")
	var invalide := etat.duplicate(true)
	invalide.shop.last_build_id = 0
	_verifier(not Snapshot.resume(s, niveau, plateau, invalide) and s.game == jeu, "Identifiants de construction incohérents")
	invalide = etat.duplicate(true)
	invalide.waves[0]._next = "illisible"
	_verifier(not Snapshot.resume(s, niveau, plateau, invalide) and s.game == jeu and jeu.gold == 1883,
		"Un état invalide ne modifie pas la partie")

func _nouvelles_rencontres() -> void:
	for id in ["pogo", "bouchon", "duvet"]:
		var numero: int = {"pogo": 3, "bouchon": 6, "duvet": 16}[id]
		var scene = load("res://scenes/niveau_%02d.tscn" % numero).instantiate()
		var niveau: LevelDefinition = scene.level
		var plateau: BoardLayout = scene.carte.layout()
		scene.free()
		var s := Luma.new_session()
		s.skip_story = true
		s.start(niveau, plateau)
		var jeu := s.game
		jeu.wave = 0 if id == "pogo" else 1
		jeu.launch()
		for i in (300 if id == "duvet" else 60):
			jeu.step(GameSession.STEP)
		var mob := jeu.mobs[0]
		_verifier(mob.species.id == id and s.city.research.discovered(id), "Rencontre inscrite au laboratoire • " + id)
		jeu._combat.hit(mob, 1)
		for i in 12:
			jeu.step(GameSession.STEP)
		var suite := Luma.new_session()
		suite.skip_story = true
		suite.profile.wallet = GoldWallet.new(jeu.gold)
		if not Snapshot.resume(suite, niveau, plateau, Snapshot.capture(s)):
			_verifier(false, "Reprise de la rencontre • " + id)
			continue
		var copie := suite.game.mobs[0]
		_verifier(copie.species == mob.species and copie.capture_state() == mob.capture_state(), "État du pouvoir restauré • " + id)
		for i in 240:
			jeu.step(GameSession.STEP)
			suite.game.step(GameSession.STEP)
		_verifier(copie.capture_state() == mob.capture_state() and suite.game.current_wave.spawned == jeu.current_wave.spawned,
				"Même trajectoire et mêmes départs après la reprise • " + id)

func _jouer() -> void:
	_nouvelles_rencontres()
	_opale_v4()
	_succes_sniper()
	_ancien_jardin()
	_ancienne_campagne()
	_anciennes_voies()
	_ancien_trace(1, 9, 3188.7947)
	_ancien_trace(7, 9, 3232.2008)
	_ancien_trace(26, 15, 2158.7356)
	_ancien_trace(26, 30, 4386.8223)
	_ancien_trace(30, 17, 1467.5407)
	var jeu := OPALE.instantiate()
	jeu._storage = stockage
	var s: GameSession = jeu.session
	s.profile.wallet = GoldWallet.new(2000)
	s.sound = false
	s.profile.city = preload("res://tests/balance.gd").ville_equipee()
	root.add_child(jeu)
	current_scene = jeu
	jeu.set_process(false)
	var initial := s.wallet.balance
	s.menu("city")
	_verifier(s.build_in_city("port-1"), "Réparation pendant la tentative")
	s.menu("factory")
	_verifier(s.upgrade_model("luciole", "range"), "Amélioration à l’usine")
	s.back()
	s.back()
	_verifier(s.game.build(6, "luciole") and s.game.improve(6) and s.game.build(8, "comete"), "Construction et amélioration des tours")
	s.launch()
	_fin_vague(s)
	_verifier(s.game.state == "ready" and s.game.wave == 1, "Première vague terminée")
	var or_avant := s.game.gold
	var vie_avant := s.game.life
	var depense := s.game.towers[6].paid
	jeu = await _reouvrir()
	s = jeu.session
	_verifier(jeu.level.number == 2 and s.game.state == "ready" and s.game.wave == 1, "Retour à Opale, vague 2 prête à lancer")
	_verifier(s.game.gold == or_avant and s.game.life == vie_avant and "port-1" in s.city.built and s.city.upgrade_level("luciole", "range") == 1, "Or, cœurs, ville et usine conservés")
	_verifier(s.game.towers[6] != null and s.game.towers[6].level == 1 and s.game.towers[6].paid == depense, "Tour améliorée et coût payés conservés")
	if erreurs:
		_terminer()
		return
	s.launch()
	# Interrompre la vague après un tir de Comète, avec un projectile en vol.
	for i in 7200:
		s.advance(GameSession.STEP)
		if not s.game.projectiles.is_empty():
			break
	_verifier(s.game.state == "wave" and not s.game.projectiles.is_empty(), "Projectile en vol")
	if erreurs:
		_terminer()
		return
	# Retirer la tour en vol : son projectile doit encore produire son impact.
	_verifier(not s.game.sell(8) and s.game._shop.sell(8, true), "Retrait de Comète pendant le tir")
	s.game.projectiles[0].target.slow_down(0.35, s.game.time + 1.5)
	s.menu("pause")
	var reference := s.game
	var vague := s.game.current_wave
	or_avant = reference.gold
	vie_avant = reference.life
	jeu = await _reouvrir()
	s = jeu.session
	_verifier(s.game.state == "wave" and s.game.wave == 2 and s.modal == "pause", "Reprise de la vague en pause")
	_verifier(s.game.gold == or_avant and s.game.life == vie_avant and s.game.current_wave.resolved == vague.resolved, "Solde et éliminations sans doublon")
	_verifier(s.game.towers[8] == null and s.game.projectiles.size() == reference.projectiles.size(), "Tour vendue et projectile conservé")
	if erreurs:
		_terminer()
		return
	_verifier(s.game.projectiles[0].source.definition.id == "comete" and s.game.projectiles[0].target.id == reference.projectiles[0].target.id, "Source et cible du projectile reconstituées")
	_verifier(s.game.projectiles[0].target._slows == reference.projectiles[0].target._slows, "Ralentissements conservés")
	s.menu("")
	# Faire évoluer les deux simulations jusqu’à la fin et comparer leurs résultats.
	for i in 7200:
		if s.game.state != "wave" and reference.state != "wave":
			break
		s.game.step(GameSession.STEP)
		reference.step(GameSession.STEP)
	_verifier(s.game.state == reference.state and s.game.life == reference.life and s.game.gold == reference.gold and s.game.defeated == reference.defeated, "Le combat repris produit les mêmes résultats")
	# La défaite conserve le véritable point de départ, même après deux réouvertures.
	if s.game.state == "ready":
		s.game.life = 1
		s.game.sell(6)
		s.launch()
		_fin_vague(s)
		_verifier(s.game.state == "lost" and s.game.gold == initial and "port-1" not in s.city.built and s.city.upgrade_level("luciole", "range") == 0, "Point de départ d’origine restauré")
	jeu = await _reouvrir()
	s = jeu.session
	_verifier(s.game.wave == 0 and s.game.state == "ready" and s.game.gold == initial, "Retour à la même carte après défaite")
	_verifier(s.game.build(6, "luciole"), "Placement après défaite")
	jeu.recommencer()
	_verifier(stockage.active_run().data.wave == 0 and stockage.active_run().data.slots.count(0) == s.game.towers.size(), "Relance volontaire enregistrée")
	s.menu("pause")
	s.menu("new_game")
	jeu._nouvelle_partie()
	await process_frame
	await process_frame
	current_scene.set_process(false)
	s = current_scene.session
	_verifier(current_scene.level.number == 1 and s.game.wave == 0 and s.game.gold == 0 and s.city.built.is_empty() and stockage.records().is_empty(), "Nouvelle partie efface la tentative enregistrée")
	_terminer()

func _terminer() -> void:
	if current_scene:
		current_scene.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(fichier))
	print("Reprise de partie • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
