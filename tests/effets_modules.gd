extends SceneTree
## Tests déterministes des deux emplacements et des interactions entre modules.
const JARDIN := preload("res://content/levels/jardin.tres")
var erreurs := 0
var route: GroundPath
var ville := CityState.new(Luma.campaign())

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _initialize() -> void:
	var courbe := PackedVector2Array([Vector2.ZERO, Vector2(1600, 0)])
	route = GroundPath.new(courbe, .8)
	ville.restore(PackedStringArray(ville.sites.keys()), null, {"givre": {}, "comete": {}})
	ville.skins.unlock_all()
	ville.research.restore_collection({}, null, PackedStringArray(Research.MODULES.keys()))
	_montage()
	_degats()
	_synergies()
	_conditions_des_modules()
	_harmonie()
	_specialistes()
	_roles()
	_detonateur()
	_neutralisation_iem()
	_lampion()
	_frisson()
	_prix()
	_coup_de_grace()
	_mines_de_passage()
	_synergies_zone()
	_combinaisons()
	quit(int(erreurs > 0))

func _montage() -> void:
	var plateau := BoardLayout.new(route)
	plateau.add_slot(Vector2(200, 0))
	plateau.add_slot(Vector2(300, 0))
	var s := Luma.new_session()
	s.profile.wallet = GoldWallet.new(2000)
	s.profile.city = ville
	s.start(JARDIN, plateau)
	var recherche := ville.research
	_verifier(s.game.build(0, "luciole"), "Luciole de référence")
	s.select_slot(0)
	s.menu("city")
	s.menu("workshop")
	_verifier(not s.equip_module("luciole", 0, "M004") and not s.equip_module("luciole", 0, "M004", true), "Aucun emplacement avant déblocage à l’usine")
	s.back()
	s.menu("factory")
	_verifier(s.upgrade_model("luciole", "modules") and ville.module_slots("luciole") == 1 and ville.module_slots("givre") == 0, "Premier emplacement acheté pour Luciole")
	s.back()
	s.menu("workshop")
	_verifier(not s.equip_module("givre", 0, "M085"), "Les emplacements sont propres à chaque tour")
	_verifier(s.equip_module("luciole", 0, "M004") and not s.equip_module("luciole", 1, "M003"), "Deuxième emplacement encore verrouillé")
	s.back()
	s.menu("factory")
	_verifier(s.upgrade_model("luciole", "modules") and not s.upgrade_model("luciole", "modules") and ville.module_slots("luciole") == 2, "Deuxième emplacement au maximum")
	s.back()
	s.menu("workshop")
	_verifier(not s.equip_module("luciole", -1, "M004") and not s.equip_module("luciole", 2, "M004"), "Deux emplacements exactement")
	_verifier(not s.equip_module("luciole", 0, "M029") and not s.equip_module("luciole", 0, "inconnu"), "Compatibilité et possession")
	_verifier(not s.equip_module("luciole", 1, "M004"), "Une seule copie par tour")
	_verifier(s.equip_module("luciole", 1, "M003"), "Deuxième emplacement")
	_verifier(s.equip_module("luciole", 1, "M006", true), "Modification locale")
	_verifier(s.game.build(1, "luciole") and s.game.towers[1].modules[1] == "M003" and s.selected.modules[1] == "M006", "Le socle ne modifie pas le modèle")
	var sauvegarde := Preferences.new("user://montage_%d.cfg" % OS.get_process_id())
	_verifier(sauvegarde.save(s, JARDIN.id) == OK, "Écriture du montage")
	var lu := Luma.new_session()
	sauvegarde.read(lu, JARDIN.id)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(sauvegarde._path))
	var paire := PackedStringArray(["M004","M003"])
	_verifier(lu.city.research.loadout("luciole") == paire, "Les deux choix du modèle persistent")
	var etape := LevelCheckpoint.new(s.wallet, ville, s.collection)
	_verifier(s.equip_module("luciole", 0, "M004") and s.game.towers[1].modules[0].is_empty(), "Retrait gratuit")
	_verifier(s.selected.modules == PackedStringArray(["M004", "M006"]), "La personnalisation du socle est préservée")
	etape.restore(s.wallet, ville, s.collection)
	_verifier(recherche.loadout("luciole") == paire, "Restauration après défaite")
	_verifier(s.equip_module("luciole", 1, "M003", true) and s.selected.custom_modules.is_empty(), "Retour au montage du modèle")
	s.back()
	s.back()
	s.launch()
	_verifier(s.selected == null and s.game.towers[0].fitted == paire and not s.equip_module("luciole", 0, "M004"), "Montage figé pendant la vague")
	recherche.restore_equipment({"luciole": PackedStringArray(["M004", "M004", "M006"]), "givre": PackedStringArray(["M085"])}, ville.module_slots)
	_verifier(recherche.loadout("luciole") == PackedStringArray(["M004",""]) and recherche.loadout("givre") == PackedStringArray(Research.EMPTY), "Données invalides ou verrouillées filtrées")

