extends Node2D
## Les navettes partagent le repère du plan, avant le zoom de la ville.

const DESSIN := preload("res://ville/archipel/illustrations.gd")
const LIVREE := preload("res://ville/archipel/navettes.gdshader")
const OMBRE := Color("#0064bf")
const ECLAT := [
	Vector2(0, -1.6), Vector2(0.36, -0.36), Vector2(1.3, 0), Vector2(0.36, 0.36),
	Vector2(0, 1.6), Vector2(-0.36, 0.36), Vector2(-1.3, 0), Vector2(-0.36, -0.36),
]

# Les deux silhouettes du pack gardent leurs hublots. Chaque navette a ses
# propres quais et lignes réversibles, avec les poignées de Bézier entre les quais.
const SERVICES := [
	{ # La grande bleue dessert le sud de l’archipel.
		"coque": 0, "taille": 0.76, "couleur": Color.TRANSPARENT, "depart": "port",
		"delai": Vector2(2.8, 4.2), "vitesse": Vector2(36, 42), "pause": Vector2(14, 26),
		"sortie": 0.16, "absence": Vector2(5, 10), "bord": Vector2.DOWN,
		"quais": {"ecume": Vector2(1282, 886), "veille": Vector2(553, 1002), "large": Vector2(890, 1500)},
		"lignes": [
			["port", "ecume", Vector2(1172, 725), Vector2(1178, 870)],
			["port", "veille", Vector2(1060, 990), Vector2(806, 950)],
			["ecume", "veille", Vector2(1096, 1052), Vector2(737, 930)],
			["ecume", "large", Vector2(1170, 940), Vector2(936, 1130)],
			["veille", "large", Vector2(758, 1020), Vector2(835, 1200)],
		],
	}, { # La turquoise relie les îles de l’est et passe parfois sous la planète.
		"coque": 1, "taille": 0.76, "couleur": Color("#00bca9"), "depart": "port",
		"delai": Vector2(10.5, 14.5), "vitesse": Vector2(39, 45), "pause": Vector2(11, 20),
		"sortie": 0.18, "absence": Vector2(6, 13), "bord": Vector2.RIGHT,
		"quais": {"ecume": Vector2(1842, 661), "alizes": Vector2(1624, 420), "petales": Vector2(604, 305),
			"large": Vector2(2450, 445)},
		"lignes": [
			["port", "ecume", Vector2(1490, 718), Vector2(1680, 556)],
			["port", "alizes", Vector2(1500, 727), Vector2(1750, 571)],
			["alizes", "ecume", Vector2(1830, 482), Vector2(2280, 461)],
			["alizes", "petales", Vector2(1358, 350), Vector2(1360, 95), Vector2(1115, 116),
				Vector2(972, 127), Vector2(975, 249), Vector2(816, 252),
				Vector2(717, 254), Vector2(674, 229)],
			["alizes", "large", Vector2(1810, 555), Vector2(2060, 308)],
			["ecume", "large", Vector2(2000, 649), Vector2(2110, 458)],
		],
	}, { # La rose fait de petits sauts entre le phare, les cerisiers et le cap.
		"coque": 0, "taille": 0.57, "couleur": Color("#f04385"), "depart": "petales",
		"delai": Vector2(6, 9), "vitesse": Vector2(29, 36), "pause": Vector2(17, 33),
		"sortie": 0.24, "absence": Vector2(9, 18), "bord": Vector2.LEFT,
		"quais": {"port": Vector2(340, 589), "petales": Vector2(228, 513),
			"veille": Vector2(103, 685), "large": Vector2(-430, 493)},
		"lignes": [
			["port", "petales", Vector2(321, 515), Vector2(289, 538)],
			["port", "veille", Vector2(267, 606), Vector2(206, 697)],
			["petales", "veille", Vector2(108, 519), Vector2(60, 585)],
			["port", "large", Vector2(112, 672), Vector2(-155, 448)],
			["veille", "large", Vector2(-93, 647), Vector2(-190, 450)],
		],
	}, { # La violette plane lentement en altitude et fait de longues escales.
		"coque": 1, "taille": 0.60, "couleur": Color("#9461f9"), "depart": "alizes",
		"delai": Vector2(19, 28), "vitesse": Vector2(26, 33), "pause": Vector2(24, 43),
		"sortie": 0.21, "absence": Vector2(12, 22), "bord": Vector2.UP,
		"quais": {"port": Vector2(1178, 224), "alizes": Vector2(1411, 110),
			"petales": Vector2(601, 159), "large": Vector2(1170, -300)},
		"lignes": [
			["port", "alizes", Vector2(1279, 219), Vector2(1343, 130)],
			["port", "petales", Vector2(1020, 27), Vector2(946, 238), Vector2(796, 252),
				Vector2(678, 263), Vector2(640, 208)],
			["port", "large", Vector2(1239, 65), Vector2(1112, -82)],
			["alizes", "large", Vector2(1256, 106), Vector2(1186, -64)],
		],
	}, { # La visiteuse dorée repart au large après une ou deux escales.
		"coque": 0, "taille": 0.61, "couleur": Color("#ff8a17"), "depart": "large",
		"delai": Vector2(4, 8), "vitesse": Vector2(33, 40), "pause": Vector2(19, 34),
		"sortie": 0.55, "absence": Vector2(29, 52), "bord": Vector2.RIGHT,
		"quais": {"port": Vector2(1793, 534), "alizes": Vector2(2028, 309),
			"ecume": Vector2(2043, 827), "large": Vector2(2430, 755)},
		"lignes": [
			["large", "ecume", Vector2(2226, 747), Vector2(2182, 867)],
			["large", "port", Vector2(2184, 601), Vector2(1931, 483)],
			["large", "alizes", Vector2(2129, 703), Vector2(2003, 545)],
			["port", "ecume", Vector2(2010, 502), Vector2(2054, 665)],
			["port", "alizes", Vector2(1918, 534), Vector2(2009, 458)],
			["alizes", "ecume", Vector2(2118, 514), Vector2(2004, 651)],
		],
	},
]

