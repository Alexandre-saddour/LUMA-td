extends RefCounted
## Les promenades partent de la position de chaque figurant et se parcourent
## dans les deux sens. Les distances sont exprimées dans le repère du port.
const PREPARATIONS := preload("res://ville/archipel/preparations.gd")
const PACK := preload("res://ville/archipel/archipel.tres")
const BALADES := {
	"port-1": Vector2(24, -28),
	"port-2": Vector2(-35, 0),
	"port-5": Vector2(96, 26),
	"port-6": Vector2(-48, 9),
	"port-7": Vector2(0, 39),
	"port-8": Vector2(57, 11),
	"port-9": Vector2(-38, 1),
	"port-11": Vector2(58, 1),
	"port-13": Vector2(54, -6),
	"port-14": Vector2(20, 27),
	"port-15": Vector2(15, -19),
	"port-16": Vector2(56, -2),
	"port-17": Vector2(48, 3),
	"port-18": Vector2(59, 1),
	"port-20": Vector2(27, 10),
	"ecume-1": Vector2(-60, 11),
	"ecume-2": Vector2(-47, -14),
	"ecume-3": Vector2(50, 1),
	"ecume-5": Vector2(-86, 20),
	"ecume-6": Vector2(26, -53),
	"ecume-3/2": Vector2(-30, -9),
	"alizes-1": Vector2(-32, 30),
	"alizes-2": Vector2(-40, -20),
	"alizes-4": Vector2(-58, 17),
	"alizes-5": Vector2(-52, -3),
	"petales-1": Vector2(49, -22),
	"petales-2": Vector2(-46, 71),
	"petales-4": Vector2(-64, -14),
	"petales-5": Vector2(66, -25),
	"veille-1": Vector2(55, 23),
	"veille-2": Vector2(41, -6),
	"veille-3": Vector2(-39, -1),
	"veille-4": Vector2(-35, 14),
	"veille-5": Vector2(54, -6),
	"veille-6": Vector2(35, 0),
}
const ECHARPES := [Color("fb487d"), Color("ffd716"), Color("00e2ff")]
const COUPLES := ["port-3", "port-4", "port-12", "port-19", "ecume-4", "alizes-6", "petales-3"]


