extends Node2D
## Une pose fixe dans le jardin, aux dimensions des apparences du jeu.

enum Famille { TOUR, TETE, CREATURE, DECOR }
const SUD_OUEST := 3
const MENTHE := Color("92ffe0")
const ENCRE := Color("241542")

class Repere:
	var nom: String
	var texture: Texture2D
	var dimension: int
	var ancrage: float

	func _init(n: String, image: Texture2D, pixels: float, y: float) -> void:
		nom = n
		texture = image
		dimension = roundi(pixels)
		ancrage = y

var reperes: Array[Repere] = []
var _style: GameSkin
var _socle: Vector2
var _mode: Famille
var _image: Texture2D
var _dimensions: Vector2
var _decalage: float

func configurer(style: GameSkin, socle: Vector2) -> void:
	_style = style
	_socle = socle
	var givre := style.towers.givre
	var luciole := style.towers.luciole
	var pom := style.creatures.pom
	reperes = [
		Repere.new("Givre", givre.base(0), givre.width, givre.base_anchor),
		Repere.new("Luciole", luciole.heads[SUD_OUEST], luciole.head_rect(0, SUD_OUEST).size.y, 0.89),
		Repere.new("Pom", pom.right, pom.width, 0.94),
		Repere.new("Corail", preload("res://assets/corail_duo.webp"), 78, 0.91),
	]

func afficher(mode: Famille, image: Texture2D, taille: float, decalage: float) -> Vector2:
	_mode = mode
	_image = image
	_decalage = decalage
	var axe := image.get_height() if mode == Famille.TETE else image.get_width()
	_dimensions = image.get_size() * (taille / axe)
	queue_redraw()
	return _dimensions

func _sprite(tex: Texture2D, pied: Vector2, largeur: float, y: float) -> void:
	var s := tex.get_size() * largeur / tex.get_width()
	draw_texture_rect(tex, Rect2(pied - s * Vector2(0.5, y), s), false)

func _voisins(centre: Vector2) -> void:
	var pom := _style.creatures.pom
	var filou := _style.creatures.filou
	var gauche := centre + Vector2(-102, 0)
	var droite := centre + Vector2(103, 0)
	for p in [centre, gauche, droite]:
		_sprite(_style.images.ombre, p + Vector2(3, 5), pom.width, 0.5)
	_sprite(pom.right, gauche, pom.width, 0.94)
	_sprite(filou.right, droite, filou.width, 0.94)

func _draw() -> void:
	if not _image:
		return
	var centre := _socle
	match _mode:
		Famille.TETE:
			var luciole := _style.towers.luciole
			var base := luciole.base_rect(0)
			draw_texture_rect(luciole.base(0), Rect2(_socle + base.position, base.size), false)
			var tete := luciole.head_rect(0, SUD_OUEST)
			centre.y += tete.position.y + tete.size.y * reperes[_mode].ancrage
		Famille.CREATURE:
			centre = Vector2(875, 685)
			_voisins(centre)
		Famille.DECOR:
			centre = Vector2(868, 753)
	var origine := centre + Vector2(0, _decalage) - _dimensions * Vector2(0.5, reperes[_mode].ancrage)
	draw_texture_rect(_image, Rect2(origine, _dimensions), false)
	var pointe := Vector2(centre.x, minf(845, _socle.y + 44 if _mode == Famille.TETE else centre.y + 44))
	var triangle := PackedVector2Array([pointe, pointe + Vector2(-13, 19), pointe + Vector2(13, 19)])
	draw_colored_polygon(triangle, MENTHE)
	triangle.append(pointe)
	draw_polyline(triangle, ENCRE, 3.0, true)
