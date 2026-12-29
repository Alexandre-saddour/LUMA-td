extends SceneTree
## Rencontres isolées sur un chemin droit, sans sauvegarde ni achat obligatoire.

const JARDIN := preload("res://content/levels/jardin.tres")
const THEME := preload("res://content/styles/orbital.tres")
var erreurs := 0

func _initialize() -> void:
	_pogo()
	_bouchon()
	_duvet()
	_saut()
	_sauts_en_groupe()
	_lucioles()
	_desert()
	_banquise()
	_jardins()
	_citadelle()
	_vol()
	print("Capacités du bestiaire • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _rencontre(ids: Array, or_initial := 100, raccourci := Vector2(0.1, 0.6)) -> Simulation:
	var piste := PackedVector2Array([Vector2.ZERO, Vector2(1200, 0)])
	var plateau := BoardLayout.new(GroundPath.new(piste, 0.8))
	var niveau := LevelDefinition.new()
	niveau.shortcut = raccourci
	var vague := WaveDefinition.new()
	vague.first_spawn = 0
	for id in ids:
		var groupe := SpawnGroup.new()
		groupe.species = load("res://content/species/%s.tres" % id)
		groupe.interval = 0
		vague.groups.append(groupe)
	niveau.waves.append(vague)
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(or_initial))
	jeu.launch()
	jeu.step(GameSession.STEP)
	return jeu

func _avancer(jeu: Simulation, duree: float) -> void:
	for i in roundi(duree / GameSession.STEP):
		jeu.step(GameSession.STEP)

func _pogo() -> void:
	var jeu := _rencontre(["pogo", "pogo"])
	var pogo := jeu.mobs[0]
	var freine := jeu.mobs[1]
	var style := THEME.creatures.pogo
	var depart := pogo.distance
	freine.slow_down(.5, jeu.time + 1.0)
	for mob in jeu.mobs:
		jeu._combat.hit(mob, 1)
	_avancer(jeu, .3)
	_verifier(pogo.targetable and pogo.jump_height > 60 and style.frame(pogo, jeu.time) == style.variants.pogo_bond,
			"Bond de Pogo sous les tirs")
	_verifier(is_equal_approx(pogo.distance - depart, 2 * (freine.distance - depart)), "Givre raccourcit le bond")
	jeu._combat.hit(pogo, 1)
	_verifier(style.frame(pogo, jeu.time, true) == style.variants.pogo_bond_surprise, "Réaction en plein bond")
	_avancer(jeu, .3)
	var distance := pogo.species.speed * 6.75 * .6
	_verifier(is_equal_approx(pogo.distance - depart, distance)
			and is_equal_approx(freine.distance - depart, distance * .5), "Distance du bond de Pogo avec et sans Givre")
	_avancer(jeu, .1)
	_verifier(is_equal_approx(pogo.distance - depart, distance + pogo.species.speed * .1)
			and pogo.jump_height == 0 and style.frame(pogo, jeu.time) == style.variants.pogo_apres, "Réception après un seul bond")
	jeu._combat.hit(pogo, 1)
	_avancer(jeu, .2)
	_verifier(pogo.jump_height == 0 and pogo.speed_now == pogo.species.speed, "Pas de deuxième bond")