class Promeneur:
	var maison: Rect2
	var ombre: Vector2
	var trajet: Vector2
	var depart: float
	var duree: float
	var periode: float
	var phase: float
	var variante: int
	var regard: float
	var marche: float
	var pas: float
	var salut: float
	var joie: float
	var echange: float
	var seconde: float
	var voisin: bool
	var reponse := -10.

	func _init(d: Dictionary) -> void:
		maison = d.cadre
		ombre = d.ombre.position
		variante = int(d.cle.get_slice("-", 1))
		voisin = d.id in COUPLES
		var cle: String = d.id if d.habitant == 1 else d.id + "/" + str(d.habitant)
		trajet = BALADES.get(cle, Vector2.ZERO)
		phase = fposmod(ombre.x * .029 + ombre.y * .095, TAU)
		duree = trajet.length() / (16. + 3. * sin(phase))
		periode = 2. * duree + 6.8 + 1.4 * cos(phase)
		depart = -fposmod(phase * 7.9, periode)

	func avancer(d: Dictionary, temps: float) -> void:
		seconde = maxf(0., temps - depart)
		var t := fposmod(seconde, periode)
		var decal := Vector2.ZERO
		marche = 0.
		var tourne := 1.
		regard = -1. if variante == 2 else 1.
		if duree > 0.:
			# Départ, observation de la destination, demi-tour, retour et pause.
			var aller := t - 1.6
			var retour := aller - duree - 2.2
			var u := _trajet(aller) - _trajet(retour)
			decal = trajet * u
			var age := retour if retour > 0. else aller
			marche = smoothstep(0., .20, age) * (1. - smoothstep(duree - .20, duree, age))
			pas = u * trajet.length() * TAU / maxf(5., maison.size.x * .54)
			if retour > 0.:
				pas = -pas
			var sens := 1. if trajet.x < 0 else -1.
			var changement := smoothstep(-.65, -.31, retour) - smoothstep(duree + .65, duree + 1., retour)
			regard = sens if changement < .5 else -sens
			tourne = 1. - .36 * sin(PI * changement)
		var epoque := fposmod(temps + float(d.id.hash() % 183) / 13., 13.)
		if voisin:
			regard = -1. if d.habitant == 1 else 1.
			if d.id == "ecume-4":
				regard = -regard
			echange = clampf((epoque - 1.8) / 2., 0., 1.) if d.habitant == 1 else 0.
		else:
			echange = 0.
			epoque = fposmod(temps + phase * 4.8, 14. + cos(phase))
		var signe: float = epoque - .65 * (d.habitant - 1)
		salut = smoothstep(.72, 1.05, signe) * (1. - smoothstep(1.92, 2.32, signe)) * (1. - marche)
		joie = sin(PI * clampf((signe - 1.15) / .56, 0., 1.)) if voisin else 0.
		var accueil := temps - reponse
		salut = maxf(salut, smoothstep(0., .24, accueil) - smoothstep(1.02, 1.37, accueil))
		var taille := maison.size
		var pied := maison.position + taille * Vector2(.5, .94) + decal
		pied.y -= taille.y * (.14 * joie + .039 * absf(sin(pas)) * marche)
		taille.x *= tourne
		d.cadre = Rect2(pied - taille * Vector2(.5, .94), taille)
		d.ombre.position = ombre + decal

	# Accélération et freinage courts, foulée uniforme entre les deux.
	func _trajet(t: float) -> float:
		var s := clampf(t, 0., duree)
		var rampe := minf(.30, duree * .25)
		if s < rampe:
			return s * s * .5 / rampe / (duree - rampe)
		if s > duree - rampe:
			return 1. - (duree - s) ** 2 * .5 / rampe / (duree - rampe)
		return (s - .5 * rampe) / (duree - rampe)


# Le casque et la combinaison sont ceux du dessin original. Une seule série
# de calques pour tous les habitants, la couleur de l'écharpe varie par pilote.
enum { TETE, BUSTE, RUBAN, COL, BRAS, JAMBE }
var _atlas: Texture2DArray
var _support: Texture2D


const PILOTE := "decor/pilote-0"
const DENSITE := 1.5
const COUCHES := ["habitants", 100, 120, DENSITE, TETE, BUSTE, RUBAN, COL, BRAS, JAMBE]

static func _texture(corps: String, defs: String) -> Image:
	var image := Image.new()
	var svg := (
		'<svg xmlns="http://www.w3.org/2000/svg" width="100" height="120" viewBox="0 0 100 120">'
		+ defs
		+ corps
		+ "</svg>"
	)
	var erreur := image.load_svg_from_string(svg, DENSITE)
	assert(erreur == OK)
	image.fix_alpha_edges()
	image.generate_mipmaps()
	return image


static func rasteriser() -> Array[Image]:
	var images: Array[Image] = []
	var svg: String = PACK.svg[PILOTE]
	var defs := svg.substr(svg.find("<defs>")).split("</defs>")[0] + "</defs>"
	var formes := svg.split("</defs>")[1].trim_suffix("</svg>")
	var casque := formes.find('<circle cx="53"')
	images.append(_texture(formes.substr(casque), defs))
	var pieces := formes.left(casque).replace("#FB487D", "#FFFFFF").replace("/>", "/>|").split("|", false)
	images.append(_texture(pieces[0] + pieces[7] + "".join(pieces.slice(11, 16)), defs))
	images.append(_texture(pieces[1] + pieces[2], defs))
	images.append(_texture(pieces[16], defs))
	images.append(_texture('<path fill="url(#luHelmet)" d="M33 60Q21 60 21 78L32 80L40 66Z"/>' + pieces[9], defs))
	images.append(_texture(
		'<path fill="#091761" d="M33 87H50L49 105H32Z"/>' + pieces[4] + '<path fill="#5A85FB" d="M34 91H49V98H31Z"/>',
		defs
	))
	return images


