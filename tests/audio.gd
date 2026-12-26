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

func _clip(clip: AudioStreamWAV, kind: String) -> void:
	var data := clip.data
	_verifier(clip.stereo and clip.get_length() > 0.08 and data.size() > 0, "Échantillon stéréo • " + kind)
	var source := AudioStreamWAV.load_from_file(clip.resource_path)
	_verifier(clip.format == AudioStreamWAV.FORMAT_16_BITS and clip.mix_rate == source.mix_rate
		and data == source.data, "Import PCM sans perte • " + kind)
	var peak := 0
	for i in range(0, data.size(), 2):
		peak = maxi(peak, absi(data.decode_s16(i)))
	_verifier(peak > 2000 and peak < 32767, "Niveau audible sans saturation • " + kind)

func _batiments(niveau) -> void:
	var s: GameSession = niveau.session
	var arbre: ResearchTree = niveau.hud.research_tree
	var audio = niveau.audio
	var commandes: LevelControls = niveau.controls
	s.menu("city")
	_verifier(audio._ambience.playing and audio._last.has("city_open"), "Ambiance de l’archipel à l’entrée")
	_verifier(s.build_in_city("technologie"), "Centre construit")
	_verifier(s.build_in_city(CityState.SKIN_SHOP), "Boutique")
	s.profile.record_stars("niveau_3", 1)
	commandes._action("tech")
	_verifier(not audio._ambience.playing, "L’ambiance s’arrête dans les bâtiments")
	niveau.actualiser(0.0)
	_verifier(audio._navigation.stream == audio.BUILDINGS.tech.open and not audio._last.has("tech_ui"), "Ouverture du Centre sans clic")
	commandes._action("tech_study")
	_verifier(s.city.research.owns("ARM_01") and audio._action.stream == audio.BUILDINGS.tech.study_complete, "Recherche technologique")
	commandes._action("tech_select_ARM_07")
	_verifier(audio._navigation.stream == audio.BUILDINGS.tech.ui, "Sélection au Centre")
	commandes._action("tech_study")
	arbre._process(0.69)
	_verifier(arbre.ui.reveal.visible and not audio._last.has("tech_medal"), "Silence avant le premier médaillon")
	arbre._process(0.02)
	_verifier(audio._impact.stream == audio.BUILDINGS.tech.medal and audio._impact.pitch_scale == 1.0, "Première note au premier médaillon")
	arbre._process(0.5)
	_verifier(audio._navigation.stream == audio.BUILDINGS.tech.comet and audio._impact.pitch_scale > 1.0, "Comète et deuxième note")
	commandes._key(KEY_ESCAPE, false)
	niveau.actualiser(0.0)
	_verifier(s.modal == "city" and not audio._impact.playing and not audio._navigation.playing, "Échap interrompt la cascade")
	_verifier(s.build_in_city("usine"), "Usine")
	_verifier(s.build_in_city("genetique"), "Laboratoire")
	_verifier(s.build_in_city("atelier"), "Atelier")
	s.menu("tech")
	_verifier(s.research("CHI_04") and s.research("CHI_02"), "Prérequis de Givre")
	niveau.actualiser(0.0)
	commandes._action("tech_page_factory")
	_verifier(audio._navigation.stream == audio.BUILDINGS.factory.open and not audio._action.playing, "Changement d’onglet sans superposition")
	_verifier(s.upgrade_model("luciole", "cap") and audio._action.stream == audio.BUILDINGS.factory.upgrade, "Amélioration à l’usine")
	_verifier(s.upgrade_model("luciole", "cap"), "Rang maximal disponible")
	commandes._action("tech_model_givre")
	_verifier(audio._navigation.stream == audio.BUILDINGS.factory.ui and not arbre.factory.assembly_active(), "Sélection sans assemblage avant achat")
	commandes._action("model_givre")
	_verifier(audio._action.stream == audio.BUILDINGS.factory.purchase and arbre.factory.assembly_active(), "Achat de Givre")
	arbre._process(0.11)
	_verifier(not audio._last.has("factory_piece"), "Silence avant le premier contact")
	arbre._process(0.02)
	_verifier(audio._impact.stream == audio.BUILDINGS.factory.piece, "Déclic au contact")
	arbre._process(0.7)
	_verifier(audio._impact.stream == audio.BUILDINGS.factory.lock, "Verrouillage final même après une image longue")
	s.city.research.observe("pom")
	commandes._action("tech_page_lab")
	_verifier(audio._navigation.stream == audio.BUILDINGS.lab.open and not audio._impact.playing, "Ouverture du Laboratoire")
	commandes._action("tech_bestiary")
	_verifier(audio._navigation.stream == audio.BUILDINGS.lab.ui, "Bestiaire")
	commandes._action("tech_select_GEN_01")
	commandes._action("tech_study")
	_verifier(s.city.research.active_study == "GEN_01" and audio._action.stream == audio.BUILDINGS.lab.study_start, "Étude lancée")
	_verifier(not s.validate_study("GEN_01") and retours.back() == "invalid" and audio._action.stream == audio.DENIED, "Refus avant l’objectif")
	commandes._key(KEY_M, false)
	_verifier(not audio._navigation.playing and not audio._action.playing, "Coupure immédiate dans le Laboratoire")
	commandes._key(KEY_M, false)
	commandes._action("back")
	_verifier(s.modal == "city" and not audio._navigation.playing, "Retour par la flèche")
	for ancien in ["ui", "invalid", "select", "upgrade", "purchase", "study_start", "study_complete"]:
		_verifier(not audio._last.has(ancien), "Aucun ancien effet • " + ancien)
	s.back()