func _tour(modele: String, a: String, b: String) -> TowerState:
	var tour := TowerState.new(0, Vector2(220, 0), JARDIN.tower(modele), ville)
	tour.custom_modules = PackedStringArray([a,b])
	tour.prepare_wave()
	return tour

func _cible(id: int, espece: String, distance: float) -> MobState:
	var mob := MobState.new(id, load("res://content/species/%s.tres" % espece), 10, 0, Vector2.ZERO)
	mob.place(route, distance)
	return mob

func _degats() -> void:
	var jeu := Combat.new(route, MatchEvents.new())
	var tour := _tour("luciole", "M003", "M004")
	var cible := _cible(1, "pom", 200)
	jeu.resolve(0, 1, [cible], [tour])
	_verifier(cible.hp == cible.max_hp - 17, "Impact de base plus pointe")
	tour.cooldown = 0
	jeu.resolve(0, 1.5, [cible], [tour])
	_verifier(cible.hp == cible.max_hp - 35, "Acharnement et pointe ensemble")
	var perle := _cible(2, "perline", 200)
	tour = _tour("luciole", "M002", "M001")
	jeu.resolve(0, 2, [perle], [tour])
	_verifier(perle.charges == 4 and perle.hp == perle.max_hp and not perle.marks.has("burn") and not perle.marks.has("rest"), "Aucun effet sur une perle absorbée")
	tour = _tour("givre", "M085", "M093")
	jeu.resolve(0, 3, [cible], [tour])
	cible.advance(route, GameSession.STEP, 3.1)
	_verifier(is_equal_approx(cible.slow, .43), "Impulsion renforcée")
	cible.advance(route, GameSession.STEP, 4.5)
	_verifier(is_equal_approx(cible.slow, .27), "Relais du ralentissement faible")
	tour = _tour("givre", "M032", "M085")
	_verifier(is_equal_approx(tour.radius, tour.rank.radius), "Cœur dense préserve le rayon de Givre")
	tour = _tour("comete", "M029", "M004")
	var voisin := _cible(3,"carapace",215)
	var vie := cible.hp
	jeu.resolve(0, 5, [cible,voisin], [tour])
	jeu.resolve(.8, 5.8, [cible,voisin], [tour])
	_verifier(cible.hp == vie - 43 and voisin.hp == voisin.max_hp - 52, "Bonus collectif, pointe uniquement sur la cible")

func _synergies() -> void:
	var jeu := Combat.new(route, MatchEvents.new())
	var cible := _cible(1, "pom", 200)
	var luciole := _tour("luciole", "M001", "M022")
	jeu.resolve(0, 0, [cible], [luciole])
	cible.heal(10, .1)
	_verifier(cible.hp == cible.max_hp - 11, "Les soins sont réduits de 75 % avec arrondi au supérieur")
	jeu.resolve(0, .5, [cible], [luciole])
	_verifier(cible.hp == cible.max_hp - 12, "Premier dégât de brûlure")
	luciole = _tour("luciole", "M083", "")
	jeu.resolve(0, .6, [cible], [luciole])
	_verifier(cible.hp == cible.max_hp - 31 and not cible.marks.has("burn"), "Fusion consomme les trois ticks restants")

	var apres := cible.hp
	cible.heal(8, 3.0)
	_verifier(cible.hp == apres + 8, "Après trois secondes, la cible retrouve ses soins")
	var givre := _tour("givre", "M089", "M090")
	luciole = _tour("luciole", "", "")
	cible.hp = 25
	jeu.resolve(0, 3, [cible], [givre, luciole])
	_verifier(cible.hp == 0 and is_equal_approx(givre.cooldown, .84 * givre.period), "Fenêtre de tir et récupération sur élimination")

	var porteur := _cible(2, "boreole", 700)
	var protege := _cible(3, "pom", 415)
	protege.shield = porteur
	givre = _tour("givre", "M092", "")
	jeu.resolve(0, 4, [porteur, protege], [givre])
	_verifier(is_equal_approx(porteur.disabled_until, 6.025) and protege.hp == protege.max_hp - 6, "Champ coupé à distance avant les dégâts")

