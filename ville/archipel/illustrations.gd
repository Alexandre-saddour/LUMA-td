extends RefCounted
## Une vue d’ensemble reste disponible pendant la lecture des détails de la cible.
const TEXTURES := preload("res://ville/archipel/textures.gd")
const BUDGET_US := 1800
const LOT_PIXELS := 1800000
const CACHE_PIXELS := 26000000
const FONDU := 0.13
var _pack := TEXTURES.new()
var _bases: Dictionary[String, Texture2D] = {}
var _cache: Dictionary[String, Texture2D] = {}
var _pixels := 0
var _demandes := {}
var _attente := {}
var _fondus := {}
var _niveaux := {}
var _vue: Rect2
var _px := 1.0
var sources: Dictionary
var tailles: Dictionary

func init(svg: Dictionary, assets: Dictionary) -> void:
	sources = svg
	tailles = assets

# Les masques de sélection conservent exactement le seuil et la taille d’origine.
func rasteriseur(cle: String, largeur: float) -> Image:
	var img := Image.new()
	var erreur := img.load_svg_from_string(sources[cle], largeur / float(tailles[cle].width))
	assert(erreur == OK, cle)
	return img

func base(cle: String) -> Texture2D:
	if not _bases.has(cle):
		_bases[cle] = ImageTexture.create_from_image(_pack.image(cle))
	return _bases[cle]

func _niveau(densite: float) -> int:
	if densite <= 1.05:
		return 1
	for k: int in TEXTURES.NIVEAUX:
		if densite <= k * 1.05:
			return k
	return TEXTURES.NIVEAUX.back()

func _grille(r: Rect2, vue: Rect2, pas: float) -> Rect2i:
	var zone := r.intersection(vue)
	var debut := ((zone.position - r.position) / pas).floor()
	var fin := ((zone.end - r.position) / pas).ceil()
	return Rect2i(Vector2i(debut), Vector2i(fin - debut))

func prevoir(commandes: Array, vue: Rect2, densite: float) -> void:
	# La destination est connue dès le clic, même quand la carte est encore loin.
	# Remplacer les requêtes obsolètes à chaque changement de direction.
	_demandes.clear()
	_niveaux.clear()
	var sols := []
	for d in commandes:
		var r: Rect2 = d.cadre
		# Une navette peut entrer dans le champ sans mouvement de caméra.
		if not vue.intersects(r) and not d.has("largeur_mobile"):
			continue
		if d.sol:
			sols.append(d)
			continue
		var cle: String = d.cle
		var largeur := float(d.get("largeur_mobile", r.size.x)) * densite
		if largeur > _pack.index[cle][3] * 1.05:
			var hd := cle + "#hd"
			var demi: bool = largeur <= _pack.index[hd][3] * 0.53 and not _cache.has(hd)
			_demandes[cle + "#mi" if demi else hd] = true
	# Priorité aux bâtiments, puis aux seules tuiles visibles des deux états du sol.
	for d in sols:
		var cle: String = d.cle
		var r: Rect2 = d.cadre
		var echelle := r.size.x / float(tailles[cle].viewBox[2])
		var k := _niveau(densite * echelle)
		_niveaux[cle] = k
		if k == 1:
			continue
		var grille := _grille(r, vue, TEXTURES.COTE * echelle / k)
		for y in range(grille.position.y, grille.end.y):
			for x in range(grille.position.x, grille.end.x):
				var id := TEXTURES.tuile(cle, k, x, y)
				if _pack.index.has(id):
					_demandes[id] = true
	_lancer_lot()

func _lancer_lot() -> void:
	if _attente.is_empty():
		_pack.commencer(_demandes, _cache, LOT_PIXELS)

func en_cours() -> bool:
	return _pack.occupe() or not _attente.is_empty() or not _fondus.is_empty()

func avancer(delta: float) -> bool:
	# Un passage par image pour les détails, même si Godot rappelle _draw.
	var redessiner := not _fondus.is_empty()
	for id in _fondus.keys():
		_fondus[id] -= delta
		if _fondus[id] <= 0:
			_fondus.erase(id)
	if _pack.pret():
		_attente = _pack.terminer()
	var debut := Time.get_ticks_usec()
	for id in _attente.keys():
		var image: Image = _attente[id]
		_attente.erase(id)
		if not _demandes.has(id):
			continue
		_cache[id] = ImageTexture.create_from_image(image)
		_pixels += image.get_width() * image.get_height()
		_fondus[id] = FONDU
		redessiner = true
		if Time.get_ticks_usec() - debut >= BUDGET_US:
			break
	if _pixels > CACHE_PIXELS:
		# L’ordre du dictionnaire suit les derniers accès. Garder la vue courante.
		for id in _cache.keys():
			if _demandes.has(id):
				continue
			_pixels -= _cache[id].get_width() * _cache[id].get_height()
			_cache.erase(id)
			_fondus.erase(id)
			if _pixels <= CACHE_PIXELS:
				break
	_lancer_lot()
	return redessiner

