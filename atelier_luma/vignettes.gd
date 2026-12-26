extends SceneTree
## Après l'import des images, exécuter avec --headless --script res://atelier_luma/vignettes.gd.
const Thumbnails := preload("res://scripts/presentation/hud/menu_thumbnails.gd")
const PATH := "res://assets/boutique/vignettes.res"

# Garder les niveaux des textures importées, y compris les derniers filtres.
# La première division des portraits de 1 254 px donne 627 px. La suivante
# perdrait un demi-texel et changerait le choix des niveaux au dessin.
static func miniature(texture: Texture2D, level: int) -> ImageTexture:
	var source := texture.get_image()
	var data := source.get_data().slice(source.get_mipmap_offset(level))
	var image := Image.create_from_data(source.get_width() >> level, source.get_height() >> level,
			true, source.get_format(), data)
	return ImageTexture.create_from_image(image)

static func verrouillee(icon: Texture2D) -> ImageTexture:
	var image := icon.get_image()
	image.resize(22, 22, Image.INTERPOLATE_LANCZOS)
	# Un pixel transparent autour du dessin avant le lissage des bords.
	image = image.get_region(Rect2i(-1, -1, 24, 24))
	image.resize(96, 96, Image.INTERPOLATE_CUBIC)
	image.convert(Image.FORMAT_LA8)
	return ImageTexture.create_from_image(image)

func _initialize() -> void:
	var result := Thumbnails.new()
	for id in Thumbnails.PORTRAITS:
		var texture: Texture2D = load(Thumbnails.PORTRAITS[id])
		result.pilots[id] = miniature(texture, 1 if texture.get_width() == 1254 else 2)
	var skin := load("res://content/styles/orbital.tres") as GameSkin
	for family in SkinCollection.FAMILIES:
		for id in CityState.PLAYABLE_TOWERS:
			var style := skin.tower_variant(id + "_" + family)
			result.locked[style.code] = verrouillee(style.icon)
	# Affichée au plus à 147 px de large dans le laboratoire et l'usine.
	result.planet = miniature(load("res://assets/recherche/hud/planet-icone.svg"), 2)
	var status := ResourceSaver.save(result, PATH)
	print("%d pilotes, %d icônes de tours et une planète • %s" % [
			result.pilots.size(), result.locked.size(), error_string(status)])
	quit(status)
