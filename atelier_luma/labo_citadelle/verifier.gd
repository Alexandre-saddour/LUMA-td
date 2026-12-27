extends "res://atelier_luma/commun/controle.gd"

const RACINE := "res://build/labo-citadelle/"
const PONT := RACINE + "chaines/"
const PORT := RACINE + "port/"
const PORTE := RACINE + "porte/"
const MODELES := [
	preload("modeles/porte.png"), preload("modeles/port.png"),
	preload("modeles/chaines.png"), preload("reference.png")
]


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("La vérification du rendu du labo nécessite un affichage.")
		quit(1)
		return
	_examiner.call_deferred()


func _examiner() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PORTE))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PONT))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PORT))
	labo = preload("labo.tscn").instantiate()
	root.add_child(labo)
	# Le scénario appelle _input directement. Isoler la prise de vue des frappes réelles.
	labo.set_process_input(false)
	await process_frame
	_verifier(labo.masque.visible and labo.separateur.visible and labo.plan.visible, "Vue initiale")
	for i in MODELES.size():
		sortie = [PORTE, PORT, PONT, RACINE][i]
		var anime := sortie != RACINE
		var plan: Node2D = labo.plan
		var image: Texture2D = MODELES[i]
		var croix := preload("calques/chaines/socle.png") if anime else preload("res://assets/atlas/citadelle/socle.svg")
		_verifier(labo.cible.texture == image, "Modèle incorrect")
		_verifier(plan._supports.size() == (9 if anime else 13), "Nombre de socles")
		for s in plan._supports:
			_verifier(s is BuildSlot and s.texture == croix, "Socle de la Citadelle")
		_verifier(plan.couches.Terrasses.get_child_count() == 3, "Relief incomplet")
		_verifier(labo.bouton_pause.visible == anime, "Commande de pause")
		_touche(KEY_R)
		await _photo("Labo",root)
		_touche(KEY_2)
		await _photo("Comparaison",root)
		var p := Vector2(labo._coupe(), labo.cadre.size.y * .5)
		_clic(p, MOUSE_BUTTON_LEFT, true)
		var geste := InputEventMouseMotion.new()
		geste.position = p * Vector2(1.38,1.)
		labo._input(geste)
		_clic(geste.position, MOUSE_BUTTON_LEFT, false)
		_verifier(labo.partage > .6, "Séparateur immobile")
		for j in 6:
			_clic(Vector2(640, 430), MOUSE_BUTTON_WHEEL_UP, true)
		_verifier(labo.echelle > 2. and plan.position == labo.cible.position and plan.scale == labo.cible.scale, "Zoom")
		await _photo("Zoom", root)
		_touche(KEY_SPACE)
		_verifier(not plan.visible and labo.masque.size.x == labo.cadre.size.x, "Référence incomplète")
		_touche(KEY_SPACE, false)
		_verifier(plan.visible and labo.separateur.visible, "Retour de la référence sur " + labo.CARTES[i].nom)
		for nom in labo.interrupteurs:
			labo.interrupteurs[nom].pressed.emit()
			_verifier(not plan.couches[nom].visible, "Interrupteur inactif • " + nom)
		_touche(KEY_R)
		_touche(KEY_TAB)
		_verifier(not labo.outils.visible, "Masquage de l’interface")
		_touche(KEY_TAB)
		_touche(KEY_T)
		_touche(KEY_2)
		_clic(Vector2(650, 400), MOUSE_BUTTON_WHEEL_UP, true)
		if anime:
			_touche(KEY_P)
			_verifier(plan.en_pause, "Arrêt du vol")
			labo.suivant.pressed.emit()
			_touche(KEY_LEFT)
			_verifier(labo.plan.en_pause, "Pause perdue au changement de planche")
		_touche(KEY_RIGHT)
		_verifier(labo.index == (i + 1) % MODELES.size() and labo.echelle > 1. and labo.separateur.visible, "Navigation")
		_verifier(labo.plan.couches.Terrasses.visible and not labo.plan.couches.Socles.visible and not labo.plan.couches.Piste.visible, "Calques au changement")
	root.remove_child(labo)
	labo.free()
	var vue := SubViewport.new()
	vue.size = Vector2i(1672, 941)
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vue)
	await _captures_porte(vue)
	await _captures(vue)
	await _captures_port(vue)
	print("Porte, Port, Chaînes et Terrasses • 40 socles • %d erreur(s)" % erreurs)
	quit(1 if erreurs else 0)


