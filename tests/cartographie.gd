extends SceneTree
## Mesure les scènes de la campagne sans toucher au profil. Les captures demandent un affichage.
const Controle := preload("res://scripts/presentation/map/terrain/controle.gd")
const PAS := 4
var options := {}
var erreurs := 0

func _initialize() -> void:
	_executer.call_deferred()

func _erreur(message: String) -> void:
	erreurs += 1
	push_error(message)

func _mesurer(carte: MapView, niveau: LevelDefinition) -> Dictionary:
	var plateau := carte.layout()
	var titre := niveau.title + " • "
	var resultat := {"voies": [], "socles": [], "rayon": niveau.tower("luciole").ranks[0].radius}
	var erreur := plateau.validation_error(niveau)
	if not erreur.is_empty():
		_erreur(titre + erreur)
		return resultat
	var chemin := carte.get_node("Chemin")
	for conflit in Controle.verifier(chemin, plateau):
		_erreur(titre + conflit)
	var reperes := carte.get_node("Socles").get_children()
	for i in plateau.slots.size():
		var p := plateau.slots[i]
		var nom := plateau.slot_ids[i]
		if not plateau.bounds.has_point(p):
			_erreur(titre + nom + " hors plateau")
		for j in i:
			if plateau.route.distance(p, plateau.slots[j]) <= 114:
				_erreur(titre + nom + " trop proche de " + str(reperes[j].name))
		resultat.socles.append({"id": nom, "position": [p.x, p.y], "orientation": reperes[i].orientation, "couverture": []})
	for voie in plateau.routes:
		var courbe: Curve2D = chemin.curve if not voie.portal else chemin.voies[voie.portal - 1].courbe
		var donnees := {"ouverture": voie.opens_at, "longueur": voie.length, "bezier": [], "sans_couverture": 0}
		for i in courbe.point_count:
			for v in [courbe.get_point_position(i), courbe.get_point_in(i), courbe.get_point_out(i)]:
				donnees.bezier.append_array([v.x, v.y])
		resultat.voies.append(donnees)
		var proximite := PackedFloat32Array()
		proximite.resize(plateau.slots.size())
		proximite.fill(INF)
		for socle in resultat.socles:
			socle.couverture.append(0)
		for distance in range(0, ceili(voie.length), PAS):
			var p := voie.sample(distance).origin
			if not plateau.bounds.has_point(p):
				_erreur(titre + "voie %d hors plateau" % (voie.portal + 1))
				break
			var couvert := false
			for i in plateau.slots.size():
				var d := voie.distance(p, plateau.slots[i])
				proximite[i] = minf(proximite[i], d)
				if d <= resultat.rayon:
					resultat.socles[i].couverture[voie.portal] += PAS
					couvert = true
			if not couvert:
				donnees.sans_couverture += PAS
		for i in proximite.size():
			if proximite[i] <= 94:
				_erreur(titre + "%s sur la voie %d" % [reperes[i].name, voie.portal + 1])
	for socle in resultat.socles:
		if socle.couverture.max() == 0:
			_erreur(titre + socle.id + " sans couverture de Luciole")
	return resultat

func _capturer(vue: SubViewport, jeu: Node, numero: int) -> void:
	jeu.set_process(false)
	jeu.set_process_input(false)
	match options.get("mode", "carte"):
		"terrain":
			jeu.get_node("Interface").hide()
			for calque in ["Socles", "Portee", "Acces"]:
				jeu.carte.get_node(calque).hide()
		"combat":
			if not jeu.session.game.build(0, "luciole"):
				_erreur("Pose de Luciole impossible • %d" % numero)
			jeu.session.launch()
			for i in 540:
				jeu.session.advance(1.0 / 60.0)
			if jeu.session.game.state != "wave" or jeu.session.game.mobs.is_empty():
				_erreur("Vague sans créatures • %d" % numero)
	jeu.actualiser(0.0)
	for i in 3:
		await process_frame
		RenderingServer.force_draw(false)
	var image := vue.get_texture().get_image()
	var fichier: String = options.captures.path_join("%02d.png" % numero)
	if not image or image.save_png(fichier) != OK:
		_erreur("Capture impossible • " + fichier)

