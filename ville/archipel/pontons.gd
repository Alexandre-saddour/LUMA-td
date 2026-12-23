extends RefCounted
## Chaque portion de l’atlas est dessinée dans le repère du plan de ville.
## L’aplomb de la coque est indépendant des bords du décor (piles, végétation…).

const ATLAS := preload("res://ville/archipel/ponton.svg")
const COULEURS := preload("res://ville/archipel/pontons.gdshader")
const DENSITE := 4
const QUAIS := {
	"gare": {
		"ile": "port", "centre": Vector2(1199, 640), "largeur": 116,
		"coin": Vector2(992, 552), "region": Rect2(0, 0, 304, 144),
	},
	"chantier": {
		"ile": "port", "centre": Vector2(1624, 578), "largeur": 114,
		"coin": Vector2(1516, 513), "region": Rect2(304, 0, 188, 128),
	},
	"phare": {
		"ile": "port", "centre": Vector2(383, 691), "largeur": 108,
		"coin": Vector2(308, 630), "region": Rect2(492, 0, 176, 128),
	},
	"jetee": {
		"ile": "ecume", "centre": Vector2(1911, 1031), "largeur": 110,
		"coin": Vector2(1770, 970), "region": Rect2(668, 0, 228, 128),
	},
	"petales": {
		"ile": "petales", "requis": "petales-5", "centre": Vector2(302, 417), "largeur": 112,
		"coin": Vector2(202, 350), "region": Rect2(0, 144, 200, 128),
	},
	"alizes": {
		"ile": "alizes", "requis": "alizes-4", "centre": Vector2(1653, 372), "largeur": 112,
		"coin": Vector2(1534, 282), "region": Rect2(200, 144, 208, 144),
	},
	"veille": {
		"ile": "veille", "centre": Vector2(228, 1086), "largeur": 116,
		"coin": Vector2(147, 998), "region": Rect2(408, 144, 176, 134),
	},
	"cascade": {
		"ile": "ecume", "centre": Vector2(1332, 912), "largeur": 118,
		"coin": Vector2(1256, 834), "region": Rect2(584, 144, 248, 144),
	},
}

static func cadre(id: String) -> Rect2:
	var quai: Dictionary = QUAIS[id]
	return Rect2(quai.coin, quai.region.size)

static func dessiner(c: CanvasItem, id: String, restauration := 1.0) -> void:
	var source: Rect2 = QUAIS[id].region
	var pixels := Rect2(source.position * DENSITE, source.size * DENSITE)
	c.draw_texture_rect_region(ATLAS, cadre(id), pixels, Color(restauration, 1, 1))
