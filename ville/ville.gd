class_name CityView
extends HudCanvas
## Les façades classiques et les skins partagent les mêmes coordonnées de ville.

signal batiment_clique(identifiant: String)

const FORMAT := Vector2(1672, 941)
const SEPARATION := 826.0
const ESPLANADES := preload("res://ville/esplanades.png")
const FACADES := preload("res://ville/facades.gd")
const PLANS := "res://ville/skins/socles/positions.json"
const ENTRE_RANGEES := 456.0
const COLLECTIONS := {"lagon": "Lagon", "canopee": "Canopée", "eclipse": "Éclipse"}
# Rectangles du kit LUMA 2, en pixels dans l’illustration de la ville.
const IMPLANTATIONS := [
	Rect2(263, 26, 536, 357), Rect2(877, 28, 588, 360),
	Rect2(21, 281, 564, 408), Rect2(1136, 313, 524, 382),
]
const ZONE_USINE_ECLIPSE := Rect2(855, 10, 542, 350)
# Le toit de la façade classique reste devant le skin de la rangée du fond.
const TOITS := [
	[Vector2(0,456), Vector2(64,456), Vector2(154,407), Vector2(179,383), Vector2(211,366),
		Vector2(242,356), Vector2(243,349), Vector2(277,342), Vector2(277,320), Vector2(286,312),
		Vector2(304,313), Vector2(312,324), Vector2(312,342), Vector2(343,352), Vector2(346,357),
		Vector2(382,371), Vector2(402,386), Vector2(493,456), Vector2(SEPARATION,456)],
	[Vector2(SEPARATION,456), Vector2(1252,456), Vector2(1255,419), Vector2(1279,397),
		Vector2(1298,387), Vector2(1298,381), Vector2(1320,375), Vector2(1320,361), Vector2(1315,353),
		Vector2(1318,343), Vector2(1332,341), Vector2(1337,349), Vector2(1331,359), Vector2(1331,375),
		Vector2(1350,377), Vector2(1377,355), Vector2(1390,350), Vector2(1392,344), Vector2(1422,339),
		Vector2(1422,321), Vector2(1431,316), Vector2(1440,324), Vector2(1440,340), Vector2(1450,347),
		Vector2(1480,359), Vector2(1497,375), Vector2(1498,328), Vector2(1490,318), Vector2(1494,306),
		Vector2(1506,301), Vector2(1516,310), Vector2(1516,320), Vector2(1510,327), Vector2(1510,380),
		Vector2(1567,456), Vector2(1672,456)]
]
# Les deux rangées se recouvrent. Chacune des quatre illustrations contient
# une combinaison avant/fond par côté. Le raccord traverse la place centrale.
const VUES := [
	preload("res://ville/terrains.png"), preload("res://ville/avant.png"),
	preload("res://ville/fond.png"), preload("res://ville/complete.png")
]
const NOMS := ["Centre technologique", "Usine", "Banque", "Laboratoire génétique"]
const CENTRES := [Vector2(530,300), Vector2(1170,300), Vector2(306,578), Vector2(1406,582)]
const RAYONS := [Vector2(266,77), Vector2(295,79), Vector2(294,117), Vector2(263,110)]
const LARGEURS := [400, 220, 244, 406]
const ESCALIERS := [Rect2(548,365,206,75), Rect2(924,365,153,76),
	Rect2(330,648,227,106), Rect2(1268,669,167,71)]
# Contours en coordonnées de l’illustration, y compris les étals de la banque.
var _contours: Array[PackedVector2Array] = [
	PackedVector2Array([Vector2(310,325), Vector2(320,261), Vector2(405,190), Vector2(421,100), Vector2(494,14), Vector2(501,152),
		Vector2(556,111), Vector2(534,19), Vector2(563,4), Vector2(658,24), Vector2(682,102), Vector2(648,131), Vector2(650,176), Vector2(693,152),
		Vector2(698,96), Vector2(720,148), Vector2(731,62), Vector2(745,144), Vector2(770,178), Vector2(767,257), Vector2(797,278),
		Vector2(817,371), Vector2(730,395), Vector2(552,395), Vector2(368,369)]),
	PackedVector2Array([Vector2(835,373), Vector2(851,282), Vector2(913,258), Vector2(969,191), Vector2(1074,113),
		Vector2(1111,129), Vector2(1159,108), Vector2(1172,124), Vector2(1177,53), Vector2(1239,51), Vector2(1252,114),
		Vector2(1274,120), Vector2(1277,76), Vector2(1330,73), Vector2(1341,181), Vector2(1382,200), Vector2(1394,252),
		Vector2(1448,280), Vector2(1456,366), Vector2(1241,419), Vector2(1094,417), Vector2(918,393)]),
	PackedVector2Array([Vector2(60,580), Vector2(59,429), Vector2(125,410), Vector2(168,372), Vector2(263,342), Vector2(277,295),
		Vector2(309,292), Vector2(320,339), Vector2(402,375), Vector2(544,480), Vector2(527,623), Vector2(534,651), Vector2(344,689),
		Vector2(242,683), Vector2(239,751), Vector2(168,761), Vector2(21,723), Vector2(6,615)]),
	PackedVector2Array([Vector2(1150,651), Vector2(1177,546), Vector2(1257,487), Vector2(1250,413), Vector2(1309,371),
		Vector2(1324,315), Vector2(1351,347), Vector2(1408,311), Vector2(1431,270), Vector2(1473,320), Vector2(1496,305),
		Vector2(1518,369), Vector2(1524,444), Vector2(1569,392), Vector2(1630,460), Vector2(1633,555), Vector2(1652,651),
		Vector2(1545,690), Vector2(1260,693)])
]

