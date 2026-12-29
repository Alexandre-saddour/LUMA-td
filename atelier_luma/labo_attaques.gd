extends Node2D
## Banc d'essai hors campagne. Simulation, visée, acteurs et VFX sont ceux de la carte.
const JARDIN := preload("res://content/levels/jardin.tres")
const ILE := preload("res://assets/atlas/nacre/ile.png")
const POM := preload("res://content/species/pom.tres")
const PERLINE := preload("res://content/species/perline.tres")
const LAMPION := preload("res://content/species/lampion.tres")
const SpecializationFX := preload("res://scripts/presentation/vfx/specialization.gd")
const SUR_PISTE := [TowerRank.MAGNET, TowerRank.CARPET, TowerRank.ROADBLOCK, TowerRank.GUIDED_SHOT]
const MURS := Rect2(-171, -110, 900, 363)
const VITESSES := [0.25, 0.5, 1.0, 2.0]
const MODES := ["Solo", "Groupe", "Mobile"]
const CADRE := Rect2(428, 146, 1460, 607)
const PAS := GameSession.STEP
const PROJECTION := Vector2(1, 0.8)
const VISEE_INITIALE := Vector2(0.90, 0.055)
const RANG_MAX := TowerDefinition.MAX_LEVEL - 1

class Mannequin extends MobState:
	var but: Vector2
	var sur_piste := false
	func advance(route: GroundPath, dt: float, now: float) -> void:
		super.advance(route, dt, now)
		if sur_piste:
			return
		position = but
		angle = PI if position.x > 0 else 0.0

@onready var carte: MapView = $Carte
@onready var plateau: Node2D = $Plateau
@onready var commandes := $Commandes
var jeu: Simulation
var tour: TowerState
var modeles := JARDIN.towers
var index := 2
var rang := RANG_MAX
var specialise := true
var famille := 0
var vitesse := 1
var mode := 0
var specialisation := 0
var _choix_par_tour := {}
var _mouvement := 0.0
var _mouvement_tir := 0.0
var _depart_guide := -1.0
var _debut_cercle := 0.0
var ralentie := true
var soins := true
var bouclier := true
var soin_recu := 0
var _obus_avant := {}
var _piste: GroundPath
var inverses := 0
var _soin_a := INF
var _eliminations_avant := 0
var _allie := BuildSlot.new()
var degats := 0
var touches := 0
var automatique := true
var pause := false
var jardin := false
var visee := VISEE_INITIALE
var duree := 1.0
var _reserve := 0.0
var _niveau := LevelDefinition.new()
var _route: GroundPath
var _glisse := ""
var _touche := -1
var _famille_affichee := -1
var _cible_tiree := 0
var _image_examinee := -1

func _ready() -> void:
	get_window().title = "LUMA  •  Labo des attaques"
	get_viewport().size_changed.connect(_cadrer)
	_cadrer()
	plateau.draw.connect(_dessiner_plateau)
	carte.skin = carte.skin.duplicate()
	carte.skin.towers = carte.skin.towers.duplicate()
	carte.get_node("Socles").add_child(BuildSlot.new())
	_allie.position = Vector2(-210, -114)
	carte.get_node("Socles").add_child(_allie)
	carte.get_node("Chemin").hide()
	# Les portails du chemin restent hors cadre. Sa métrique est celle du jardin.
	var courbe := Curve2D.new()
	courbe.add_point(Vector2(-4000, 0))
	courbe.add_point(Vector2(4000, 0))
	_route = PathSampler.from_curve(courbe, PROJECTION.y)
	_niveau.towers = modeles
	_niveau.waves = [WaveDefinition.new()]
	_configurer()

func _cadrer() -> void:
	var taille := get_viewport_rect().size
	position = ((taille - Vector2(1920, 1080)) * 0.5).round()
	$Ciel.scale = Vector2.ONE * maxf(taille.x / 1920, taille.y / 1080)
	plateau.queue_redraw()
	commandes.queue_redraw()

func famille_id() -> String:
	return SkinCollection.FAMILIES.keys()[famille]