func _captures(vue: SubViewport) -> void:
	sortie = RACINE
	var carte := preload("citadelle.tscn").instantiate()
	vue.add_child(carte)
	await _photo("Reconstruction",vue)
	carte.couches.Socles.hide()
	await _photo("Sans-socles",vue)
	for cle in ["Details","Acces","Piste"]:
		carte.couches[cle].hide()
	await _photo("Terrain",vue)
	vue.remove_child(carte)
	carte.free()
	sortie = PONT
	var pont := preload("chaines.tscn").instantiate()
	pont.en_pause = true
	vue.add_child(pont)
	await _photo("Reconstruction",vue)
	var initial := vue.get_texture().get_image()
	pont.placer(.83)
	await _photo("Vol",vue)
	var anime := vue.get_texture().get_image()
	for zone in [Rect2i(610,110,70,44),Rect2i(685,152,45,43),Rect2i(90,779,43,43),
			Rect2i(24,245,48,47),Rect2i(1463,264,47,45),Rect2i(1554,822,47,45)]:
		_verifier(not _meme(initial, anime, zone), "Mouvement absent en " + str(zone))
	_verifier(_meme(initial, anime, Rect2i(469,302,665,209)), "Pont entraîné par le vol")
	pont.placer(0.)
	pont.couches.Socles.hide()
	await _photo("Sans-socles",vue)
	var sol := vue.get_texture().get_image()
	for s in pont._supports:
		_verifier(not _meme(initial, sol, Rect2i(Vector2i(s.position) - Vector2i(5,5),Vector2i(10,10))), "Socle invisible")
	pont.couches.Details.hide()
	await _photo("Sans-decor",vue)
	var route := vue.get_texture().get_image()
	for zone in [Rect2i(125,355,64,10), Rect2i(362,516,37,14), Rect2i(385,521,22,10)]:
		_verifier(_meme(sol, route, zone), "Ombre de plante sur la voie en " + str(zone))
	pont.couches.Acces.hide()
	pont._pont.hide()
	await _photo("Sans-pont",vue)
	var faille := vue.get_texture().get_image()
	for zone in [Rect2i(523,419,18,12), Rect2i(947,445,20,20),Rect2i(730,400,16,14),
			Rect2i(605,469,4,3),Rect2i(1013,467,4,3)]:
		_verifier(not _meme(route, faille, zone), "Élément du pont absent en " + str(zone))
	for zone in [Rect2i(574,431,68,16),Rect2i(980,432,69,14),Rect2i(743,425,120,87),
			Rect2i(562,507,513,306), Rect2i(584,467,4,3), Rect2i(626,467,4,3),
			Rect2i(991,465,4,3), Rect2i(1034,465,4,3)]:
		_verifier(_meme(route, faille, zone), "Trouée obstruée en " + str(zone))
	pont.couches.Piste.hide()
	await _photo("Terrain",vue)
	_verifier(_meme(faille, vue.get_texture().get_image(), Rect2i(491,317,620,181)), "Empreinte de la piste")

	vue.remove_child(pont)
	pont.free()