func _executer() -> void:
	var numeros := []
	for arg in OS.get_cmdline_user_args():
		if arg.is_valid_int():
			numeros.append(int(arg))
			continue
		var paire := arg.split("=", true, 1)
		if paire.size() != 2 or paire[0] not in ["rapport", "comparer", "captures", "mode", "relief"] or paire[1].is_empty():
			_erreur("Argument inconnu ou vide • " + arg)
			continue
		options[paire[0]] = paire[1]
	if options.has("mode") and (not options.has("captures") or options.mode not in ["carte", "combat", "terrain"]):
		_erreur("Utiliser captures=… avec mode=carte, mode=terrain ou mode=combat")
	if options.has("relief") and options.relief not in ["oui", "non"]:
		_erreur("Utiliser relief=oui ou relief=non")
	if options.has("rapport") and options.has("comparer") and ProjectSettings.globalize_path(options.rapport) == ProjectSettings.globalize_path(options.comparer):
		_erreur("Choisir un fichier différent de la référence pour le rapport")
	var campagne = load("res://scenes/campagne.tscn").instantiate()
	var destinations: Dictionary = campagne.destinations
	campagne.free()
	var tout := numeros.is_empty()
	if tout:
		numeros = destinations.keys()
		numeros.sort()
	for numero in numeros:
		if not destinations.has(numero):
			_erreur("Carte inconnue • %d" % numero)
	if erreurs:
		quit(1)
		return
	var vue: SubViewport
	if options.has("captures"):
		if DisplayServer.get_name() == "headless":
			_erreur("Lancer sans --headless pour obtenir les captures.")
			quit(1)
			return
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(options.captures))
		root.mode = Window.MODE_MINIMIZED
		vue = SubViewport.new()
		vue.size = Vector2i(1920, 1080)
		vue.disable_3d = true
		vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vue)
	var rapport := {}
	var voies := 0
	var socles := 0
	for numero in numeros:
		var jeu = load(destinations[numero]).instantiate()
		jeu.preferences = false
		jeu.session.sound = false
		jeu.session.skip_story = true
		if options.has("relief"):
			jeu.carte.get_node("Chemin").relief_actif = options.relief == "oui"
		if vue:
			vue.add_child(jeu)
		else:
			root.add_child(jeu)
		if not jeu.session.game or rapport.has(jeu.level.id):
			_erreur("Niveau invalide ou en double • %d" % numero)
			jeu.free()
			continue
		var mesure := _mesurer(jeu.carte, jeu.level)
		rapport[jeu.level.id] = mesure
		voies += mesure.voies.size()
		socles += mesure.socles.size()
		if vue:
			await _capturer(vue, jeu, numero)
		jeu.free()
	if options.has("rapport"):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(options.rapport).get_base_dir())
		var fichier := FileAccess.open(options.rapport, FileAccess.WRITE)
		if fichier:
			fichier.store_string(JSON.stringify(rapport, "\t", true, true))
			fichier.close()
		else:
			_erreur("Écriture du rapport impossible")
	if options.has("comparer"):
		var avant: Variant = JSON.parse_string(FileAccess.get_file_as_string(options.comparer))
		var apres: Dictionary = JSON.parse_string(JSON.stringify(rapport, "", true, true))
		if not avant is Dictionary:
			_erreur("Référence illisible")
		else:
			if tout and avant.size() != apres.size():
				_erreur("Nombre de cartes modifié")
			for id in apres:
				if avant.get(id) != apres[id]:
					_erreur("Géométrie ou couverture modifiée • " + id)
	print("Cartographie • %d cartes • %d voies • %d socles • %d erreur(s)" % [numeros.size(), voies, socles, erreurs])
	quit(1 if erreurs else 0)
