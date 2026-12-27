extends SceneTree
## De la Lune de nacre à la Citadelle, avec la même ville et le même portefeuille.

const Parcours := preload("res://tests/support/parcours.gd")
const DISTANCES := [
	[8129], [9740], [8629, 8629], [9076, 9076], [9664, 6452, 7631],
	[10747], [8557, 8557], [11730, 8624], [10177, 10177, 10412], [9756, 9756, 9243],
	[8908, 8908], [12185, 9000], [10812, 10812, 8566], [11220, 11220, 9596], [9428, 9428, 10434],
	[10229, 10229], [9401, 9401], [10218, 10218, 8090], [10324, 10324, 8785], [8739, 8739, 9167, 9167],
	[8924, 8924], [9768, 9768, 8650], [9190, 9190, 9834], [9823, 9823, 9131], [8977, 8977, 8730, 8730],
	[8945, 8945, 8774], [8451, 8451, 9187], [8660, 8660, 9503, 9503], [8658, 8658, 9388, 9388], [9907, 9907, 9239, 9239],
]
const SOCLES := [
	15, 16, 30, 30, 45, 18, 30, 30, 45, 45, 30, 30, 45, 45, 45,
	30, 30, 45, 45, 60, 30, 45, 45, 45, 60, 45, 45, 60, 60, 60,
]
const BOSS := ["roi", "mycelios", "sirocco", "floe", "azalee", "umbro"]
var pilote := Parcours.new("parfait")
var decouvertes := {}
var erreurs := 0
var pepins := 0
var manque := 0
var defenses := 0
var revenus := 0

func _initialize() -> void:
	_parcourir.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _clic(p: Vector2) -> void:
	for presse in [true, false]:
		var e := InputEventMouseButton.new()
		e.pressed = presse
		e.position = p
		e.button_index = MOUSE_BUTTON_LEFT
		root.push_input(e, true)

func _geometrie(n: int, carte: MapView, jeu: Simulation) -> void:
	var route := jeu.board.route
	var socles := jeu.board.slots
	var murs := jeu.board.bounds
	var decor := carte.get_node("Decor") as Node2D
	_verifier(murs.is_equal_approx(decor.transform * BoardLayout.TERRAIN),
			"Murs du Railgun dans le repère du terrain • %d" % n)
	var longueurs := jeu.board.routes.map(func(voie: GroundPath): return roundi(voie.length))
	_verifier(longueurs == DISTANCES[n - 1], "Longueurs de la carte %d" % n)
	_verifier(jeu.towers.count(null) == socles.size() and socles.size() == SOCLES[n - 1], "Emplacements libres")
	_verifier(route.sample(0).origin.is_equal_approx(carte.get_node("Acces/Entree").position), "Portail")
	_verifier(route.sample(route.length).origin.is_equal_approx(carte.get_node("Acces/Sortie").position), "Serre")
	var points := PackedVector2Array()
	for voie in jeu.board.routes:
		for distance in range(0, ceili(voie.length), 2):
			points.append(voie.sample(distance).origin)
	_verifier(Array(points).all(func(p: Vector2): return murs.has_point(p)), "Chemins entre les murs • %d" % n)
	for i in socles.size():
		_verifier(murs.has_point(socles[i]), "Socle entre les murs")
		var proche := INF
		for point in points:
			proche = minf(proche, route.distance(point, socles[i]))
		for j in i:
			_verifier(route.distance(socles[i], socles[j]) > 114, "Socles superposés")
		_verifier(proche > 94.0, "Socle sur la piste")
		for tour in jeu.level.towers:
			_verifier(proche < tour.ranks[0].radius, "Socle hors de portée")