func _conditions_des_modules() -> void:
	var combat := Combat.new(route, MatchEvents.new())
	var cible := _cible(1, "pom", 200)
	var relais := _tour("luciole", "M073", "")
	var voisine := _tour("luciole", "", "")
	voisine.slot = 1
	combat.resolve(0, 0, [cible], [relais, voisine])
	combat.resolve(0, .1, [cible], [relais, voisine])
	cible.advance(route, 0, .2)
	_verifier(is_equal_approx(cible.slow, .6885), "Frein à retardement fonctionne aussi dans deux zones superposées")
	cible.freeze(.2)
	combat.resolve(0, .3, [cible], [_tour("canon", "M075", "")])
	_verifier(cible.slow == 0 and cible.is_frozen(.3), "Brise-glace retire le freinage temporaire et préserve le bloc")

	var acide := _tour("canon", "M076", "")
	cible = _cible(2, "carapace", 200)
	combat.resolve(0, 1, [cible], [acide])
	var avant := cible.hp
	combat.resolve(0, 1.1, [cible], [_tour("canon", "", "")])
	var tir_simple := avant - cible.hp
	avant = cible.hp
	combat.resolve(0, 1.2, [cible], [_tour("canon", "M076", "")])
	_verifier(avant - cible.hp > tir_simple, "Seul un nouvel impact équipé déclenche Réaction acide")

	var porteur := _cible(3, "boreole", 200)
	combat.resolve(0, 2, [porteur], [_tour("givre", "M087", "")])
	_verifier(is_equal_approx(porteur.disabled_until, 3.35), "Contrecoup coupe aussi un champ isolé")
	for modele in ["iem", "inhibitrice"]:
		for id in ["M085", "M093"]:
			var tour := _tour(modele, id, "")
			cible = _cible(4, "pom", 200)
			combat.resolve(0, 3, [cible], [tour])
			cible.advance(route, 0, 3.1)
			_verifier(cible.slow > 0, "%s freine dès l’impact de %s" % [id, modele])
			cible.advance(route, 0, 3.1 + tour.definition.attack.duration)
			_verifier((cible.slow > 0) == (id == "M093"), "Seule Onde résiduelle prolonge le freinage • " + modele)

func _specialistes() -> void:
	var jeu := Combat.new(route, MatchEvents.new())
	var cible := _cible(1, "pom", 220)
	cible.slow_down(.5, 6)
	cible.advance(route, 0, 1)
	var luciole := _tour("luciole", "M080", "M001")
	jeu.resolve(0, 1, [cible], [luciole])
	_verifier(cible.hp == cible.max_hp - 20 and cible.marks.burn == 5, "Hors saison augmente les dégâts et prolonge la brûlure de deux secondes")
	luciole.cooldown = 0
	jeu.resolve(0, 1.2, [cible], [luciole])
	_verifier(cible.marks.burn == 7, "Le deuxième tir prolonge à nouveau la brûlure")

	var centre := _cible(2, "pom", 300)
	var bord := _cible(3, "pom", 402)
	var voisin := _cible(4, "pom", 450)
	var comete := _tour("comete", "M032", "")
	jeu.effects.advance(jeu, route, [centre, bord, voisin], [comete])
	var tir := Projectile.new(comete, centre, .2)
	BlastEffects.blast(jeu, tir)
	_verifier(is_equal_approx(tir.radius, comete.rank.blast) and centre.hp == centre.max_hp - 56 and bord.hp == bord.max_hp - 40, "Cœur dense conserve les bords et renforce le centre")

	comete = _tour("comete", "M081", "")
	jeu.effects.advance(jeu, route, [centre, voisin], [comete])
	BlastEffects.blast(jeu, Projectile.new(comete, centre, .2))
	_verifier(voisin.hp == voisin.max_hp, "Un premier impact isolé prépare Tir de réglage")
	comete.aim = route.ground_delta(comete.position, centre.position)
	jeu.launch_projectile(comete, centre, .2, INF, comete.damage)
	_verifier(jeu.projectiles.size() == 3 and voisin.hp == voisin.max_hp, "Trois projectiles partent avant les impacts")
	jeu._advance_projectiles(.2)
	_verifier(voisin.hp == voisin.max_hp - 23, "Un éclat latéral atteint la cible hors du rayon principal")

	var artillerie := _tour("artillerie", "M040", "")
	var loin := _cible(5, "carapace", 1600)
	var pres := _cible(6, "carapace", 220)
	artillerie.aim = route.ground_delta(artillerie.position, loin.position)
	jeu.effects.advance(jeu, route, [loin], [artillerie])
	BlastEffects.blast(jeu, Projectile.new(artillerie, loin, .2))
	artillerie.aim = route.ground_delta(artillerie.position, pres.position)
	jeu.effects.advance(jeu, route, [pres], [artillerie])
	BlastEffects.blast(jeu, Projectile.new(artillerie, pres, .2))
	_verifier(loin.max_hp - loin.hp > pres.max_hp - pres.hp and loin.max_hp - loin.hp > artillerie.damage, "Longue course amplifie les tirs lointains d’Artillerie")

	for distance in [3000, 10000]:
		var victime := _cible(7, "carapace", 220)
		victime.position = artillerie.position + Vector2(distance, 0)
		artillerie.aim = route.ground_delta(artillerie.position, victime.position)
		jeu.effects.advance(jeu, route, [victime], [artillerie])
		BlastEffects.blast(jeu, Projectile.new(artillerie, victime, .2))
		_verifier(victime.max_hp - victime.hp == roundi(artillerie.damage * 1.32), "Longue course plafonne à 3 000 unités")

