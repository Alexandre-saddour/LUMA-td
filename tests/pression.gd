extends SceneTree
## Contrats de la campagne, sans donner de ressources à un joueur.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
var erreurs := 0

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	var connus := {}
	var total := 0
	var foule := 0
	var signatures := []
	var cartes := {}
	for fichier in ResourceLoader.list_directory(Luma.LEVELS):
		if fichier.ends_with(".tres"):
			var niveau := load(Luma.LEVELS.path_join(fichier)) as LevelDefinition
			cartes[niveau.number] = niveau
	for n in range(1,31):
		var niveau: LevelDefinition = cartes[n]
		var livre := Bestiary.new(niveau)
		var biome := floori((n - 1) / 5.0)
		_verifier(niveau.validation_error().is_empty(), "Ressources valides • %d" % n)
		_verifier(livre.gold == BiomeRoster.GOLD[n-1], "Budget respecté malgré les escortes • %d" % n)
		_rencontres(niveau, connus, biome)
		if n in BiomeRoster.VisitorWaves.PLANS:
			_formations(niveau, signatures)
		total += niveau.waves.size()
		foule += livre.total
	_verifier(total == 328 and foule == 23868, "Effectif des six biomes")
	_verifier(signatures.size() == 23, "Un rythme propre à chaque carte à partir de la huitième")
	_pv_finaux(cartes)
	for n in [7, 10, 16, 28, 30]:
		_reprise_formations(n)
	_reprise()
	_relais()
	_ronde()
	_reprise_finale(4, {
		"Socle_03": Vector2(2014.563, 1361.651),
		"Socle_04": Vector2(2645.631, 1361.651),
	})
	_reprise_finale(6, {
		"Socle_02": Vector2(3184.035, 968.958),
		"Socle_14": Vector2(1904.656, 827.051),
		"Socle_17": Vector2(1631.929, 1026.608),
	})
	print("Pression • %d vagues • %d ennemis • %d erreur(s)" % [total, foule, erreurs])
	quit(int(erreurs > 0))

func _pv_finaux(cartes: Dictionary) -> void:
	# La formation finale est aussi jouée en vague 8 ou 12, sans bonus.
	for n in [6, 13]:
		var courte: LevelDefinition = cartes[n]
		_verifier(is_equal_approx(courte.waves.back().power, courte.final_power), "PV de la finale courte • %d" % n)
	for n in range(5, 31, 5):
		var niveau: LevelDefinition = cartes[n]
		for i in range(11, 15):
			var v := niveau.waves[i]
			var puissance: float = niveau.final_power * BiomeRoster.PRESSURE[i]
			if n == 10:
				puissance *= 1.0 + .11 * (i - 8)
			var attendu := puissance * (1.0 if i == 11 else 1.10)
			_verifier(is_equal_approx(v.power, attendu), "Bonus unique dès la vague 13 • %d V%d" % [n, i + 1])
			for g in v.groups:
				var espece := g.species
				var pv := espece.hp if espece.boss else roundi(espece.hp * attendu)
				_verifier(espece.health_at(v.power) == pv, "PV des créatures et du boss • " + espece.id)

func _formations(niveau: LevelDefinition, signatures: Array) -> void:
	var n := niveau.number
	var plans: Dictionary = BiomeRoster.VisitorWaves.PLANS[n]
	var precedente := niveau.roster.make_waves(n, niveau.visitors, niveau.final_power, false, true)
	var signature := []
	var formes := {}
	var invites := {}
	for i in niveau.waves.size():
		var definition := niveau.waves[i]
		var avant := WaveRun.new(precedente[i])
		var apres := WaveRun.new(definition)
		var plan: Array = plans.get(i + 1, [])
		signature.append(plan[0] if plan else -1)
		if plan:
			formes[plan[0]] = true
			_verifier(i >= 2 and apres.scheduled == avant.scheduled + plan[3],
					"Effectif ajouté après les découvertes • %d V%d" % [n, i + 1])
			for j in [1, 2]:
				var espece: Species = Luma.campaign().species[plan[j]]
				_verifier(espece in niveau.visitors and apres._species.count(espece) > avant._species.count(espece),
						"Invité de la formation • %d V%d • %s" % [n, i + 1, espece.id])
		else:
			_verifier(apres._species == avant._species and apres._times == avant._times, "Défilé conservé • %d V%d" % [n, i+1])
		if avant.boss:
			var voies := 3 if n <= 15 else 4
			_verifier(avant.boss_index % voies == apres.boss_index % voies, "Portail du boss • %d" % n)
		for g in definition.groups:
			if g.species in niveau.visitors:
				invites[g.species] = true
	_verifier(invites.size() == niveau.visitors.size(), "Chaque visiteur annoncé participe • %d" % n)
	_verifier(formes.size() >= 3 and signature not in signatures, "Alternance des groupes • %d" % n)
	signatures.append(signature)

