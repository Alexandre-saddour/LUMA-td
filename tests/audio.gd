extends SceneTree
## Les retours de progression suivent les actions réussies, même dans les menus.

const JARDIN := preload("res://scenes/niveau_01.tscn")
var erreurs := 0
var retours: Array[String] = []


func _initialize() -> void:
	_jouer.call_deferred()


func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)


func _jouer() -> void:
	var niveau := JARDIN.instantiate()
	niveau.preferences = false
	var s: GameSession = niveau.session
	s.profile.wallet = GoldWallet.new(20000)
	s.skip_story = true
	s.profile.prologue = "intro"
	s.feedback.connect(func(cue: String): retours.append(cue))
	root.add_child(niveau)
	niveau.set_process(false)
	var audio = niveau.audio
	await process_frame
	_verifier(s.modal.is_empty() and not audio._last.has("story_explosion"), "Introduction ignorée sans explosion")

	_verifier(audio.REWARDS.size() == 10 and not audio._effects.has("boss_down"), "Dix récompenses sans son de boss vaincu")
	for kind in audio.REWARDS:
		var clip: AudioStreamWAV = audio._effects[kind].stream
		_verifier(clip == audio.REWARDS[kind] and clip.resource_path == "res://assets/audio/rewards/%s.wav" % kind, "WAV préchargé • " + kind)
		var data := clip.data
		_verifier(clip.stereo and clip.get_length() > 0.2 and data.size() > 0, "Échantillon stéréo • " + kind)
		var source := AudioStreamWAV.load_from_file(clip.resource_path)
		_verifier(clip.format == AudioStreamWAV.FORMAT_16_BITS and clip.mix_rate == source.mix_rate
			and data == source.data, "Import PCM sans perte • " + kind)
		var peak := 0
		for i in range(0, data.size(), 2):
			peak = maxi(peak, absi(data.decode_s16(i)))
		_verifier(peak > 2000 and peak < 32767, "Niveau audible sans saturation • " + kind)

	s.profile.prologue = "complete"
	s.menu("city")
	_verifier(s.build_in_city("technologie") and audio._last.has("build"), "Construction audible en ville")
	_verifier(s.build_in_city(CityState.SKIN_SHOP), "Boutique")
	s.menu("tech")
	_verifier(s.research("ARM_01") and audio._last.has("study_complete"), "Recherche technologique audible en pause")
	_verifier(s.research("ARM_07"), "Assemblage modulaire")
	s.back()
	_verifier(s.build_in_city("usine"), "Usine")
	_verifier(s.build_in_city("genetique"), "Laboratoire")
	_verifier(s.build_in_city("atelier"), "Atelier")
	s.menu("factory")
	_verifier(s.upgrade_model("luciole", "cap") and audio._last.has("upgrade"), "Amélioration audible à l'usine")
	_verifier(s.upgrade_model("luciole", "cap"), "Rang maximal disponible")
	s.back()
	s.menu("lab")
	s.city.research.observe("pom")
	_verifier(s.research("GEN_01") and audio._last.has("study_start"), "Étude lancée")
	_verifier(not s.validate_study("GEN_01") and retours.back() == "invalid", "Aucune récompense avant l'objectif")
	s.back()
	s.back()

	var game := s.game
	_verifier(game.build(0, "luciole"), "Tour construite")
	for i in 4:
		_verifier(game.improve(0, TowerRank.DOUBLE_SHOT if i == 3 else ""), "Amélioration de tour %d" % (i + 1))
	_verifier(audio._last.has("max_rank"), "Dernier rang distinct")
	s.launch()
	for i in 22:
		var mob := game.reinforce(Luma.campaign().species.pom, 0)
		game._combat.hit(mob, mob.max_hp)
	_verifier(retours.count("study_ready") == 1 and audio._last.has("study_ready"), "Objectif d'étude signalé une seule fois")
	game._end_wave()
	_verifier(audio._last.has("clear"), "Fin de vague audible")
	s.menu("lab")
	OS.delay_msec(70)
	await process_frame
	var completions := retours.count("study_complete")
	var last_completion: int = audio._last["study_complete"]
	_verifier(s.validate_study("GEN_01") and retours.count("study_complete") == completions + 1
		and audio._last["study_complete"] > last_completion, "Validation récompensée")
	_verifier(not s.validate_study("GEN_01") and retours.count("study_complete") == completions + 1, "Étude non rejouée")
	s.back()
	s.menu("city")
	s.menu("workshop")
	_verifier(s.research("M020") and audio._last.has("unlock"), "Module fabriqué avec confirmation sonore")
	s.back()
	s.back()
	s.menu("skins")
	s.select_skin("pilote_lunaire")
	s.confirm_skin()
	_verifier(audio._last.has("purchase"), "Skin acheté avec confirmation sonore")
	s.back()

	s.profile.prologue = "defend"
	niveau.recommencer()
	s.auto_victory = true
	s.launch()
	_verifier(s.modal == "won" and audio._last.has("win"), "Fanfare de victoire malgré la pause")
	_verifier(not audio._last.has("story_radio"), "Victoire sans transmission avec Skip story")
	s.toggle_sound()
	_verifier(not audio._effects.win.playing, "Coupure immédiate du son")
	audio.play("max_rank")
	_verifier(not audio._effects.max_rank.playing, "Récompenses muettes en mode silencieux")

	# Laisser le serveur audio libérer les lectures arrêtées avant de quitter.
	OS.delay_msec(150)
	await process_frame
	niveau.free()
	await process_frame
	print("Sons de progression • %d erreur(s)" % erreurs)
	quit(int(erreurs > 0))
