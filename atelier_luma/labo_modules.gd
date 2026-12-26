extends Node2D
## Atelier autonome. La ville, le portefeuille et la vague appartiennent à l’essai.
const Essai := preload("res://atelier_luma/essai_module.gd")
const Etat := Essai.Etat
const VITESSES := [.25, .5, 1.0, 2.0]
const PISTE := Rect2(560, 855, 1128, 52)
const CADRE := Rect2(510, 281, 1400, 460)

@onready var carte: MapView = $Carte
@onready var commandes := $Commandes
@onready var plateau: Node2D = $Plateau
var modules := PackedStringArray(Research.MODULES.keys())
var familles := {}
var essai: Essai
var index := 0
var vitesse := 2
var pause := false
var defilement := false
var brasier := true
var combinaison := true
var partenaire := ""
var association := false
var sommaire := false
var plages: Array[Vector2i] = []
var impacts := PackedInt32Array()
var instants := PackedInt32Array()
var ecarts := PackedInt32Array()
var instant: int:
	get:
		return instants[0]
var _reserve := 0.0
var _derniere_image := 0
var _glisse := false
var _touche := -1

func _ready() -> void:
	get_window().title = "LUMA  •  Labo des modules"
	get_viewport().size_changed.connect(_cadrer)
	_cadrer()
	for id in modules:
		var famille: String = Research.MODULES[id].family
		if not familles.has(famille):
			familles[famille] = []
		familles[famille].append(id)
	plateau.draw.connect(_dessiner_plateau)
	carte.get_node("Chemin").hide()
	choisir(modules.find("M008"))

func _cadrer() -> void:
	var taille := get_viewport_rect().size
	position = ((taille - Vector2(1920, 1080)) * .5).round()
	$Ciel.scale = Vector2.ONE * maxf(taille.x / 1920, taille.y / 1080)
	commandes.queue_redraw()

func choisir(i: int, modele := "") -> void:
	index = posmod(i, modules.size())
	var id := modules[index]
	var compatibles: Array = Research.MODULES[id].towers
	if modele not in compatibles:
		modele = compatibles[0]
	partenaire = ""
	_relancer(id, modele)

func associer(autre: String) -> void:
	if Essai.compatible(essai.id, essai.modele, autre):
		partenaire = autre
		_relancer(essai.id, essai.modele)

func _relancer(id: String, modele: String) -> void:
	commandes.hover = ""
	sommaire = false
	association = false
	combinaison = true
	pause = false
	_reperer(_essai(id, modele, true))
	_recommencer(id, modele, true)

func _essai(id: String, modele: String, equipe: bool) -> Essai:
	return Essai.new(id, modele, equipe, brasier, combinaison, partenaire)

