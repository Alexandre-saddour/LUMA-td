extends SceneTree
## Vérifie la piste du bois, les images de la carte et la charge de Mycélios.

const CLAIRIERE := preload("res://scenes/niveau_06.tscn")
const IMAGES := "res://assets/bois/"
const OR_INITIAL := 2500
# Deux Lucioles spécialisées par voie, puis deux renforts pour le sprint.
# Les deux entrées sont ouvertes à partir de la quatrième vague.
const PLAN := [
	[22, 4], [], [], [23, 5], [14, 15], [], [8], [9],
]
var erreurs := 0

func _initialize() -> void:
	_jouer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(point: Vector2) -> void:
	for presse in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = presse
		root.push_input(event, true)

func _carte(carte: MapView, plateau: BoardLayout, clairiere: GroundPath) -> void:
	var route := plateau.route
	_verifier(plateau.routes.size() == 2 and plateau.routes[1].opens_at == 4, "Deuxième entrée à la vague quatre")
	for voie in plateau.routes:
		_verifier(voie.y_scale == clairiere.y_scale, "Même projection dans les bois")
	_verifier(route.sample(0).origin.is_equal_approx(carte.get_node("Acces/Entree").position), "Portail")
	_verifier(route.sample(route.length).origin.is_equal_approx(carte.get_node("Acces/Sortie").position), "Serre")
	_verifier(plateau.starters.is_empty() and plateau.slots.size() == 30, "Trente socles libres")
	var largeur: float = carte.get_node("Chemin").largeur
	var marge := INF
	for voie in plateau.routes:
		var points := PackedVector2Array()
		var croisements := 0
		for s in range(0, ceili(voie.length), 8):
			var point := voie.sample(s).origin
			for socle in plateau.slots:
				marge = minf(marge, voie.distance(point, socle))
			# Chaque boucle se recoupe une fois sur la carte actuelle.
			for i in range(points.size() - 19):
				if Geometry2D.segment_intersects_segment(points[-1], point, points[i], points[i+1]) != null:
					croisements += 1
			points.append(point)
		_verifier(croisements == 1, "Un seul croisement par boucle")
	_verifier(marge > largeur * 0.5 + 50, "Un socle empiète sur le chemin.")
	print("Bois %.2f px • Clairière %.2f px • Marge des socles %.2f px" % [route.length, clairiere.length, marge])

func _images(carte: MapView) -> void:
	for sprite in carte.find_children("*", "Sprite2D", true, false):
		var chemin: String = sprite.texture.resource_path
		if chemin not in ["res://assets/portail.webp", carte.skin.outfits.serre.resource_path]:
			_verifier(chemin.begins_with("res://assets/atlas/"), "Ancien décor • " + chemin)
	var theme := carte.skin
	for nom in theme.images:
		if nom not in ["pilote", "embleme", "socle_plus"]:
			_verifier(theme.images[nom].resource_path.begins_with(IMAGES), "Effet • " + nom)
	_verifier(theme.towers == preload("res://content/styles/orbital.tres").towers, "Tours classiques par défaut")
	for tour in theme.towers.values():
		_verifier(tour.resource_name == "Les petits pilotes", "Famille par défaut • " + tour.resource_path)
		_verifier(tour.icon is AtlasTexture and tour.icon.atlas == preload("res://assets/boutique/bleu_nuit/tours.webp"),
			"Vignettes communes • " + tour.resource_path)
		var rig: TowerSkin.Rig = tour.combat_rig()
		for pose in rig.poses:
			for image in pose:
				_verifier(image is AtlasTexture and image.atlas == rig.piece(0, "socle").atlas,
					"Une seule planche de combat • " + tour.resource_path)
	var boss := theme.creatures["mycelios"]
	_verifier(boss.right.resource_path == "res://assets/bestiaire/mycelios.webp"
		and boss.variants.mycelios_charge.resource_path == "res://assets/bestiaire/mycelios_charge.webp", "Deux poses originales de Mycélios")

func _charge(jeu: Simulation) -> void:
	var boss: Species = WaveRun.new(preload("res://content/levels/chene.tres").waves.back()).boss
	_verifier(boss.id == "mycelios" and boss.charge_factor == 1.4, "Boss de la quinzième vague")
	var route := jeu.board.route
	var mob := MobState.new(1, boss, 1, 0, route.sample(0).origin)
	var combat := Combat.new(route, MatchEvents.new())
	combat.hit(mob, boss.hp / 2 - 1)
	mob.advance(route, 1, 1)
	_verifier(not mob.charging and mob.distance == 84, "Vitesse normale au-dessus du seuil")
	combat.hit(mob, 1)
	mob.advance(route, 1, 2)
	_verifier(mob.charging and is_equal_approx(mob.distance, 84 + 117.6), "Accélération à mi-vie")
	mob.slow_down(0.5, 4)
	mob.advance(route, 1, 3)
	_verifier(is_equal_approx(mob.distance, 84 + 117.6 + 82.32), "Givre ralentit aussi la charge")

