extends RefCounted
## Chaque essai se rejoue à partir du même état. Le banc place les cibles et
## décide quand cesser le feu. Simulation.step garde la main sur tout le combat.
const Etat := preload("res://scripts/presentation/vfx/module_status.gd")
const JARDIN := preload("res://content/levels/jardin.tres")
const PAS := GameSession.STEP
const DEPART := 4000.0
const SOUTIENS := ["M077", "M079", "M080", "M082", "M083", "M090"]
const HARMONIE := [Vector2(0, 0), Vector2(-210, -40), Vector2(210, -40), Vector2(-124, 92), Vector2(124, 92)]

var jeu: Simulation
var skins: SkinCollection
var tour: TowerState
var cible: MobState
var voisine: MobState
var id: String
var modele: String
var partenaire := ""
var equipe: bool
var image := 0
var duree := 210
var tirs := 0
var degats := 0
var soins := 0
var prix := 0
var niveau_prix := 2
var _limite := 1
var _autres := PackedStringArray()
var _distance := 206.0

static func compatible(module: String, choix: String, autre: String) -> bool:
	return autre != module and autre in Research.MODULES and choix in Research.MODULES[autre].towers

func _init(module: String, choix: String, avec: bool, brasier := true, combinaison := true, autre := "") -> void:
	id = module
	modele = choix
	equipe = avec
	var campagne := Luma.campaign()
	var ville := CityState.new(campagne)
	ville.unlock_all()
	skins = ville.skins
	if id in Research.CONSTELLATIONS or autre in Research.CONSTELLATIONS:
		skins.unlock_all()
		for nom in CityState.PLAYABLE_TOWERS:
			skins.toggle(nom + "_A")
	# Un premier départ au-delà du dernier essai garde la vague ouverte même
	# sans cible (mine, construction). Les mannequins arrivent en renfort.
	var groupe := SpawnGroup.new()
	groupe.species = campagne.species.pom
	var vague := WaveDefinition.new()
	vague.first_spawn = 90
	vague.groups = [groupe]
	var niveau := LevelDefinition.new()
	niveau.towers = JARDIN.towers
	niveau.waves = [vague]
	var plan := BoardLayout.new(_piste())
	var avec_brasier := id in ["M076", "M081"] and modele == "comete" and brasier
	if id == Research.THREAD:
		plan.add_slot(Vector2(-95, -82))
		plan.add_slot(Vector2(95, 82))
	elif id == Research.FAMILY:
		plan.add_slot(Vector2(-183, 28))
		plan.add_slot(Vector2.ZERO)
	elif id in ["M103", Research.LIVING]:
		for position in HARMONIE:
			plan.add_slot(position)
		for definition in niveau.towers:
			if definition.id != modele:
				_autres.append(definition.id)
	else:
		plan.add_slot(Vector2(0, 57) if avec_brasier else Vector2.ZERO)
		if id == "M073":
			plan.add_slot(Vector2(640, 0))
		elif id in SOUTIENS:
			plan.add_slot(Vector2(400, 6))
		elif id in ["M100", "M101"]:
			plan.add_slot(Vector2(-125, 62))
		elif id == "M102":
			plan.add_slot(Vector2(246, 0))
	jeu = Simulation.new(niveau, plan, campagne, GoldWallet.new(20000), ville)
	if equipe:
		jeu.equip_module(modele, 0, id)
	# Le témoin conserve le deuxième emplacement et le même scénario.
	if compatible(id, modele, autre):
		partenaire = autre
	elif id == "M100":
		partenaire = {"canon": "M022", "givre": "M079"}.get(modele, "M001")
	if partenaire and combinaison:
		jeu.equip_module(modele, 1, partenaire)
	if id in [Research.THREAD, Research.FAMILY]:
		_construire(1, "luciole" if modele != "luciole" else "canon", .75 if id == Research.FAMILY else INF)
	elif id == "M073":
		# La couverture seule suffit. Laisser le Canon lourd au repos.
		_construire(1, "canon")
	elif id in ["M080", "M083"]:
		var allie := "railgun" if modele == "luciole" else "luciole"
		jeu.equip_module(allie, 0, "M001")
		_construire(1, allie, .4)
	elif id == "M082":
		_construire(1, "givre", .4)
	_construire(0, modele, .75)
	tour = jeu.towers[0]
	if id in [Research.THREAD, Research.FAMILY]:
		tour.cooldown = INF
	elif id == "M102":
		tour.level = 0
	elif avec_brasier:
		tour.level = tour.definition.ranks.size() - 1
		tour.specialization = TowerRank.BLAZE
	jeu.launch()
	if partenaire == "M005":
		# La chambre a déjà eu le temps de charger avant l'arrivée des cibles.
		tour.prepare_wave(jeu.time - 3.0)
	_preparer()

