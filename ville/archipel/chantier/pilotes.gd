extends RefCounted

# Dessin articulé, repère de la tenue des pilotes de l'archipel.
const PACK := preload("res://ville/archipel/archipel.tres")
const NUIT := Color("061348")
const BLEU := Color("0d46c9")
const FROID := Color("b8e4ff")
const JAUNE := Color("ffcd13")
const BLANC := Color("fffbee")
var casque: Texture2D
var plastron: Texture2D
var bottine: Texture2D
var module: Texture2D
var moufle: Texture2D
var source: String
var defs: String


func _svg(corps: String, boite: String, l: int, h: int) -> Texture2D:
	var svg := (
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%s"><defs>%s</defs>%s</svg>'
		% [l, h, boite, defs, corps]
	)
	var image := Image.new()
	var status := image.load_svg_from_string(svg, 3.)
	assert(status == OK)
	image.fix_alpha_edges()
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _init():
	source = PACK.svg["decor/pilote-0"]
	defs = source.split("<defs>")[1].split("</defs>")[0]
	var visage := source.substr(source.find('<circle cx="53" cy="34"')).trim_suffix("</svg>")
	var chapeau := """
	<path d="M17 29Q15 1 43-6Q78-12 87 27Z" fill="#dc630b"/>
	<path d="M18 25Q18 -1 46-5Q75-7 81 25Z" fill="#ffb400"/>
	<path d="M18 23Q21 -1 44-5Q59-2 64 23Z" fill="#ffe52c"/>
	<path d="M21 19Q28 0 42 1Q31 5 28 19Z" fill="#fff9ac"/>
	<path d="M38 21Q37 2 43-8L55-8Q49 3 52 21Z" fill="#ec8410"/>
	<path d="M35 21Q33 6 39-8H49Q44 3 47 21Z" fill="#ffc30b"/>
	<path d="M35 12Q34 2 39-8H48Q40-4 40 11Z" fill="#fff18b"/>
	<path d="M10 19L85 21Q91 22 89 29L15 27Q2 26 10 19Z" fill="#e7790c"/>
	<path d="M9 18L83 20L87 25L9 23Q3 21 9 18Z" fill="#ffd52a"/>
	<path d="M12 19L59 20L57 22L9 21Z" fill="#fff8b6"/>
	<rect x="61" y="12" width="17" height="9" rx="3" fill="#f58913"/>
	<rect x="64" y="13" width="11" height="6" rx="2" fill="#fff8cd"/>
	"""
	casque = _svg(visage + chapeau, "0 -12 96 80", 96, 80)
	plastron = _svg(
		"""
	<path d="M34 58Q50 56 66 59L72 90Q50 94 29 90Z" fill="url(#luHelmet)"/>
	<path d="M30 81Q50 84 71 81L72 90Q50 94 29 90Z" fill="#0043C8"/>
	<rect x="35" y="64" width="23" height="17" rx="4" fill="#0042C0"/>
	<circle cx="41" cy="70" r="2.5" fill="#fffbee"/><circle cx="51" cy="70" r="2.5" fill="#ffda16"/>
	<rect x="40" y="74" width="13" height="2.5" rx="1" fill="#08E6FB"/>
	<rect x="47" y="82" width="6" height="10" rx="1" fill="#ffbd00"/>
	""",
		"24 54 52 42",
		52,
		42
	)
	bottine = _svg(
		"""
	<rect x="0" y="-2" width="16" height="26" rx="7" fill="#051d70"/>
	<path d="M0 5H16V13H0Z" fill="#698dfc"/>
	<rect x="-7" y="16" width="25" height="13" rx="6" fill="#031344"/>
	<path d="M-5 24H16V27H-4Z" fill="#062891"/>
	""",
		"-10 -5 32 38",
		32,
		38
	)
	module = _svg(
		"""
	<rect x="1" y="0" width="25" height="36" rx="8" fill="#133895"/>
	<rect x="5" y="2" width="17" height="35" rx="6" fill="#0b7ad4"/>
	<rect x="7" y="3" width="11" height="32" rx="4" fill="#b5ecff"/>
	<path d="M2 28H23L26 39H0Z" fill="#151d59"/><rect x="1" y="35" width="24" height="5" rx="2" fill="#00d1ff"/>
	<rect x="3" y="15" width="21" height="7" rx="2" fill="#ffa018"/>
	""",
		"-2 -2 32 44",
		32,
		44
	)
	moufle = _svg(
		"""
	<rect x="-7" y="-9" width="16" height="20" rx="7" fill="#09144b"/>
	<rect x="-8" y="-10" width="15" height="18" rx="6" fill="#ff9105"/>
	<rect x="-8" y="-10" width="13" height="15" rx="6" fill="#ffdb21"/>
	<rect x="-6" y="-9" width="6" height="10" rx="3" fill="#fff4aa"/>
	<ellipse cx="6" cy="2" rx="5" ry="5" fill="#ffbf01"/>
	""",
		"-12 -13 26 28",
		26,
		28
	)