func _bouchon() -> void:
	var jeu := _rencontre(["pom", "bouchon"])
	var pom := jeu.mobs[0]
	var bouchon := jeu.mobs[1]
	var ville := CityState.new(Luma.campaign())
	var luciole := TowerState.new(0, Vector2.ZERO, JARDIN.tower("luciole"), ville)
	var comete := TowerState.new(1, Vector2.ZERO, JARDIN.tower("comete"), ville)
	luciole.cooldown = 1.0
	comete.cooldown = 1.0
	jeu._combat.resolve(0, jeu.time, jeu.mobs, [luciole, comete])
	_verifier(luciole.target == pom and not bouchon.field_active(jeu.time), "Pas de diversion avant le premier coup")
	jeu._combat.hit(bouchon, 1)
	jeu._combat.resolve(0, jeu.time, jeu.mobs, [luciole, comete])
	_verifier(luciole.target == bouchon and comete.target == pom, "Bouchon attire seulement les tirs directs")
	bouchon.disable_field(jeu.time, .5)
	jeu._combat.resolve(0, jeu.time, jeu.mobs, [luciole])
	_verifier(luciole.target == pom, "L’IEM libère la cible")
	_avancer(jeu, 1.0)
	jeu._combat.hit(bouchon, 1)
	var style := THEME.creatures.bouchon
	_verifier(style.frame(bouchon, jeu.time) == style.variants.bouchon_aggro, "Lunettes de Bouchon actives")
	_avancer(jeu, 1.1)
	_verifier(not bouchon.field_active(jeu.time) and style.frame(bouchon, jeu.time) == style.right, "Diversion non renouvelée")

func _duvet() -> void:
	var jeu := _rencontre(["duvet", "duvet", "duvet"])
	var petit := jeu.mobs[0]
	var moyen := jeu.mobs[1]
	var grand := jeu.mobs[2]
	var style := THEME.creatures.duvet
	jeu._combat.hit(petit, 1)
	petit.heal(1, jeu.time)
	_avancer(jeu, 4.1)
	_verifier(style.frame(moyen, jeu.time) == style.variants.duvet_moyen, "Première couche de laine")
	jeu._combat.hit(moyen, 10)
	_avancer(jeu, 4.1)
	_verifier(style.frame(petit, jeu.time) == style.variants.duvet_petit_stable
			and style.frame(moyen, jeu.time) == style.variants.duvet_moyen_stable
			and style.frame(grand, jeu.time) == style.variants.duvet_grand, "Croissance arrêtée au premier dégât, même après soin")
	_verifier(jeu._combat.hit(petit, 10) == 10 and jeu._combat.hit(moyen, 10) == 8
			and jeu._combat.hit(grand, 10) == 6, "Trois épaisseurs de laine")

func _saut() -> void:
	var jeu := _rencontre(["sautille"])
	var lapin := jeu.mobs[0]
	var saut := lapin.shortcut
	_avancer(jeu, saut.x / lapin.species.speed + MobState.JUMP_DURATION * 0.5)
	_verifier(lapin.jump_height > 80 and lapin.targetable, "Saut vulnérable entre les deux tronçons")
	jeu._combat.hit(lapin, 1)
	_avancer(jeu, MobState.JUMP_DURATION * 0.5 + 0.1)
	_verifier(lapin.distance > saut.y and lapin.shortcut == Vector2.ZERO and lapin.jump_height == 0, "Saut unique et réception après un impact")
	_verifier(lapin.hp == lapin.max_hp - 1 and lapin.position == jeu.board.route.sample(lapin.distance).origin, "Retour sur la courbe")

func _sauts_en_groupe() -> void:
	var groupe := ["sautille", "sautille", "sautille", "sautille", "sautille", "sautille"]
	var reference := Vector2(0.5, 0.82)
	var jeu := _rencontre(groupe, 100, reference)
	var longueur := jeu.board.route.length
	# Les départs vont de 45 % à 53 % de la piste pour une boucle de 32 %.
	var boucle := (reference.y - reference.x) * longueur
	var limite := 0.85 * longueur
	var precedent := -INF
	for lapin in jeu.mobs:
		var saut := lapin.shortcut
		_verifier(saut.x >= 0.45 * longueur and saut.y <= limite, "Assez de piste avant et après le saut")
		_verifier(is_equal_approx(saut.y - saut.x, boucle), "Même longueur de raccourci pour tous les lapins")
		_verifier(absf(saut.x - precedent) >= 0.02 * longueur, "Points de départ espacés pour deux lapins consécutifs")
		precedent = saut.x
	_verifier(jeu.level.shortcut == reference, "Raccourci de la carte inchangé")
	jeu = _rencontre(["sautille"], 100, Vector2(0.5, 0.99))
	var lapin := jeu.mobs[0]
	var arrivee := lapin.shortcut.y
	_verifier(arrivee > lapin.shortcut.x and arrivee <= limite, "Réception avancée si le raccourci mène à la serre")
	_avancer(jeu, lapin.shortcut.x / lapin.species.speed + MobState.JUMP_DURATION + 0.1)
	_verifier(lapin.distance > arrivee and lapin in jeu.mobs and jeu.life == 12, "Le lapin reprend sa marche sans perte de cœur")
	jeu = _rencontre(["sautille"], 100, Vector2(0.9, 0.99))
	_verifier(jeu.mobs[0].shortcut == Vector2.ZERO, "Pas de saut si le départ est déjà trop près de la serre")

