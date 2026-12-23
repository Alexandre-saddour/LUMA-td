extends Node2D
## Les navettes partagent le repère du plan, avant le zoom de la ville.

const DESSIN := preload("res://ville/archipel/illustrations.gd")
const PONTONS := preload("res://ville/archipel/pontons.gd")
const LIVREE := preload("res://ville/archipel/navettes.gdshader")
const OMBRE := Color("#1c3785")
const ECLAT := [
	Vector2(0, -1.6), Vector2(0.36, -0.36), Vector2(1.3, 0), Vector2(0.36, 0.36),
	Vector2(0, 1.6), Vector2(-0.36, 0.36), Vector2(-1.3, 0), Vector2(-0.36, -0.36),
]

# Les lignes sont réversibles. Chaque tronçon de Bézier indique ses deux
# poignées, puis son point de passage si ce n'est pas encore le ponton.
const TRAVERSEE_NORD := [
	"alizes", "petales", Vector2(1441, 421), Vector2(1347, 94), Vector2(1115, 116),
	Vector2(972, 127), Vector2(975, 249), Vector2(816, 252),
	Vector2(717, 254), Vector2(629, 231), Vector2(581, 340),
	Vector2(501, 521), Vector2(405, 504),
]
const TOUR_DE_LA_BAIE := [
	"alizes", "jetee", Vector2(1872, 447), Vector2(2082, 548), Vector2(2076, 809),
	Vector2(2073, 918), Vector2(2030, 1002),
]
const TOUR_DU_CAP := [
	"phare", "veille", Vector2(207, 567), Vector2(-72, 685), Vector2(-74, 883),
	Vector2(-76, 993), Vector2(56, 1101),
]

const SERVICES := {
	"port-4": { # Gare des navettes
		"nom": "Navette bleue",
		"coque": 0, "taille": 0.55, "couleur": Color.TRANSPARENT, "depart": "gare",
		"delai": Vector2(2.8, 4.2), "vitesse": Vector2(36, 42), "pause": Vector2(14, 26),
		"sortie": 0.16, "absence": Vector2(5, 10), "bord": Vector2(1000, 1490),
		"lignes": [
			["gare", "cascade", Vector2(1134, 773), Vector2(1189, 910)],
			["gare", "veille", Vector2(1127, 935), Vector2(809, 979), Vector2(620, 999),
				Vector2(461, 1016), Vector2(476, 1112)],
			["cascade", "veille", Vector2(1156, 1045), Vector2(805, 965), Vector2(612, 1002),
				Vector2(455, 1032), Vector2(432, 1128)],
			["cascade", "large", Vector2(1170, 989), Vector2(1011, 1158)],
			["veille", "large", Vector2(442, 1113), Vector2(751, 1106)],
		],
	},
	"port-11": { # Chantier naval
		"nom": "Navette turquoise",
		"coque": 1, "taille": 0.71, "couleur": Color("#00bca9"), "depart": "chantier",
		"delai": Vector2(10.5, 14.5), "vitesse": Vector2(39, 45), "pause": Vector2(11, 20),
		"sortie": 0.18, "absence": Vector2(6, 13), "bord": Vector2(2480, 536),
		"lignes": [
			["chantier", "jetee", Vector2(1869, 537), Vector2(2071, 660), Vector2(2063, 852),
				Vector2(2059, 935), Vector2(2010, 1000)],
			["chantier", "alizes", Vector2(1769, 512), Vector2(1733, 439)],
			TOUR_DE_LA_BAIE, TRAVERSEE_NORD,
			["alizes", "large", Vector2(1820, 501), Vector2(2111, 337)],
			["jetee", "large", Vector2(2198, 967), Vector2(2054, 599)],
		],
	},
	"petales-5": { # Maison Pivoine
		"nom": "Navette rose",
		"coque": 0, "taille": 0.45, "couleur": Color("#f04385"), "depart": "petales",
		"delai": Vector2(6, 9), "vitesse": Vector2(29, 36), "pause": Vector2(17, 33),
		"sortie": 0.24, "absence": Vector2(9, 18), "bord": Vector2(-430, 493),
		"lignes": [
			["phare", "petales", Vector2(270, 572), Vector2(384, 522)],
			TOUR_DU_CAP,
			["petales", "veille", Vector2(239, 575), Vector2(-82, 577), Vector2(-97, 841),
				Vector2(-107, 1016), Vector2(81, 1106)],
			["phare", "large", Vector2(112, 672), Vector2(-155, 448)],
			["petales", "large", Vector2(51, 538), Vector2(-216, 394)],
		],
	},
	"alizes-4": { # Atelier des planeurs
		"nom": "Navette violette",
		"coque": 1, "taille": 0.62, "couleur": Color("#9461f9"), "depart": "alizes",
		"delai": Vector2(19, 28), "vitesse": Vector2(26, 33), "pause": Vector2(24, 43),
		"sortie": 0.21, "absence": Vector2(12, 22), "bord": Vector2(1170, -300),
		"lignes": [
			["gare", "alizes", Vector2(1312, 798), Vector2(1492, 628), Vector2(1674, 649),
				Vector2(1891, 674), Vector2(1862, 478)],
			TRAVERSEE_NORD,
			["petales", "large", Vector2(449, 543), Vector2(582, 309), Vector2(624, 204),
				Vector2(681, 61), Vector2(624, -88)],
			["alizes", "large", Vector2(1406, 392), Vector2(1321, 55)],
		],
	},
	"veille-6": { # Sphère céleste
		"nom": "Navette dorée", "premiere_escale": "veille",
		"coque": 0, "taille": 0.49, "couleur": Color("#ff8a17"), "depart": "large",
		"delai": Vector2(4, 8), "vitesse": Vector2(33, 40), "pause": Vector2(19, 34),
		"sortie": 0.55, "absence": Vector2(29, 52), "bord": Vector2(-430, 907),
		"est": {"jetee": Vector2(2460, 892), "alizes": Vector2(2460, 774)},
		"lignes": [
			["large", "veille", Vector2(-195, 930), Vector2(-30, 1069)],
			["large", "phare", Vector2(-130, 923), Vector2(-23, 579)],
			TOUR_DU_CAP,
			["large", "jetee", Vector2(2211, 907), Vector2(2109, 1055)],
			["large", "alizes", Vector2(2009, 709), Vector2(2186, 438)],
			TOUR_DE_LA_BAIE,
		],
	},
}