## Les plages, les impulsions et l’arrêt sur image viennent du combat équipé.
## Ces repères restent fixes pour comparer le témoin au même instant.
func _reperer(test: Essai) -> void:
	plages.clear()
	impacts.clear()
	instants.clear()
	ecarts = PackedInt32Array([0])
	var temoin := _essai(test.id, test.modele, false)
	var debut := -1
	var maximum := 0.0
	var sommet := 0
	for i in test.duree:
		var avant := test.degats
		var soins := test.soins
		test.avancer()
		temoin.avancer()
		ecarts.append(test.prix - temoin.prix if test.id == "M102" else test.degats - temoin.degats)
		var valeur := test.jauge()
		if test.id == "M022" and test.soins > soins:
			# Montrer le premier soin réduit, puis le retour du soin normal.
			if not instants or (instants.size() == 1 and valeur <= 0):
				instants.append(test.image + 13)
		if valeur > 0 and debut < 0:
			debut = test.image
		if debut >= 0 and (valeur <= 0 or test.image == test.duree):
			plages.append(Vector2i(debut, test.image))
			debut = -1
		if test.id in ["M005", "M006"] and test.tour.last_shot == test.jeu.time:
			impacts.append(test.image)
		elif test.tour.triggered_at.get(test.id, -INF) == test.jeu.time:
			impacts.append(test.image)
		if valeur > maximum or (test.id == "M004" and avant < test.degats):
			maximum = valeur
			sommet = test.image
	if test.id == "M102":
		# Une comparaison avant chaque amélioration de la seconde tour.
		for i in 4:
			instants.append(sommet + 21 + i * 42)
		return
	if test.id in [Research.FAMILY, Research.MASTERY]:
		instants.append(70)
		return
	if test.id == Research.LIVING:
		# Montrer les cinq skins une fois la dernière construction terminée.
		instants.append(sommet + 67)
		return
	if test.id == "M100" and impacts:
		# Les deux départs, les altérations après l'impact, puis la perte et
		# le retour du bonus à la construction et à la vente de la voisine.
		instants.append(impacts[0] + (6 if test.modele in ["comete", "givre"] else 3))
		instants.append(impacts[0] + (45 if test.modele == "comete" else 32))
		if plages.size() >= 2:
			instants.append(plages[0].y + 22)
			instants.append(plages[1].x + 5)
		return
	if test.id == "M005" and test.tour.definition.attack is SplashAttack and impacts.size() == 4:
		instants.append(impacts[-1] + 1)
		instants.append(impacts[-1] + 25)
		return
	# Laisser l'explosion se dissiper pour distinguer la brûlure ou la flaque.
	if test.id == "M076" and test.tour.specialization == TowerRank.BLAZE and impacts.size() >= 2:
		# La chaleur du premier brasier suffit à déclencher la flaque.
		instants.append(impacts[0] + 28)
		instants.append(impacts[1] + 8)
		instants.append(impacts[-1] + 60)
		return
	elif test.id == "M081" and impacts:
		instants.append(impacts[0] + 14)
		instants.append(impacts[-1] + 6)
		if test.tour.specialization == TowerRank.BLAZE:
			instants.append(impacts[-1] + 44)
		return
	elif test.id in ["M001", "M076"]:
		instants.append(sommet + 37)
	elif test.id == "M073" and impacts.size() == 2:
		# Freinage, retour à pleine vitesse puis pose de la marque.
		instants.append(impacts[1] + 21)
		instants.append(mini(test.duree, plages.back().y + 8))
		instants.append(impacts[0] + 26)
		return
	elif test.id in ["M005", "M055", "M081"] and plages:
		instants.append((plages[0].x + plages[0].y) / 2)
	elif test.id == "M003" or not impacts:
		instants.append(sommet + (21 if test.id == "M103" else 7))
	for image in impacts:
		var pose := image + 7
		if test.id == "M005" and test.tour.definition.attack is SplashAttack:
			# Voir les deux trajectoires au premier arrêt. Le projectile initial
			# vole seul six images pour Comète et quinze pour Artillerie.
			if image == impacts[0]:
				instants.append(image + 3)
			else:
				instants.insert(0, pose)
			continue
		if pose not in instants:
			instants.append(mini(test.duree, pose))

func _recommencer(id: String, modele: String, equipe: bool) -> void:
	essai = _essai(id, modele, equipe)
	_reserve = 0
	_derniere_image = 0
	var socles := carte.get_node("Socles")
	var points := essai.jeu.board.slots
	while socles.get_child_count() > points.size():
		socles.get_child(-1).free()
	for i in points.size():
		if socles.get_child_count() <= i:
			socles.add_child(BuildSlot.new())
		socles.get_child(i).position = points[i]
	carte.bind(essai.jeu, essai.skins)
	var facteur := 2.24
	carte.position = Vector2(956, 571)
	if id in ["M008", "M035"]:
		facteur = minf(2.07, 980 / (essai.tour.radius + 77))
		carte.position.x = 836
	elif id == "M073":
		facteur = 1.60
		carte.position = Vector2(700, 551)
	elif essai.tour.specialization == TowerRank.BLAZE:
		facteur = 1.51
		carte.position = Vector2(916, 550)
	elif id in Essai.SOUTIENS:
		facteur = 2.05
		carte.position.x = 801
	elif id == "M040":
		facteur = minf(2.14, 890.0 / essai.cible.position.x)
		carte.position.x = 832
	elif id == "M100" and modele == "comete":
		facteur = 1.63
		carte.position = Vector2(1028, 602)
	elif id == "M100" and modele == "givre":
		facteur = 1.39
		carte.position = Vector2(1127, 589)
	elif id in ["M100", "M101"]:
		facteur = 1.92
		carte.position.x = 1040
	elif id in ["M103", Research.LIVING]:
		carte.position = Vector2(1130, 537)
		facteur = 1.56
	elif id == Research.FAMILY:
		carte.position = Vector2(1032, 559)
		facteur = 1.65
	elif id == Research.THREAD:
		carte.position = Vector2(1200, 577)
		facteur = 1.56
	elif id in ["M044", "M055"]:
		carte.position.y = 549 if id == "M055" else 529
		facteur = 1.87
	elif modele == "artillerie":
		# Laisser l'apogée des trois obus sous le texte du module.
		facteur = 1.38
		carte.position = Vector2(964, 603)
	elif id in ["M081", "M087", "M092", "M026"]:
		carte.position.x = 875
		facteur = 1.92
	elif modele == "comete":
		facteur = 2.0
	carte.scale = Vector2.ONE * facteur
	_afficher()