# Reprise au milieu du flux, puis seconde sauvegarde de la même carte.
# Les anciens et nouveaux défilés doivent rester indépendants.
func _reprise_formations(n: int) -> void:
	var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
	var niveau: LevelDefinition = scene.level
	var carte: BoardLayout = scene.carte.layout()
	scene.free()
	var actuelle := niveau.waves
	for ancienne in [true, false]:
		var original := niveau
		if ancienne:
			original = niveau.duplicate()
			original.waves = niveau.roster.make_waves(n, niveau.visitors, niveau.final_power, false, true)
		var session := Luma.new_session()
		session.start(original, carte)
		var jeu := session.game
		jeu.wave = jeu.waves.size() - 1
		jeu.launch()
		var active := jeu.current_wave
		jeu.step(active._times[6])
		var data := Snapshot.capture(session)
		if ancienne:
			data.version = 7
		for fois in 2:
			var suite := Luma.new_session()
			suite.profile.wallet = GoldWallet.new(jeu.gold)
			if not Snapshot.resume(suite, niveau, carte, data):
				_verifier(false, "Reprise du calendrier • %d" % n)
				return
			var vague := suite.game.current_wave
			_verifier(vague._species == active._species and vague._times == active._times
					and vague.spawned == active.spawned and vague._elapsed == active._elapsed
					and suite.game.mobs.size() == jeu.mobs.size(), "Calendrier et créatures • %d" % n)
			for i in jeu.waves.size():
				_verifier(suite.game.waves[i].definition.reward == jeu.waves[i].definition.reward,
						"Prime conservée à la reprise • %d V%d" % [n, i+1])
			data = Snapshot.capture(suite)
		_verifier(niveau.waves == actuelle, "Ressource de campagne intacte • %d" % n)

func _rencontres(niveau: LevelDefinition, connus: Dictionary, biome: int) -> void:
	var n := niveau.number
	var origines := {}
	var composes := 0
	var divers := 0
	var boss := 0
	for espece in niveau.discoveries:
		_verifier(espece not in connus, "Première rencontre unique • " + espece.id)
		connus[espece] = biome
	if niveau.discoveries.size() == 2:
		var seconde := niveau.discoveries[1]
		_verifier(niveau.waves[0].groups.size() == 1 and niveau.waves[1].groups[0].species == seconde
				and niveau.waves[1].hint == seconde.guide, "Seconde découverte en vague 2 • %d" % n)
	if n % 5:
		_verifier(niveau.waves.front().groups.front().species == niveau.discovery, "Découverte • %d" % n)
	for i in niveau.waves.size():
		var w := niveau.waves[i]
		var especes := {}
		_verifier(w.reward >= BiomeRoster.MIN_REWARD, "Prime positive • %d" % n)
		for g in w.groups:
			_verifier(g.species in connus, "Aucune découverte anticipée • %d" % n)
			origines[connus.get(g.species)] = true
			especes[g.species] = true
			if g.species.boss:
				_verifier(i == niveau.waves.size()-1, "Boss à la fin • %d" % n)
				boss += g.count
		composes += int(especes.size() >= 3)
		divers += int(especes.size() >= 4)
		var run := WaveRun.new(w)
		for j in range(1,run.scheduled):
			_verifier(run._times[j] > run._times[j-1], "Départs distincts • %d" % n)
		_verifier(is_equal_approx(run._times[-1]-run._times[0],w.spawn_span), "Temps du défilé")
	_verifier(boss == int(n%5 == 0) and origines.size() == biome+1, "Origines et boss • %d" % n)
	_verifier(biome == 0 or composes >= niveau.waves.size()-3, "Trois espèces • %d" % n)
	_verifier(biome < 3 or divers >= niveau.waves.size()-3, "Quatre espèces • %d" % n)

