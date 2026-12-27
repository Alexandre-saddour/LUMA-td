extends SceneTree
## Éditions en mémoire. Les scènes et les ressources partagées restent intactes.
const Snapshot := preload("res://scripts/infrastructure/run_snapshot.gd")
const Cours := preload("res://scripts/presentation/map/terrain/cours.gd")
const Pont := preload("res://scripts/presentation/map/terrain/pont.gd")
const Controle := preload("res://scripts/presentation/map/terrain/controle.gd")
const NIVEAU := preload("res://content/levels/petales.tres")
var erreurs := 0

func _initialize() -> void:
	_executer.call_deferred()

func _verifier(ok: bool, texte: String) -> void:
	if not ok:
		erreurs += 1
		push_error(texte)

func _ligne(points: Array[Vector2]) -> Curve2D:
	var trace := Curve2D.new()
	for point in points:
		trace.add_point(point)
	return trace

func _ponts() -> void:
	var eau := Cours.new()
	eau.largeur = 24
	eau.courbe = _ligne([Vector2(200, 0), Vector2(200, 450)])
	var route := _ligne([Vector2(0, 100), Vector2(400, 100)])
	var un := Pont.trouver([route], eau, 40, 0.8)
	_verifier(un.size() == 1 and un[0].pose.origin.is_equal_approx(Vector2(200, 100)), "Un pont au croisement")
	route.add_point(Vector2(400, 300))
	route.add_point(Vector2(0, 300))
	var deux := Pont.trouver([route], eau, 40, 0.8)
	_verifier(deux.size() == 2 and deux[1].pose.x.x < 0, "Deux passages, y compris au retour")
	eau.courbe = _ligne([Vector2(192, 0), Vector2(192, 450)])
	_verifier(Pont.trouver([route], eau, 40, 0.8).size() == 2, "Un seul ouvrage par traversée à une frontière de la grille")
	eau.courbe = _ligne([Vector2(500, 0), Vector2(500, 450)])
	_verifier(Pont.trouver([route], eau, 40, 0.8).is_empty(), "Aucun pont orphelin")
	eau.courbe = _ligne([Vector2(20, 84), Vector2(380, 116)])
	var oblique := Pont.trouver([route], eau, 40, 0.8)
	_verifier(oblique.size() == 1 and not oblique.front().anomalie.is_empty(), "Avertissement sur un angle trop faible")