## Les cibles qui subissent des déplacements suivent une vraie voie. Sa
## longueur est mesurée par GroundPath, exactement comme celle d'une carte.
func _tracer(choix: String) -> GroundPath:
	if choix not in SUR_PISTE:
		return _route
	var courbe := Curve2D.new()
	var centre := (visee - VISEE_INITIALE) * 185 * PROJECTION
	match choix:
		TowerRank.CARPET:
			courbe.add_point(Vector2(-484, 17), Vector2.ZERO, Vector2(260, 340))
			courbe.add_point(Vector2(507, 23), Vector2(-285, -308))
		TowerRank.MAGNET:
			courbe.add_point(Vector2(90, -236) + centre, Vector2.ZERO, Vector2(186, 128))
			courbe.add_point(Vector2(90, 234) + centre, Vector2(186, -128))
		TowerRank.ROADBLOCK:
			courbe.add_point(Vector2(-315, 124) + centre, Vector2.ZERO, Vector2(422, 20))
			courbe.add_point(Vector2(515, -64) + centre, Vector2(-191, 8))
		TowerRank.GUIDED_SHOT:
			courbe.add_point(Vector2(-569, -73), Vector2.ZERO, Vector2(98, -3))
			courbe.add_point(Vector2(-271, 105), Vector2(-132, 0), Vector2(151, 0))
			courbe.add_point(Vector2(0, -209), Vector2(-184, 0), Vector2(184, 0))
			courbe.add_point(Vector2(271, 105), Vector2(-151, 0), Vector2(132, 0))
			courbe.add_point(Vector2(569, -73), Vector2(-98, -3))
	return PathSampler.from_curve(courbe, PROJECTION.y)

func _aligner(cible: Mannequin, i: int, nombre: int) -> void:
	cible.sur_piste = true
	var pos := _piste.length * .5
	match tour.specialization:
		TowerRank.CARPET:
			pos = _piste.length - 82 - i * (_piste.length - 130) / TowerRank.CARPET_COUNT
		TowerRank.MAGNET:
			pos += ((nombre - 1) * .5 - i) * 94
		TowerRank.ROADBLOCK:
			pos = _piste.length * .64 - i * 105
			cible.haste = 1.0
		TowerRank.GUIDED_SHOT:
			var tete := _depart_guide if _depart_guide >= 0 else .74
			if mode == 2:
				# Même horloge que le mode Mobile sur cible libre. La relecture
				# retrouve ainsi la position du dernier tir automatique.
				tete = .18 + fposmod(maxf(_depart_guide, .18) - .18 + .06 * _mouvement, .64)
			pos = _piste.length * (tete - i * minf(.108, (tete - .04) / 6))
	if mode == 2 and tour.specialization not in [TowerRank.ROADBLOCK, TowerRank.GUIDED_SHOT]:
		cible.haste = .30
		pos -= 96
	cible.place(_piste, pos)
	cible.but = cible.position