func _captures_port(vue: SubViewport) -> void:
	sortie = PORT
	var port := preload("port.tscn").instantiate()
	port.en_pause = true
	vue.add_child(port)
	await _photo("Reconstruction", vue)
	var initial := vue.get_texture().get_image()
	for k in 121:
		port.placer(k / 10.)
		var points: PackedVector2Array = port._cable.points
		_verifier(points[0].is_equal_approx(port._nacelle.position), "Câble détaché du dirigeable")
		_verifier(points[-1].is_equal_approx(Vector2(1524, 331)), "Câble détaché de la borne")
		_verifier(absf(points[-1].y - points[-2].y) < .09, "Arrivée inclinée du câble")
		_verifier(port._filet.points == points, "Reflet séparé de l’amarre")
		_verifier(port._helice.position == Vector2(107, -48), "Hélice décalée de la nacelle")
	port.placer(.83)
	await _photo("Vol", vue)
	var vol := vue.get_texture().get_image()
	for zone in [Rect2i(1260, 115, 48, 65), Rect2i(1496, 166, 25, 82), Rect2i(1403, 269, 26, 22),
			Rect2i(611, 98, 53, 61), Rect2i(714, 871, 48, 66), Rect2i(155, 439, 40, 35)]:
		_verifier(not _meme(initial, vol, zone), "Mouvement absent en " + str(zone))
	for zone in [Rect2i(1528, 313, 24, 50), Rect2i(643, 427, 525, 249), Rect2i(65, 722, 323, 190)]:
		_verifier(_meme(initial, vol, zone), "Pierre ou ancrage entraîné par le vol")
	port.placer(0.)
	port.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	var sol := vue.get_texture().get_image()
	for s in port._supports:
		var centre := Rect2i(Vector2i(s.position) - Vector2i(5, 5), Vector2i(10, 10))
		_verifier(not _meme(initial, sol, centre), "Socle masqué")
	for cle in ["Details", "Acces", "Piste"]:
		port.couches[cle].hide()
	await _photo("Terrain", vue)
	var terrain := vue.get_texture().get_image()
	port.couches.Terrasses.get_node("Viaduc").hide()
	await _photo("Sans-viaduc", vue)
	var vide := vue.get_texture().get_image()
	for x in [697, 828, 961, 1098]:
		_verifier(not _meme(terrain, vide, Rect2i(x - 9, 592, 18, 38)), "Travée absente")
	for zone in [Rect2i(657, 674, 361, 154), Rect2i(662, 388, 136, 81), Rect2i(798, 388, 45, 70), Rect2i(1204, 420, 176, 229)]:
		_verifier(_meme(terrain, vide, zone), "Le retrait du viaduc modifie une rive en " + str(zone))
	vue.remove_child(port)
	port.free()


func _meme(a: Image, b: Image, r: Rect2i) -> bool:
	return a.get_region(r).get_data() == b.get_region(r).get_data()


func _captures_porte(vue: SubViewport) -> void:
	sortie = PORTE
	var porte := preload("porte.tscn").instantiate()
	porte.en_pause = true
	vue.add_child(porte)
	await _photo("Reconstruction", vue)
	var initial := vue.get_texture().get_image()
	porte.placer(.83)
	await _photo("Brasiers", vue)
	var feu := vue.get_texture().get_image()
	for r in [Rect2i(89, 469, 54, 51), Rect2i(1518, 513, 55, 53), Rect2i(832, 160, 46, 28),
			Rect2i(939, 181, 47, 29), Rect2i(182, 788, 41, 58), Rect2i(335, 853, 38, 67)]:
		_verifier(not _meme(initial, feu, r), "Animation absente en " + str(r))
	for r in [Rect2i(65, 538, 98, 91), Rect2i(1491, 582, 100, 91), Rect2i(399, 274, 138, 155),
			Rect2i(315, 683, 363, 54), Rect2i(1004, 683, 404, 97)]:
		_verifier(_meme(initial, feu, r), "Maçonnerie ou coupe mobile en " + str(r))
	porte.placer(0.)
	porte.couches.Socles.hide()
	await _photo("Sans-socles", vue)
	var sol := vue.get_texture().get_image()
	for s in porte._supports:
		var centre := Rect2i(Vector2i(s.position) - Vector2i(5, 5), Vector2i(10, 10))
		_verifier(not _meme(initial, sol, centre), "Socle masqué")
	porte.couches.Details.hide()
	porte.couches.Acces.hide()
	await _photo("Sans-decor", vue)
	var route := vue.get_texture().get_image()
	for r in [Rect2i(73, 533, 79, 45), Rect2i(1510, 577, 78, 40), Rect2i(796, 603, 92, 83)]:
		_verifier(not _meme(sol, route, r), "Décor non isolé en " + str(r))
	porte.couches.Piste.hide()
	await _photo("Terrain", vue)
	var terrain := vue.get_texture().get_image()
	for r in [Rect2i(438, 669, 50, 46), Rect2i(815, 412, 50, 47), Rect2i(1152, 678, 50, 46)]:
		_verifier(not _meme(terrain, route, r), "Boucle absente en " + str(r))
	for r in [Rect2i(779, 512, 122, 114), Rect2i(469, 729, 56, 76), Rect2i(1233, 755, 73, 79)]:
		_verifier(_meme(terrain, route, r), "Piste sur la pierre en " + str(r))
	vue.remove_child(porte)
	porte.free()