func _preparer(c: CanvasItem) -> void:
	var images: Array[Image] = []
	for calque: Array in PREPARATIONS.lire(PILOTE, COUCHES):
		images.append(PREPARATIONS.image(calque))
	if images.is_empty():
		images = rasteriser()
	# Les six calques gardent leurs propres mipmaps et leurs bords transparents.
	_atlas = Texture2DArray.new()
	_atlas.create_from_images(images)
	c.material.set_shader_parameter("habitants", _atlas)
	_support = ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))


func _art(c: CanvasItem, base: Transform2D, calque: int, pivot: Vector2, angle: float, couleur := Color.WHITE) -> void:
	c.draw_set_transform_matrix(base * Transform2D(angle, pivot))
	# Un intervalle UV par couche, hors des UV réservés aux autres illustrations.
	var uv := Rect2(2 + 2 * calque, 0, 1, 1)
	c.draw_texture_rect_region(_support, Rect2(-pivot, Vector2(100, 120)), uv, couleur, false, false)


func dessiner(c: CanvasItem, d: Dictionary) -> void:
	if not _atlas:
		_preparer(c)
	var h: Promeneur = d.pilote
	var r: Rect2 = d.cadre
	var t := h.seconde
	var phase := h.phase + t * (2.26 + sin(h.phase) * .38)
	var k := r.size / Vector2(100, 120)
	var base := Transform2D(0., Vector2(k.x * h.regard, k.y), 0., r.get_center()).translated_local(Vector2(-50, -60))
	var miroir := Transform2D(0., Vector2(-1, 1), 0., Vector2(100, 0))
	var couleur: Color = ECHARPES[h.variante]
	var elan := sin(h.pas) * h.marche
	var respiration := sin(phase)
	var corps := base.translated_local(Vector2(-1.6 * h.marche, 1.3 * respiration))
	_art(c, corps, RUBAN, Vector2(40, 61), .18 * sin(phase * 2.6) + .37 * h.marche, couleur)
	_art(c, base * miroir, JAMBE, Vector2(41, 88), elan * .48)
	_art(c, base, JAMBE, Vector2(41, 88), elan * .54)
	_art(c, corps, BUSTE, Vector2.ZERO, 0.)
	_art(c, corps * miroir, BRAS, Vector2(34, 63), -.07 + .36 * elan - .26 * h.joie)
	_art(c, corps, BRAS, Vector2(34, 63), .07 + .39 * elan + h.salut * (1.71 + .28 * sin(16. * t)))
	_art(c, corps, COL, Vector2.ZERO, 0., couleur)
	var regard := .12 * sin(phase * .56) + .19 * h.salut - .06 * h.marche
	_art(c, corps, TETE, Vector2(49, 58), regard)
	c.draw_set_transform(Vector2.ZERO)
	if h.echange > 0 and h.echange < 1.:
		var point := r.get_center() + r.size * Vector2(-.45 * h.regard, -.58 - .56 * h.echange)
		var rayon := r.size.x * .235 * sin(h.echange * PI)
		if rayon < .45:
			return
		var teinte := Color("ff4773")
		for sens in [-1, 1]:
			c.draw_circle(point + Vector2(sens * .46, -.21) * rayon, rayon * .61, teinte, true, -1, true)
		c.draw_colored_polygon(
			PackedVector2Array(
				[point + Vector2(-.99, .1) * rayon, point + Vector2(.99, .1) * rayon, point + Vector2(0, 1.09) * rayon]
			),
			teinte
		)
		c.draw_circle(point + Vector2(-.48, -.41) * rayon, rayon * .185, Color.WHITE, true, -1, true)