func _musiques_boutique(niveau) -> void:
	var s: GameSession = niveau.session
	var pistes: Dictionary = niveau.audio.MenuAudio.SKIN_PURCHASES
	var lecteur: AudioStreamPlayer = niveau.audio._effects.purchase
	_verifier(lecteur.stream == pistes.pilote, "Thème des pilotes après la première confirmation")
	var contenus := {}
	for groupe in pistes:
		var piste: AudioStreamWAV = pistes[groupe]
		if groupe != "tours":
			_clip(piste, groupe)
		contenus[hash(piste.data)] = true
	_verifier(contenus.size() == 7, "Sept compositions distinctes dans la boutique")
	for id in SkinCollection.PRICES:
		var slot := id.get_slice("_", 0)
		var groupe := "tours" if slot in CityState.PLAYABLE_TOWERS or not pistes.has(slot) else slot
		_verifier(niveau.audio.MenuAudio.skin_purchase(id) == pistes[groupe], "Musique du catalogue • " + id)
	var exemples := {
		"luciole_A": "tours", "pilote_alba_printemps_eternel": "pilote", "serre_eclipse": "serre",
		"phare_lagon": "tours", "marche_canopee": "tours",
		"technologie_canopee": "technologie", "usine_lagon": "usine",
		"genetique_eclipse": "genetique", "atelier_canopee": "atelier", "givre_E": "tours",
	}
	for id in exemples:
		var avant := lecteur.get_stream_playback()
		s.select_skin(id)
		_verifier(s.modal == "purchase" and lecteur.get_stream_playback() == avant, "Aperçu sans couper la fanfare • " + id)
		s.confirm_skin()
		_verifier(s.modal == "skins" and lecteur.playing and lecteur.stream == pistes[exemples[id]]
			and lecteur.get_stream_playback() != avant, "Thème joué à la confirmation • " + id)