class Navette extends Node2D:
	var service: Dictionary
	var quais: Dictionary
	var dessin: Dictionary
	var pinceau: DESSIN
	var hasard := RandomNumberGenerator.new()
	var escale: String
	var precedente := ""
	var destination := ""
	var attente: float
	var visites := 0
	var trajet := Curve2D.new()
	var temps := 0.0
	var duree: float
	var hauteur := 0.0
	var cap := Vector2.ZERO
	var distance := 0.0

	func _init(profil: Dictionary, plan: Array, iles: Array, source: DESSIN, graine: int) -> void:
		service = profil
		pinceau = source
		hasard.seed = graine
		quais = service.quais.duplicate()
		if not quais.has("port"):
			quais.port = Vector2(plan[0], plan[1])
			if plan[3] == 1:
				quais.port += Vector2(12, 17) # Dégager la falaise au décollage.
		escale = service.depart if service.depart == "large" or service.depart in iles else "port"
		attente = intervalle(service.delai)
		dessin = {"cle": "decor/navette-" + str(int(plan[3])), "sol": false,
				"id": "" if escale == "large" else "port-4", "largeur_mobile": float(plan[2]) * service.taille}
		dessin.cadre = cadre_a(0.0)
		var peinture := ShaderMaterial.new()
		peinture.shader = LIVREE
		peinture.set_shader_parameter("couleur", service.couleur)
		material = peinture

	func intervalle(plage: Vector2) -> float:
		return hasard.randf_range(plage.x, plage.y)

	func echelle(ile: String) -> float:
		match ile:
			"port": return 1.0
			"ecume", "veille": return 0.81
			"large": return 0.52
			_: return 0.71

	func preparer(ligne: Array) -> void:
		var points := [quais[ligne[0]]] + ligne.slice(2) + [quais[ligne[1]]]
		if ligne[0] != escale:
			points.reverse()
		destination = ligne[1] if ligne[0] == escale else ligne[0]
		trajet.clear_points()
		for i in range(0, points.size(), 3):
			var p: Vector2 = points[i]
			trajet.add_point(p, points[i - 1] - p if i else Vector2.ZERO,
					points[i + 1] - p if i + 1 < points.size() else Vector2.ZERO)
		duree = 2.4 + trajet.get_baked_length() / intervalle(service.vitesse)
		temps = 0.0

	# Même position pour le dessin et la vérification des croisements.
	func cadre_a(seconde: float) -> Rect2:
		var point: Vector2 = quais[escale]
		var largeur: float = dessin.largeur_mobile * echelle(escale)
		if not destination.is_empty():
			var t := smoothstep(0.0, duree, seconde)
			var levee := altitude(seconde)
			point = trajet.sample_baked(trajet.get_baked_length() * t, true)
			largeur = dessin.largeur_mobile * lerpf(echelle(escale), echelle(destination), t) * (1.0 - 0.12 * levee)
			point.y -= (0.105 * largeur + 2.3 * sin(seconde * 1.55)) * levee
		var taille := Vector2(largeur, largeur * 11.0 / 24.0)
		return Rect2(point - taille * 0.5, taille)

	func altitude(seconde: float) -> float:
		return smoothstep(0.0, 2.5, minf(seconde, duree - seconde))

	func avancer(delta: float) -> void:
		temps = minf(temps + delta, duree)
		hauteur = altitude(temps)
		distance = trajet.get_baked_length() * smoothstep(0.0, duree, temps)
		cap = trajet.sample_baked_with_rotation(distance, true).x
		dessin.cadre = cadre_a(temps)
		if temps >= duree:
			precedente = escale
			escale = destination
			destination = ""
			dessin.id = "port-4" if escale != "large" else ""
			attente = intervalle(service.absence if escale == "large" else service.pause)
			visites = 0 if escale == "large" else visites + 1
		queue_redraw()

	func _draw() -> void:
		if escale == "large" and destination.is_empty():
			return
		var cadre: Rect2 = dessin.cadre
		var centre := cadre.get_center()
		var w := cadre.size.x
		if hauteur < 1:
			var ombre := centre + Vector2.DOWN * w * (0.33 + hauteur * 0.14)
			draw_set_transform(ombre, 0, Vector2(0.32, 0.034) * w * (1.0 - 0.35 * hauteur))
			draw_circle(Vector2.ZERO, 1.0, Color(OMBRE, 0.8 * (1.0 - hauteur)), true, -1, true)
			draw_set_transform(Vector2.ZERO)
		if hauteur > 0:
			_sillage(w)
		var angle := hauteur * cap.x * (0.038 + 0.065 * cap.y)
		draw_set_transform(centre, angle)
		pinceau.sprite(self, dessin.cle, Rect2(-cadre.size * 0.5, cadre.size))

	func _sillage(largeur: float) -> void:
		var pas := 21.0
		var arriere := distance - largeur * 0.41
		for i in 4:
			var rang := floori(arriere / pas) - i
			if rang < 0:
				break
			var age := (arriere - rang * pas) / (4.0 * pas)
			var force := sin(PI * age) * hauteur
			var p := trajet.sample_baked(rang * pas, true)
			p.y += 7.0 * sin(rang * 2.4) - largeur * 0.05 - 12.0 * age
			draw_circle(p, 6.0 * force, Color(0.5, 0.96, 1, 0.18 * force), true, -1, true)
			if rang % 3 == 0:
				draw_set_transform(p, 0, Vector2.ONE * 4.2 * force)
				draw_colored_polygon(ECLAT, Color(1, 0.94, 0.68, force))
				draw_set_transform(Vector2.ZERO)
			else:
				draw_circle(p, 2.4 * force, Color(1, 1, 0.94, 0.86 * force), true, -1, true)