func _configurer(debut := 0.0, cible_imposee := 0) -> void:
	var modele := modeles[index]
	if famille != _famille_affichee:
		_famille_affichee = famille
		for definition in modeles:
			carte.skin.towers[definition.id] = carte.skin.tower_variant(definition.id + "_" + famille_id())
	var options := _options()
	_piste = _tracer(options[specialisation] if options else "")
	var board := BoardLayout.new(_piste)
	if options and options[specialisation] == TowerRank.WALL_BOUNCE:
		board.bounds = MURS
	elif options and options[specialisation] == TowerRank.GUIDED_SHOT:
		board.bounds = Rect2(-630, -344, 1260, 529)
	board.add_slot(Vector2.ZERO, modele.id)
	_allie.visible = not options.is_empty() and options[specialisation] == TowerRank.TRANSFER
	board.add_slot(_allie.position, "sniper" if _allie.visible else "")
	jeu = Simulation.new(_niveau, board, Luma.campaign())
	tour = jeu.towers[0]
	tour.level = rang
	if options:
		tour.specialization = options[specialisation]
	if _allie.visible:
		jeu.towers[1].level = RANG_MAX
		jeu.towers[1].cooldown = INF
	if tour.specialization == TowerRank.HEADHUNTER and cible_imposee:
		tour.kills = _eliminations_avant
	_soin_a = INF
	soin_recu = 0
	inverses = 0
	degats = 0
	touches = 0
	var zone := tour.affects_all_in_range
	var echelle := minf(2.55, 764.0 / _portee())
	carte.position = Vector2(840, 528)
	if tour.specialization == TowerRank.MAGNET:
		echelle = 1.20
		carte.position = Vector2(987, 452)
	elif tour.specialization == TowerRank.ROADBLOCK:
		echelle = 1.51
		carte.position = Vector2(1060, 495)
	elif tour.specialization == TowerRank.CARPET:
		echelle = 1.15
		carte.position = Vector2(1160, 499)
	elif tour.specialization == TowerRank.WALL_BOUNCE:
		echelle = 1.47
		carte.position = Vector2(740, 350)
	elif tour.specialization == TowerRank.GUIDED_SHOT:
		echelle = 1.15
		carte.position = Vector2(1160, 541)
	elif zone:
		echelle = 320.0 / tour.radius
		carte.position = Vector2(1156, 477)
	elif modele.id == "artillerie":
		echelle = 1.34
	elif modele.id == "comete":
		# Laisser l'orbite et le sommet de la trajectoire dans le cadre.
		echelle = minf(1.98, 682.0 / _portee())
		carte.position = Vector2(818, 523)
	elif modele.attack is SplashAttack:
		echelle = minf(echelle, 2.03)
		carte.position = Vector2(840, 505)
	if mode == 1 and not zone:
		echelle = minf(echelle, 2.12)
	carte.scale = Vector2.ONE * echelle
	var nombre := (4 if zone else 3) if mode == 1 else 1
	if mode == 1 and tour.specialization == TowerRank.CARPET:
		nombre = TowerRank.CARPET_COUNT
	elif mode == 1 and tour.specialization == TowerRank.ROADBLOCK:
		nombre = 4
	elif mode == 1 and tour.specialization == TowerRank.GUIDED_SHOT:
		nombre = 7
	for i in nombre:
		var protegee := bouclier and (tour.specialization == TowerRank.SHORT_CIRCUIT and i == 0 or
				modele.id == "artillerie" and specialisation == 0)
		var espece := PERLINE if protegee else POM
		if mode == 1 and tour.specialization == TowerRank.ICE_PRISON and i == 0:
			espece = LAMPION
		var cible := Mannequin.new(i + 1, espece, 1000, -1.0, Vector2.ZERO)
		cible.haste = 0.0
		if i == 0 and ralentie and tour.specialization == TowerRank.TEAMWORK:
			cible.slow_down(0.4, INF)
		if _piste != _route:
			_aligner(cible, i, nombre)
		else:
			# Placer Lampion derrière les Pom pour illustrer la priorité de la prison.
			cible.place(_route, 3900.0 - (nombre if espece == LAMPION else i) * 80)
		if i == 0 and tour.specialization == TowerRank.IMPALE and cible_imposee:
			cible.marks = _obus_avant.duplicate()
		jeu.mobs.append(cible)
	jeu.time = debut
	_mouvement = _mouvement_tir if cible_imposee else debut
	jeu.launch()
	if tour.specialization == TowerRank.ICE_PRISON:
		jeu.events.imprisoned.connect(_memoriser_cible)
	else:
		jeu.events.fired.connect(_memoriser_cible)
	jeu.events.inverted.connect(_inversion)
	jeu.events.exploded.connect(_impact)
	carte.bind(jeu)
	duree = maxf(tour.period, 0.45)
	if tour.specialization == TowerRank.ICE_PRISON:
		duree = TowerRank.AUTO_COOLDOWNS[TowerRank.ICE_PRISON]
	elif tour.specialization == TowerRank.BLAZE:
		duree = .5 + TowerRank.BLAZE_TICKS * .5
	elif tour.specialization == TowerRank.FIRE_RING:
		duree = 4.0
		_debut_cercle = debut
	elif tour.specialization == TowerRank.MAGNET:
		duree = TowerRank.MAGNET_DELAY + .7
	elif tour.specialization == TowerRank.CARPET:
		duree = 3.5
	elif tour.specialization == TowerRank.ROADBLOCK:
		duree = TowerRank.BLOCK_DURATION + .72
	elif tour.specialization in [TowerRank.TRANSFER, TowerRank.INVERSION]:
		duree = 2.35
	_reserve = 0.0
	if tour.specialization == TowerRank.FIRE_RING:
		pause = false
		_mouvement = debut
		_placer()
		for mob: Mannequin in jeu.mobs:
			mob.position = mob.but
		_afficher()
	elif cible_imposee and modele.id == "artillerie" and mode == 1 and _piste == _route:
		# L'artillerie choisit au hasard. Pour rejouer le même tir, seule sa
		# cible est éligible lors du départ, puis tout le groupe reçoit l'impact.
		_placer()
		var groupe := jeu.mobs
		jeu.mobs = [groupe[mini(cible_imposee, groupe.size()) - 1]]
		jeu.step(PAS)
		jeu.mobs = groupe
		for mob: Mannequin in groupe:
			mob.position = mob.but
			mob.angle = PI if mob.position.x > 0 else 0.0
		tour.cooldown = INF
		_afficher()
	else:
		tirer()