func _piste() -> GroundPath:
	var points := PackedVector2Array([Vector2(DEPART, 0), Vector2(-DEPART, 0)])
	if id == "M073":
		points = PackedVector2Array([Vector2(-DEPART, 36), Vector2(DEPART, 36)])
	elif id == "M071":
		points = PackedVector2Array([Vector2(DEPART, 0), Vector2(_distance, 0), Vector2(_distance, 3200)])
	elif id == "M055":
		points = PackedVector2Array([Vector2(_distance, -3200), Vector2(_distance, 3200)])
	return GroundPath.new(points, .8)

func _construire(index: int, nom: String, delai := INF) -> void:
	jeu.build(index, nom)
	var t := jeu.towers[index]
	t.priority = TowerState.NEAREST
	t.cooldown = delai
	if delai < INF:
		t.level = 2

func _ennemi(x: float, y := 0.0, espece := "pom") -> MobState:
	var m := jeu.reinforce(jeu.species_by_id[espece], DEPART + x if id == "M073" else DEPART - x)
	if y:
		var voie := GroundPath.new(PackedVector2Array([Vector2(DEPART, y), Vector2(-DEPART, y)]), .8)
		m.place(voie, DEPART - x)
	m.haste = 0
	m.max_hp = 4000
	m.hp = m.max_hp
	return m

func _preparer() -> void:
	if id == "M102":
		duree = 210
		return
	if id == "M055":
		duree = 444
		_limite = 0
		return
	var rayon := tour.radius
	match id:
		"M005": _distance = 248 if modele == "comete" else 191
		"M032", "M041": _distance = minf(_distance, rayon * .48)
		"M035", "M008": _distance = rayon * .55
		"M085", "M093": _distance = rayon * .92
		"M040": _distance = minf(610, rayon * .9)
		"M068": _distance = minf(rayon * .95, 358)
		"M073": _distance = 100
		"M076":
			if tour.specialization == TowerRank.BLAZE:
				_distance = 312
		"M081": _distance = 264
		"M087", "M092": _distance = rayon - 54
		"M100": _distance = minf(204, rayon * .54)
		"M103": _distance = 293
		Research.LIVING: _distance = 315
		Research.FAMILY: _distance = jeu.towers[1].normal_radius / jeu.towers[1].range_factor * 1.1
		Research.THREAD: _distance = 169
	var espece := "pom"
	if id in ["M087", "M094"]:
		espece = "boreole"
	elif id == "M091":
		espece = "frisson"
	var rebond := id in ["M025", "M015"] and modele == "railgun"
	cible = _ennemi(_distance, 44 if id == "M100" or rebond else 0, espece)
	if id == "M100":
		# Ni alignement du Railgun ni recouvrement par la première explosion.
		voisine = _ennemi(minf(rayon - 16, _distance + 146), -26 if modele == "comete" else -44)
	elif rebond:
		# La troisième cible est sur le nouvel axe et hors du premier rayon.
		voisine = _ennemi(_distance + 66, -16)
		_ennemi(_distance + 132, -76)
	elif id in ["M009", "M011", "M015", "M024", "M025", "M033", "M075", "M101"]:
		voisine = _ennemi(_distance + 66, 50)
	match id:
		"M001": duree = 265
		"M002", "M013", "M016", "M094":
			_limite = 4 if id in ["M002", "M013"] else 2
			duree = maxi(210, ceili((2.3 + tour.period * (_limite - 1)) / PAS))
		"M003", "M009":
			_limite = Etat.Rules.STREAK_LIMIT + 1 if id == "M003" else 4
			duree = ceili((2.25 + tour.period * (_limite - 1)) / PAS)
		"M005":
			voisine = _ennemi(_distance + 104, 60)
			duree = 336
			tour.cooldown = 3.8
		"M006":
			_limite = 100
			# Terminer sur une salve complète avant le retour au début.
			var cycle := ceili(tour.period * 1.75 / PAS)
			duree = ceili(tour.cooldown / PAS) + (4 if modele == "luciole" else 2) * cycle - 1
		"M007":
			_limite = 100
			duree = 462
		"M008", "M100", "M101":
			_limite = 100
			duree = 354
			if id == "M008":
				voisine = _ennemi(rayon + 59, 49)
		"M011", "M015", "M089":
			cible.hp = 1
			if id == "M011":
				_limite = 100
				duree = 424
		"M017":
			cible.hp = 800
			_limite = 2
		"M022":
			cible.hp = 2000
			duree = 300
		"M024":
			cible.hp = 2001
		"M026":
			_ennemi(_distance + 108, -48)
			_ennemi(_distance + 108, 48)
		"M029", "M030":
			voisine = _ennemi(_distance + 82)
			if id == "M030":
				_limite = 2
				duree = ceili((3.0 + tour.period) / PAS)
		"M033":
			cible.hp = tour.damage + 1
			_limite = 2
			duree = 286
			if partenaire == "M001":
				# Laisser les Braises achever la première cible avant le tir suivant.
				_limite = 1
				voisine.hp = 1
				_ennemi(_distance + 132).hp = 1
		"M035":
			_limite = 100
			duree = 540
		"M044":
			_ennemi(_distance, -106)
			_ennemi(_distance, 106)
		"M068":
			cible.haste = 1.48
		"M073":
			cible.haste = 1.0
			cible.speed_now = cible.species.speed
			duree = 240 if modele == "givre" else 210
		"M075", "M078", "M080":
			cible.slow_down(.35, 4.5 if id == "M080" else 3.0)
			if id == "M078":
				cible.marks.wound = 2.5
			if id == "M080":
				tour.cooldown = 1.2
				_limite = 2
				duree = 358
		"M076", "M081":
			_limite = 2
			duree = ceili((3.1 + tour.period) / PAS)
			if tour.specialization == TowerRank.BLAZE:
				# Laisser brûler le second impact jusqu'à sa dernière pulsation.
				duree = ceili((1.75 + tour.period + TowerRank.BLAZE_TICKS * .5) / PAS)
		"M082", "M083":
			tour.cooldown = 1.28
		"M087", "M092":
			voisine = _ennemi(_distance + 97, 0, "boreole")
		"M091":
			cible.phase = "ghost"
			cible.phase_end = 2.2
		"M085", "M093":
			cible.haste = .28
			duree = 315
		Research.THREAD:
			cible.haste = 1.0
		Research.MASTERY:
			_limite = 8
		"M103", Research.LIVING:
			_limite = 100
			duree = 392
	if partenaire in ["M100", "M025", "M015", "M009", "M033"] and jeu.mobs.size() == 1 and id not in ["M081", "M020"]:
		voisine = _ennemi(minf(rayon - 20, _distance + 66), 50)