func _relais() -> void:
	for n in BiomeRoster.RELAYS:
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		var carte: BoardLayout = scene.carte.layout()
		var niveau: LevelDefinition = scene.level
		scene.free()
		for i in range(niveau.waves.size() - 2, niveau.waves.size()):
			var s := Luma.new_session()
			s.start(niveau, carte)
			s.game.wave = i
			s.game.launch()
			var active := s.game.current_wave
			s.game.step(active._times[5])
			var data := Snapshot.capture(s)
			var prochaine := active.next_species
			for ancienne in [false, true]:
				if ancienne:
					# Le prochain départ du calendrier resserré est déjà dépassé.
					data.waves[i]._elapsed = active._times[10]
				var suite := Luma.new_session()
				suite.profile.wallet = GoldWallet.new(s.game.gold)
				if not Snapshot.resume(suite, niveau, carte, data):
					_verifier(false, "Reprise du relais • %d" % n)
					continue
				var reprise := suite.game.current_wave
				_verifier(reprise.spawned == active.spawned and reprise.next_species == prochaine
						and reprise._elapsed == active._elapsed, "Départ et horloge du relais • %d" % n)
				suite.game.step(GameSession.STEP)
				_verifier(reprise.spawned == active.spawned, "Aucune rafale à la reprise • %d" % n)

func _ronde() -> void:
	var scene := preload("res://scenes/niveau_06.tscn").instantiate()
	var carte: BoardLayout = scene.carte.layout()
	var niveau: LevelDefinition = scene.level
	scene.free()
	var session := Luma.new_session()
	session.start(niveau, carte)
	var jeu := session.game
	jeu.wave = jeu.waves.size() - 1
	jeu.launch()
	var finale := jeu.current_wave
	_verifier(finale.scheduled == 93 and finale.definition.spawn_span == 72.0 and finale.definition.power == 36.0
			and finale.definition.haste_percent == 115, "La ronde éclair retrouve sa durée et sa puissance")
	_verifier(finale.next_species.id == "pom" and finale._species[18].id == "meduse" and finale._species[45].id == "pom"
			and finale._species[57].id == "meduse" and finale._species[75].id == "filou", "Les Filous terminent la ronde")
	var actuelle := Snapshot.capture(session)
	# Sauvegarde de la variante temporaire, avec un Filou déjà sur la piste.
	finale._species[0] = jeu.species_by_id.filou
	jeu.step(finale._times[0])
	_verifier(finale.spawned == 1 and jeu.mobs.size() == 1 and jeu.mobs[0].species.id == "filou",
			"Un seul Filou avant la sauvegarde de la variante temporaire")
	var ancienne := Snapshot.capture(session)
	ancienne.version = 7
	ancienne.erase("previous_round")
	ancienne.waves.back()._elapsed = 14.0
	for i in 2:
		var suite := Luma.new_session()
		suite.profile.wallet = GoldWallet.new(jeu.gold)
		if not Snapshot.resume(suite, niveau, carte, ancienne):
			_verifier(false, "Reprise de l’ancienne ronde")
			return
		var vague := suite.game.current_wave
		_verifier(vague.spawned == 1 and suite.game.mobs.size() == 1 and suite.game.mobs[0].species.id == "filou"
				and vague.next_species.id == "filou" and vague._species[18].id == "meduse"
				and vague._species[63].id == "pom", "Reprise de la variante sans doublons")
		suite.game.step(GameSession.STEP)
		_verifier(vague.spawned == 1, "Aucune rafale après la reprise de la ronde")
		ancienne = Snapshot.capture(suite)
	var relue := Luma.new_session()
	relue.profile.wallet = GoldWallet.new(jeu.gold)
	_verifier(Snapshot.resume(relue, niveau, carte, actuelle) and relue.game.current_wave.next_species.id == "pom",
			"Une partie récente conserve la ronde d’origine")
	actuelle.version = 6
	actuelle.erase("previous_round")
	relue = Luma.new_session()
	relue.profile.wallet = GoldWallet.new(jeu.gold)
	_verifier(Snapshot.resume(relue, niveau, carte, actuelle) and relue.game.current_wave.next_species.id == "pom",
			"La version 6 conserve la ronde d’origine")