func _memoriser_cible(_tour: TowerState, cible: MobState) -> void:
	if _tour != tour:
		return
	_cible_tiree = cible.id
	_mouvement_tir = _mouvement
	if tour.specialization == TowerRank.IMPALE:
		_obus_avant = cible.marks.duplicate()
	if tour.specialization == TowerRank.HEADHUNTER:
		_eliminations_avant = tour.kills
		degats = tour.damage
	if tour.specialization in [TowerRank.TRANSFER, TowerRank.INVERSION] and soins:
		inverses = 0
		_soin_a = jeu.time + .33
		cible.next_regen = _soin_a + .1
	if _allie.visible:
		# Même tir avec ou sans soin pour comparer les dégâts de l'allié.
		jeu.towers[1].cooldown = .60

func _impact(tir: Projectile) -> void:
	if tir.blaze:
		degats = 0
	elif tir.crushing:
		degats = tir.target.max_hp - tir.target.hp
		tir.target.heal(100, jeu.time)
		soin_recu = tir.target.hp - (tir.target.max_hp - degats)

func _inversion(_cible: MobState, montant: int) -> void:
	inverses += montant

func _portee() -> float:
	if tour.specialization == TowerRank.SKY_EYE:
		return 1050.0
	return minf(530.0, tour.radius) if tour.definition.id == "artillerie" else tour.radius

func _placer() -> void:
	if _piste != _route:
		if tour.specialization == TowerRank.GUIDED_SHOT and mode == 2:
			_aligner(jeu.mobs[0], 0, 1)
		return
	var delta := visee * _portee()
	if tour.specialization == TowerRank.FIRE_RING and visee == VISEE_INITIALE:
		delta *= .73
	if tour.specialization == TowerRank.WALL_BOUNCE and visee == VISEE_INITIALE:
		delta = Vector2(.76, .16) * _portee()
	if mode == 2:
		delta = delta.rotated(sin(_mouvement * 2.2) * 0.29) * (0.92 + 0.08 * cos(_mouvement * 1.7))
	if tour.specialization == TowerRank.WALL_BOUNCE:
		_placer_rebond(delta)
		return
	for i in jeu.mobs.size():
		var cible := jeu.mobs[i] as Mannequin
		var point := delta
		if i:
			if tour.affects_all_in_range:
				point = delta.rotated(i * PI * 0.5) * 0.9
			elif tour.definition.id == "railgun":
				point = delta * (0.46 if i == 1 else 0.74)
			elif tour.definition.id == "luciole":
				point += Vector2(-72, -109 if i == 1 else 87).rotated(delta.angle())
			else:
				point += Vector2(-60, -55 if i == 1 else 55).rotated(delta.angle())
		cible.but = point.limit_length(_portee() * 0.99) * PROJECTION

func _placer_rebond(delta: Vector2) -> void:
	var cible := jeu.mobs[0] as Mannequin
	cible.but = (delta * PROJECTION).clamp(MURS.position + Vector2(48, 61), MURS.end - Vector2(48, 22))
	if mode == 1:
		# L'une des cibles est au-delà de la portée, l'autre sur le trajet retour.
		var tir := TowerState.RailShot.new()
		tir.bounce(Vector2.ZERO, cible.but, MURS)
		(jeu.mobs[1] as Mannequin).but = cible.but.lerp(tir.points[1], .60)
		(jeu.mobs[2] as Mannequin).but = tir.points[1].lerp(tir.points[2], .67)