func _vagues(session: GameSession) -> void:
	var jeu := session.game
	var charges: Array[String] = []
	jeu.events.charged.connect(func(mob: MobState): charges.append(mob.species.id))
	session.cycle_speed()
	session.cycle_speed()
	_verifier(session.speed == 3 and jeu.waves.size() == PLAN.size(), "Huit vagues à vitesse ×3")
	for actions in PLAN:
		for slot in actions:
			_verifier(jeu.build(slot, "luciole") and jeu.improve(slot) and jeu.improve(slot)
					and jeu.improve(slot, TowerRank.DOUBLE_SHOT) and jeu.towers[slot].level == 2,
					"Luciole spécialisée au niveau 3 sur le socle %d" % (slot + 1))
		session.launch()
		for tick in 4000:
			session.advance(0.05)
			if jeu.state != "wave":
				break
		_verifier(jeu.state != "wave", "La vague %d ne se termine pas." % jeu.wave)
	_verifier(charges.is_empty() and not jeu.waves.back().boss, "Mycélios attend le grand chêne")
	_verifier(jeu.gold == OR_INITIAL + 2559 + 8 * session.city.income_per_wave - jeu.tower_spending and jeu.defeated == Bestiary.new(jeu.level).total, "Récompenses du bois")
	_verifier(session.modal == "won" and jeu.life == 12 and session.best == 3, "Victoire parfaite")
	print("%d créatures arrêtées • %d cœurs • %d or" % [jeu.defeated, jeu.life, jeu.gold])

func _jouer() -> void:
	var clairiere := CLAIRIERE.instantiate()
	clairiere.preferences = false
	clairiere.session.profile.wallet = GoldWallet.new(OR_INITIAL)
	clairiere.session.sound = false
	clairiere.session.skip_story = true
	clairiere.session.profile.record_visit("niveau_5")
	# Luciole équipée de deux modules, avec les spécialisations débloquées.
	var ville := CityState.new(Luma.campaign())
	ville.research.modules = PackedStringArray(["M013","M025"])
	ville.restore(PackedStringArray(["port-13","port-10","port-8"]), null,
		{"luciole":{"specialization":1,"range":2,"speed":3,"modules":2}},
		PackedStringArray(["ARM_01","ARM_02","ARM_06","ARM_03"]))
	ville.research.equipment.luciole = PackedStringArray(["M013","M025"])
	clairiere.session.profile.city = ville
	root.add_child(clairiere)
	current_scene = clairiere
	await process_frame
	var precedent: LevelDefinition = clairiere.level
	var trajet: GroundPath = clairiere.session.game.board.route
	_clic(Vector2(1840, 57))
	_clic(HudLayout.MENUS.pause.atlas.get_center())
	clairiere.hud.atlas.select_number(7)
	_clic(clairiere.hud.layout.menu_buttons("atlas").visit.get_center())
	_verifier(clairiere.session.modal == "switch", "Confirmation du passage au niveau 7")
	_clic(Vector2(1140, 626))
	await process_frame
	await process_frame
	var niveau = current_scene
	if not niveau or niveau.level.number != 7:
		push_error("Le bois des lanternes est inaccessible.")
		quit(1)
		return
	var jeu: Simulation = niveau.session.game
	_verifier(jeu.gold == OR_INITIAL and jeu.towers.count(null) == 30 and niveau.carte.acteurs.get_child_count() == 0, "Départ sans tour")
	_verifier(jeu.level.id != precedent.id and jeu.level.towers == precedent.towers, "Même catalogue, record distinct")
	_carte(niveau.carte, jeu.board, trajet)
	_images(niveau.carte)
	_charge(jeu)
	var vide := Simulation.new(jeu.level, jeu.board, Luma.campaign())
	_verifier(vide.launch(), "Vague sans renforts")
	for tick in 18000:
		vide.step(GameSession.STEP)
		if vide.state != "wave":
			break
	_verifier(vide.state == "lost", "Défaite sans achat")
	_vagues(niveau.session)
	var solde := jeu.gold
	niveau.actualiser(0.0)
	niveau.session.menu("atlas")
	niveau.actualiser(0.0)
	niveau.hud.atlas.select_number(precedent.number)
	_clic(niveau.hud.layout.menu_buttons("atlas").visit.get_center())
	await process_frame
	await process_frame
	_verifier(current_scene != null and current_scene.level == precedent and current_scene.session.best == 0, "Retour à la clairière")
	_verifier(current_scene.session.game.gold == solde, "Solde du bois conservé à la clairière")
	print("Le bois des lanternes • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