func _sprite(c: CanvasItem, base: Transform2D, texte: Texture2D, coin: Vector2):
	c.draw_set_transform_matrix(base)
	c.draw_texture_rect(texte, Rect2(coin, texte.get_size() / 3.), false)


func _membre(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2):
	var ligne := PackedVector2Array([a, b, d])
	for style in [[NUIT, 15.], [Color("9fb5fb"), 12.], [BLANC, 8.5]]:
		c.draw_polyline(ligne, style[0], style[1], true)
		c.draw_circle(b, style[1] * .50, style[0], true, -1, true)
	c.draw_line(b.lerp(d, .46), b.lerp(d, .73), BLEU, 14., true)


func _feu(c: CanvasItem, centre: Vector2, puissance: float, t: float):
	if puissance <= .01:
		return
	var x := 4. * sin(25. * t) * puissance
	var hauteur := puissance * (35. + 4. * cos(65. * t) + 3. * sin(87. * t))
	for i in 3:
		var r: float = [11., 8., 5.][i]
		var y: float = hauteur * (1. - .24 * i)
		var pts := PackedVector2Array(
			[
				centre + Vector2(-r, 0),
				centre + Vector2(-.82 * r, y * .43),
				centre + Vector2(x, y),
				centre + Vector2(.86 * r, y * .42),
				centre + Vector2(r, 0)
			]
		)
		c.draw_colored_polygon(pts, [Color("175afa", .92), Color("0afaff"), Color("eaffff")][i])


func dessiner(
	c: CanvasItem,
	pose: Transform2D,
	main: Vector2,
	t: float,
	cote: int,
	inclinaison: float,
	force: float,
	prise: float,
	salut: float
):
	var accent := Color("fc3b62") if cote < 0 else Color("11e3d5")
	var sombre := Color("c61b48") if cote < 0 else Color("0085c2")
	var ph := t * 17. + cote * .58
	c.draw_set_transform_matrix(pose)
	_feu(c, Vector2(29, 31), force, ph * .08)
	_sprite(c, pose, module, Vector2(14, -11))
	for j in 2:
		var a := .17 + (.42 * sin(ph) + .13) * (1. if j else -1.) + .46 * inclinaison
		var b := Transform2D(a, Vector2(-10. + 19. * j, 18.))
		_sprite(c, pose * b, bottine, Vector2(-18, -5))
	c.draw_set_transform_matrix(pose)
	var loin := Vector2(16, -4)
	var gant := Vector2(32. + 6. * salut, 10. - salut * 13.)
	_membre(c, loin, Vector2(25, 1), gant)
	_sprite(c, pose * Transform2D(.38, gant), moufle, Vector2(-12, -13))
	_sprite(c, pose, plastron, Vector2(-26, -14))
	c.draw_set_transform_matrix(pose)
	var flot := 4. * sin(ph)
	var ruban := PackedVector2Array(
		[
			Vector2(4, -11),
			Vector2(26., -14.),
			Vector2(43., -8. + flot),
			Vector2(56., -14. + flot),
			Vector2(51., -4. + flot),
			Vector2(58., flot),
			Vector2(37., 3. + flot),
			Vector2(17., -3.),
			Vector2(0, -2)
		]
	)
	c.draw_colored_polygon(ruban, accent)
	c.draw_line(Vector2(19., -8.), Vector2(39., -.5 + flot), sombre, 3.8, true)
	c.draw_line(Vector2(-16, -7), Vector2(17, -7), accent, 10., true)
	var tete := Transform2D(-.1 + .21 * salut + .09 * sin(ph) - .15 * inclinaison, Vector2(2., -30. + 1.4 * cos(ph)))
	_sprite(c, pose * tete, casque, Vector2(-53, -46))
	c.draw_set_transform_matrix(pose)
	var coude := Vector2(-29, 9. - 3. * prise).lerp(Vector2(-33., -6.), salut)
	_membre(c, Vector2(-14., -3.), coude, main)
	_sprite(c, pose * Transform2D(lerpf(-.83, .04, salut), main), moufle, Vector2(-12, -13))
