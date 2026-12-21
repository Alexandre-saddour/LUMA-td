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
var _centre_canon: Vector2
var _planche: TowerSkin.Rig

func configurer(style: GameSkin, socle: Vector2) -> void:
	_style = style
	_socle = socle
	var givre := style.towers.givre
	var luciole := style.towers.luciole
	var pom := style.creatures.pom
	# L’atelier mesure les pixels visibles, en excluant les marges de la cellule.
	var glace := givre.preview_rect()
	_planche = luciole.combat_rig()
	var canon := _planche.piece(SUD_OUEST, "mobile").duplicate() as AtlasTexture
	var vue := luciole.head_rect(0, SUD_OUEST)
	var echelle := vue.size / canon.get_size()
	_centre_canon = vue.position + (canon.margin.position + canon.region.size * .5) * echelle
	if _planche.mirrors[SUD_OUEST]:
		_centre_canon.x *= -1
	canon.margin = Rect2()
	reperes = [
		Repere.new("Givre", givre.icon, glace.size.x, -glace.position.y / glace.size.y),
		Repere.new("Luciole", canon, canon.get_height() * echelle.y, .5),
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
		Famille.TOUR:
			centre.x += _style.towers.givre.preview_rect().get_center().x
		Famille.TETE:
			centre += _centre_canon
		Famille.CREATURE:
			centre = Vector2(875, 685)
			_voisins(centre)
		Famille.DECOR:
			centre = Vector2(868, 753)
	var origine := centre + Vector2(0, _decalage) - _dimensions * Vector2(0.5, reperes[_mode].ancrage)
	if _mode == Famille.TETE:
		# La tête testée remplace le mobile à sa place dans l'ordre des calques.
		var cellule := _style.towers.luciole.base_rect(0)
		var miroir := Vector2(-1, 1) if _planche.mirrors[SUD_OUEST] else Vector2.ONE
		for calque: AtlasTexture in _planche.poses[SUD_OUEST]:
			if calque.resource_name == "mobile":
				var sens := miroir if _image == reperes[_mode].texture else Vector2.ONE
				draw_set_transform(centre + Vector2(0, _decalage), 0, sens)
				draw_texture_rect(_image, Rect2(-_dimensions * .5, _dimensions), false)
			elif calque.resource_name != "emission":
				draw_set_transform(_socle, 0, miroir)
				draw_texture_rect(calque, cellule, false)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(_image, Rect2(origine, _dimensions), false)
	var pointe := Vector2(centre.x, minf(845, _socle.y + 44 if _mode == Famille.TETE else centre.y + 44))
	var triangle := PackedVector2Array([pointe, pointe + Vector2(-13, 19), pointe + Vector2(13, 19)])
	draw_colored_polygon(triangle, MENTHE)
	triangle.append(pointe)
	draw_polyline(triangle, ENCRE, 3.0, true)