func _lucioles() -> void:
	var jeu := _rencontre(["meduse", "lampion", "lampion", "vifollet", "moussu"])
	var meduse := jeu.mobs[0]
	var vif := jeu.mobs[3]
	var moussu := jeu.mobs[4]
	_avancer(jeu, 1.1)
	jeu._combat.hit(vif, 40)
	jeu._combat.hit(moussu, 60)
	var depart := meduse.distance
	var avance := vif.distance
	_avancer(jeu, 0.6)
	_verifier(is_equal_approx(meduse.distance - depart, 140 * 1.28 * 0.6), "Deux Lampions ne cumulent pas leur bonus")
	_verifier(vif.distance - avance > meduse.distance - depart and vif.distance - avance < 188 * 0.6, "Vifollet accélère sans dépasser Filou")
	_verifier(moussu.charges == 1 and moussu.hp > moussu.max_hp - 60, "Première régénération")
	var vie := moussu.hp
	moussu.inhibited_until = jeu.time + 4
	_avancer(jeu, 3.0)
	_verifier(moussu.hp == vie and moussu.charges == 0, "Un soin inhibé consomme un bourgeon")

func _desert() -> void:
	var jeu := _rencontre(["galeo", "sablot", "figue"])
	var galeo := jeu.mobs[0]
	var sablot := jeu.mobs[1]
	jeu._combat.hit(galeo, 4)
	jeu._combat.hit(galeo, 12)
	_verifier(galeo.hp == galeo.max_hp - 8, "Armure fixe sans annuler les petits impacts")
	jeu._combat.hit(sablot, sablot.hp - 20)
	var soins := {"total": 0}
	sablot.healed.connect(func(gain: int, _reduit: bool, _temps: float): soins.total += gain)
	var depart := sablot.distance
	jeu._combat.hit(sablot, 500)
	_avancer(jeu, 0.5)
	_verifier(sablot.distance == depart and not sablot.targetable and sablot.hp > 20, "Sablot immobile et invulnérable pendant le soin")
	_avancer(jeu, 1.6)
	_verifier(sablot.targetable and sablot.hp == sablot.max_hp and sablot.distance > depart, "Reprise à pleine vie")
	_verifier(soins.total == sablot.max_hp - 20, "Le soin affiché suit la récupération de Sablot")
	jeu._combat.hit(sablot, sablot.hp - 15)
	_verifier(sablot.targetable, "Pas de nouvel enfouissement pendant la recharge")
	_avancer(jeu, 3.5)
	_verifier(jeu.mobs.size() == 5 and jeu.current_wave.reinforcements == 3 and jeu.current_wave.resolved == 1, "Trois Pépins à mi-chemin")
	jeu = _rencontre(["sirocco"])
	var chef := jeu.mobs[0]
	jeu._combat.hit(chef, 100)
	_verifier(chef.hp == chef.max_hp - 56 and jeu.mobs.size() == 3, "Deux wagons protègent le chef")
	_verifier(not jeu.mobs[1].targetable, "Les wagons encore dans le portail ne sont pas ciblables")
	_avancer(jeu, 3.5)
	jeu._combat.hit(jeu.mobs[1], 500)
	jeu._combat.hit(chef, 100)
	_verifier(chef.hp == chef.max_hp - 56 - 78 and jeu.gold == 100, "Protection réduite et aucun butin de wagon")
	jeu._combat.hit(chef, chef.hp * 2)
	jeu.step(GameSession.STEP)
	_verifier(jeu.state == "won" and jeu.mobs.is_empty() and jeu.gold == 100 + chef.species.loot, "Disparition du convoi")