func _pas() -> void:
	_image_examinee = -1
	_placer()
	var cible := jeu.mobs[0]
	var recharge := automatique and tour.specialization == TowerRank.MAGNET and tour.ability_ready_at > 0 \
			and jeu.time < tour.ability_ready_at and jeu.time + PAS >= tour.ability_ready_at
	# Le déplacement précède le tir. Reformer le groupe si la cible va sortir de portée.
	var hors_portee := automatique and tour.specialization == TowerRank.ROADBLOCK and tour.cooldown > 0 \
			and tour.cooldown <= PAS and _piste.distance(tour.position, cible.position) + cible.speed_now * PAS > tour.radius
	if _piste != _route and (recharge or hors_portee or cible.remaining < 58):
		for i in jeu.mobs.size():
			_aligner(jeu.mobs[i], i, jeu.mobs.size())
	if tour.specialization == TowerRank.SHORT_CIRCUIT and bouclier and tour.cooldown <= PAS:
		cible.charges = 5
	if tour.specialization == TowerRank.HEADHUNTER:
		cible.max_hp = tour.damage
		cible.hp = cible.max_hp
		cible.summoned = true
	if tour.specialization in [TowerRank.TRANSFER, TowerRank.INVERSION] and soins:
		# Une cible blessée tente un gros soin puis se régénère comme en campagne.
		cible.hp = cible.max_hp - 1500
		if jeu.time >= _soin_a:
			cible.heal(360, jeu.time)
			cible.regen = 18
			_soin_a = INF
	var avant := cible.hp
	if not automatique and tour.specialization == TowerRank.ICE_PRISON and tour.cooldown > 0:
		# En manuel, garder la prison prête jusqu'au prochain appui sur Tirer.
		var prochain_gel := tour.ability_ready_at
		tour.ability_ready_at = INF
		jeu.step(PAS)
		tour.ability_ready_at = prochain_gel
	else:
		jeu.step(PAS)
	if cible.hp == 0 and tour.specialization == TowerRank.HEADHUNTER:
		# Le Sniper doit vraiment porter le coup fatal pour faire monter le compteur.
		var remplaçant := Mannequin.new(tour.kills + 3, POM, 1000, jeu.time, cible.position)
		remplaçant.haste = 0.0
		remplaçant.place(_route, 3900.0)
		remplaçant.but = cible.position
		remplaçant.position = cible.position
		jeu.mobs.push_front(remplaçant)
		cible = remplaçant
	if _allie.visible and jeu.towers[1].last_shot == jeu.time:
		jeu.towers[1].cooldown = INF
	if not cible.is_disabled(jeu.time):
		_mouvement += PAS * (1.0 - cible.slow if tour.definition.id == "givre" else 1.0)
	if tour.specialization == TowerRank.FIRE_RING:
		# La barre mesure quatre secondes d'exposition sans interrompre le feu.
		if jeu.time - _debut_cercle > duree + .000001:
			_debut_cercle += duree
			degats = 0
		degats += avant - cible.hp
	elif tour.specialization == TowerRank.BLAZE:
		degats += avant - cible.hp
	elif tour.specialization and tour.last_shot == jeu.time and tour.specialization != TowerRank.HEADHUNTER:
		# Relever l'impact réel avant de rendre ses PV au mannequin principal.
		degats = avant - cible.hp
		if tour.rail:
			touches = 0
			for mob in jeu.mobs:
				touches += int(mob.hp < mob.max_hp)
	for mob in jeu.mobs:
		mob.hp = mob.max_hp
	if not automatique and tour.specialization != TowerRank.FIRE_RING:
		tour.cooldown = INF

func _afficher() -> void:
	carte.actualiser(jeu, -1, -1, "", 0)
	plateau.queue_redraw()
	commandes.queue_redraw()

func tirer() -> void:
	pause = false
	if tour.specialization == TowerRank.FIRE_RING:
		_configurer()
		return
	if tour.specialization in SUR_PISTE and is_finite(tour.last_shot):
		_configurer(jeu.time)
		return
	tour.cooldown = 0.0
	_pas()
	_afficher()

func _process(delta: float) -> void:
	if pause:
		return
	if not automatique and tour.specialization in [TowerRank.MAGNET, TowerRank.CARPET] and progression() >= 1:
		return
	_reserve += minf(delta, 0.1) * VITESSES[vitesse]
	if _reserve < PAS:
		return
	while _reserve >= PAS:
		_reserve -= PAS
		_pas()
	_afficher()

func _depart() -> float:
	if tour.specialization == TowerRank.FIRE_RING:
		return _debut_cercle
	if tour.specialization in TowerRank.AUTO_COOLDOWNS and tour.ability_ready_at > 0:
		return tour.ability_ready_at - TowerRank.AUTO_COOLDOWNS[tour.specialization]
	return tour.last_shot