func _reprise() -> void:
	var scene := preload("res://scenes/niveau_07.tscn").instantiate()
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(700)
	s.start(scene.level, scene.carte.layout())
	scene.free()
	var g := s.game
	g.wave = 4
	g.launch()
	g.step(4.0)
	var data := Snapshot.capture(s)
	data.version = 4
	# La troisième vague avait moins de départs, la cinquième une autre cadence.
	data.waves[2]._next = 36
	data.waves[2].resolved = 36
	data.waves[2].income = 180
	data.waves[4]._elapsed = 50.0
	var suite := Luma.new_session()
	suite.profile.wallet = GoldWallet.new(700)
	if not Snapshot.resume(suite,g.level,g.board,data):
		_verifier(false,"Reprise de la version 4")
		return
	var passe := suite.game.waves[2]
	var active := suite.game.current_wave
	_verifier(passe.resolved == passe.size and passe.income == 180, "Ancienne vague soldée sans nouvel or")
	_verifier(active.spawned == g.current_wave.spawned and active._elapsed == active._times[active.spawned-1],
			"Rotation conservée sans déferlement à la reprise")
	_verifier(suite.game.gold == 700 and suite.game.mobs.size() == g.mobs.size(),"Solde et créatures présents")

# En version 5, mêmes identifiants mais anciens socles et finale plus lente.
func _reprise_finale(n: int, anciens: Dictionary) -> void:
	var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
	var avant: BoardLayout = scene.carte.layout()
	var apres: BoardLayout = scene.carte.layout()
	var niveau: LevelDefinition = scene.level
	scene.free()
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(1000)
	for id in anciens:
		var j := avant.slot_ids.find(id)
		_verifier(j >= 0 and avant.slots[j] != anciens[id], "Socle stable et déplacé • " + id)
		avant.slots[j] = anciens[id]
	s.start(niveau, avant)
	var jeu := s.game
	for id in anciens:
		_verifier(jeu.build(avant.slot_ids.find(id),"luciole"), "Pose avant reprise • " + id)
	jeu.wave = jeu.waves.size() - 1
	jeu.launch()
	jeu.step(4.0)
	var data := Snapshot.capture(s)
	data.version = 5
	data.waves.back()._elapsed = 14.0
	var suite := Luma.new_session()
	suite.profile.wallet = GoldWallet.new(jeu.gold)
	if not Snapshot.resume(suite,niveau,apres,data):
		_verifier(false, "Reprise de la finale • %d" % n)
		return
	var g := suite.game
	for id in anciens:
		var j := apres.slot_ids.find(id)
		_verifier(g.towers[j] and g.towers[j].position == apres.slots[j], "Tour au nouveau socle • " + id)
	var vague := g.current_wave
	_verifier(g.gold == jeu.gold and g.tower_spending == jeu.tower_spending, "Solde intact • %d" % n)
	_verifier(vague.spawned == jeu.current_wave.spawned and vague._elapsed == vague._times[vague.spawned-1],
		"Prochain départ recalé • %d" % n)
	g.step(GameSession.STEP)
	_verifier(vague.spawned == jeu.current_wave.spawned, "Aucune rafale à la reprise • %d" % n)