func _jouer(n: int, session: GameSession) -> void:
	var jeu := session.game
	var niveau := jeu.level
	var livre := Bestiary.new(niveau)
	_verifier(jeu.waves.size() == (6 if n == 1 else [8, 8, 12, 12, 15][(n - 1) % 5]), "Nombre de vagues • %d" % n)
	var boss := jeu.waves[-1].boss
	_verifier((boss.id if boss else "") == (BOSS[(n - 1) / 5] if n % 5 == 0 else ""), "Boss de chaque biome")
	var precedent := []
	for visiteur in niveau.visitors:
		_verifier(visiteur in decouvertes and not visiteur.boss, "Invité déjà découvert")
		precedent.append(decouvertes.get(visiteur))
	for biome in floori((n - 1) / 5.0):
		_verifier(biome in precedent, "Chaque biome précédent est représenté")
	for espece in niveau.discoveries:
		decouvertes[espece] = floori((n - 1) / 5.0)
	var composes := 0
	for i in niveau.waves.size():
		var especes := {}
		for groupe in niveau.waves[i].groups:
			_verifier(groupe.species in decouvertes and (not groupe.species.boss or i == niveau.waves.size() - 1), "Pas d’apparition anticipée")
			especes[groupe.species] = true
		if especes.size() >= 3:
			composes += 1
	_verifier(n <= 5 or composes >= niveau.waves.size() - 3, "Vagues composites • %d" % n)
	# Les Figuines écloses, les fourgons arrivés et les vols non récupérés
	# réduisent le butin même quand la serre garde tous ses cœurs.
	pepins = 0
	manque = 0
	jeu.events.spawned.connect(func(mob: MobState):
		if mob.species == Luma.campaign().species.pepin:
			pepins += 1
		if mob.species.id == "fourgon":
			manque += mob.loot)
	jeu.events.robbed.connect(func(mob: MobState): manque += mob.stolen)
	jeu.events.killed.connect(func(mob: MobState):
		manque -= mob.stolen
		if mob.species.id == "fourgon":
			manque -= mob.loot)
	_verifier(pilote.play(session), "Victoire au niveau %d" % n)
	_verifier(jeu.life == 12 and jeu.mobs.is_empty(), "Aucun cœur perdu • %d" % n)
	for vague in jeu.waves:
		_verifier(vague.resolved == vague.size, "Tous les renforts sont résolus")
	manque += floori(pepins / 3.0) * Luma.campaign().species.figue.loot
	_verifier(pepins % 3 == 0 and pilote.earned - pilote.bonus == livre.gold - manque, "Butin des créatures arrêtées • %d" % n)
	# La ville peut financer une défense avec les gains des cartes précédentes.
	defenses += pilote.defense
	revenus += pilote.earned
	_verifier(defenses * 4 <= revenus * 3, "Quart du revenu de campagne préservé jusqu’à la carte %d" % n)

func _parcourir() -> void:
	var premier := preload("res://scenes/niveau_01.tscn").instantiate()
	premier.preferences = false
	premier.session.sound = false
	var ville: CityState = premier.session.city
	premier.session.profile.wallet = GoldWallet.new(0)
	root.add_child(premier)
	current_scene = premier
	var solde := 0
	for n in range(1, SOCLES.size() + 1):
		var niveau := current_scene
		niveau.set_process(false)
		var session: GameSession = niveau.session
		_verifier(session.game.level.number == n and session.game.gold == solde and session.city == ville, "Continuité de la campagne")
		_geometrie(n, niveau.carte, session.game)
		_jouer(n, session)
		if session.modal != "won":
			break
		solde = session.game.gold
		niveau.actualiser(0.0)
		var boutons: Dictionary = niveau.hud.layout.menu_buttons("won")
		_verifier(not boutons.has("new_game"), "Aucune remise à zéro après la victoire")
		for action in boutons:
			_verifier(not action.begins_with("level"), "Aucun raccourci de niveau après la victoire")
		if n < SOCLES.size():
			_clic(boutons["continue"].get_center())
			await process_frame
			await process_frame
		else:
			_verifier(not boutons.has("continue") and boutons.restart == HudLayout.PANEL_PRIMARY, "Rejouer au dernier niveau")
	_verifier(decouvertes.size() == 33 and ville.built.size() == 44, "Archipel complet")
	_verifier(ville.research.learned.size() == 21 and ville.research.modules.size() == Research.MODULES.size() and ville.research.studies.size() == 10, "Toutes les recherches et tous les modules")
	for modele in CityState.FACTORY_TOWERS:
		_verifier(ville.owns_model(modele), "Modèle acquis • " + modele)
		if modele in CityState.PLAYABLE_TOWERS:
			for stat in CityState.UPGRADE_LIMITS:
				_verifier(ville.upgrade_level(modele, stat) == CityState.UPGRADE_LIMITS[stat], "Tous les paliers")
	print("Six biomes • %d erreur(s)" % erreurs)
	quit(0 if erreurs == 0 else 1)
