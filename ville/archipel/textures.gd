extends RefCounted
## Chaque entrée est une image RGBA8 décompressable isolément.
const FICHIER := "res://ville/archipel/textures.bin"
const VERSION := "LUM1"
const COTE := 512
const BORD := 4
const NIVEAUX := [2, 4, 8]

static func tuile(cle: String, niveau: int, x: int, y: int) -> String:
	return "%s@%d:%d:%d" % [cle, niveau, x, y]

static func indexer(fichier: FileAccess) -> Dictionary:
	if fichier == null or fichier.get_buffer(4).get_string_from_ascii() != VERSION:
		push_error("Relance ville/archipel/preparer_textures.gd pour préparer la ville.")
		return {}
	fichier.seek(fichier.get_64())
	return fichier.get_var()

static func lire(fichier: FileAccess, entree: PackedInt32Array, demi := false) -> Image:
	fichier.seek(entree[0])
	var donnees := fichier.get_buffer(entree[1]).decompress(entree[2], FileAccess.COMPRESSION_ZSTD)
	var largeur := entree[3]
	var hauteur := entree[4]
	if demi:
		# Sauter le premier niveau déjà filtré évite un transfert HD inutile.
		donnees = donnees.slice(largeur * hauteur * 4)
		largeur >>= 1
		hauteur >>= 1
	var avec_mipmaps := donnees.size() > largeur * hauteur * 4
	var image := Image.create_from_data(largeur, hauteur, avec_mipmaps, Image.FORMAT_RGBA8, donnees)
	if not avec_mipmaps:
		image.generate_mipmaps()
	return image

# L’index en lecture seule est partagé. Chaque lot ouvre son propre curseur.
var _fichier := FileAccess.open(FICHIER, FileAccess.READ)
var index := indexer(_fichier)
var _tache := -1
var _lot := {}

func image(id: String) -> Image:
	return lire(_fichier, index[id])

func commencer(demandes: Dictionary, cache: Dictionary, limite: int) -> void:
	if occupe():
		return
	var ids: Array[String] = []
	var pixels := 0
	for id: String in demandes:
		if cache.has(id):
			continue
		var bloc := _entree(id)
		ids.append(id)
		pixels += (bloc[3] * bloc[4]) >> (2 if id.ends_with("#mi") else 0)
		if pixels >= limite:
			break
	if not ids.is_empty():
		_tache = WorkerThreadPool.add_task(_charger.bind(ids), false, "Textures de la ville")

func _entree(id: String) -> PackedInt32Array:
	return index[id.trim_suffix("#mi") + "#hd" if id.ends_with("#mi") else id]

func _charger(ids: Array[String]) -> void:
	var fichier := FileAccess.open(FICHIER, FileAccess.READ)
	for id in ids:
		_lot[id] = lire(fichier, _entree(id), id.ends_with("#mi"))

func pret() -> bool:
	return _tache != -1 and WorkerThreadPool.is_task_completed(_tache)

func terminer() -> Dictionary:
	if _tache != -1:
		WorkerThreadPool.wait_for_task_completion(_tache)
		_tache = -1
	var images := _lot
	_lot = {}
	return images

func occupe() -> bool:
	return _tache != -1