func suspendre() -> void:
	# Laisser le dernier lot se terminer sans bloquer la sortie de la ville.
	_attente.clear()
	_fondus.clear()
	_demandes.clear()
	_cache.clear()
	_pixels = 0

func fermer() -> void:
	suspendre()
	_pack.terminer()

func debut(vue: Rect2, px: float) -> void:
	_vue = vue
	_px = px

func _detail(id: String) -> Texture2D:
	var texture := _cache[id]
	_cache.erase(id)
	_cache[id] = texture
	return texture

func _teinte(id: String, opacite: float, agrandissement: float) -> Color:
	# Partir de la netteté déjà visible. Quand la caméra est encore loin,
	# la nouvelle texture ne doit jamais brouiller un bâtiment déjà net.
	var reste: float = _fondus.get(id, 0.0)
	if reste <= 0.0 or agrandissement <= 1.0:
		return Color(1, 1, 1, opacite)
	var ecart := minf(1.0, log(agrandissement) / log(4.0))
	return Color(1.0 - ecart * smoothstep(0.0, FONDU, reste), 1.0, 1.0, opacite)

func ciel(c: CanvasItem, vue: Rect2) -> void:
	var cote := maxf(vue.size.x, vue.size.y * 16 / 9)
	var taille := Vector2(cote, cote * 9 / 16)
	c.draw_texture_rect(base("decor/ciel"), Rect2(vue.get_center() - taille * 0.5, taille), false)

func sprite(c: CanvasItem, cle: String, r: Rect2, opacite := 1.0) -> void:
	var id := cle + "#hd" if _cache.has(cle + "#hd") else cle + "#mi"
	if _cache.has(id):
		var largeur: int = _pack.index[cle][3]
		if id.ends_with("#hd") and _cache.has(cle + "#mi"):
			largeur = _cache[cle + "#mi"].get_width()
		c.draw_texture_rect(_detail(id), r, false, _teinte(id, opacite, r.size.x * _px / largeur))
	else:
		c.draw_texture_rect(base(cle), r, false, Color(1, 1, 1, opacite))

func terrain(c: CanvasItem, cle: String, r: Rect2, opacite: float) -> void:
	var echelle := r.size.x / float(tailles[cle].viewBox[2])
	var k := maxi(_niveau(_px * echelle), _niveaux.get(cle, 1))
	var modulation := Color(1, 1, 1, opacite)
	if k == 1:
		c.draw_texture_rect(base(cle), r, false, modulation)
		return
	var pas := TEXTURES.COTE * echelle / k
	var grille := _grille(r, _vue, pas)
	for y in range(grille.position.y, grille.end.y):
		for x in range(grille.position.x, grille.end.x):
			var origine := Vector2(x, y) * pas
			var cible := Rect2(r.position + origine, Vector2.ONE * pas).intersection(r)
			var niveau := k
			var id := TEXTURES.tuile(cle, niveau, x, y)
			# Les tuiles transparentes ne figurent pas dans le fichier.
			if not _pack.index.has(id):
				continue
			var case_x := x
			var case_y := y
			while niveau > 1 and not _cache.has(id):
				niveau >>= 1
				case_x >>= 1
				case_y >>= 1
				id = TEXTURES.tuile(cle, niveau, case_x, case_y)
			var cadre := Rect2(origine / echelle, cible.size / echelle)
			if niveau == 1:
				c.draw_texture_rect_region(base(cle), cible, cadre, modulation, false, false)
			else:
				cadre.position = cadre.position * niveau - Vector2(case_x, case_y) * TEXTURES.COTE + Vector2.ONE * TEXTURES.BORD
				cadre.size *= niveau
				var teinte := _teinte(id, opacite, _px * echelle / (niveau >> 1))
				c.draw_texture_rect_region(_detail(id), cible, cadre, teinte, false, false)
