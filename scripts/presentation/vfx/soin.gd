extends RefCounted
## Une seule indication par créature. Les petites récupérations successives
## de la régénération alimentent le même nombre pendant sa montée.

const Motif := preload("motif.gd")
const Auras := Motif.Auras
const REGION := Rect2(Auras.SOIN.position / Auras.COTE, Auras.SOIN.size / Auras.COTE)
const CROIX := preload("res://assets/bestiaire/soin.svg")
const DUREE := .72
const MENTHE := Color("71ffbe")
const OMBRE := Color("06263e")

# En fin de soin, le rayon devient trop petit pour trianguler les sommets à l'écran.
static var _etoile := PackedVector2Array([Vector2(0, -1.3), Vector2(.23, -.25), Vector2(1, 0), Vector2(.23, .25),
		Vector2(0, 1.3), Vector2(-.23, .25), Vector2(-1, 0), Vector2(-.23, -.25)])
static var _triangles := Geometry2D.triangulate_polygon(_etoile)

static var _envol := Motif.new(true)
static var _groupe := Motif.new(true)
static var _sonnerie := Motif.new(true)

var montant := 0
var reduit := false
var _debut := -INF
var _dernier := -INF
var _ancre := Vector2.ZERO
var _compact := false
var _ligne := 0

func ajouter(gain: int, attenuation: bool, temps: float) -> void:
	if temps - _dernier > .21 or temps - _debut >= .60 or reduit != attenuation:
		_debut = temps
		montant = 0
		_compact = false
	montant += gain
	reduit = attenuation
	_dernier = temps

func termine(temps: float) -> bool:
	return temps - _dernier >= DUREE

## Carillon et la régénération peuvent soigner tout un groupe d'un coup.
## Garder le nombre sur deux rangées au maximum, puis les signes seuls.
func placer(ancre: Vector2, voisins: Array) -> void:
	_ancre = ancre
	var occupe := [false, false]
	for autre in voisins:
		var ecart: Vector2 = _ancre - autre._ancre
		if absf(ecart.x) >= 172 or absf(ecart.y) >= 61:
			continue
		_compact = true
		autre._compact = true
		if absf(ecart.x) < 68 and autre._ligne >= 0:
			for i in 2:
				if absf(ecart.y + (autre._ligne - i) * 26) < 23:
					occupe[i] = true
	_ligne = occupe.find(false)
	voisins.append(self)

static func _halo(c: Node2D, lueur: Texture2D, p: Vector2, rayon: float, couleur: Color) -> void:
	var taille := Vector2.ONE * rayon
	c.draw_texture_rect(lueur, Rect2(p - taille, taille * 2), false, couleur)

static func _etoile_du_lot(lot: Motif, p: Vector2, rayon: float, alpha: float) -> void:
	var pose := Transform2D(0, Vector2.ONE * rayon, 0, p)
	lot.polygone(pose * _etoile, _triangles, Color("f6ffdf", alpha))

static func _reflet(c: Node2D, p: Vector2, rayon: float, alpha: float) -> void:
	var pose := Transform2D(0, Vector2.ONE * rayon, 0, p)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), _triangles,
			pose * _etoile, PackedColorArray([Color("f6ffdf", alpha)]))

## Les éclats convergent vers Carillon avant la sonnerie. Seuls les
## bénéficiaires d’un soin effectif feront ensuite monter des croix.
static func preparer(c: Node2D, lueur: Texture2D, centre: Vector2, largeur: float, reste: float) -> void:
	var u := 1.0 - clampf(reste / Encounters.CARILLON_DELAY, 0, 1)
	_halo(c, lueur, centre, largeur * 1.08, Color(MENTHE, .28 + .56 * u))
	for i in 6:
		var angle := i * TAU / 6 + u * .64
		var p := centre + Vector2.from_angle(angle) * largeur * (.93 - .49 * u * u)
		_sonnerie.halo(p, 13, Color(MENTHE, .68))
		_etoile_du_lot(_sonnerie, p, 3.5 + 2.5 * sin(u * PI), .95)
	_sonnerie.dessiner(c)