var pinceau: DESSIN
var flotte: Array[Navette] = []
var _iles := []
var _hasard := RandomNumberGenerator.new()

func _ready() -> void:
	visibility_changed.connect(_activer)
	_activer()

func _activer() -> void:
	set_process(is_visible_in_tree() and not flotte.is_empty())

func configurer(plan: Array, iles: Array[Dictionary]) -> void:
	# La baie s’ouvre quand le phare et la gare sont réparés. Une nouvelle
	# découverte enrichit les destinations sans interrompre les vols en cours.
	var accessibles := iles.map(func(ile): return ile.id)
	if not _iles.all(func(id): return id in accessibles):
		for n in flotte:
			n.free()
		flotte.clear()
	_iles = accessibles
	if "ecume" in _iles and flotte.is_empty():
		for profil in SERVICES:
			var n := Navette.new(profil, plan[profil.coque], _iles, pinceau, _hasard.randi())
			flotte.append(n)
			add_child(n)
	_activer()

func rafraichir() -> void:
	for n in flotte:
		n.queue_redraw()

func _au_large(n: Navette) -> Vector2:
	# Les points de fuite suivent les bords, y compris au format panoramique.
	var vue := (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(140.0)
	var p: Vector2 = n.service.quais.large
	match n.service.bord:
		Vector2.LEFT: p.x = minf(p.x, vue.position.x)
		Vector2.RIGHT: p.x = maxf(p.x, vue.end.x)
		Vector2.UP: p.y = minf(p.y, vue.position.y)
		Vector2.DOWN: p.y = maxf(p.y, vue.end.y)
	return p

func _choisir(n: Navette) -> Array:
	var choix := []
	var sortie := []
	for ligne in n.service.lignes:
		if n.escale != ligne[0] and n.escale != ligne[1]:
			continue
		var vers: String = ligne[1] if ligne[0] == n.escale else ligne[0]
		if vers == "large":
			sortie = ligne
		elif vers in _iles:
			choix.append(ligne)
	var dehors := flotte.filter(func(v): return v.escale == "large" or v.destination == "large").size()
	if not sortie.is_empty():
		var visiteuse: bool = n.service.depart == "large"
		if choix.is_empty() or (visiteuse and n.visites >= 2):
			return sortie if dehors < 2 else []
		if dehors < 2 and (visiteuse or n.precedente != "large") and n.hasard.randf() < n.service.sortie:
			return sortie
	if choix.is_empty():
		return []
	if choix.size() > 1 and n.hasard.randf() < 0.74:
		choix = choix.filter(func(l): return n.precedente not in [l[0], l[1]])
	return choix[n.hasard.randi_range(0, choix.size() - 1)]

# Réserver la place des deux coques sur chaque quart de seconde, jusqu’au
# dernier atterrissage. Une navette posée garde sa place tant qu’elle n’a pas
# annoncé de départ. Le contrôle n’a lieu qu’au quai, jamais de freinage en vol.
func _passage_libre(n: Navette) -> bool:
	for autre in flotte:
		if n == autre:
			continue
		var fin := maxf(n.duree, autre.duree - autre.temps)
		var a := n.cadre_a(0.0)
		var b: Rect2 = autre.dessin.cadre
		for i in range(1, ceili(fin * 4.0) + 1):
			var t := i * 0.25
			var suivant := n.cadre_a(t)
			var voisin := autre.cadre_a(autre.temps + t) if autre.destination != "" else b
			if a.merge(suivant).grow(15.0).intersects(b.merge(voisin)):
				return false
			a = suivant
			b = voisin
	return true

func _depart(n: Navette) -> bool:
	# Garder des temps de repos, même quand les cinq appareils sont présents.
	if flotte.filter(func(v): return v.destination != "").size() >= 3:
		return false
	var ligne := _choisir(n)
	if ligne.is_empty():
		return false
	if "large" in ligne:
		n.quais.large = _au_large(n)
	n.preparer(ligne)
	if not _passage_libre(n):
		n.destination = ""
		return false
	n.dessin.id = "" # Laisser passer les clics pendant la traversée.
	n.avancer(0.0)
	return true

func _process(delta: float) -> void:
	# Placer tout le monde au même instant avant d’autoriser les départs.
	for n in flotte:
		if n.destination.is_empty():
			n.attente -= delta
		else:
			n.avancer(delta)
	for n in flotte:
		if n.destination.is_empty() and n.attente <= 0.0 and not _depart(n):
			n.attente = n.hasard.randf_range(2.0, 5.0)