func progression() -> float:
	return clampf((jeu.time - _depart()) / duree, 0, 1)

func examiner(fraction: float) -> void:
	# Reconstruire un seul tir à l'heure d'origine, y compris les points de
	# trajectoire intermédiaires. Aucun enregistrement d'image n'est nécessaire.
	var pas := roundi(clampf(fraction, 0, 1) * duree / PAS)
	if _image_examinee == pas and pause:
		return
	automatique = false
	var depart := _image_examinee
	if depart < 0 or pas < depart:
		_configurer(_depart() if tour.specialization == TowerRank.FIRE_RING else maxf(0, _depart() - PAS), _cible_tiree)
		depart = 0
	pause = true
	for i in range(depart, pas):
		_pas()
		if not jeu.projectiles.is_empty():
			carte.effets.cometes.actualiser(jeu)
	_image_examinee = pas
	_afficher()

func choisir(i: int) -> void:
	index = posmod(i, modeles.size())
	specialisation = _choix_par_tour.get(index, 0)
	visee = VISEE_INITIALE
	_depart_guide = -1.0
	_grouper_si_utile()
	_configurer()

func _grouper_si_utile() -> void:
	var options := _options()
	if mode == 0 and options and (options[specialisation] in SUR_PISTE or options[specialisation] in [
			TowerRank.DOUBLE_SHOT, TowerRank.BLIZZARD, TowerRank.ICE_PRISON, TowerRank.FIRE_RING, TowerRank.WALL_BOUNCE]):
		mode = 1

func _options() -> PackedStringArray:
	return modeles[index].ranks[rang].specializations if specialise else PackedStringArray()

func comparer() -> void:
	rang = RANG_MAX
	specialise = not specialise
	_comparer_tir()

func _comparer_tir() -> void:
	# En pause, conserver le temps écoulé depuis le départ du tir, quelle
	# que soit la cadence du rang ou la spécialisation choisie.
	if not pause:
		_configurer()
		return
	var ecoule := jeu.time - _depart()
	var auto_avant := automatique
	automatique = false
	_configurer(maxf(0, _depart() - PAS), _cible_tiree)
	_image_examinee = 0
	examiner(ecoule / duree)
	if auto_avant:
		automatique = true
		tour.cooldown = maxf(0, tour.period - ecoule)
		commandes.queue_redraw()

func _commande(id: String) -> void:
	var i := int(id.get_slice("_", 1))
	match id.get_slice("_", 0):
		"tour": choisir(i)
		"comparer": comparer()
		"rang":
			specialise = i > RANG_MAX
			rang = mini(i, RANG_MAX)
			_grouper_si_utile()
			_configurer()
		"specialisation":
			if i >= 0 and i < _options().size():
				specialisation = i
				_choix_par_tour[index] = i
				_grouper_si_utile()
				_comparer_tir()
		"ralentir":
			if tour.specialization == TowerRank.TEAMWORK:
				ralentie = not ralentie
				_comparer_tir()
			elif tour.specialization in [TowerRank.TRANSFER, TowerRank.INVERSION]:
				soins = not soins
				_comparer_tir()
			elif tour.specialization == TowerRank.HEADHUNTER:
				_eliminations_avant = 0
				_comparer_tir()
			elif tour.specialization in [TowerRank.CRUSHER, TowerRank.SHORT_CIRCUIT]:
				bouclier = not bouclier
				_comparer_tir()
		"famille":
			famille = posmod(famille + i, SkinCollection.FAMILIES.size())
			_configurer()
		"cible":
			mode = i
			_depart_guide = -1.0
			_configurer()
		"fond":
			jardin = not jardin
			plateau.queue_redraw()
		"tir": tirer()
		"auto":
			if tour.specialization == TowerRank.FIRE_RING:
				return
			automatique = not automatique
			if automatique:
				tirer()
			else:
				tour.cooldown = INF
		"pause": pause = not pause
		"pas":
			pause = true
			_pas()
			_afficher()
		"vitesse": vitesse = i
	commandes.queue_redraw()

