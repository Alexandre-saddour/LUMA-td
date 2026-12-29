extends SceneTree
## Vérifie les événements, les voix disponibles et les pauses sans sortie audio physique.

const JARDIN := preload("res://scenes/niveau_01.tscn")
const OPALE := preload("res://scenes/niveau_02.tscn")
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _ouvrir(scene: PackedScene):
	var jeu := scene.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.profile.prologue = "complete"
	s.skip_story = true
	s.profile.wallet = GoldWallet.new(20000)
	s.city.unlock_all()
	s.music = true
	root.add_child(jeu)
	jeu.set_process(false)
	return jeu

func _plateau(jeu) -> void:
	var s: GameSession = jeu.session
	var g := s.game
	var audio = jeu.audio
	var mix = audio._combat
	_verifier(audio._score.playing, "Musique sur le plateau")
	jeu.controls._action("speed")
	jeu.controls._action("zoom_in")
	_verifier(audio._last.has("speed") and audio._last.has("zoom"), "Commandes en jeu")
	jeu.controls._action("overview")
	for i in g.catalog.size():
		_verifier(g.build(i, g.catalog[i].id), "Pose de " + g.catalog[i].id)
	for montage in ["build", "build_splash", "build_pulse"]:
		_verifier(audio._last.has(montage), "Montage par famille • " + montage)
	s.select_slot(0)
	for i in 3:
		s.improve()
	_verifier(s.modal == "specialization", "Choix au dernier rang")
	s.specialize(0)
	_verifier(audio._effects.max_rank.playing and s.modal.is_empty(), "Le dernier rang reste audible au retour")
	var avis: AchievementToast = jeu.hud.achievement_toast
	for tier in ["bronze", "argent", "or"]:
		avis.clear()
		for id in Achievements.CATALOG:
			if s.achievements.entry(id).tier == tier:
				avis._on_unlocked(id)
				break
		avis.advance(.05)
		_verifier(not audio._last.has(tier), "Silence avant le bandeau • " + tier)
		for i in 38:
			avis.advance(.05)
		_verifier(audio._last.has(tier), "Médaille du bandeau • " + tier)
	s.launch()
	var mob := g.reinforce(Luma.campaign().species.pom, 10.0)
	_verifier(audio._effects.launch.playing, "Appel de la vague")
	var clips := []
	for i in g.catalog.size():
		mix.reset()
		var tour := g.towers[i]
		var id := tour.definition.id
		g.events.fired.emit(tour, mob)
		var son: AudioStreamPlayer2D = mix._voices[(mix._cursor - 1) % mix.VOICES]
		_verifier(son.stream == mix.SHOTS[id] and son.stream not in clips, "Timbre propre • " + id)
		clips.append(son.stream)
		_verifier((son.position.x - 960) * (jeu.carte.to_global(tour.position).x - 960) >= 0, "Côté du tir • " + id)
		if id in ["comete", "artillerie"]:
			_verifier("impact" not in mix._next, "Aucune explosion avant l’arrivée")
			g.events.exploded.emit(Projectile.new(tour, mob, .5))
			var impact: AudioStreamPlayer2D = mix._voices[(mix._cursor - 1) % mix.VOICES]
			_verifier(impact.stream == mix.EFFECTS["impact_" + id], "Explosion • " + id)
	mix.reset()
	for i in 90:
		g.events.fired.emit(g.towers[i % g.catalog.size()], mob)
	_verifier(mix._next.size() == mix.SALVO, "Un nombre borné de tirs simultanés")
	g.events.robbed.emit(mob)
	g.events.leaked.emit(mob)
	g.events.charged.emit(mob)
	g.reinforce(Luma.campaign().species.roi, 0)
	for alerte in ["boss", "leak", "charge", "robbed"]:
		_verifier(audio._effects[alerte].playing, "Alerte audible pendant une salve • " + alerte)
	s.menu("pause")
	_verifier(audio._score.stream_paused and not mix.is_processing() and not audio._effects.boss.playing, "Pause")
	_verifier(mix._voices.all(func(v): return not v.playing), "Arrêt du plateau")
	s.back()
	_verifier(audio._score.playing and not audio._score.stream_paused and mix.is_processing(), "Reprise")
	s.toggle_music()
	_verifier(not audio._score.playing and mix.is_processing(), "Effets seuls")
	s.toggle_sound()
	g.events.fired.emit(g.towers[0], mob)
	_verifier(mix._next.is_empty(), "Aucun tir en mode silencieux")
	s.set_music_volume(0.40)
	_verifier(audio._score.playing and not mix.is_processing()
		and is_equal_approx(audio._score.volume_db, audio.level_to_db(0.40)), "Musique seule avec sons coupés")
	s.set_sound_volume(0.50)
	_verifier(mix.is_processing() and audio._score.playing
		and is_equal_approx(mix._volume_db, audio.level_to_db(0.50))
		and is_equal_approx(audio._score.volume_db, audio.level_to_db(0.40)), "Volumes séparés sons et musique")
	s.toggle_audio()
	_verifier(not audio._score.playing and not mix.is_processing(), "Coupure globale M arrête sons et musique")
	s.toggle_audio()
	_verifier(audio._score.playing and mix.is_processing()
		and is_equal_approx(s.sound_volume, 0.50) and is_equal_approx(s.music_volume, 0.40), "Réactivation globale restaure les deux volumes")
	s.run_in_background = true
	jeu._on_focus_exited()
	_verifier(audio._score.playing and not audio._score.stream_paused and mix.is_processing(), "Audio maintenu en arrière-plan par défaut")
	jeu._on_focus_entered()
	s.toggle_mute_in_background()
	jeu._on_focus_exited()
	g.events.fired.emit(g.towers[0], mob)
	_verifier(audio._score.stream_paused and not mix.is_processing() and mix._next.is_empty(), "Sons et musique coupés en arrière-plan")
	jeu._on_focus_entered()
	_verifier(audio._score.playing and not audio._score.stream_paused and mix.is_processing()
		and is_equal_approx(s.sound_volume, 0.50) and is_equal_approx(s.music_volume, 0.40), "Audio repris au retour sur la fenêtre avec volumes intacts")
	s.toggle_mute_in_background()
	s.run_in_background = false
	s.set_sound_volume(1.0)
	g.life = 1
	g._arrive(mob)
	_verifier(audio._effects.lose.playing and not audio._effects.leak.playing
		and audio._score.stream_paused and not audio._effects.win.playing, "Défaite seule sur le bilan")
	jeu._relancer_niveau()
	_verifier(not audio._effects.lose.playing and s.modal.is_empty()
		and audio._score.playing and not audio._score.stream_paused, "Reprise de la musique sans son résiduel")