func avancer() -> void:
	image += 1
	_evenements()
	# Laisser chaque cycle se terminer, y compris les remboursements de recharge.
	if tour.counters.get("shots", tirs) >= _limite and tour.cooldown <= PAS:
		tour.cooldown = INF
	if jeu.towers.size() > 1 and jeu.towers[1] and is_finite(jeu.towers[1].last_shot):
		jeu.towers[1].cooldown = INF
	var avant := _vie()
	jeu.step(PAS)
	degats += avant - _vie()
	if tour.last_shot == jeu.time:
		tirs += 1
		if id == "M081" and tour.counters.get("shots", tirs) == 2 and not tour.shot_module:
			# Après la visée de l'Artillerie, les renforts entrent sur les côtés.
			_ennemi(_distance - 137)
			_ennemi(_distance + 137)
			_ennemi(_distance, 62)

func _vie() -> int:
	var total := 0
	for m in jeu.mobs:
		total += m.hp
	return total

func _evenements() -> void:
	match id:
		"M003":
			if image == duree - 45:
				cible.place(cible.route, DEPART - tour.radius - 130)
				_ennemi(_distance)
		"M007":
			if image == 399:
				jeu.retire(cible)
		"M008":
			var arrivee := smoothstep(55, 125, image) - smoothstep(229, 299, image)
			voisine.place(voisine.route, DEPART - lerpf(tour.radius + 59, _distance + 90, arrivee))
		"M022":
			if image in [101, 149, 197, 250]:
				var avant := cible.hp
				cible.heal(80, jeu.time)
				soins += cible.hp - avant
		"M030":
			if image == 92:
				if modele == "railgun":
					voisine.place(GroundPath.new(PackedVector2Array([Vector2(DEPART, 33), Vector2(-DEPART, 33)]), .8), DEPART - _distance - 85)
				else:
					voisine.place(voisine.route, DEPART - _distance - tour.blast_radius * 1.04)
		"M035":
			var phase := image % 270
			var sortie := smoothstep(71, 125, phase) - smoothstep(151, 210, phase)
			cible.place(cible.route, DEPART - lerpf(_distance, tour.radius + 58, sortie))
		"M055":
			if image == 335:
				cible = _ennemi(100)
				cible.haste = .60
			if image == 427:
				cible.haste = 0.0
		"M068":
			if image == 58:
				cible.haste = 0
		"M077", "M079", "M090":
			if image == 95:
				var allie := "canon" if modele != "canon" else "luciole"
				if id == "M079":
					allie = "givre"
				_construire(1, allie, .19)
		"M100", "M101":
			if image == 140:
				_construire(1, modele)
			if image == 255:
				jeu._shop.sell(1, true)
		"M102":
			if image == 59:
				_construire(1, modele)
				prix = jeu.towers[1].upgrade_cost
			if image in [101, 143, 185]:
				var seconde := jeu.towers[1]
				var choix := seconde.specialization_choices
				jeu.improve(1, choix[0] if choix else "")
				if seconde.next_rank or seconde.can_specialize:
					niveau_prix = seconde.level + 2 if seconde.next_rank else 0
					prix = seconde.upgrade_cost
		"M103", Research.LIVING:
			if image in [45, 93, 141, 189]:
				var index := 1 + (image - 45) / 48
				_construire(index, _autres[index - 1])
			if image in [293, 338]:
				jeu._shop.sell(4 if image == 293 else 3, true)