func _viser_guide(point: Vector2) -> void:
	var local := (point - carte.position) / carte.scale
	# Garder assez de place derrière la cible pour les six autres mannequins.
	var minimum := .51 if mode == 1 else .18
	var meilleur := INF
	for i in 121:
		var fraction := lerpf(minimum, .82, i / 120.0)
		var ecart := _piste.sample(_piste.length * fraction).origin.distance_squared_to(local)
		if ecart < meilleur:
			meilleur = ecart
			_depart_guide = fraction
	if mode == 2:
		_depart_guide = .18 + fposmod(_depart_guide - .18 - .06 * _mouvement, .64)
	for i in jeu.mobs.size():
		_aligner(jeu.mobs[i], i, jeu.mobs.size())
	tour.aim = jeu.mobs[0].position / PROJECTION
	_image_examinee = -1
	_afficher()

func _pointer(point: Vector2, debut: bool, fin: bool) -> void:
	if debut:
		_glisse = commandes.action(point)
		if _glisse == "" and CADRE.has_point(point):
			_glisse = "viser"
		if _glisse not in ["", "viser", "temps"]:
			_commande(_glisse)
	if _glisse == "temps":
		examiner((point.x - commandes.PISTE.position.x) / commandes.PISTE.size.x)
	elif _glisse == "viser" and tour.specialization == TowerRank.GUIDED_SHOT:
		_viser_guide(point)
		if fin:
			tirer()
	elif _glisse == "viser":
		var marge := Vector2(58, 76) * carte.scale
		var but := point.clamp(CADRE.position + marge, CADRE.end - Vector2(marge.x, 33))
		var delta := (but - carte.position) / carte.scale / PROJECTION
		if delta.length() > 5:
			visee = delta.normalized() * clampf(delta.length() / _portee(), 0.41, 0.98)
			_placer()
			for mob: Mannequin in jeu.mobs:
				mob.position = mob.but
			tour.aim = visee * _portee()
			_image_examinee = -1
			_afficher()
		if fin:
			tirer()
	if fin:
		_glisse = ""

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_ENTER: tirer()
			KEY_P: _commande("pause")
			KEY_A: _commande("auto")
			KEY_M: _commande("comparer")
			KEY_S: _commande("specialisation_%d" % (1 - specialisation))
			KEY_R: _commande("ralentir")
			KEY_J: _commande("fond")
			KEY_C: _commande("cible_%d" % ((mode + 1) % MODES.size()))
			KEY_UP: choisir(index - 1)
			KEY_DOWN: choisir(index + 1)
			KEY_RIGHT: _commande("pas")
			KEY_LEFT: examiner(progression() - PAS / duree)
			KEY_ESCAPE: get_tree().quit()
			_:
				if event.keycode >= KEY_1 and event.keycode < KEY_1 + modeles.size():
					choisir(event.keycode - KEY_1)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer(to_local(event.position), event.pressed, not event.pressed)
	elif event is InputEventMouseMotion:
		var p := to_local(event.position)
		var survol: String = commandes.action(p)
		if survol != commandes.hover:
			commandes.hover = survol
			commandes.queue_redraw()
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if survol else Input.CURSOR_CROSS if CADRE.has_point(p) else Input.CURSOR_ARROW)
		if _glisse:
			_pointer(p, false, false)
	elif event is InputEventScreenTouch:
		if event.pressed and _touche == -1:
			_touche = event.index
		if _touche == event.index:
			_pointer(to_local(event.position), event.pressed, not event.pressed)
			if not event.pressed:
				_touche = -1
	elif event is InputEventScreenDrag and event.index == _touche:
		_pointer(to_local(event.position), false, false)