func _menus(niveau) -> void:
	var s: GameSession = niveau.session
	var commandes: LevelControls = niveau.controls
	var audio = niveau.audio
	var sons: Dictionary = audio.MenuAudio.CLIPS
	commandes._action("pause")
	_verifier(audio._navigation.stream == sons.pause, "Ouverture de la pause")
	commandes._action("settings")
	_verifier(audio._navigation.stream == sons.menu_open, "Réglages")
	commandes._action("music")
	_verifier(audio._navigation.stream == sons.toggle_on and audio._score.playing, "Interrupteur musique activé avec aperçu")
	s.set_music_volume(0.45)
	_verifier(is_equal_approx(audio._score.volume_db, audio.level_to_db(0.45)), "Volume de la musique appliqué en direct")
	s.set_sound_volume(0.50)
	_verifier(is_equal_approx(audio._navigation.volume_db, audio.level_to_db(0.50)), "Volume des sons appliqué indépendamment")
	s.set_sound_volume(1.0)
	commandes._action("music")
	_verifier(audio._navigation.stream == sons.toggle_off and not audio._score.playing, "Interrupteur musique désactivé")
	commandes._action("back")
	_verifier(audio._navigation.stream == sons.back, "Pas de nouvelle ouverture de pause au retour")
	commandes._action("resume")
	_verifier(audio._navigation.stream == sons.resume, "Reprise du jeu")
	commandes._action("city")
	niveau.actualiser(0.0)
	commandes._key(KEY_RIGHT, false)
	_verifier(audio._navigation.stream == sons.city_select, "Sélection d’un lieu au clavier")
	commandes._action("fiche")
	_verifier(audio._navigation.stream == sons.city_panel, "Fiche du lieu")
	commandes._action("fermer")
	commandes._action("bilan")
	_verifier(audio._navigation.stream == sons.city_report, "Bilan de la ville")
	commandes._action("fermer")
	commandes._key(KEY_M, false)
	_verifier(not audio._ambience.playing and not audio._navigation.playing, "Silence immédiat dans la ville")
	commandes._key(KEY_M, false)
	_verifier(audio._ambience.playing, "Retour de l’ambiance")
	s.toggle_mute_in_background()
	niveau._on_focus_exited()
	_verifier(not audio._ambience.playing, "Ambiance coupée en arrière-plan")
	niveau._on_focus_entered()
	_verifier(audio._ambience.playing, "Ambiance rétablie au retour sur la fenêtre")
	s.toggle_mute_in_background()
	commandes._action("skins")
	niveau.actualiser(0.0)
	_verifier(not audio._ambience.playing and audio._navigation.stream == sons.shop_open, "Boutique sans fond de ville")
	commandes._action("tab_1")
	_verifier(audio._navigation.stream == sons.shop_tab, "Onglet pilotes")
	commandes._action("pick_pilote_lunaire")
	_verifier(audio._navigation.stream == sons.shop_select, "Choix sans paiement")
	commandes._action("skin_pilote_lunaire")
	_verifier(s.modal == "purchase" and audio._navigation.stream == sons.shop_confirm, "Demande de confirmation")
	commandes._action("back")
	_verifier(s.modal == "skins" and not audio._last.has("purchase"), "Aucune fanfare après annulation")
	var achats := retours.count("purchase")
	commandes._action("skin_pilote_lunaire")
	commandes._action("confirm_skin")
	_verifier(s.modal == "skins" and s.collection.current("pilote") == "pilote_lunaire"
		and audio._effects.purchase.playing and not audio._navigation.playing, "La fanfare accompagne le skin équipé")
	s.confirm_skin()
	_verifier(retours.count("purchase") == achats + 1, "Une seule fanfare pour un achat")
	s.select_skin("pilote")
	_verifier(audio._navigation.stream == sons.shop_equip and retours.count("purchase") == achats + 1, "Équipement distinct de l’achat")
	_musiques_boutique(niveau)
	commandes._action("back")
	_verifier(s.modal == "city" and audio._ambience.playing and not audio._effects.purchase.playing, "Retour dans la ville sans fanfare résiduelle")
	commandes._action("back")
	_verifier(not audio._ambience.playing, "Pas d’ambiance de ville en combat")

func _niveau_sonore(clip: AudioStreamWAV, debut: float) -> float:
	# Valeur efficace sur 100 ms de PCM stéréo.
	var data := clip.data
	var premier := roundi(debut * clip.mix_rate) * 4
	var taille := roundi(0.1 * clip.mix_rate) * 4
	if premier < 0 or premier + taille > data.size():
		return 0.0
	var somme := 0.0
	for i in range(premier, premier + taille, 2):
		var amplitude := data.decode_s16(i) / 32768.0
		somme += amplitude * amplitude
	return sqrt(somme / (taille / 2.0))

func _intro() -> void:
	var jeu := JARDIN.instantiate()
	jeu.preferences = false
	var s: GameSession = jeu.session
	s.profile.prologue = "intro"
	s.skip_story = false
	root.add_child(jeu)
	jeu.set_process(false)
	var attaque: AudioStreamPlayer = jeu.audio._effects.story_explosion
	var radio: AudioStreamPlayer = jeu.audio._effects.story_radio
	_verifier(attaque.playing and attaque.pitch_scale == 1.0 and not radio.playing, "Début de l’attaque sur fond noir")
	var lecture := attaque.get_stream_playback()
	var piste: AudioStreamWAV = attaque.stream
	_verifier(jeu._prologue.FLASHES.size() == 3, "Trois lueurs sur fond noir")
	for flash in jeu._prologue.FLASHES:
		var t: float = flash.at
		var impact := _niveau_sonore(piste, t)
		_verifier(impact > 3.0 * _niveau_sonore(piste, t - .12), "Éclair calé sur la détonation à %.2f s" % t)
		_verifier(_niveau_sonore(piste, t + .9) > .005, "Grondement après l’impact à %.2f s" % t)
	for i in 51:
		jeu.actualiser(.1)
	_verifier(attaque.get_stream_playback() == lecture and not radio.playing, "Une seule piste pour les trois explosions")
	jeu.actualiser(.1)
	jeu.actualiser(.01)
	_verifier(radio.playing, "Ouverture de la radio après les trois détonations")
	s.toggle_skip_story()
	jeu.actualiser(0.)
	_verifier(not attaque.playing and not radio.playing, "Skip story coupe le souffle et la radio")
	s.toggle_sound()
	jeu.free()