const RETOUR := Rect2(36, 962, 228, 76)
const SKINS := Rect2(288, 962, 196, 76)
const DUREE := 0.65
var _textures: Dictionary[String, Texture2D] = {}
var _masques: Dictionary[Texture2D, BitMap] = {}
var _facades := FACADES.new(VUES)
var _socle := "socle"
var _plans: Dictionary = {}
var _centres := CENTRES.duplicate()
var _rayons := RAYONS.duplicate()
var _escaliers := ESCALIERS.duplicate()
var _zones := IMPLANTATIONS.duplicate()
var _session: GameSession
var _etincelles := [0.0, 0.0, 0.0, 0.0]
var _message := ""
var _temps := 0.0

func _ready() -> void:
	set_process(false)
	visibility_changed.connect(_effacer_effets)

func bind(session: GameSession, theme_data: GameSkin) -> void:
	_session = session
	skin = theme_data
	var choix := session.collection.current("socle")
	if choix != _socle:
		_disposer(choix)
		queue_redraw()

func _disposer(choix: String) -> void:
	_socle = choix
	if choix == "socle":
		_centres = CENTRES.duplicate()
		_rayons = RAYONS.duplicate()
		_escaliers = ESCALIERS.duplicate()
		_zones = IMPLANTATIONS.duplicate()
		return
	if _plans.is_empty():
		_plans = JSON.parse_string(FileAccess.get_file_as_string(PLANS)).socles
	var terrains: Dictionary = _plans[choix.get_slice("_", 1)].terrains
	for i in CityState.IDS.size():
		var lot: Dictionary = terrains[CityState.IDS[i]]
		var p: Array = lot.parcelle
		var e: Array = lot.escalier
		var b: Array = lot.batiment
		_centres[i] = Vector2(p[0], p[1])
		_rayons[i] = Vector2(p[2], p[3])
		_escaliers[i] = Rect2(e[0], e[1], e[2], e[3])
		_zones[i] = Rect2(b[0], b[1], b[2], b[3])

func _effacer_effets() -> void:
	_etincelles.fill(0.0)
	_temps = 0.0
	set_process(false)

func _construit(i: int) -> bool:
	return CityState.IDS[i] in _session.city.built

func _etat(cote: int) -> int:
	return int(_construit(cote + 2)) + 2 * int(_construit(cote))

# Les quatre façades classiques font partie des illustrations de la ville.
static func portrait_classique(categorie: String) -> AtlasTexture:
	var i := CityState.IDS.find(categorie)
	var centre: Vector2 = [Vector2(586, 207), Vector2(1168, 285), Vector2(292, 521), Vector2(1410, 504)][i]
	var rayon: int = [205, 213, 225, 207][i]
	var cadre := AtlasTexture.new()
	cadre.atlas = VUES[2 if i < 2 else 1]
	cadre.region = Rect2(centre - Vector2.ONE * rayon, Vector2.ONE * rayon * 2)
	return cadre

func texture_apparence(id: String) -> Texture2D:
	if id == "socle":
		return VUES[0]
	if not _textures.has(id):
		var fichier := "res://ville/skins/%s/%s.png" % [id.get_slice("_", 1), id.get_slice("_", 0)]
		if id.begins_with("socle_"):
			fichier = "res://ville/skins/socles/%s.png" % id.get_slice("_", 1)
		_textures[id] = load(fichier)
	return _textures[id]

func _texture_skin(i: int) -> Texture2D:
	var categorie: String = CityState.IDS[i]
	var id := _session.collection.current(categorie)
	return null if id == categorie else texture_apparence(id)