func _scene() -> void:
	var carte: MapView = preload("res://scenes/petales.tscn").instantiate()
	var chemin := carte.get_node("Chemin")
	var courbe: Curve2D = chemin.curve.duplicate()
	chemin.curve = courbe
	var lit: Cours = chemin.cours[0].duplicate(true)
	chemin.cours = [lit] as Array[Cours]
	var lanterne := carte.get_node("Decor/Lanterne_de_pierre_02")
	lanterne.lit = lit
	root.add_child(carte)
	var plateau := carte.layout()
	_verifier(chemin.illustration_active and not chemin.piste, "Piste originale au chargement")
	_verifier(not carte.get_node("Decor/Terrasse_01").visible and chemin.ponts.is_empty(), "Relief désactivé")
	var ancienne_poignee := courbe.get_point_in(1)
	courbe.set_point_in(1, ancienne_poignee + Vector2(0, 12))
	await process_frame
	_verifier(not chemin.illustration_active and chemin.piste != null and chemin.lits.is_empty(), "Piste recalculée après déplacement d’une poignée, sans réactiver le relief")
	courbe.set_point_in(1, ancienne_poignee)
	await process_frame
	_verifier(chemin.illustration_active and not chemin.piste, "Retour à l’illustration avec le tracé d’origine")
	chemin.relief_actif = true
	await process_frame
	_verifier(not chemin.illustration_active and carte.get_node("Decor/Terrasse_01").visible, "Relief activé sur la carte de test")
	_verifier(Controle.verifier(chemin, plateau).is_empty(), "Jardins sans conflit initial")
	_verifier(lanterne.position.distance_to(Vector2(448, 600)) < 0.1, "Lanterne en bord de cascade")
	_verifier(carte.get_node("Decor/Azalees_03").position.distance_to(Vector2(1488, 636)) < 0.1, "Massif attaché à la seconde voie")
	lit.chute += 0.05
	await process_frame
	_verifier(lanterne.position.distance_to(Vector2(448, 600)) > 10, "La lanterne suit la cascade")
	var massif := carte.get_node("Decor/Azalees_05")
	carte.socle_par_id("Socle_27").position.x += 20
	_verifier(massif.position.distance_to(Vector2(967, 740)) < 0.1, "Le massif suit son socle")
	carte.socle_par_id("Socle_27").position.x -= 20
	var origine: Vector2 = chemin.ponts[0].pose.origin
	var empreinte: int = chemin.piste.get_instance_id()
	chemin.animer(3.0)
	_verifier(chemin.lits[0].berge.temps == 3.0 and chemin.lits[0].berge.cascade != null, "Cascade animée par la simulation")
	_verifier(chemin.piste.get_instance_id() == empreinte, "Le temps ne reconstruit pas le relief")
	courbe.set_point_position(1, courbe.get_point_position(1) + Vector2(0, 6))
	await process_frame
	_verifier(empreinte != chemin.piste.get_instance_id(), "Mise à jour de la piste après déplacement du virage")
	_verifier(chemin.ponts.size() == 1 and chemin.ponts[0].pose.origin.distance_to(origine) > 3, "Le pont suit le virage")
	_verifier(plateau.route.geometry_hash != carte.layout().route.geometry_hash, "La géométrie de combat suit la courbe")
	_verifier(plateau.slots == carte.layout().slots, "Les socles restent en place lors d'une retouche du tracé")
	lit.courbe = _ligne([Vector2(256, 200), Vector2(256, 380)])
	await process_frame
	_verifier(chemin.ponts.is_empty(), "Le changement de lit retire le pont")
	_verifier(not Controle.verifier(chemin, plateau).is_empty(), "Berge sur un socle détectée")
	chemin.cours = [] as Array[Cours]
	await process_frame
	_verifier(not lanterne.visible and not lanterne.anomalie.is_empty(), "Ancrage orphelin signalé")
	var reperes := carte.get_node("Socles")
	var terrasse := carte.get_node("Decor/Terrasse_01")
	var ancien: Vector2 = terrasse.sommets[0]
	var socle := reperes.get_node(terrasse.supports[0]) as BuildSlot
	socle.position.x += 20
	_verifier(is_equal_approx(terrasse.sommets[0].x - ancien.x, 20 * carte.scale.x), "La terrasse suit le socle")
	chemin.relief_actif = false
	await process_frame
	_verifier(not terrasse.visible and lanterne.visible and lanterne.position == Vector2(448, 600), "Retour au décor d’origine")
	carte.free()

func _precalcul() -> void:
	var carte: MapView = preload("res://scenes/remparts.tscn").instantiate()
	var chemin := carte.get_node("Chemin")
	var fond := carte.get_node("Decor/Ile/Collines") as Node2D
	var courbe: Curve2D = chemin.curve.duplicate()
	chemin.curve = courbe
	root.add_child(carte)
	_verifier(chemin.relief_actif and chemin.relief_precalcule != null, "Relief local des remparts")
	_verifier(fond.visible and fond.material == null, "Le fond précalculé se dessine sans shader")
	_verifier(chemin.piste_encaissee, "Le chemin passe sous les lèvres de roche")
	_verifier(not carte.get_node("Decor/Details").visible, "Les cailloux d'origine sont remplacés")
	_verifier(chemin.illustration_active and not chemin.piste, "Piste illustrée indépendante du fond")
	_verifier(chemin.lits.is_empty() and chemin.ponts.is_empty() and not carte.get_node("Decor/Terrasse_01").visible, "Un seul décor actif")
	_verifier(Controle.verifier(chemin, carte.layout()).is_empty(), "Décor à jour au chargement")
	_verifier_coupe(carte)
	var support := carte.socle_par_id("Socle_25")
	support.position.x += 20
	await process_frame
	_verifier(not fond.visible and chemin.illustration_active and not chemin.piste_encaissee, "Déplacer un socle rend la piste à Chemin")
	_verifier(not Controle.verifier(chemin, carte.layout()).is_empty(), "Précalcul périmé signalé")
	support.position.x -= 20
	await process_frame
	_verifier(fond.visible, "Retour de la terrasse après restauration du socle")
	var poignee := courbe.get_point_out(1)
	courbe.set_point_out(1, poignee + Vector2(3, 0))
	await process_frame
	_verifier(not fond.visible and not chemin.illustration_active and chemin.piste != null, "Le nouveau tracé reste jouable sans l’ancien décor")
	courbe.set_point_out(1, poignee)
	await process_frame
	_verifier(fond.visible and chemin.piste_encaissee and not chemin.piste, "Le fond et la piste reviennent ensemble")
	chemin.relief_actif = false
	await process_frame
	_verifier(not fond.visible and chemin.illustration_active and not chemin.piste_encaissee, "Retour au visuel d’origine des remparts")
	_verifier(carte.get_node("Decor/Details").visible, "Les cailloux d'origine sont restaurés")
	chemin.relief_actif = true
	await process_frame
	_verifier(fond.visible and fond.material == null, "Réactivation du dessin précalculé")
	carte.free()