func _roles() -> void:
	var combat := Combat.new(route, MatchEvents.new())
	var canon := _tour("canon", "M077", "")
	var cible := _cible(1, "pom", 270)
	cible.armor = 64
	_verifier(combat.hit(cible, 35) == 1 and combat.hit(cible, 120) == 56, "Le blindage absorbe les petits coups")
	cible.armor = 0
	combat.resolve(0, 1, [cible], [canon])
	var charge := roundi(_tour("luciole", "", "").damage * .60)
	_verifier(cible.marks.get("bomb", 0) == charge and charge < canon.damage * .60, "Même référence pour Détonateur sur le Canon")
	var voisin := _cible(2, "pom", 250)
	combat.resolve(0, 1.1, [voisin, cible], [_tour("luciole", "", "")])
	_verifier(voisin.max_hp - voisin.hp == charge, "Un autre modèle amorce la charge une seule fois")
	var regen := _cible(3, "pom", 205)
	regen.regen = 20
	regen.hp -= 100
	regen.advance(route, GameSession.STEP, .1)
	_verifier(regen.hp == regen.max_hp - 80, "Le groupe régénère ses PV")
	combat.resolve(0, .2, [regen], [_tour("inhibitrice", "", "")])
	var vie := regen.hp
	regen.advance(route, GameSession.STEP, .3)
	_verifier(regen.hp == vie and regen.inhibited_until > .3, "L’impulsion interrompt la régénération")
	var noctin := _cible(4, "noctin", 205)
	combat.resolve(0, .4, [noctin], [_tour("iem", "", "")])
	_verifier(noctin.charges == 0, "Impulsion IEM sur la protection de Noctin")
	var ligne: Array[MobState] = [_cible(5, "pom", 260), _cible(6, "pom", 340)]
	combat.resolve(0, .5, ligne, [_tour("railgun", "", "")])
	_verifier(ligne.all(func(m): return m.hp < m.max_hp), "Railgun traverse les cibles alignées")
	var rapide := _cible(8, "pom", 200)
	rapide.haste = 3.05
	rapide.slow_down(.5, 5)
	rapide.advance(route, .1, 1)
	_verifier(is_equal_approx(rapide.speed_now, rapide.species.speed * 3.05 * .5), "Le ralentissement se combine avec le vent")

	rapide.armor = 40
	rapide.momentum_armor = 260
	_verifier(rapide.impact_armor() < 50, "Le froid affaiblit le blindage lié à l’élan")
	rapide.thaw()
	rapide.advance(route, .1, 1.1)
	_verifier(rapide.impact_armor() == 300, "Le blindage revient à pleine vitesse")

func _detonateur() -> void:
	var plateau := BoardLayout.new(route)
	plateau.add_slot(Vector2(220, 0))
	var session := Luma.new_session()
	session.profile.wallet = GoldWallet.new(1000)
	session.profile.city = ville
	session.start(JARDIN, plateau)
	var jeu := session.game
	_verifier(jeu.build(0, "luciole") and jeu.equip_module("luciole", 0, "M077", jeu.towers[0])
		and jeu.launch(), "Luciole avec Détonateur")
	var tour := jeu.towers[0]
	var avant := _cible(1, "pom", 270)
	jeu._combat.resolve(0, 1, [avant], jeu.towers)
	_verifier(jeu.improve(0), "Amélioration pendant la vague")
	var apres := _cible(2, "pom", 300)
	tour.cooldown = 0
	jeu._combat.resolve(0, 2, [apres], jeu.towers)
	_verifier(avant.marks.get("bomb") == ville.detonator_damage(0)
		and apres.marks.get("bomb") == ville.detonator_damage(1), "Chaque charge conserve le rang du tir qui l’a posée")
	var donnees := Preferences.RunSnapshot.capture(session)
	donnees.towers[donnees.slots[0]].charge_damage = ville.detonator_damage(0)
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.gold)
	copie.profile.city = ville
	_verifier(Preferences.RunSnapshot.resume(copie, JARDIN, plateau, donnees)
		and copie.game.towers[0].charge_damage == ville.detonator_damage(1), "La reprise ignore les dégâts périmés des anciennes sauvegardes")

func _neutralisation_iem() -> void:
	var combat := Combat.new(route, MatchEvents.new())
	var iem := _tour("iem", "M087", "M094")
	var limite := iem.position.x + iem.radius
	var source := _cible(1, "boreole", limite - 20)
	var voisine := _cible(2, "boreole", limite + 20)
	var distante := _cible(3, "boreole", limite + 120)
	combat.resolve(0, 1, [source, voisine, distante], [iem])
	_verifier(is_equal_approx(voisine.disabled_until, 2.08) and distante.field_active(1),
		"Contrecoup se propage hors de la portée de l’IEM sans réaction en chaîne")
	_verifier(iem.counters.charges == 2, "Aimant à éclats compte les deux champs coupés, y compris par Contrecoup")
	iem = _tour("iem", "M091", "M094")
	source = _cible(4, "boreole", 300)
	var protege := _cible(5, "pom", 310)
	protege.shield = source
	combat.resolve(0, 2, [protege, source], [iem])
	_verifier(is_equal_approx(source.disabled_until, 4.97) and iem.counters.charges == 1,
		"Fausse sortie et Aimant à éclats comptent une seule coupure même si le protégé est touché en premier")
	iem.cooldown = 0
	combat.resolve(0, 2.5, [source], [iem])
	_verifier(iem.counters.charges == 0, "Un champ déjà coupé ne recharge pas l’IEM")
	iem.cooldown = 0
	combat.resolve(0, 5, [source], [iem])
	_verifier(is_equal_approx(source.disabled_until, 6.62) and iem.counters.charges == 1,
		"La deuxième coupure de Fausse sortie dure 1,62 s")