func _victoire(jeu) -> void:
	var s: GameSession = jeu.session
	var audio = jeu.audio
	var menus = jeu.hud.get_node("Menus")
	# Sans carte suivante, quitter la ville revient au bilan de cette partie.
	s.configure_destinations(s.game.level.number, [s.game.level.number])
	s.auto_victory = true
	s.game.life -= 1
	s.launch()
	jeu.actualiser(0.)
	for i in 6:
		menus._process(.04)
	_verifier(audio._effects.win.playing and not audio._stars[0].playing, "Pas de note avant l’étoile")
	for i in 10:
		menus._process(.04)
	_verifier(audio._stars[0].playing and audio._stars[1].playing and not audio._stars[2].playing,
		"Deux notes pour deux étoiles")
	s.menu("city")
	_verifier(not audio._effects.win.playing and not audio._stars[1].playing, "La fanfare s’arrête en ville")
	s.back()
	_verifier(s.modal == "won" and not audio._effects.win.playing, "Retour au bilan sans seconde fanfare")

func _musiques_par_biome() -> void:
	var biomes := {}
	for fichier in ResourceLoader.list_directory(Luma.LEVELS):
		if fichier.get_extension() != "tres":
			continue
		var carte := load(Luma.LEVELS.path_join(fichier)) as LevelDefinition
		if carte.biome in biomes:
			continue
		biomes[carte.biome] = true
		var jeu = _ouvrir(load("res://scenes/niveau_%02d.tscn" % carte.number))
		var audio = jeu.audio
		_verifier(carte.biome in audio.BIOMES, "Partition prévue pour " + carte.biome)
		if carte.biome in audio.BIOMES:
			var theme: Dictionary = audio.BIOMES[carte.biome]
			var lecture: AudioStreamPlayback = audio._score.get_stream_playback()
			_verifier(audio._score.playing and audio._score.stream.resource_path == theme.score, "Combat • " + carte.biome)
			jeu.recommencer()
			_verifier(audio._score.get_stream_playback() == lecture, "Même boucle après une relance • " + carte.biome)
			jeu.session.auto_victory = true
			jeu.session.launch()
			_verifier(audio._score.stream_paused and audio._effects.win.playing
				and audio._effects.win.stream.resource_path == theme.win, "Victoire • " + carte.biome)
			for i in 3:
				_verifier(is_equal_approx(audio._stars[i].pitch_scale, pow(2.0, theme.notes[i] / 12.0)),
					"Accord des étoiles • " + carte.biome)
		jeu.session.toggle_audio()
		jeu.free()
	_verifier(biomes.size() == 6, "Six biomes joués")

func _jouer() -> void:
	_musiques_par_biome()
	var jeu = _ouvrir(JARDIN)
	_plateau(jeu)
	_victoire(jeu)
	jeu.session.toggle_audio()
	var opale = _ouvrir(OPALE)
	_verifier(opale.session.game.repair(11) and opale.audio._last.has("repair")
		and not opale.audio._last.has("build"), "Réparation distincte d’une pose")
	opale.session.toggle_skip_story()
	opale.session.queue_dialogue(StoryCatalog.map_intro_for("niveau_croissant"))
	opale.actualiser(0.)
	_verifier(opale.audio._effects.story_radio.playing, "Déclic de la transmission à l’ouverture")
	opale.session.toggle_skip_story()
	opale.actualiser(0.)
	_verifier(not opale.audio._effects.story_radio.playing, "Interruption avec Skip story")
	opale.session.toggle_audio()
	# Le pilote audio tourne sur sa propre horloge, même si les scènes
	# sont initialisées et jouées dans une seule longue image du test.
	await process_frame
	OS.delay_msec(200)
	await process_frame
	jeu.free()
	opale.free()
	await process_frame
	print("Sons du combat • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
