extends RefCounted
## Les formes découpées restent dans le repère
## du dessin d'origine, avec ses transformations, ses masques et ses dégradés.
const PREPARATIONS := preload("res://ville/archipel/preparations.gd")
const PLANS := preload("res://ville/archipel/plans_reconstruction.gd")
const PACK := preload("res://ville/archipel/archipel.tres")
const COTE := 640
const MARGE := 2

class Piece:
	var indice: int
	var cadre: Rect2
	var mouvement: int
	var debut: float
	var texture: Texture2D
	var image: Image
	var masque: BitMap

static func _formes(corps: String, balises: RegEx) -> PackedStringArray:
	var formes := PackedStringArray()
	var niveau := 0
	var origine := 0
	for balise in balises.search_all(corps):
		var code := balise.get_string()
		if code.begins_with("</"):
			niveau -= 1
		elif not code.ends_with("/>"):
			niveau += 1
		if niveau == 0:
			formes.append(corps.substr(origine, balise.get_end() - origine).strip_edges())
			origine = balise.get_end()
	return formes

static func _decouper(svg: String, id: String) -> PackedStringArray:
	var debut := svg.find("</defs>") + 7
	var en_tete := svg.left(debut)
	var fin := "</svg>"
	var balises := RegEx.create_from_string("<[^>]+>")
	var formes := _formes(svg.substr(debut, svg.rfind("</svg>") - debut), balises)
	# Le miroir de certaines maisons est un deuxième groupe englobant.
	while formes.size() == 1 and formes[0].begins_with("<g"):
		var groupe := formes[0]
		var ouverture := groupe.left(groupe.find(">") + 1)
		en_tete += ouverture
		fin = "</g>" + fin
		formes = _formes(groupe.trim_prefix(ouverture).trim_suffix("</g>"), balises)
	# Le fanion reste dehors, la maison en dessous est comprimée en hauteur.
	if id in ["port-3", "port-6"] and formes.size() == 2:
		var maison := formes[1]
		var ouverture := maison.left(maison.find(">") + 1)
		formes.resize(1)
		for forme in _formes(maison.trim_prefix(ouverture).trim_suffix("</g>"), balises):
			formes.append(ouverture + forme + "</g>")
	formes.insert(0, en_tete)
	formes.append(fin)
	return formes

# En ville, on regroupe les parties solidaires du dessin pour limiter les
# textures et les commandes de rendu. Le chantier garde toutes ses pièces.
static func options(id: String, cle: String, fins: Array, cote: int) -> Array:
	return ["chantier" if fins.is_empty() else "mecanisme", id, cote, fins,
			PLANS.pour_lieu(id, cle), PREPARATIONS.SEUIL, MARGE]

static func preparer(id: String, cle: String, fins := [], cote := COTE) -> Array[Piece]:
	var choix := options(id, cle, fins, cote)
	var donnees := PREPARATIONS.lire(cle, choix)
	if donnees.is_empty():
		return rasteriser(id, cle, fins, cote)
	var resultat: Array[Piece] = []
	for entree: Array in donnees:
		var piece := Piece.new()
		piece.image = PREPARATIONS.image(entree)
		piece.indice = entree[2]
		piece.cadre = entree[3]
		var etape: Array = choix[4][piece.indice]
		piece.debut = etape[1] * 0.001
		piece.mouvement = etape[2]
		if not fins.is_empty():
			piece.masque = PREPARATIONS.bitmap(entree[4])
		resultat.append(piece)
	return resultat

static func rasteriser(id: String, cle: String, fins := [], cote := COTE) -> Array[Piece]:
	var resultat: Array[Piece] = []
	var plan := PLANS.pour_lieu(id, cle)
	var formes := _decouper(PACK.svg[cle], id)
	if plan.is_empty() or plan.back()[0] != formes.size() - 3:
		push_warning("Découpe de reconstruction à actualiser pour " + cle)
		return []
	var origine := 1
	for i in plan.size():
		if not fins.is_empty() and i not in fins and i < plan.size() - 1:
			continue
		var etape: Array = plan[i]
		var fin: int = etape[0] + 2
		var svg := formes[0] + "".join(formes.slice(origine, fin)) + formes[-1]
		origine = fin
		var image := Image.new()
		if image.load_svg_from_string(svg, float(cote) / PACK.plan.assets[cle].width) != OK:
			return []
		var zone := image.get_used_rect()
		if not zone.has_area():
			push_warning("Pièce vide pour %s à la forme %d" % [cle, etape[0]])
			return []
		zone = zone.grow(MARGE).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
		var piece := Piece.new()
		piece.indice = i
		piece.cadre = Rect2(Vector2(zone.position), Vector2(zone.size))
		piece.cadre.position *= 200.0 / image.get_width()
		piece.cadre.size *= 200.0 / image.get_width()
		piece.debut = etape[1] * 0.001
		piece.mouvement = etape[2]
		var extrait := image.get_region(zone)
		extrait.fix_alpha_edges()
		extrait.generate_mipmaps()
		piece.image = extrait
		resultat.append(piece)
	return resultat