func _lampion() -> void:
	var jeu := Simulation.new(JARDIN, BoardLayout.new(route), Luma.campaign())
	var combat := Combat.new(route, MatchEvents.new())
	var lampion := _cible(1, "lampion", 205)
	var allie := _cible(2, "pom", 260)
	jeu.mobs.assign([lampion, allie])
	jeu.time = 1.2
	Encounters.fields(jeu)
	_verifier(lampion.field_active(jeu.time) and allie.boosted, "Lampion accélère son escorte")

	combat.resolve(0, jeu.time, jeu.mobs, [_tour("iem", "", "")])
	Encounters.fields(jeu)
	_verifier(lampion.field_active(jeu.time) and allie.boosted, "L'IEM native laisse la bioluminescence active")
	var inhibitrice := _tour("inhibitrice", "", "")
	combat.resolve(0, jeu.time, jeu.mobs, [inhibitrice])
	Encounters.fields(jeu)
	_verifier(not lampion.field_active(jeu.time) and not allie.boosted, "L'inhibitrice éteint Lampion et coupe son aura")
	jeu.time = 3.3
	Encounters.fields(jeu)
	_verifier(not lampion.field_active(jeu.time) and not allie.boosted, "Inhibition durant 2,2 secondes")
	jeu.time = 3.5
	Encounters.fields(jeu)
	_verifier(lampion.field_active(jeu.time) and allie.boosted, "L'aura revient après l'inhibition")

	inhibitrice = _tour("inhibitrice", "M094", "")
	combat.resolve(0, jeu.time, [lampion], [inhibitrice])
	_verifier(inhibitrice.counters.charges == 1, "Aimant à éclats compte toujours la neutralisation du Lampion")

func _frisson() -> void:
	var combat := Combat.new(route, MatchEvents.new())
	var fantome := _cible(1, "frisson", 205)
	combat.resolve(0, 1, [fantome], [_tour("iem", "", "")])
	_verifier(fantome.phase == "ghost", "L'IEM native laisse Frisson déclencher sa phase fantôme")
	var vie := fantome.hp
	combat.resolve(0, 1.1, [fantome], [_tour("inhibitrice", "", "")])
	_verifier(fantome.phase == "ghost" and fantome.hp == vie, "Une phase fantôme déjà active reste invulnérable")
	combat.resolve(0, 1.2, [fantome], [_tour("iem", "M091", "")])
	_verifier(fantome.targetable, "Fausse sortie neutralise toujours la phase fantôme")

	var frisson := _cible(2, "frisson", 205)
	combat.resolve(0, 2, [frisson], [_tour("inhibitrice", "", "")])
	_verifier(frisson.targetable and is_equal_approx(frisson.inhibited_until, 4.2), "L'inhibitrice empêche la transformation durant 2,2 secondes")
	combat.resolve(0, 4.1, [frisson], [])
	combat.hit(frisson, 1)
	_verifier(frisson.targetable, "Les coups suivants ne déclenchent pas la phase pendant l'inhibition")
	combat.resolve(0, 4.3, [frisson], [])
	combat.hit(frisson, 1)
	_verifier(frisson.phase == "ghost", "Frisson retrouve son réflexe après l'inhibition")

func _prix() -> void:
	ville.research.equipment.luciole = PackedStringArray(["M102", "M004"])
	var plateau := BoardLayout.new(route)
	plateau.add_slot(Vector2.ZERO)
	plateau.add_slot(Vector2(300, 0))
	var session := Luma.new_session()
	session.profile.city = ville
	session.profile.wallet = GoldWallet.new(200)
	session.start(JARDIN, plateau)
	var jeu := session.game
	_verifier(jeu.build(0, "luciole") and jeu.build(1, "luciole"), "Paire de tours")
	_verifier(jeu.towers[0].upgrade_cost == 95 and jeu.towers[1].upgrade_cost == 67, "Remise de groupe, arrondi supérieur")
	var manques: Array[int] = []
	session.refused.connect(func(motif, _modele, manque):
		if motif == GameSession.Refusal.MISSING_GOLD:
			manques.append(manque))
	session.select_slot(1)
	session.improve()
	_verifier(manques == [17] and jeu.gold == 50, "Le montant manquant tient compte de la remise M102")
	session.wallet.credit(300)
	_verifier(jeu.improve(1) and jeu.refund(1) == 142 and jeu.towers[1].upgrade_cost == 98, "Remise au rang suivant, remboursement réel")
	var sauvegarde := Preferences.RunSnapshot.capture(session)
	var reprise := Luma.new_session()
	reprise.profile.city = ville
	reprise.profile.wallet = GoldWallet.new(jeu.gold)
	_verifier(Preferences.RunSnapshot.resume(reprise, JARDIN, plateau, sauvegarde)
			and reprise.game.towers[1].upgrade_cost == 98 and reprise.game.improve(1)
			and reprise.game.refund(1) == 240, "La remise et le prix payé survivent à la reprise")
	_verifier(jeu.sell(1) and jeu.build(1, "luciole") and jeu.towers[1].upgrade_cost == 95, "Revente sans arbitrage")
	_verifier(jeu.gold == 350 and jeu.tower_spending == 150, "Dépenses nettes")