func _verifier_coupe(carte: MapView) -> void:
	var outil := preload("res://atelier_luma/terrains/reliefs.gd").new()
	outil.installer(carte)
	var terrain := carte.get_node("Chemin").relief_precalcule as Resource
	var image := Image.new()
	var lecture := image.load_png_from_buffer(FileAccess.get_file_as_bytes(terrain.image.resource_path))
	_verifier(lecture == OK and image.get_used_rect().has_area(), "Texture de terrain lisible")
	if lecture == OK:
		outil.cadre = terrain.cadre
		_verifier(image.get_size() == Vector2i(outil.cadre.size * outil.DEFINITION), "Définition du terrain")
		outil.verifier_ouvertures(image)
		_verifier(outil.erreurs.is_empty(), "Passage dégagé sur toutes les voies")
	# Une paroi à travers un socle doit empêcher l'écriture du calque.
	outil.crete([outil.ancre(25, -40, 0, 0), outil.ancre(25, 0, -6, 14), outil.ancre(25, 40, 0, 0)])
	_verifier(not outil.erreurs.is_empty() and "Socle_25" in outil.erreurs[-1], "Chevauchement d'une paroi et d'un socle détecté")
	outil.free()

func _crateres() -> void:
	var jeu := preload("res://scenes/niveau_03.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var fond := carte.get_node("Decor/Ile/Collines") as CanvasItem
	var jardins := carte.get_node("Decor/Jardins") as CanvasItem
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var horizon := ile.texture
	var ciel := ile.get_node("CielOuest") as Sprite2D
	var roue := jardins.get_node("Face/Roue") as Sprite2D
	var bateau := jardins.get_node("BateauRose") as Sprite2D
	var axe := roue.global_position
	var rotation := roue.rotation
	var amarre := bateau.position
	var lunette := jardins.get_node("Lunette") as Sprite2D
	var canne := jardins.get_node("Canne") as Sprite2D
	var casque := jardins.get_node("Casque") as Sprite2D
	var details := carte.get_node("Decor/Details") as CanvasItem
	_verifier(fond.visible and jardins.visible and not details.visible, "Les cratères et leurs accessoires sont actifs en campagne")
	var angle := lunette.rotation
	jeu.actualiser(0.75)
	_verifier(ciel.show_behind_parent and ile.get_node("CielEst").show_behind_parent, "Le ciel élargi passe derrière les rives du moulin")
	_verifier(roue.rotation < rotation and roue.global_position.is_equal_approx(axe), "Les pales descendent côté cascade et le moyeu reste fixe")
	_verifier(not bateau.position.is_equal_approx(amarre), "Le bateau en papier flotte dès la préparation")
	_verifier(not is_equal_approx(angle, lunette.rotation), "La lunette bouge dès la préparation")
	jeu.actualiser(1.1)
	var touche := Vector2(canne.rotation, casque.rotation)
	jeu.actualiser(0.55)
	var geste := Vector2(canne.rotation, casque.rotation)
	_verifier(geste.x < touche.x and geste.y < touche.y, "Le pêcheur relève la canne et la tête après la touche")
	angle = lunette.rotation
	rotation = roue.rotation
	amarre = bateau.position
	jeu.session.menu("pause")
	jeu.actualiser(0.75)
	_verifier(is_equal_approx(rotation, roue.rotation) and amarre == bateau.position, "La pause arrête la roue et les bateaux")
	_verifier(is_equal_approx(angle, lunette.rotation), "La pause arrête le décor")
	_verifier(geste.is_equal_approx(Vector2(canne.rotation, casque.rotation)), "La pause fige le pêcheur en plein geste")
	var socle := carte.socle_par_id("Socle_19")
	var origine := socle.position
	socle.position.x += 20.0
	await process_frame
	_verifier(not fond.visible and not jardins.visible and details.visible, "Le socle déplacé invalide le bassin et ses accessoires ensemble")
	_verifier(ile.texture.resource_path == ExtendedSky.NACRE and not ciel.visible, "En édition, le sol de Nacre remplace le panorama")
	_verifier(carte.get_node("Chemin").illustration_active, "La piste reste indépendante des cratères")
	socle.position = origine
	await process_frame
	_verifier(fond.visible and jardins.visible and not details.visible, "Le retour du socle restaure les deux calques")
	_verifier(ile.texture == horizon and ciel.visible, "Le retour du socle rétablit le ciel et ses prolongements")
	carte.get_node("Chemin").relief_precalcule = null
	await process_frame
	_verifier(fond.visible and not jardins.visible, "Le relief dynamique ne conserve pas les accessoires des anciens bassins")
	jeu.free()

func _huit() -> void:
	var jeu := preload("res://scenes/niveau_04.tscn").instantiate()
	jeu.preferences = false
	jeu.session.sound = false
	jeu.session.skip_story = true
	root.add_child(jeu)
	jeu.set_process(false)
	var carte: MapView = jeu.carte
	var ile := carte.get_node("Decor/Ile") as Sprite2D
	var ciel := ile.get_node("CielEst") as Sprite2D
	var escale := carte.get_node("Decor/Escale") as Node2D
	var voilier := escale.get_node("Voilier") as Node2D
	_verifier(escale.has_node("Ponton") and not escale.has_node("Astronaute"), "Le ponton reste libre")
	var voile := voilier.get_node("Voile").material as ShaderMaterial
	var fanion := voilier.get_node("Fanion").material as ShaderMaterial
	var horizon := ile.texture
	_verifier(escale.visible and ciel.visible and horizon.resource_path.ends_with("huit/horizon.png"), "Le huit céleste en campagne")
	var depart := voilier.transform
	jeu.actualiser(1.6)
	_verifier(not depart.is_equal_approx(voilier.transform), "Le voilier roule au mouillage")
	var vent: float = voile.get_shader_parameter("instant")
	_verifier(vent > 0.0 and fanion.get_shader_parameter("instant") == vent, "La voile et le fanion suivent la même brise")
	var roulis := voilier.transform
	jeu.session.menu("pause")
	jeu.actualiser(0.7)
	_verifier(voilier.transform.is_equal_approx(roulis), "La pause arrête le roulis")
	_verifier(voile.get_shader_parameter("instant") == vent and fanion.get_shader_parameter("instant") == vent, "La pause fige les tissus")
	var socle := carte.socle_par_id("Socle_28")
	var origine := socle.position
	socle.position.x += 20.0
	await process_frame
	_verifier(not escale.visible and not ciel.visible and ile.texture != horizon, "Le changement de palier restaure le fond de base")
	socle.position = origine
	await process_frame
	_verifier(escale.visible and ciel.visible and ile.texture == horizon, "Le ciel et le voilier reviennent avec le palier")
	jeu.free()

func _reprise() -> void:
	var carte: MapView = preload("res://scenes/petales.tscn").instantiate()
	var avant := carte.layout()
	var session := Luma.new_session()
	session.profile.wallet = GoldWallet.new(2000)
	session.start(NIVEAU, avant)
	var jeu := session.game
	_verifier(jeu.build(1, "luciole") and jeu.improve(1), "Tour de référence")
	jeu.launch()
	jeu.step(0.5)
	var mob := jeu.mobs[0]
	mob.place(avant.route, avant.route.length * 0.42)
	mob.marks = {"print_1": 1.0, "sector_0": 2, "origin": 1}
	jeu.active_abilities.append({"kind": TowerRank.MAGNET, "origin": avant.slots[1],
		"points": PackedVector2Array([mob.position]), "start": jeu.time, "portal": 0,
		"distance": mob.distance, "damage": 10, "radius": 110.0, "index": 0, "next": jeu.time + 0.5})
	var sauvegarde := Snapshot.capture(session)
	var historique := sauvegarde.duplicate(true)
	historique.version = 3
	historique.erase("layout")
	var ancienne := Luma.new_session()
	ancienne.profile.wallet = GoldWallet.new(jeu.gold)
	_verifier(Snapshot.resume(ancienne, NIVEAU, avant, historique) and ancienne.game.active_abilities[0].points[0] == mob.position, "Version 3 avec une capacité en cours")
	var voie := PathSampler.from_curve(_ligne([Vector2(300, 240), Vector2(1200, 410), avant.route.sample(INF).origin]), 0.8, Transform2D.IDENTITY)
	var chemin := carte.get_node("Chemin")
	var principale := PathSampler.from_curve(chemin.voies[0].courbe, chemin.projection_y, chemin.transform)
	var apres := BoardLayout.new(principale, avant.route_ids[1])
	apres.add_route(voie, 1, avant.route_ids[0])
	apres.add_slot(Vector2(220, 550), "", avant.slot_ids[1])
	apres.add_slot(avant.slots[0], "", avant.slot_ids[0])
	apres.add_slot(Vector2(50, 20), "", "Bonus")
	_verifier(apres.validation_error(NIVEAU).is_empty(), "Nouvelle géométrie acceptée")
	var copie := Luma.new_session()
	copie.profile.wallet = GoldWallet.new(jeu.gold)
	if Snapshot.resume(copie, NIVEAU, apres, sauvegarde):
		var tour := copie.game.towers[0]
		var reprise := copie.game.mobs[0]
		_verifier(tour != null and tour.level == 1 and tour.position == apres.slots[0], "Tour améliorée sur le bon identifiant")
		_verifier(copie.game.towers.count(null) == 2 and copie.game.gold == jeu.gold, "Emplacements ajoutés libres, solde inchangé")
		_verifier(reprise.route == voie and reprise.position.is_equal_approx(voie.sample(voie.length * 0.42).origin), "Progression relative après permutation des portails")
		_verifier(reprise.marks.get("sector_1") == 2 and reprise.marks.get("print_0") == 1.0 and reprise.marks.origin == 0, "Marques des modules réindexées")
		var frappe := copie.game.active_abilities[0]
		_verifier(frappe.portal == 1 and frappe.points[0].is_equal_approx(reprise.position), "Frappe sur le nouveau tracé")
		_verifier(sauvegarde.abilities[0].points[0] == mob.position, "Instantané source inchangé")
	else:
		_verifier(false, "Chargement après modification")
	apres.slot_ids[0] = "Nouveau"
	var retrait := Luma.new_session()
	retrait.profile.wallet = GoldWallet.new(jeu.gold)
	var invalide := sauvegarde.duplicate(true)
	invalide.abilities = [{}]
	_verifier(not Snapshot.resume(retrait, NIVEAU, apres, invalide) and retrait.wallet.balance == jeu.gold, "Aucun remboursement partiel si la sauvegarde est rejetée")
	_verifier(Snapshot.resume(retrait, NIVEAU, apres, sauvegarde) and retrait.wallet.balance == jeu.gold + jeu.towers[1].paid, "Remboursement du socle supprimé")
	var nouveau := Snapshot.capture(retrait)
	var solde := retrait.wallet.balance
	_verifier(Snapshot.resume(retrait, NIVEAU, apres, nouveau) and retrait.wallet.balance == solde, "Aucun second remboursement")
	apres.slot_ids[1] = "Nouveau"
	_verifier(not apres.validation_error(NIVEAU).is_empty(), "Doublon refusé")
	_verifier(not Snapshot.resume(retrait, NIVEAU, apres, sauvegarde) and retrait.wallet.balance == solde, "Aucune reprise ambiguë")
	apres.slot_ids[1] = avant.slot_ids[0]
	apres.route_ids[1] = "Autre"
	_verifier(not Snapshot.resume(retrait, NIVEAU, apres, sauvegarde) and retrait.wallet.balance == solde, "Aucun transfert implicite vers un portail étranger")
	carte.free()

func _executer() -> void:
	_ponts()
	await _scene()
	await _precalcul()
	await _crateres()
	await _huit()
	_reprise()
	print("Terrains • tracés, traversées, terrasses, précalcul, reprise • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)
