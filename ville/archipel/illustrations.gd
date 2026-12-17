extends RefCounted
## Les SVG restent embarqués. Les textures sont dessinées à la demande à
## la résolution de la caméra. Le cache ne conserve pas les îles hors champ.
const COTE_TUILE := 192.0
const BORD := 2
const BUDGET_US := 8500
const SEUIL := 44000000
var sources: Dictionary
var tailles: Dictionary
var _cache := {}
var _utilise := {}
var _vue: Rect2
var _px := 1.0
var _depart := 0
var _a_finir := false
var _corps := {}

func init(svg: Dictionary, assets: Dictionary) -> void:
	sources = svg
	tailles = assets

func debut(vue: Rect2, px: float) -> void:
	_vue = vue
	_px = px
	_depart = Time.get_ticks_usec()
	_a_finir = false
	_utilise.clear()

func fin() -> bool:
	var n := 0
	for t in _cache.values():
		n += t.get_width() * t.get_height()
	if n > SEUIL:
		for id in _cache.keys():
			if not _utilise.has(id):
				_cache.erase(id)
	return _a_finir

func _lire(source: String, facteur: float) -> Image:
	var img := Image.new()
	var erreur := img.load_svg_from_string(source, facteur)
	if erreur != OK:
		push_error("Échec du décodage SVG. Vérifie le module SVG de Godot.")
		img = Image.create(2, 2, false, Image.FORMAT_RGBA8)
	return img

func rasteriseur(cle: String, largeur: float) -> Image:
	return _lire(sources[cle], largeur / float(tailles[cle].width))

func _stocker(id: String, img: Image, mipmaps: bool) -> Texture2D:
	if mipmaps and min(img.get_width(), img.get_height()) >= 8:
		img.fix_alpha_edges()
		img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[id] = tex
	_utilise[id] = true
	return tex

func _texture(id: String) -> Texture2D:
	_utilise[id] = true
	return _cache[id]

func _basse(cle: String, px: int) -> Texture2D:
	var id := cle + "@" + str(px)
	if _cache.has(id):
		return _texture(id)
	return _stocker(id, rasteriseur(cle, px), false)

func ciel(c: CanvasItem, vue: Rect2) -> void:
	# Le ciel reste à la taille de l’écran, même pour les vues très rapprochées.
	var cote := maxf(vue.size.x, vue.size.y * 16 / 9)
	var taille := Vector2(cote, cote * 9 / 16)
	var largeur := clampi(ceili(cote * _px / 512) * 512, 1024, 4096)
	var tex := _basse("decor/ciel", largeur)
	c.draw_texture_rect(tex, Rect2(vue.get_center() - taille * 0.5, taille), false)

func sprite(c: CanvasItem, cle: String, r: Rect2) -> void:
	# Paliers pour réutiliser les images pendant un zoom.
	var largeur := maxi(64, ceili(r.size.x * _px))
	var niveau := 64
	while niveau < largeur:
		niveau = ceili(niveau * 1.5)
	niveau = mini(niveau, int(tailles[cle].width))
	var id := cle + "#" + str(niveau)
	if _cache.has(id):
		c.draw_texture_rect(_texture(id), r, false)
	elif Time.get_ticks_usec() - _depart > BUDGET_US and niveau > 192:
		_a_finir = true
		c.draw_texture_rect(_basse(cle, 192), r, false)
	else:
		var texture := _stocker(id, rasteriseur(cle, niveau), true)
		c.draw_texture_rect(texture, r, false)

func tuile(cle: String, origine: Vector2, densite: int) -> Image:
	# Déborder de deux pixels pour que le filtrage ne laisse aucun filet aux joints.
	var px := roundi(COTE_TUILE * densite) + 2 * BORD
	if not _corps.has(cle):
		var source: String = sources[cle]
		_corps[cle] = source.substr(source.find(">") + 1).trim_suffix("</svg>")
	var dx := BORD - roundi(origine.x * densite)
	var dy := BORD - roundi(origine.y * densite)
	var entete := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><g transform="translate(%d %d) scale(%d)">' % [px, px, px, px, dx, dy, densite]
	return _lire(entete + _corps[cle] + "</g></svg>", 1.0)

func terrain(c: CanvasItem, cle: String, r: Rect2, opacite: float) -> void:
	var v: Array = tailles[cle].viewBox
	var echelle := r.size.x / float(v[2])
	var facteur := _px * echelle
	var modulation := Color(1, 1, 1, opacite)
	if facteur <= 2.0:
		var arrondi := ceili(v[2]) * (1 if facteur <= 1.0 else 2)
		c.draw_texture_rect(_basse(cle, arrondi), r, false, modulation)
		return
	var k := clampi(ceili(facteur / 2.0) * 2, 4, 12)
	var zone := r.intersection(_vue)
	var pas := COTE_TUILE * echelle
	var depart := ((zone.position - r.position) / pas).floor()
	var fin_zone := ((zone.end - r.position) / pas).ceil()
	for y in range(int(depart.y), int(fin_zone.y)):
		for x in range(int(depart.x), int(fin_zone.x)):
			var id := "%s@%d:%d:%d" % [cle, k, x, y]
			var origine := Vector2(x, y) * COTE_TUILE
			var cible := Rect2(r.position + origine * echelle, Vector2.ONE * pas).intersection(r)
			var cadre := Rect2(Vector2.ONE * BORD, cible.size * k / echelle)
			var tex: Texture2D
			if _cache.has(id):
				tex = _texture(id)
			elif Time.get_ticks_usec() - _depart < BUDGET_US:
				tex = _stocker(id, tuile(cle, origine, k), false)
			else:
				_a_finir = true
				tex = _basse(cle, ceili(v[2]))
				cadre = Rect2(origine, cible.size / echelle)
			c.draw_texture_rect_region(tex, cible, cadre, modulation, false, false)
