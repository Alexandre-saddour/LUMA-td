extends SceneTree
## À relancer après remplacement des dessins de l’archipel.
const PACK := preload("res://ville/archipel/archipel.tres")
const TEXTURES := preload("res://ville/archipel/textures.gd")
const TEMP := TEXTURES.FICHIER + ".tmp"
var _sortie: FileAccess
var _index := {}

func _initialize() -> void:
	_sortie = FileAccess.open(TEMP, FileAccess.WRITE)
	if not _sortie:
		quit(FileAccess.get_open_error())
		return
	_sortie.store_buffer(TEXTURES.VERSION.to_ascii_buffer())
	_sortie.store_64(0)
	for cle: String in PACK.svg:
		var info: Dictionary = PACK.plan.assets[cle]
		if cle.ends_with("/sol") or cle.ends_with("/sol-abandon"):
			_sol(cle, Vector2i(info.viewBox[2], info.viewBox[3]))
		elif cle == "decor/ciel":
			_enregistrer(cle, _image(cle, 2048))
		else:
			_enregistrer(cle, _image(cle, clampi(ceili(info.width * 0.18), 80, 512)))
			_enregistrer(cle + "#hd", _image(cle, mini(info.width, 2048)))
		if not cle.begins_with("details/") and (not cle.begins_with("decor/") or cle.begins_with("decor/planete-")):
			var portrait := _image(cle, 640 if cle.begins_with("port/") else 256)
			_enregistrer(cle + "#portrait", portrait.get_region(portrait.get_used_rect()))
	var fin := _sortie.get_position()
	_sortie.store_var(_index)
	_sortie.seek(4)
	_sortie.store_64(fin)
	_sortie.close()
	var erreur := DirAccess.rename_absolute(TEMP, TEXTURES.FICHIER)
	print("Archipel • %d images • %.1f Mio • %s" % [_index.size(), fin / 1048576.0, error_string(erreur)])
	quit(erreur)

func _image(cle: String, largeur: int) -> Image:
	var image := Image.new()
	var erreur := image.load_svg_from_string(PACK.svg[cle], float(largeur) / PACK.plan.assets[cle].width)
	assert(erreur == OK, cle)
	return image

func _sol(cle: String, dimensions: Vector2i) -> void:
	_enregistrer(cle, _image(cle, dimensions.x))
	var svg: String = PACK.svg[cle]
	var corps := svg.substr(svg.find(">") + 1).trim_suffix("</svg>")
	var cote := TEXTURES.COTE
	var bord := TEXTURES.BORD
	for k: int in TEXTURES.NIVEAUX:
		# Même repère pour les tuiles voisines. Le débord garde les joints invisibles.
		for y in range(0, dimensions.y * k, cote):
			for x in range(0, dimensions.x * k, cote):
				var taille := (dimensions * k - Vector2i(x, y)).min(Vector2i.ONE * cote) + Vector2i.ONE * 2 * bord
				var entete := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><g transform="translate(%d %d) scale(%d)">' % [taille.x, taille.y, taille.x, taille.y, bord - x, bord - y, k]
				var image := Image.new()
				var erreur := image.load_svg_from_string(entete + corps + "</g></svg>")
				assert(erreur == OK, cle)
				if image.get_used_rect().has_area():
					@warning_ignore("integer_division")
					_enregistrer(TEXTURES.tuile(cle, k, x / cote, y / cote), image)
	print(cle, " • ", _index.size())

func _enregistrer(id: String, image: Image) -> void:
	image.fix_alpha_edges()
	# Les trois résolutions du sol sont déjà découpées. Pour ces seuls
	# fragments, les petits niveaux du filtre seront reconstruits hors rendu.
	if not id.contains("@"):
		image.generate_mipmaps()
	var pixels := image.get_data()
	var bloc := pixels.compress(FileAccess.COMPRESSION_ZSTD)
	_index[id] = PackedInt32Array([_sortie.get_position(), bloc.size(), pixels.size(), image.get_width(), image.get_height()])
	_sortie.store_buffer(bloc)
