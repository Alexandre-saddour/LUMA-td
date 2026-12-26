extends RefCounted
## Complément facultatif de textures.bin. Une seule entrée lue par opération,
## avec un curseur indépendant sur chaque fil et un index partagé en lecture.
const PACK := preload("res://ville/archipel/archipel.tres")
const FICHIER := "res://ville/archipel/pieces.bin"
const VERSION := "LVP1"
const SEUIL := 0.14
const ENTETE := 16

static var _verrou := Mutex.new()
static var _index := {}
static var _charge := false
static var _sources := {}


static func signature(cle: String, options: Array) -> String:
	# La clef couvre le SVG, son échelle dans le plan, les options et l'ordre
	# des pièces. Changer VERSION pour une modification de l'algorithme.
	# Les tuiles d'un même sol partagent toutes le même SVG.
	var svg: String = PACK.svg[cle]
	_verrou.lock()
	var source: Array = _sources.get(cle, [])
	if source.is_empty() or source[0] != svg:
		source = [svg, svg.sha256_text()]
		_sources[cle] = source
	_verrou.unlock()
	var donnees := [VERSION, Engine.get_version_info().hex, PACK.plan.assets[cle].width, options]
	return (source[1] + JSON.stringify(donnees)).sha256_text()


static func indexer(fichier: FileAccess) -> Dictionary:
	if not fichier or fichier.get_length() < ENTETE or fichier.get_buffer(4).get_string_from_ascii() != VERSION:
		return {}
	var position := fichier.get_64()
	var empreinte := fichier.get_32()
	var taille := fichier.get_length() - position
	if position < ENTETE or taille <= 0 or taille > 4 * 1024 * 1024:
		return {}
	fichier.seek(position)
	var donnees := fichier.get_buffer(taille)
	if hash(donnees) != empreinte:
		return {}
	var index = bytes_to_var(donnees)
	return index if index is Dictionary else {}


static func extraire(fichier: FileAccess, cle: String, options: Array) -> PackedByteArray:
	if not fichier:
		return PackedByteArray()
	_verrou.lock()
	if not _charge:
		_index = indexer(fichier)
		_charge = true
	var entree: Array = _index.get(options[0] + "/" + cle, [])
	_verrou.unlock()
	if entree.is_empty() or entree[0] != signature(cle, options):
		return PackedByteArray()
	var bloc: PackedInt64Array = entree[1]
	if bloc[0] < ENTETE or bloc[0] + bloc[1] > fichier.get_length() or bloc[2] > 16 * 1024 * 1024:
		return PackedByteArray()
	fichier.seek(bloc[0])
	var charge := fichier.get_buffer(bloc[1])
	if hash(charge) != bloc[3]:
		return PackedByteArray()
	var donnees := charge.decompress(bloc[2], FileAccess.COMPRESSION_ZSTD)
	return donnees if donnees.size() == bloc[2] else PackedByteArray()


static func lire(cle: String, options: Array) -> Array:
	var donnees := extraire(FileAccess.open(FICHIER, FileAccess.READ), cle, options)
	if donnees.is_empty():
		return []
	var elements = bytes_to_var(donnees)
	return elements if elements is Array else []


static func image(enregistrement: Array) -> Image:
	var taille: Vector2i = enregistrement[0]
	return Image.create_from_data(taille.x, taille.y, true, Image.FORMAT_RGBA8, enregistrement[1])


static func masque(img: Image) -> BitMap:
	var masque := BitMap.new()
	masque.create_from_image_alpha(img, SEUIL)
	return masque


static func bitmap(donnees: Dictionary) -> BitMap:
	var masque := BitMap.new()
	masque.set("data", donnees)
	return masque


static func clic(cle: String) -> Array:
	var sol := cle.ends_with("/sol") or cle.ends_with("/sol-abandon")
	return ["clic", 384 if sol else 160, SEUIL]