func _harmonie() -> void:
	var tour := _tour("luciole", Research.HARMONY, "")
	var tours: Array[TowerState] = [tour, null]
	var jeu := Combat.new(route, MatchEvents.new())
	var modeles := ["luciole", "givre", "comete", "canon", "sniper", "railgun"]
	for i in modeles.size() + 1:
		if i > 0:
			var autre := _tour(modeles[i - 1], "", "")
			autre.position = Vector2(10000, 10000)
			tours.append(autre)
		var nombre := clampi(i, 1, 5)
		tour.cooldown = 0
		jeu.resolve(0, float(i), [_cible(i + 1, "carapace", 220)], tours)
		_verifier(is_equal_approx(tour.cooldown, tour.period / (1.0 + .08 * nombre)), "Harmonie · %d modèles au palier %d" % [i, nombre])
	# Une vente retire le bonus quand le dernier exemplaire disparaît.
	tours.remove_at(tours.size() - 1)
	tours.remove_at(tours.size() - 1)
	tour.cooldown = 0
	jeu.resolve(0, 8, [_cible(100, "carapace", 220)], tours)
	_verifier(is_equal_approx(tour.cooldown, tour.period / 1.32), "Harmonie recalculée après les ventes")

func _coup_de_grace() -> void:
	var jeu := Combat.new(route, MatchEvents.new())
	var tour := _tour("luciole", "M011", "")
	var cible1 := _cible(1, "pom", 200)
	cible1.hp = 1
	jeu.resolve(0, 1.0, [cible1], [tour])
	_verifier(is_equal_approx(tour.cooldown, tour.period / 1.2) and is_equal_approx(tour.counters.get("grace", 0.0), 6.0), "Coup de grâce · +20 % de cadence pendant 5 s")
	var cible2 := _cible(2, "pom", 200)
	cible2.hp = 1
	tour.cooldown = 0
	jeu.resolve(0, 2.0, [cible2], [tour])
	_verifier(is_equal_approx(tour.cooldown, tour.period / 1.2) and is_equal_approx(tour.counters.get("grace", 0.0), 11.0), "Coup de grâce · cumule la durée (+5 s) sans cumuler le pourcentage")
	var cible3 := _cible(3, "carapace", 200)
	tour.cooldown = 0
	jeu.resolve(0, 10.5, [cible3], [tour])
	_verifier(is_equal_approx(tour.cooldown, tour.period / 1.2), "Coup de grâce · toujours actif pendant la durée cumulée")
	tour.cooldown = 0
	jeu.resolve(0, 11.0, [cible3], [tour])
	_verifier(is_equal_approx(tour.cooldown, tour.period), "Coup de grâce · retour à la cadence normale après expiration")

func _mines_de_passage() -> void:
	var jeu := Combat.new(route, MatchEvents.new())
	var tour := _tour("canon", "M055", "")
	jeu.resolve(0, 0.0, [], [tour])
	jeu.resolve(0, 4.9, [], [tour])
	_verifier(tour.counters.get("mines", []).is_empty(), "Mine de passage · aucune mine avant 5 s sans cible")
	jeu.resolve(0, 5.0, [], [tour])
	_verifier(tour.counters.get("mines", []).size() == 1, "Mine de passage · première mine posée à 5 s")
	jeu.resolve(0, 9.9, [], [tour])
	_verifier(tour.counters.get("mines", []).size() == 1, "Mine de passage · attente de 5 s entre deux mines")
	jeu.resolve(0, 10.0, [], [tour])
	_verifier(tour.counters.get("mines", []).size() == 2, "Mine de passage · deuxième mine posée à 10 s")
	jeu.resolve(0, 15.0, [], [tour])
	jeu.resolve(0, 25.0, [], [tour])
	var mines: Array = tour.counters.get("mines", [])
	_verifier(mines.size() == 3, "Mine de passage · plafonnée à 3 mines actives")
	var cible := _cible(1, "carapace", mines[0].position.x)
	var voisin := _cible(2, "carapace", mines[0].position.x + 60)
	tour.cooldown = 10.0
	jeu.resolve(0, 26.0, [cible, voisin], [tour])
	var attendu := roundi(tour.damage * 1.50)
	_verifier(mines.size() == 2 and cible.max_hp - cible.hp == attendu and voisin.max_hp - voisin.hp == attendu, "Mine de passage · explosion en zone à 150 % au passage d’un ennemi")
	jeu.resolve(0, 32.0, [cible], [tour])
	_verifier(mines.size() == 2, "Mine de passage · aucune pose tant qu’un ennemi est à portée")
	jeu.resolve(0, 33.0, [], [tour])
	jeu.resolve(0, 37.9, [], [tour])
	_verifier(mines.size() == 2, "Mine de passage · repart à 5 s après le départ des ennemis")
	jeu.resolve(0, 38.0, [], [tour])
	_verifier(mines.size() == 3, "Mine de passage · recharge une mine après 5 s d’accalmie")