func _zone_skin(i: int) -> Rect2:
	if _socle == "socle" and i == 1 and _session.collection.current("usine") == "usine_eclipse":
		return ZONE_USINE_ECLIPSE
	return _zones[i]

func _touche_skin(i: int, p: Vector2) -> bool:
	var texture := _texture_skin(i)
	if not texture and _socle == "socle":
		return Geometry2D.is_point_in_polygon(p, _contours[i])
	var zone := _zone_skin(i)
	if not zone.has_point(p):
		return false
	if not texture:
		return Geometry2D.is_point_in_polygon((p - zone.position) / zone.size, _facades.points[i])
	# Les espaces transparents laissent passer le clic vers la rangée du fond.
	if not _masques.has(texture):
		var masque := BitMap.new()
		masque.create_from_image_alpha(texture.get_image(), 0.2)
		_masques[texture] = masque
	var pixel := Vector2i((p - zone.position) / zone.size * texture.get_size())
	return _masques[texture].get_bitv(pixel)

func _pastille(i: int) -> Rect2:
	var dimensions := Vector2(LARGEURS[i], 68)
	return Rect2(_centres[i] - dimensions * 0.5, dimensions)

func hit(point: Vector2) -> String:
	if RETOUR.has_point(point):
		return "back"
	if SKINS.has_point(point):
		return "skins"
	var p := point * FORMAT / size
	for i in CityState.IDS.size():
		if not _construit(i) and _pastille(i).has_point(p):
			return "lot_%d" % i
	# Un bâtiment du premier plan peut recouvrir une partie du terrain du fond.
	for i in [2, 3, 0, 1]:
		if _escaliers[i].has_point(p):
			return "lot_%d" % i
		if _construit(i):
			if _touche_skin(i, p):
				return "lot_%d" % i
		elif ((p - _centres[i]) / _rayons[i]).length_squared() <= 1.0:
			return "lot_%d" % i
	return ""

func voisin(cible: String, touche: int) -> String:
	if not cible.begins_with("lot_"):
		return "lot_0"
	var pas := 1 if touche in [KEY_LEFT, KEY_RIGHT] else 2
	return "lot_%d" % (cible.trim_prefix("lot_").to_int() ^ pas)

func activer(i: int) -> void:
	if _session.modal != "city" or not _session.can_visit_city or i < 0 or i >= CityState.IDS.size():
		return
	var id: String = CityState.IDS[i]
	if _construit(i):
		batiment_clique.emit(id)
		return
	if _session.build_in_city(id):
		_etincelles[i] = DUREE
		_message = "%s   •   −%d or" % [NOMS[i], CityState.COST]
	else:
		var manque := CityState.COST - _session.wallet.balance
		_message = "Il manque %d pièce%s d’or." % [manque, "s" if manque > 1 else ""]
	_temps = 1.6
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	for i in _etincelles.size():
		_etincelles[i] = maxf(0.0, _etincelles[i] - delta)
	_temps = maxf(0.0, _temps - delta)
	set_process(_temps > 0)
	queue_redraw()