func _afficher() -> void:
	# Les poses suivent le temps du labo, y compris en lecture image par image.
	carte.actualiser(essai.jeu, -1, -1, "", (essai.image - _derniere_image) * Essai.PAS)
	_derniere_image = essai.image
	plateau.queue_redraw()
	commandes.queue_redraw()

func _pas() -> void:
	essai.avancer()
	# Les couronnes et les traînées ont un historique, même pendant un saut.
	carte.effets.modules.update(essai.jeu)
	if essai.jeu.projectiles:
		carte.effets.cometes.actualiser(essai.jeu)

func examiner(image: int) -> void:
	pause = true
	_reserve = 0
	image = clampi(image, 0, essai.duree)
	if image < essai.image:
		_recommencer(essai.id, essai.modele, essai.equipe)
	while essai.image < image:
		_pas()
	_afficher()

func comparer() -> void:
	var image := essai.image
	var en_pause := pause
	_recommencer(essai.id, essai.modele, not essai.equipe)
	examiner(image)
	pause = en_pause

func _process(delta: float) -> void:
	if pause or sommaire:
		return
	_reserve += minf(delta, .1) * VITESSES[vitesse]
	if _reserve < Essai.PAS:
		return
	while _reserve >= Essai.PAS:
		if essai.image >= essai.duree:
			if defilement:
				choisir(index + 1)
			else:
				_recommencer(essai.id, essai.modele, essai.equipe)
			return
		_reserve -= Essai.PAS
		_pas()
	_afficher()

func commande(cle: String) -> void:
	match cle:
		"avant": choisir(index - 1)
		"apres": choisir(index + 1)
		"liste", "fermer", "partenaires":
			sommaire = not sommaire
			association = sommaire and cle == "partenaires"
			commandes.hover = ""
		"pause": pause = not pause
		"retour": examiner(essai.image - 1)
		"pas": examiner(essai.image + 1)
		"instant":
			var numero := instants.find(essai.image) if pause else -1
			examiner(instants[(numero + 1) % instants.size()])
		"avec", "sans":
			if (cle == "avec") != essai.equipe:
				comparer()
		"comparaison": comparer()
		"combinaison":
			var image := essai.image
			var en_pause := pause
			combinaison = not combinaison
			_reperer(_essai(essai.id, essai.modele, true))
			_recommencer(essai.id, essai.modele, essai.equipe)
			examiner(image)
			pause = en_pause
		"classique", "brasier":
			if brasier != (cle == "brasier"):
				brasier = cle == "brasier"
				_reperer(_essai(essai.id, essai.modele, true))
				_recommencer(essai.id, essai.modele, essai.equipe)
				pause = false
		"rejouer":
			_recommencer(essai.id, essai.modele, essai.equipe)
			pause = false
		"tout":
			defilement = not defilement
			if defilement:
				pause = false
				if not essai.equipe:
					comparer()
		_:
			if cle in Research.MODULES:
				choisir(modules.find(cle))
			elif cle.begins_with("associer_"):
				associer(cle.trim_prefix("associer_"))
			elif cle.begins_with("tour_"):
				choisir(index, cle.trim_prefix("tour_"))
			elif cle.begins_with("vitesse_"):
				vitesse = cle.get_slice("_", 1).to_int()
	commandes.queue_redraw()