func _synergies_zone() -> void:
	var jeu := Combat.new(route, MatchEvents.new())
	var cible := _cible(1, "carapace", 260)
	var baliseur := _tour("luciole", "M079", "")
	baliseur.build_id = 1
	jeu.resolve(0, 0.0, [cible], [baliseur])
	_verifier(is_equal_approx(cible.marks.get("beacon", 0.0), 2.5), "Balise de tir · marque posée pour 2,5 s")

	var sniper := _tour("sniper", "", "")
	sniper.build_id = 2
	var avant := cible.hp
	jeu.resolve(0, 0.1, [cible], [sniper])
	_verifier(avant - cible.hp == sniper.damage, "Balise de tir · ne renforce pas un tir monocible")

	var artillerie := _tour("artillerie", "", "")
	artillerie.build_id = 3
	avant = cible.hp
	jeu.time = 0.2
	jeu.effects.advance(jeu, route, [cible], [artillerie])
	BlastEffects.blast(jeu, Projectile.new(artillerie, cible, .2))
	_verifier(avant - cible.hp == roundi(artillerie.damage * 1.27), "Balise de tir · renforce Artillerie de 27 %")

	var railgun := _tour("railgun", "", "")
	railgun.build_id = 4
	avant = cible.hp
	jeu.resolve(0, 0.3, [cible], [railgun])
	_verifier(avant - cible.hp == roundi(railgun.damage * 1.27), "Balise de tir · renforce Railgun de 27 %")

	var iem := _tour("iem", "", "")
	iem.build_id = 5
	avant = cible.hp
	jeu.resolve(0, 0.4, [cible], [iem])
	_verifier(avant - cible.hp == roundi(iem.damage * 1.27), "Balise de tir · renforce une impulsion (Tour IEM) de 27 %")

	avant = cible.hp
	jeu.effects.ground_zones.append({"point": cible.position, "radius": 80.0, "next": 0.5, "left": 1, "damage": 20, "fire": true, "start": 0.0})
	jeu.resolve(0, 0.5, [cible], [])
	_verifier(avant - cible.hp == roundi(20 * 1.27), "Balise de tir · renforce les zones au sol")

	avant = cible.hp
	jeu.effects.area(jeu, cible.position, 90.0, 30)
	_verifier(avant - cible.hp == roundi(30 * 1.27), "Balise de tir · renforce les explosions de modules et mines")

	var devant := _cible(2, "carapace", 280)
	var derriere := _cible(3, "carapace", 360)
	derriere.marks.beacon = 3.0
	var sniper_cone := _tour("sniper", "M026", "")
	sniper_cone.build_id = 6
	sniper_cone.priority = TowerState.NEAREST
	avant = derriere.hp
	jeu.resolve(0, 1.4, [devant, derriere], [sniper_cone])
	_verifier(avant - derriere.hp == roundi(roundi(sniper_cone.damage * .32) * 1.27), "Balise de tir · renforce Éventail")

	avant = cible.hp
	jeu.abilities.casts.append({"kind": TowerRank.CARPET, "origin": Vector2.ZERO, "points": PackedVector2Array([cible.position]),
			"start": 1.0, "portal": 0, "distance": cible.distance, "damage": 40, "radius": 80.0, "index": 0, "next": 1.5})
	jeu.resolve(0, 1.5, [cible], [])
	_verifier(avant - cible.hp == roundi(40 * 1.27), "Balise de tir · renforce Tapis de bombes")

	# Tir combiné (M082) sur toutes les sources de dégâts de zone, sans auto-déclenchement.
	var c2 := _cible(10, "carapace", 260)
	var luciole_simple := _tour("luciole", "", "")
	luciole_simple.build_id = 10
	jeu.resolve(0, 5.0, [c2], [luciole_simple])
	_verifier(not c2.marks.has("heavy"), "Tir combiné · un tir monocible ne pose pas la marque")

	var combinee := _tour("luciole", "M082", "")
	combinee.build_id = 11
	jeu.time = 5.5
	jeu.effects.advance(jeu, route, [c2], [artillerie])
	BlastEffects.blast(jeu, Projectile.new(artillerie, c2, .2))
	avant = c2.hp
	jeu.resolve(0, 5.6, [c2], [combinee])
	_verifier(avant - c2.hp == roundi(combinee.damage * 1.54) and is_equal_approx(combinee.cooldown, combinee.period * 1.15)
			and not c2.marks.has("heavy"), "Tir combiné · déclenché par Artillerie et consommé une fois")

	var givre := _tour("givre", "", "")
	givre.build_id = 12
	jeu.resolve(0, 6.0, [c2], [givre])
	combinee.cooldown = 0
	avant = c2.hp
	jeu.resolve(0, 6.1, [c2], [combinee])
	_verifier(avant - c2.hp == roundi(combinee.damage * 1.54), "Tir combiné · déclenché par une impulsion (Givre)")

	var sniper_m082 := _tour("sniper", "M082", "")
	sniper_m082.build_id = 13
	railgun.cooldown = 0
	jeu.resolve(0, 7.0, [c2], [railgun])
	avant = c2.hp
	jeu.resolve(0, 7.1, [c2], [sniper_m082])
	_verifier(avant - c2.hp == roundi(sniper_m082.damage * 1.54), "Tir combiné · déclenché par Railgun")

	var railgun_solo := _tour("railgun", "M082", "")
	railgun_solo.build_id = 14
	var c3 := _cible(11, "carapace", 260)
	avant = c3.hp
	jeu.resolve(0, 8.0, [c3], [railgun_solo])
	_verifier(avant - c3.hp == railgun_solo.damage, "Tir combiné · premier tir normal d’un Railgun seul")
	railgun_solo.cooldown = 0
	avant = c3.hp
	jeu.resolve(0, 8.5, [c3], [railgun_solo])
	_verifier(avant - c3.hp == railgun_solo.damage and is_equal_approx(railgun_solo.cooldown, railgun_solo.period),
			"Tir combiné · un Railgun seul ne s’auto-déclenche pas")

	jeu.effects.ground_zones.append({"point": c3.position, "radius": 80.0, "next": 9.0, "left": 1, "damage": 20, "fire": true, "start": 8.5})
	jeu.resolve(0, 9.0, [c3], [])
	railgun_solo.cooldown = 0
	avant = c3.hp
	jeu.resolve(0, 9.1, [c3], [railgun_solo])
	_verifier(avant - c3.hp == roundi(railgun_solo.damage * 1.54) and is_equal_approx(railgun_solo.cooldown, railgun_solo.period * 1.15),
			"Tir combiné · déclenché par une zone au sol")

	jeu.abilities.casts.append({"kind": TowerRank.CARPET, "origin": Vector2.ZERO, "points": PackedVector2Array([c3.position]),
			"start": 9.5, "portal": 0, "distance": c3.distance, "damage": 25, "radius": 80.0, "index": 0, "next": 10.0})
	jeu.resolve(0, 10.0, [c3], [])
	combinee.cooldown = 0
	avant = c3.hp
	jeu.resolve(0, 10.1, [c3], [combinee])
	_verifier(avant - c3.hp == roundi(combinee.damage * 1.54), "Tir combiné · déclenché par Tapis de bombes")

	jeu.effects.area(jeu, c3.position, 90.0, 20)
	combinee.cooldown = 0
	avant = c3.hp
	jeu.resolve(0, 10.2, [c3], [combinee])
	_verifier(avant - c3.hp == roundi(combinee.damage * 1.54), "Tir combiné · déclenché par une explosion de module ou mine")

	var perle := _cible(12, "perline", 260)
	jeu.effects.advance(jeu, route, [perle], [])
	jeu.effects.area(jeu, perle.position, 90.0, 20)
	_verifier(not perle.marks.has("heavy"), "Tir combiné · un dégât de zone absorbé ne pose pas la marque")

func _combinaisons() -> void:
	var nombre := 0
	var vus := {}
	for modele in CityState.PLAYABLE_TOWERS:
		var pieces := Research.MODULES.keys().filter(func(id): return ville.research.can_fit(modele, id))
		for a in pieces.size():
			vus[pieces[a]] = true
			for b in a:
				var tour := _tour(modele, pieces[a], pieces[b])
				var combat := Combat.new(route, MatchEvents.new())
				var cibles: Array[MobState] = [_cible(1,"pom",150), _cible(2,"carapace",215), _cible(3,"lampion",270)]
				for i in 12:
					var maintenant := i * .5
					tour.cooldown = maxf(0.0, tour.cooldown - .5)
					combat.resolve(.5, maintenant, cibles, [tour])
					for mob in cibles:
						mob.advance(route, .07, maintenant)
				_verifier(tour.last_shot >= 0 and tour.cooldown >= 0 and cibles[2].hp < cibles[2].max_hp, "Combinaison • " + str(tour.fitted))
				nombre += 1
	_verifier(vus.size() == Research.MODULES.size(), "Chaque module équipe au moins une tour jouable")
	print("%d modules • %d paires compatibles • %d erreur(s)" % [vus.size(), nombre, erreurs])