func _jouer() -> void:
	_intro()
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

	_verifier(not audio._effects.has("boss_down") and not audio.CUES.has("ui") and not audio.CUES.has("lose"), "Anciens signaux retirés")
	for bank in [audio.CUES, audio.CombatAudio.SHOTS, audio.CombatAudio.EFFECTS]:
		for kind in bank:
			_clip(bank[kind], kind)
	_clip(audio.STAR, "étoiles")
	var partitions := {}
	var victoires := {}
	for biome in audio.BIOMES:
		var theme: Dictionary = audio.BIOMES[biome]
		var partition := load(theme.score) as AudioStreamOggVorbis
		_verifier(partition.loop and partition.get_length() > 60 and partition.loop_offset == 0,
			"Partition de combat en boucle • " + biome)
		_clip(load(theme.win), "Victoire • " + biome)
		partitions[theme.score] = true
		victoires[theme.win] = true
	_verifier(partitions.size() == 6 and victoires.size() == 6, "Six partitions et six fanfares distinctes")
	for kind in audio.REWARDS:
		var clip: AudioStreamWAV = audio._effects[kind].stream
		_verifier(clip == audio.REWARDS[kind] and clip.resource_path == "res://assets/audio/rewards/%s.wav" % kind, "WAV préchargé • " + kind)
		_clip(clip, kind)
	for page in audio.BUILDINGS:
		for kind in audio.BUILDINGS[page]:
			_clip(audio.BUILDINGS[page][kind], page + "_" + kind)
	for kind in audio.MenuAudio.CLIPS:
		_clip(audio.MenuAudio.CLIPS[kind], kind)
	var ambiance: AudioStreamWAV = audio._ambience.stream
	_verifier(ambiance.loop_mode == AudioStreamWAV.LOOP_FORWARD and ambiance.stereo
		and ambiance.data == AudioStreamWAV.load_from_file(ambiance.resource_path).data, "Ambiance stéréo en boucle sans perte")

	s.profile.prologue = "complete"
	_batiments(niveau)

	var game := s.game
	_verifier("build" not in retours and not audio._last.has("build"), "Pas de confirmation de tour sur les chantiers de la ville")
	_verifier(game.build(0, "luciole") and audio._last.has("build"), "Confirmation sonore de la pose d'une tour")
	for i in 4:
		_verifier(game.improve(0, TowerRank.DOUBLE_SHOT if i == 3 else ""), "Amélioration de tour %d" % (i + 1))
	_verifier(audio._last.has("upgrade") and audio._last.has("max_rank"), "Paliers et dernier rang distincts au combat")
	s.launch()
	for i in 22:
		var mob := game.reinforce(Luma.campaign().species.pom, 0)
		game._combat.hit(mob, mob.max_hp)
	_verifier(retours.count("study_ready") == 1 and audio._last.has("study_ready"), "Objectif d'étude signalé une seule fois")
	game._end_wave()
	_verifier(audio._last.has("clear"), "Fin de vague audible")
	s.menu("lab")
	var completions := retours.count("study_complete")
	_verifier(s.validate_study("GEN_01") and retours.count("study_complete") == completions + 1
		and audio._action.stream == audio.BUILDINGS.lab.study_complete, "Validation récompensée")
	_verifier(not s.validate_study("GEN_01") and retours.count("study_complete") == completions + 1, "Étude non rejouée")
	s.back()
	s.menu("city")
	s.menu("workshop")
	_verifier(s.research("M020") and audio._last.has("workshop_unlock"), "Module fabriqué avec confirmation sonore")
	s.back()
	s.menu("tech")
	niveau.actualiser(0.0)
	niveau.controls._action("tech_reset")
	niveau.controls._action("tech_confirm")
	_verifier(audio._action.stream == audio.BUILDINGS.tech.reset and s.city.research.learned.is_empty(), "Réinitialisation du Centre")
	s.back()
	s.back()
	_menus(niveau)

	s.profile.prologue = "defend"
	niveau.recommencer()
	s.auto_victory = true
	s.launch()
	_verifier(s.modal == "won" and audio._last.has("win"), "Fanfare de victoire malgré la pause")
	_verifier(not audio._last.has("story_radio"), "Victoire sans transmission avec Skip story")
	_verifier(audio._construction.stream == null, "Aucun son de chantier sans animation, y compris pour le phare ignoré")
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