class Navette extends Node2D:
	var batiment: String
	var service: Dictionary
	var quais := {}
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

	func _init(id: String, silhouettes: Array, source: DESSIN, graine: int) -> void:
		batiment = id
		service = SERVICES[id]
		var plan: Array = silhouettes[service.coque]
		pinceau = source
		hasard.seed = graine
		escale = service.depart
		attente = intervalle(service.delai)
		dessin = {"cle": "decor/navette-" + str(int(plan[3])), "sol": false,
				"id": "" if escale == "large" else batiment, "largeur_mobile": float(plan[2]) * service.taille}
		quais.large = service.bord
		for ligne in service.lignes:
			for quai in [ligne[0], ligne[1]]:
				if not quais.has(quai):
					var sol: Vector2 = PONTONS.QUAIS[quai].centre
					quais[quai] = sol - Vector2.DOWN * dessin.largeur_mobile * echelle(quai) * 0.26
		dessin.cadre = cadre_a(0.0)
		var peinture := ShaderMaterial.new()
		peinture.shader = LIVREE
		peinture.set_shader_parameter("couleur", service.couleur)
		material = peinture

	func intervalle(plage: Vector2) -> float:
		return hasard.randf_range(plage.x, plage.y)

	func echelle(quai: String) -> float:
		return 0.6 if quai == "large" else PONTONS.QUAIS[quai].largeur / 140.0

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

	# Monter à la verticale avant de s'écarter du quai, se poser au centre de l’escale.
	func progression(seconde: float) -> float:
		return smoothstep(0.9, duree - 0.9, seconde)

	# Même position pour le dessin et la vérification des croisements.
	func cadre_a(seconde: float) -> Rect2:
		var point: Vector2 = quais[escale]
		var largeur: float = dessin.largeur_mobile * echelle(escale)
		if not destination.is_empty():
			var t := progression(seconde)
			var levee := altitude(seconde)
			point = trajet.sample_baked(trajet.get_baked_length() * t, true)
			largeur = dessin.largeur_mobile * lerpf(echelle(escale), echelle(destination), t) * (1.0 - 0.12 * levee)
			point.y -= (0.23 * largeur + 2.3 * sin(seconde * 1.55)) * levee
		var taille := Vector2(largeur, largeur * 11.0 / 24.0)
		return Rect2(point - taille * 0.5, taille)

	func altitude(seconde: float) -> float:
		return smoothstep(0.0, 2.5, minf(seconde, duree - seconde))

	func avancer(delta: float) -> void:
		temps = minf(temps + delta, duree)
		hauteur = altitude(temps)
		distance = trajet.get_baked_length() * progression(temps)
		cap = trajet.sample_baked_with_rotation(distance, true).x
		dessin.cadre = cadre_a(temps)
		if temps >= duree:
			precedente = escale
			escale = destination
			destination = ""
			dessin.id = batiment if escale != "large" else ""
			attente = intervalle(service.absence if escale == "large" else service.pause)
			visites = 0 if escale == "large" else visites + 1
		queue_redraw()

	func _draw() -> void:
		if escale == "large" and destination.is_empty():
			return
		var cadre: Rect2 = dessin.cadre
		var centre := cadre.get_center()
		var w := cadre.size.x
		var quai := escale if destination.is_empty() or temps < duree * 0.5 else destination
		if hauteur < 1 and quai != "large":
			var ombre: Vector2 = PONTONS.QUAIS[quai].centre
			draw_set_transform(ombre, 0, Vector2(0.14, 0.024) * w * (1.0 - 0.35 * hauteur))
			draw_circle(Vector2.ZERO, 2.0, Color(OMBRE, 0.34 * (1.0 - hauteur)), true, -1, true)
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
var escales := {}
var _restauration := {}
var _hasard := RandomNumberGenerator.new()