func _pointer(point: Vector2, debut: bool, fin: bool) -> void:
	if debut:
		var cle: String = commandes.action(point)
		_glisse = cle == "piste"
		if not _glisse:
			if cle:
				commande(cle)
			elif not sommaire and CADRE.has_point(point):
				commande("pause")
	if _glisse:
		examiner(roundi((point.x - PISTE.position.x) / PISTE.size.x * essai.duree))
		if fin:
			_glisse = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.echo and event.keycode not in [KEY_LEFT, KEY_RIGHT]:
			return
		if event.keycode == KEY_ESCAPE:
			if sommaire: commande("liste")
			else: get_tree().quit()
		elif event.keycode == KEY_L:
			commande("liste")
		elif event.keycode == KEY_C:
			commande("partenaires")
		elif not sommaire:
			match event.keycode:
				KEY_UP: commande("avant")
				KEY_DOWN: commande("apres")
				KEY_SPACE, KEY_P: commande("pause")
				KEY_R: commande("rejouer")
				KEY_A: commande("tout")
				KEY_M: commande("comparaison")
				KEY_E: commande("instant")
				KEY_LEFT: commande("retour")
				KEY_RIGHT: commande("pas")
				_:
					var choix: int = event.keycode - KEY_1
					var tours: Array = Research.MODULES[essai.id].towers
					if choix >= 0 and choix < tours.size():
						choisir(index, tours[choix])
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer(to_local(event.position), event.pressed, not event.pressed)
	elif event is InputEventMouseMotion:
		var point := to_local(event.position)
		var cle: String = commandes.action(point)
		if commandes.hover != cle:
			commandes.hover = cle
			commandes.queue_redraw()
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if cle else Input.CURSOR_ARROW)
		if _glisse:
			_pointer(point, false, false)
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
	var sol := carte.position
	var facteur := carte.scale.x
	var encre := Etat.color(essai.id) if essai.equipe else HudCanvas.HUD_MUTED
	if essai.id == "M073":
		_dessiner_relais(sol, facteur)
	elif essai.id == Research.FAMILY:
		var rayon := essai.jeu.towers[1].radius * facteur
		plateau.draw_set_transform(sol, 0, Vector2(1, .8))
		plateau.draw_arc(Vector2.ZERO, rayon, -.25, .25, 32, encre, 4, true)
	elif essai.id == Research.THREAD:
		plateau.draw_line(sol - Vector2(493, 0), sol + Vector2(493, 0), Color("66d9ff27"), 64, true)
	elif essai.id in ["M008", "M035", "M087", "M092"]:
		var rayon := essai.tour.radius * facteur
		plateau.draw_set_transform(sol, 0, Vector2(1, .8))
		for i in range(-9, 9):
			var angle := i * .041
			plateau.draw_arc(Vector2.ZERO, rayon, angle, angle + .024, 5, Color(encre, .60), 3.2, true)
	elif essai.id in ["M055", "M071"]:
		var trace := PackedVector2Array()
		var teintes := PackedColorArray()
		var debut := -210 if essai.id == "M055" else -420
		for i in 81:
			var distance := Essai.DEPART + lerpf(debut, 155, i / 80.0)
			trace.append(sol + essai.jeu.board.route.sample(distance).origin * facteur)
			var alpha := smoothstep(0, 19, i) * (1.0 - smoothstep(65, 80, i))
			teintes.append(Color("66d9ff", alpha * .16))
		plateau.draw_polyline_colors(trace, teintes, 64, true)
	for t in essai.jeu.towers:
		if not t:
			continue
		var point := sol + t.position * facteur
		var teinte := encre if t == essai.porteuse() else HudCanvas.HUD_SKY
		var r := 79 * facteur
		plateau.draw_set_transform(point, 0, Vector2(1, .4))
		plateau.draw_circle(Vector2.ZERO, r, Color(teinte, .10), true, -1, true)
		plateau.draw_arc(Vector2.ZERO, r, 0, TAU, 96, Color(teinte, .54), 2.5, true)
		for j in 3:
			var a := j * TAU / 3 + essai.jeu.time * .5
			plateau.draw_arc(Vector2.ZERO, r + 9, a, a + .78, 20, Color(teinte, .84), 4, true)
	plateau.draw_set_transform(Vector2.ZERO)

func _dessiner_relais(sol: Vector2, facteur: float) -> void:
	var canon := essai.jeu.towers[1]
	var centre := sol + canon.position * facteur
	var rayon := canon.radius * facteur
	var projection := essai.jeu.board.route.y_scale
	var actif := Etat.braking(essai.tour, essai.jeu) > 0
	var encre := Etat.SKY if actif else HudCanvas.HUD_SKY
	var y := sol.y + essai.cible.position.y * facteur
	var gauche := sol.x + 98 * facteur
	var droite := centre.x - 68 * facteur
	var seuil := centre.x - sqrt(rayon * rayon - pow((y - centre.y) / projection, 2))
	# Les graduations sont fixes. Le changement de cadence se lit au passage de la frontière.
	plateau.draw_line(Vector2(gauche, y), Vector2(droite, y), Color(encre, .10), 30, true)
	for x in range(roundi(gauche), roundi(droite), 40):
		var teinte := encre if x >= seuil else Color.WHITE
		plateau.draw_line(Vector2(x, y - 6), Vector2(x, y + 6), Color(teinte, .55), 3, true)
	plateau.draw_set_transform(centre, 0, Vector2(1, projection))
	plateau.draw_arc(Vector2.ZERO, rayon, PI - .49, PI + .56, 48, Color(encre, .14 if actif else .06), 24, true)
	for i in range(-9, 10):
		var angle := PI + i * .056
		plateau.draw_arc(Vector2.ZERO, rayon, angle, angle + .035, 5, Color(encre, .95 if actif else .64), 4, true)
	plateau.draw_set_transform(Vector2.ZERO)
	plateau.draw_string(carte.skin.font, Vector2(seuil + 88, 366), "Portée du Canon lourd",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 23, encre)