func _banquise() -> void:
	var jeu := _rencontre(["perline", "glissou", "boreole", "boreole"])
	var perline := jeu.mobs[0]
	for i in 5:
		jeu._combat.hit(perline, 1000)
	_verifier(perline.hp == perline.max_hp and perline.charges == 0, "Cinq perles absorbent cinq coups, même de zone")
	jeu._combat.hit(perline, 20)
	jeu._combat.hit(jeu.mobs[2], 20)
	_verifier(perline.max_hp - perline.hp == 12 and jeu.mobs[2].max_hp - jeu.mobs[2].hp == 20, "Champs non cumulables, porteurs exposés")
	var patineur := jeu.mobs[1]
	_avancer(jeu, 1.2)
	_verifier(patineur.glide == 1, "Prise d’élan en ligne droite")
	patineur.slow_down(0.3, jeu.time + 1)
	jeu.step(GameSession.STEP)
	_verifier(patineur.glide == 0, "Givre annule l’élan")
	jeu = _rencontre(["floe"])
	_avancer(jeu, 3.85)
	var boss := jeu.mobs[0]
	_verifier(boss.phase == "signal" and jeu.mobs.size() == 4, "Halte de Floé et trois Glissous")
	var cible := jeu.mobs[1]
	jeu._combat.hit(cible, 10)
	jeu._combat.hit(boss, 10)
	_verifier(cible.hp == cible.max_hp and boss.hp < boss.max_hp, "Seuls les patineurs sont protégés")
	boss.disable_field(jeu.time, 1.0)
	jeu._combat.hit(cible, 10)
	_verifier(cible.hp == cible.max_hp - 10, "Coupure du champ")

func _jardins() -> void:
	var jeu := _rencontre(["duolys"])
	var fleur := jeu.mobs[0]
	_avancer(jeu, 1.0)
	_verifier(jeu.mobs.size() == 2 and jeu.current_wave.size == 1 and jeu.mobs[1].distance < fleur.distance, "Deux positions, une seule paire")
	for cible in jeu.mobs:
		jeu._combat.hit(cible, 30)
	_verifier(fleur.hp == fleur.max_hp - 60 and fleur.hp == jeu.mobs[1].hp, "Deux impacts pour une seule barre")
	jeu._combat.hit(jeu.mobs[1], 500)
	jeu.step(GameSession.STEP)
	_verifier(jeu.state == "won" and jeu.defeated == 1 and jeu.gold == 100 + fleur.species.loot, "Une seule récompense pour Duolys")
	jeu = _rencontre(["ruchou", "carillon"])
	var ruche := jeu.mobs[0]
	jeu._combat.hit(ruche, 50)
	_avancer(jeu, 3.0)
	_verifier(ruche.hp > ruche.max_hp - 50 and jeu.mobs[1].charges == 1 and jeu.mobs.size() == 3, "Soin de Carillon et sortie d’ouvrier")
	jeu._combat.hit(ruche, 500)
	_avancer(jeu, 0.1)
	_verifier(jeu.mobs[1].species.id == "ouvrier" and jeu.mobs[1].loot == 0, "L’ouvrier survit sans butin")
	jeu = _rencontre(["transporteur"])
	jeu._combat.hit(jeu.mobs[0], 500)
	jeu.step(GameSession.STEP)
	_verifier(jeu.state == "wave" and jeu.mobs.size() == 2 and jeu.mobs[1].species.id == "filou" and jeu.mobs[1].hp == Luma.campaign().species.filou.hp, "Passagers indemnes après le coup fatal")
	jeu = _rencontre(["azalee"])
	_avancer(jeu, 6.05)
	var reine := jeu.mobs[0]
	_verifier(jeu.mobs.size() == 5 and jeu.mobs.back().species.id == "bourgeon", "Premier semis éclos et second bourgeon fermé")
	jeu._combat.hit(reine, reine.hp)
	jeu.step(GameSession.STEP)
	_verifier(jeu.mobs.size() == 3 and jeu.mobs[0].species.id == "pom", "Les Pom survivent à Azalée, les bourgeons fanent")