func _bouton(i: int) -> void:
	var actif := hover == "lot_%d" % i
	var construit := _construit(i)
	if construit and not actif:
		return
	var zone := _pastille(i)
	var rect := Rect2(zone.position * size / FORMAT, zone.size * size / FORMAT)
	if actif:
		rect.position.y -= 4
	var centre := rect.get_center()
	if construit:
		var largeur := skin.font.get_string_size(NOMS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x + 57
		_pill(Rect2(centre - Vector2(largeur / 2, 34), Vector2(largeur, 68)), 34)
		_label(NOMS[i], centre.x, centre.y, 29)
		return
	var assez := _session.wallet.balance >= CityState.COST
	_pill(rect, 39, "dark" if assez else "dim", actif)
	var plus := Vector2(rect.position.x + 41, centre.y)
	draw_circle(plus, 24, skin.mint if assez else skin.light, true, -1, true)
	for axe in [Vector2.RIGHT, Vector2.DOWN]:
		_line(plus - 11 * axe, plus + 11 * axe, skin.plum, 6)
	var bord := rect.end.x
	_label(NOMS[i], plus.x + 38, centre.y, 29, skin.white, true, rect.size.x - 196)
	_line(Vector2(bord - 104, centre.y - 17), Vector2(bord - 104, centre.y + 17), Color("#ffffff45"), 2)
	_coin(Vector2(bord - 76, centre.y), 36)
	_label(CityState.COST, bord - 35, centre.y, 30, Color("#ffdf77") if assez else Color("#ffb5af"))

func _briller(i: int) -> void:
	var t: float = 1.0 - _etincelles[i] / DUREE
	for j in 14:
		var angle := TAU * j / 14.0
		var p := Vector2(cos(angle) * 207, sin(angle) * 113) * (0.72 + t * 0.46)
		p += _centres[i] - Vector2(0, 34 + t * 99)
		var r := (7 + (j % 4) * 3) * sin(PI * (0.18 + 0.82*t))
		var teinte := Color("fffad7") if j % 2 == 0 else Color("ffdb60")
		var points := PackedVector2Array()
		for k in 8:
			var rayon := r if k % 2 == 0 else r * 0.36
			points.append(p + Vector2.from_angle(k * PI / 4.0) * rayon * Vector2(0.8, 1.2))
		draw_colored_polygon(points, teinte)


func _dessiner_skin(i: int, texture: Texture2D) -> void:
	var zone := _zone_skin(i)
	var centre := zone.position + zone.size * Vector2(0.5, 0.86)
	var echelle := size / FORMAT
	draw_set_transform(centre * echelle, 0, echelle * Vector2(1.0, 0.21))
	for rayon in [0.49, 0.45, 0.39]:
		draw_circle(Vector2.ZERO, zone.size.x * rayon, Color("35145b1a"), true, -1.0, true)
	if not texture:
		draw_set_transform(zone.position * echelle, 0, zone.size * echelle)
		draw_colored_polygon(_facades.points[i], Color.WHITE, _facades.uvs[i], VUES[2 if i < 2 else 1])
	draw_set_transform(Vector2.ZERO, 0, echelle)
	if texture:
		draw_texture_rect(texture, zone, false)

func _dessiner_region(vue: Texture2D, zone: Rect2) -> void:
	var ratio := vue.get_size() / FORMAT
	draw_texture_rect_region(vue, zone, Rect2(zone.position * ratio, zone.size * ratio))

func _dessiner_cote(cote: int) -> void:
	var x := 0.0 if cote == 0 else SEPARATION
	var largeur := SEPARATION if cote == 0 else FORMAT.x - SEPARATION
	var fond := _texture_skin(cote) if _construit(cote) else null
	var avant := _texture_skin(cote + 2) if _construit(cote + 2) else null
	if not fond and not avant:
		_dessiner_region(VUES[_etat(cote)], Rect2(x, 0, largeur, FORMAT.y))
		return
	var haut: Texture2D = ESPLANADES if fond else VUES[2 if _construit(cote) else 0]
	_dessiner_region(haut, Rect2(x, 0, largeur, ENTRE_RANGEES))
	if fond:
		_dessiner_skin(cote, fond)
	if not avant and _construit(cote + 2):
		var points := PackedVector2Array(TOITS[cote])
		points.append(Vector2(x + largeur, FORMAT.y))
		points.append(Vector2(x, FORMAT.y))
		var uvs := PackedVector2Array()
		for p in points:
			uvs.append(p / FORMAT)
		draw_colored_polygon(points, Color.WHITE, uvs, VUES[1])
	else:
		_dessiner_region(ESPLANADES if avant else VUES[0], Rect2(x, ENTRE_RANGEES, largeur, FORMAT.y - ENTRE_RANGEES))
		if avant:
			_dessiner_skin(cote + 2, avant)

func _draw() -> void:
	if not _session:
		return
	draw_set_transform(Vector2.ZERO, 0, size / FORMAT)
	if _socle == "socle":
		for cote in 2:
			_dessiner_cote(cote)
	else:
		draw_texture_rect(texture_apparence(_socle), Rect2(Vector2.ZERO, FORMAT), false)
		for i in CityState.IDS.size():
			if _construit(i):
				_dessiner_skin(i, _texture_skin(i))
	for i in CityState.IDS.size():
		if _etincelles[i] > 0:
			_briller(i)
	draw_set_transform(Vector2.ZERO)
	for i in CityState.IDS.size():
		_bouton(i)
	_pill(RETOUR, 38, "dark", hover == "back")
	_line(Vector2(84, 988), Vector2(72, 1000))
	_line(Vector2(72, 1000), Vector2(84, 1012))
	_label("Retour", 169, 1000, 33)
	_skins_button(SKINS)
	_gold_balance(Vector2(1602, 962), _session.wallet.balance)
	_pill(Rect2(697, 962, 526, 76), 38)
	if _temps > 0:
		_label(_message, 960, 1000, 31, skin.white, false, 480)
	else:
		_label("Ma ville", 814, 1000, 34, skin.mint)
		_line(Vector2(913, 982), Vector2(913, 1018), Color("#ad83ce"), 2)
		_label("%d / %d bâtiments" % [_session.city.built.size(), CityState.IDS.size()], 1063, 1000, 31)
