extends RefCounted
## Une seule indication par créature. Les petites récupérations successives
## de la régénération alimentent le même nombre pendant sa montée.

const CROIX := preload("res://assets/bestiaire/soin.svg")
const DUREE := .72
const MENTHE := Color("71ffbe")
const OMBRE := Color("06263e")
const ETOILE := [Vector2(0, -1.3), Vector2(.23, -.25), Vector2(1, 0), Vector2(.23, .25),
		Vector2(0, 1.3), Vector2(-.23, .25), Vector2(-1, 0), Vector2(-.23, -.25)]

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

static func _reflet(c: Node2D, p: Vector2, rayon: float, alpha: float) -> void:
	var points := PackedVector2Array()
	for v: Vector2 in ETOILE:
		points.append(p + v * rayon)
	c.draw_colored_polygon(points, Color("f6ffdf", alpha))

## Les éclats convergent vers Carillon avant la sonnerie. Seuls les
## bénéficiaires d’un soin effectif feront ensuite monter des croix.
static func preparer(c: Node2D, lueur: Texture2D, centre: Vector2, largeur: float, reste: float) -> void:
	var u := 1.0 - clampf(reste / Encounters.CARILLON_DELAY, 0, 1)
	_halo(c, lueur, centre, largeur * 1.08, Color(MENTHE, .28 + .56 * u))
	for i in 6:
		var angle := i * TAU / 6 + u * .64
		var p := centre + Vector2.from_angle(angle) * largeur * (.93 - .49 * u * u)
		_halo(c, lueur, p, 13, Color(MENTHE, .68))
		_reflet(c, p, 3.5 + 2.5 * sin(u * PI), .95)

static func _croix(c: Node2D, p: Vector2, r: float, angle: float, alpha: float) -> void:
	c.draw_set_transform(p, angle)
	c.draw_texture_rect(CROIX, Rect2(-Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(Color.WHITE, alpha))
	c.draw_set_transform(Vector2.ZERO)

func dessiner(c: Node2D, lueur: Texture2D, police: Font, temps: float, centre: Vector2,
		largeur: float, barre: Vector2, niveau: Vector2) -> void:
	var age := temps - _debut
	var alpha := 1.0 - smoothstep(.47, DUREE, temps - _dernier)
	var u := clampf(age / DUREE, 0, 1)
	var intensite := .45 if _compact else 1.0
	_halo(c, lueur, centre, largeur * 1.21, Color("24f7be", alpha * (.78 - .48 * u) * intensite))
	if _compact:
		var p := barre + Vector2(largeur * .43, 16 - u * 22)
		_halo(c, lueur, p, 16, Color(MENTHE, .52 * alpha))
		_croix(c, p, 7.5, .2 - .4 * u, alpha)
	else:
		_envol(c, lueur, centre, largeur, u, alpha)
	# Le flash suit le niveau des PV même lorsque le gain est inférieur à un pixel.
	var flash := 1.0 - smoothstep(.12, .48, temps - _dernier)
	if flash > 0:
		_halo(c, lueur, niveau, 17, Color(MENTHE, flash * .95))
		_reflet(c, niveau, 6.5 * flash, flash)
	if _ligne >= 0:
		var hauteur := 20 + 6 * smoothstep(0, .14, age) + 8 * u + 26 * _ligne
		_gain(c, police, barre - Vector2(0, hauteur), alpha)

static func _envol(c: Node2D, lueur: Texture2D, centre: Vector2, largeur: float, u: float, alpha: float) -> void:
	for i in 4:
		var sens := 1.0 if i % 2 else -1.0
		var t := (u - i * .083) / .77
		if t < 0 or t > 1:
			continue
		var force := smoothstep(0, .14, t) * (1.0 - smoothstep(.6, 1, t)) * alpha
		var ecart := largeur * .51 + 8.0 * sin(t * PI) + (9 if i >= 2 else 0)
		var p := centre + Vector2(sens * ecart, (23 if i >= 2 else 11) - 53 * t)
		var r := (10.4 if i < 2 else 6.7) * (.56 + .5 * force)
		_halo(c, lueur, p, 2.1 * r, Color(MENTHE, force * .67))
		_croix(c, p, r, sens * (.26 - .44 * t), force)
		_reflet(c, p + Vector2(-sens * 9, 14), r * .43, force)
		var bulle := p + Vector2(sens * 9, -11 - 7 * t)
		c.draw_circle(bulle, 1.7 * force, Color(MENTHE, force), true, -1, true)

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