func _ready() -> void:
	var teinte := ShaderMaterial.new()
	teinte.shader = PONTONS.COULEURS
	material = teinte
	visibility_changed.connect(_activer)
	_activer()

func _activer() -> void:
	# Au port, les premières navettes attendent l’ouverture de la traversée.
	set_process(is_visible_in_tree() and _iles.size() > 1 and not flotte.is_empty())

func configurer(plan: Array, ville: CityState) -> void:
	# Conserver les vols en cours lors des réparations. Une reprise peut aussi
	# retirer un bâtiment sans changer la liste des îles découvertes.
	var accessibles := ville.islands.map(func(ile): return ile.id)
	var reseau_conserve := _iles.all(func(id): return id in accessibles) and flotte.all(func(n): return n.batiment in ville.built)
	var actives := {}
	for n in flotte:
		if reseau_conserve:
			actives[n.batiment] = n
		else:
			n.free()
	flotte.clear()
	escales.clear()
	_iles = accessibles
	_restauration.clear()
	for ile in ville.islands:
		# Le mobilier du port est déjà en couleur dès la réparation du bâtiment.
		if ile.id != "port":
			_restauration[ile.id] = float(ville.happiness.islands[ile.id].count) / ile.sites.size()
	for id in SERVICES:
		if id not in ville.built:
			continue
		var n: Navette = actives.get(id)
		if not n:
			n = Navette.new(id, plan, pinceau, _hasard.randi())
			add_child(n)
		flotte.append(n)
		for quai in n.quais:
			if quai == "large":
				continue
			var lieu: Dictionary = PONTONS.QUAIS[quai]
			if lieu.ile in _iles and (not lieu.has("requis") or lieu.requis in ville.built):
				escales[quai] = lieu.ile
	_activer()
	rafraichir()
	queue_redraw()

func _draw() -> void:
	for id in escales:
		if id != "phare":
			PONTONS.dessiner(self, id, _restauration.get(escales[id], 1.0))

func rafraichir() -> void:
	for n in flotte:
		# Une navette absente reste au-delà du nouveau bord après redimensionnement.
		if n.escale == "large" and n.destination.is_empty():
			n.quais.large = _au_large(n, n.precedente)
			n.dessin.cadre = n.cadre_a(0.0)
		n.queue_redraw()

func _au_large(n: Navette, quai: String) -> Vector2:
	# Les points de fuite suivent les bords, y compris au format panoramique.
	var vue := (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(140.0)
	var p: Vector2 = n.service.get("est", {}).get(quai, n.service.bord)
	if p.x < 0: p.x = minf(p.x, vue.position.x)
	elif p.x > 2000: p.x = maxf(p.x, vue.end.x)
	elif p.y < 0: p.y = minf(p.y, vue.position.y)
	else: p.y = maxf(p.y, vue.end.y)
	return p

func _reserve(quai: String, n: Navette) -> bool:
	for autre in flotte:
		if autre == n:
			continue
		if autre.destination == quai:
			return true
		if autre.destination.is_empty():
			if autre.escale == quai:
				return true
			# La Sphère céleste appelle la visiteuse au Cap dès sa première arrivée.
			if autre.precedente.is_empty() and autre.service.get("premiere_escale") == quai:
				return true
	return false

func _choisir(n: Navette) -> Array:
	var choix := []
	var sortie := []
	var premiere: String = n.service.get("premiere_escale", "") if n.precedente.is_empty() else ""
	for ligne in n.service.lignes:
		if n.escale != ligne[0] and n.escale != ligne[1]:
			continue
		var vers: String = ligne[1] if ligne[0] == n.escale else ligne[0]
		if vers == "large":
			sortie = ligne
		elif vers in escales and (premiere.is_empty() or vers == premiere) and not _reserve(vers, n):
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
		n.quais.large = _au_large(n, ligne[1] if ligne[0] == "large" else ligne[0])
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