func _dessiner_plateau() -> void:
	if not tour:
		return
	if jardin:
		plateau.draw_texture_rect(ILE, Rect2(-57, -43, 2426, 1365), false)
	else:
		# Quelques étoiles fixes gardent le décor immobile pendant l'analyse.
		for i in 106:
			var p := Vector2(fposmod(i * 843.5 + 56 * cos(i * 8.3), 1500) + 409, fposmod(i * 371.7, 1050))
			var rayon := 0.7 + fposmod(0.772 * i, 1)
			plateau.draw_circle(p, rayon, Color("c2dfff", 0.18 + 0.18 * cos(4 * i)), true, -1, true)
			if i % 17 == 4:
				plateau.draw_line(p - Vector2(0, 6), p + Vector2(0, 6), Color("bee7ff59"), 1.4, true)
				plateau.draw_line(p - Vector2(4, 0), p + Vector2(4, 0), Color("bee7ff59"), 1.4, true)
	var sol := carte.position
	if tour.rail:
		_reperes_rail(sol)
	if _piste != _route:
		var trace := PackedVector2Array()
		for i in 97:
			trace.append(sol + _piste.sample(i * _piste.length / 96).origin * carte.scale)
		plateau.draw_polyline(trace, Color("07102d", .53), 63, true)
		plateau.draw_polyline(trace, Color("78bdff", .23), 54, true)
		for i in range(3, 96, 7):
			plateau.draw_line(trace[i - 1], trace[i + 1], Color("c5eeff", .59), 4, true)
		if tour.specialization == TowerRank.CARPET:
			plateau.draw_set_transform(trace[0], -.18, Vector2(.64, 1))
			plateau.draw_circle(Vector2.ZERO, 51, Color("4a1f74"), true, -1, true)
			for i in 4:
				plateau.draw_arc(Vector2.ZERO, 53 - i * 11, jeu.time + i, jeu.time + i + 5.8, 39,
						Color("f2bbff", 1.0 - i * .2), 5, true)
			plateau.draw_set_transform(Vector2.ZERO)
	var r := carte.scale.x * (76.0 + rang * 2.7)
	var encre := Color("78edff") if not jardin else Color("404ca2")
	plateau.draw_texture_rect(carte.effets.lueur, Rect2(sol - Vector2(r, r * 0.35), Vector2(2 * r, 0.74 * r)), false, Color("020e2e", 0.62))
	plateau.draw_set_transform(sol, 0, Vector2(1, 0.41))
	plateau.draw_circle(Vector2.ZERO, r, Color(encre, 0.08), true, -1, true)
	plateau.draw_arc(Vector2.ZERO, r, 0, TAU, 96, Color(encre, 0.58), 3, true)
	for i in 3:
		var a := i * TAU / 3 + jeu.time * 0.48
		plateau.draw_arc(Vector2.ZERO, r + 12, a, a + 0.86, 25, Color(encre, 0.83), 4, true)
		plateau.draw_circle(Vector2.from_angle(a) * (r + 12), 6, encre, true, -1, true)
	for mob in jeu.mobs:
		var centre := sol + mob.position * carte.scale
		plateau.draw_set_transform(centre, 0, Vector2(1, 0.39))
		var teinte := Color("ffce7b") if not jardin else Color("744592")
		if tour.rail:
			teinte = SpecializationFX.tint(tour.specialization) if mob.last_hit == tour.last_shot else Color("9bafc8")
		for i in 4:
			var a := i * PI * 0.5 + 0.15
			plateau.draw_arc(Vector2.ZERO, (42 if mode == 1 else 48) * carte.scale.x, a, a + 1.25, 24, Color(teinte, 0.73), 4, true)
	plateau.draw_set_transform(Vector2.ZERO)

func _reperes_rail(sol: Vector2) -> void:
	var teinte := SpecializationFX.tint(tour.specialization)
	if tour.specialization == TowerRank.WALL_BOUNCE:
		var cadre := Rect2(sol + MURS.position * carte.scale, MURS.size * carte.scale)
		plateau.draw_rect(cadre, Color("040e2b", .18), true)
		plateau.draw_rect(cadre, Color(teinte, .45), false, 3, true)
		for x: int in [-1, 1]:
			for y: int in [-1, 1]:
				var coin := cadre.get_center() + cadre.size * .5 * Vector2(x, y)
				plateau.draw_polyline(PackedVector2Array([coin - Vector2(x * 42, 0), coin,
						coin - Vector2(0, y * 42)]), teinte, 5, true)
	# Tracer seulement la partie du cercle visible dans l'arène de test.
	var limites := MURS if tour.specialization == TowerRank.WALL_BOUNCE else jeu.board.bounds
	var rayon := tour.radius
	if is_inf(rayon):
		return
	for i in 120:
		var a := Vector2.from_angle(i * TAU / 120) * PROJECTION * rayon
		var b := Vector2.from_angle((i + .56) * TAU / 120) * PROJECTION * rayon
		if limites.has_point(a) and limites.has_point(b):
			plateau.draw_line(sol + a * carte.scale, sol + b * carte.scale, Color(teinte, .59), 2.5, true)