func dessiner(c: Node2D, lueur: Texture2D, police: Font, temps: float, centre: Vector2,
		largeur: float, barre: Vector2, niveau: Vector2) -> void:
	var age := temps - _debut
	var alpha := 1.0 - smoothstep(.47, DUREE, temps - _dernier)
	var u := clampf(age / DUREE, 0, 1)
	var intensite := .45 if _compact else 1.0
	var lot := _groupe if _compact else _envol
	lot.halo(centre, largeur * 1.21, Color("24f7be", alpha * (.78 - .48 * u) * intensite))
	if _compact:
		var p := barre + Vector2(largeur * .43, 16 - u * 22)
		lot.halo(p, 16, Color(MENTHE, .52 * alpha))
		lot.image(REGION, p, 7.5, Color(Color.WHITE, alpha), .2 - .4 * u)
	else:
		_animer(centre, largeur, u, alpha)
	lot.dessiner(c)
	# Le flash suit le niveau des PV même lorsque le gain est inférieur à un pixel.
	var flash := 1.0 - smoothstep(.12, .48, temps - _dernier)
	if flash > 0:
		_halo(c, lueur, niveau, 17, Color(MENTHE, flash * .95))
		_reflet(c, niveau, 6.5 * flash, flash)
	if _ligne >= 0:
		var hauteur := 20 + 6 * smoothstep(0, .14, age) + 8 * u + 26 * _ligne
		_gain(c, police, barre - Vector2(0, hauteur), alpha)

static func _animer(centre: Vector2, largeur: float, u: float, alpha: float) -> void:
	for i in 4:
		var sens := 1.0 if i % 2 else -1.0
		var t := (u - i * .083) / .77
		if t < 0 or t > 1:
			continue
		var force := smoothstep(0, .14, t) * (1.0 - smoothstep(.6, 1, t)) * alpha
		var ecart := largeur * .51 + 8.0 * sin(t * PI) + (9 if i >= 2 else 0)
		var p := centre + Vector2(sens * ecart, (23 if i >= 2 else 11) - 53 * t)
		var r := (10.4 if i < 2 else 6.7) * (.56 + .5 * force)
		_envol.halo(p, 2.1 * r, Color(MENTHE, force * .67))
		_envol.image(REGION, p, r, Color(Color.WHITE, force), sens * (.26 - .44 * t))
		_etoile_du_lot(_envol, p + Vector2(-sens * 9, 14), r * .43, force)
		var bulle := p + Vector2(sens * 9, -11 - 7 * t)
		_envol.disque(bulle, 1.7 * force, Color(MENTHE, force))

func _gain(c: Node2D, police: Font, p: Vector2, alpha: float) -> void:
	# La fonte reste nette même lorsque le labo agrandit la scène.
	c.draw_set_transform(p, 0, Vector2.ONE / 3)
	var texte := ("+%d" if _compact else "+%d PV") % montant
	var taille := 49 if _compact else 60
	var largeur := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
	var marge := (33 if _compact else 106) if reduit else 0
	var origine := Vector2(-largeur * .5 - marge, taille * .35)
	c.draw_string_outline(police, origine, texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, 16, Color(OMBRE, alpha))
	c.draw_string(police, origine, texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, Color(MENTHE, alpha))
	if reduit:
		var ancre := Vector2(origine.x + largeur + (36 if _compact else 48), 0)
		var fond := Color("411638", alpha)
		c.draw_circle(ancre, 31, fond, true, -1, true)
		if not _compact:
			var taux := "−%d %%" % roundi(100 * (1.0 - MobState.WOUND_HEAL_FACTOR))
			var fin := ancre + Vector2(21 + police.get_string_size(taux, HORIZONTAL_ALIGNMENT_LEFT, -1, 39).x, 0)
			c.draw_line(ancre, fin, fond, 62, true)
			c.draw_circle(fin, 31, fond, true, -1, true)
			c.draw_string(police, ancre + Vector2(33, 14), taux, HORIZONTAL_ALIGNMENT_LEFT, -1, 39, Color("ff9fbd", alpha))
		c.draw_texture_rect(CROIX, Rect2(ancre - Vector2(24, 24), Vector2(48, 48)), false, Color(Color.WHITE, alpha))
		var barre := Vector2(20, -22)
		c.draw_line(ancre - barre, ancre + barre, Color("ff527e", alpha), 10, true)
	c.draw_set_transform(Vector2.ZERO)