func _citadelle() -> void:
	var jeu := _rencontre(["noctin", "frisson", "aimantin"])
	var ombre := jeu.mobs[0]
	var fantome := jeu.mobs[1]
	var aimant := jeu.mobs[2]
	jeu._combat.hit(ombre, 200, true)
	jeu._combat.hit(ombre, 5)
	_verifier(ombre.charges == 1 and ombre.hp == ombre.max_hp - 5, "Seuls les tirs directs dissipent les leurres")
	jeu._combat.hit(fantome, 10)
	jeu._combat.hit(fantome, 200)
	_verifier(not fantome.targetable and fantome.hp == fantome.max_hp - 10, "La phase suit le premier impact")
	_avancer(jeu, 1.2)
	jeu._combat.hit(fantome, 1)
	_verifier(fantome.targetable and fantome.distance > 150, "Frisson progresse et reste vulnérable à la réapparition")
	var ville := CityState.new(Luma.campaign())
	var luciole := TowerState.new(0, Vector2.ZERO, JARDIN.tower("luciole"), ville)
	var comete := TowerState.new(1, Vector2.ZERO, JARDIN.tower("comete"), ville)
	jeu._combat.resolve(0, jeu.time, jeu.mobs, [luciole, comete])
	_verifier(luciole.target == aimant and comete.target == fantome, "Aimantin détourne uniquement les tirs directs")
	aimant.disable_field(jeu.time, 2)
	jeu._combat.resolve(0, jeu.time, jeu.mobs, [luciole])
	_verifier(luciole.target == fantome and THEME.creatures.aimantin.frame(aimant, jeu.time) != THEME.creatures.aimantin.right, "Aimant coupé et ciblage libéré")
	jeu = _rencontre(["umbro"])
	var umbro := jeu.mobs[0]
	var pom := jeu.mobs[1]
	jeu._combat.hit(pom, 10)
	_verifier(pom.hp == pom.max_hp and umbro.shield == null, "Escorte protégée, Umbro exposé")
	jeu._combat.hit(umbro, 11000)
	_avancer(jeu, 0.9)
	_verifier(umbro.hp > umbro.max_hp - 11000 and umbro.phase == "heal" and not pom.shield, "Régénération sans champ")
	jeu._combat.hit(umbro, umbro.hp - 800)
	_avancer(jeu, 1.0)
	_verifier(umbro.charging and umbro.hp == 800, "Charge sans retour à la régénération")

func _vol() -> void:
	var jeu := _rencontre(["chapardeur"], 7)
	var voleur := jeu.mobs[0]
	jeu._combat.hit(voleur, 15)
	_avancer(jeu, 7.2)
	_verifier(jeu.life == 12 and jeu.gold == 0 and voleur.stolen == 7 and voleur.returning and voleur.hp == voleur.max_hp - 15, "Demi-tour sans perte de cœur, sac borné par la bourse")
	jeu._combat.hit(voleur, 500)
	jeu.step(GameSession.STEP)
	_verifier(jeu.state == "won" and jeu.gold == 7 and jeu.current_wave.income == 0, "Récupération du sac sans gain supplémentaire")
	jeu = _rencontre(["fourgon"])
	_avancer(jeu, 16.2)
	_verifier(jeu.state == "wave" and jeu.life == 12 and jeu.mobs.size() == 2 and jeu.gold == 50, "Deux fuyards à la serre")
	_avancer(jeu, 7.5)
	_verifier(jeu.state == "won" and jeu.life == 12 and jeu.gold == 50 and jeu.current_wave.income == -50, "La vague attend la fuite et déduit le vol définitif")