func porteuse() -> TowerState:
	if id == "M102" and jeu.towers[1]:
		return jeu.towers[1]
	return tour

func jauge() -> float:
	return Etat.fill(porteuse(), id, jeu) if equipe else 0.0

func statut() -> String:
	if not equipe:
		return "Désactivé" if partenaire in tour.fitted else "Sans module"
	if id == "M102" and jeu.towers[1] and jeu.towers[1].specialization:
		return "Spécialisée"
	var texte := Etat.label(porteuse(), id, jeu, jauge())
	if texte:
		return texte
	if Etat.pulse(porteuse(), id, jeu.time):
		return "Déclenché"
	return "En attente"

func en_portee() -> int:
	var n := 0
	for m in jeu.mobs:
		if m.targetable and jeu.board.route.distance(m.position, tour.position) <= tour.radius:
			n += 1
	return n

func observation() -> String:
	if id in ["M005", "M006", "M100"] and partenaire in ["M005", "M006", "M100"] and partenaire in tour.fitted:
		return "%d tir%s  •  %d cible%s à portée" % [tirs, "s" if tirs > 1 else "", en_portee(), "s" if en_portee() > 1 else ""]
	match id:
		"M003": return "Même cible" if image < duree - 45 else "Changement de cible"
		"M004": return "Impact principal uniquement"
		"M005":
			if not tirs:
				return "La tour attend avant le premier tir"
			if not equipe:
				return "Un seul tir"
			if jeu.projectiles.size() == 2:
				return "Deux projectiles en vol"
			return "Premier tir" if tirs == 1 else "Tir de réserve"
		"M006":
			if not tirs or not equipe:
				return "%d tir%s" % [tirs, "s" if tirs > 1 else ""]
			return "Salve %d  •  %s tir" % [ceili(tirs / 2.0), "Premier" if tirs % 2 else "Deuxième"]
		"M007": return "Tirs en continu" if jeu.mobs else "Secteur vide"
		"M008", "M035":
			var n := en_portee()
			return "%d ennemi%s à portée" % [n, "s" if n > 1 else ""]
		"M011", "M015", "M033":
			if id == "M033" and partenaire == "M001" and jeu.defeated:
				return "%d élimination%s en chaîne" % [jeu.defeated, "s" if jeu.defeated > 1 else ""]
			return "Cible fragilisée" if cible.hp else "Cible éliminée"
		"M017", "M024": return ("Vie de la cible  •  %.1f %%" % (100.0 * cible.hp / cible.max_hp)).replace(".", ",")
		"M020": return "Cible isolée"
		"M022": return "Cumul des soins  •  %d PV" % soins
		"M025":
			if modele == "railgun" and tirs and equipe:
				return "Le rebond traverse deux cibles"
			return "Deux cibles proches"
		"M026": return "Deux cibles dans le cône de tir"
		"M029", "M030": return "Deux cibles alignées" if image < 92 or id == "M029" else "Seconde cible en bordure du tir"
		"M040", "M041":
			var reference := "du seuil" if is_inf(tour.radius) else "de la portée"
			return "Distance de tir  •  %d %% %s" % [roundi(100 * _distance / tour.distance_reference), reference]
		"M044": return "Deux cibles sur les flancs"
		"M055": return "Piste vide" if not cible else "Un ennemi traverse la piste"
		"M068": return "Vitesse de la cible  •  %d unités/s" % roundi(cible.speed_now)
		"M071": return "Entrée du virage"
		"M073":
			if Etat.braking(tour, jeu) > 0:
				return "Frein actif dans la portée du Canon"
			if cible.slow > 0:
				return "Ralentissement de Givre"
			if cible.marks.get("relay", 0.0) > jeu.time:
				return "Cible marquée en approche"
			return "Le Pom avance à pleine vitesse"
		"M075", "M078", "M085", "M093": return "Ralentissement  •  %d %%" % roundi(cible.slow * 100)
		"M076":
			if tour.specialization == TowerRank.BLAZE:
				if jeu.acid_zones:
					return "Brasier et flaque d’acide"
				if jeu.ground_zones:
					if equipe and Etat.pulse(tour, id, jeu.time) > 0:
						return "Explosion de la flaque"
					return "Le sol continue de brûler"
				if tirs == 2:
					return "Brasier éteint"
			return "Flaque au sol" if jeu.acid_zones else "Deux tirs au même endroit"
		"M077", "M079", "M090": return "Tir de soutien à venir" if not jeu.towers[1] else "Renfort  •  " + jeu.towers[1].definition.display_name
		"M080", "M083":
			if id == "M083" and Etat.pulse(tour, id, jeu.time) > 0:
				return "Dégâts de brûlure libérés"
			if id == "M080" and cible.marks.get("burn", 0.0) > jeu.time:
				return ("Brûlure  •  %.1f s restantes" % (cible.marks.burn - jeu.time)).replace(".", ",")
			return "Brûlure active" if cible.marks.get("burn", 0.0) > jeu.time else "Brûlure absente"
		"M081": return "Cible seule" if tirs < 2 else "Renforts sur les côtés"
		"M082": return "Dégâts de zone de Givre puis tir direct"
		"M087", "M094": return "Champ actif" if cible.field_active(jeu.time) else "Champ interrompu"
		"M089": return "Recharge récupérée  •  %d %%" % roundi(tour.counters.get("refund", 0.0) * 100)
		"M091": return "Phase fantôme" if cible.phase == "ghost" else "Cible visible"
		"M092": return "Cible protégée" if voisine.field_active(jeu.time) else "Protection coupée"
		"M100":
			if jeu.towers[1]:
				return "Tour voisine • un seul départ"
			if jeu.projectiles.size() == 2:
				return "Deux projectiles en vol"
			if partenaire in tour.fitted and partenaire in ["M001", "M022", "M079"]:
				var marque: String = {"M001": "burn", "M022": "wound", "M079": "beacon"}[partenaire]
				var nombre := int(cible.marks.get(marque, 0.0) > jeu.time) + int(voisine.marks.get(marque, 0.0) > jeu.time)
				if nombre:
					var pluriel := "s" if nombre == 2 else ""
					var etat: String = {"M001": "enflammée", "M022": "blessée", "M079": "balisée"}[partenaire]
					return "%d cible%s %s%s  •  %d tir%s" % [nombre, pluriel, etat, pluriel, tirs, "s" if tirs > 1 else ""]
			return "Tour isolée  •  %d tir%s" % [tirs, "s" if tirs > 1 else ""]
		"M101": return "Deux tours du même modèle" if jeu.towers[1] else "Une seule tour"
		"M102":
			if not jeu.towers[1]:
				return "Premier exemplaire acheté"
			return "2ᵉ exemplaire  •  Niveau %d" % (jeu.towers[1].level + 1)
		"M103": return "%d / 5 modèles déployés" % TowerState.harmony_level(jeu.towers)
		Research.LIVING: return "%d skins en jeu" % (jeu.towers.size() - jeu.towers.count(null))
		Research.FAMILY: return "Portée de l’alliée  •  %d" % roundi(jeu.towers[1].radius)
		Research.MASTERY: return "%d skins du modèle  •  %d tirs" % [skins.tower_count(modele), tirs]
		Research.THREAD: return "Ralentissement  •  %d %%" % roundi(cible.slow * 100)
	return "%d tir%s  •  %d cible%s à portée" % [tirs, "s" if tirs > 1 else "", en_portee(), "s" if en_portee() > 1 else ""]
