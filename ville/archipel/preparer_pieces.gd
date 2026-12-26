extends SceneTree
## Génère le complément de textures.bin sans modifier le pack d'origine.
const P := preload("res://ville/archipel/preparations.gd")
const D := preload("res://ville/archipel/pieces_reconstruction.gd")
const M := preload("res://ville/archipel/vie/mecanismes.gd")
const H := preload("res://ville/archipel/vie/habitants.gd")
const T := preload("res://ville/archipel/textures.gd")
const TEMP := P.FICHIER + ".tmp"
var _sortie: FileAccess
var _index := {}
var _valide := true

func _initialize() -> void:
	_sortie = FileAccess.open(TEMP, FileAccess.WRITE)
	if not _sortie:
		quit(FileAccess.get_open_error())
		return
	_sortie.store_buffer(P.VERSION.to_ascii_buffer())
	_sortie.store_64(0)
	_sortie.store_32(0)
	for ile in P.PACK.plan.iles:
		for site in ile.sites:
			for cle in site.get("skins", {"classique": site.construit}).values():
				if M.anime(site.id, cle):
					var moteur := M.Mecanisme.new({"id": site.id, "cle": cle})
					_decouper(site.id, cle, moteur.groupes(), M.COTE)
				_decouper(site.id, cle, [], D.COTE)
	for cle: String in P.PACK.svg:
		var options := P.clic(cle)
		var image := Image.new()
		var echelle := float(options[1]) / float(P.PACK.plan.assets[cle].width)
		if image.load_svg_from_string(P.PACK.svg[cle], echelle) != OK:
			push_error("SVG illisible • " + cle)
			quit(1)
			return
		_enregistrer(cle, options, [P.masque(image).get("data")])
	var calques := []
	for image in H.rasteriser():
		calques.append([image.get_size(), image.get_data()])
	_enregistrer(H.PILOTE, H.COUCHES, calques)
	var textures := T.new()
	for origine: String in textures.index:
		var demi := origine.ends_with("#hd")
		if not demi and "@" not in origine:
			continue
		var id := origine.trim_suffix("#hd") + "#mi" if demi else origine
		var cle := id.get_slice("@", 0).trim_suffix("#mi")
		var entree: PackedInt32Array = textures.index[origine]
		if not T.precalculer(id, entree):
			continue
		var image := T.lire(textures._fichier, entree, demi)
		_bloc(cle, T.options(id, entree), image.get_data())
	if not _valide or textures.index.is_empty():
		quit(1)
		return
	var fin := _sortie.get_position()
	var index := var_to_bytes(_index)
	_sortie.store_buffer(index)
	_sortie.seek(4)
	_sortie.store_64(fin)
	_sortie.store_32(hash(index))
	_sortie.close()
	var erreur := DirAccess.rename_absolute(TEMP, P.FICHIER)
	print("Ville • %d entrées • %d octets • %s" % [_index.size(), fin + index.size(), error_string(erreur)])
	quit(erreur)

func _decouper(id: String, cle: String, fins: Array, cote: int) -> void:
	var donnees := []
	for p in D.rasteriser(id, cle, fins, cote):
		var entree := [p.image.get_size(), p.image.get_data(), p.indice, p.cadre]
		if not fins.is_empty():
			entree.append(P.masque(p.image).get("data"))
		donnees.append(entree)
	_enregistrer(cle, D.options(id, cle, fins, cote), donnees)

func _enregistrer(cle: String, options: Array, elements: Array) -> void:
	if elements.is_empty():
		push_error("Aucune pièce • " + cle)
		_valide = false
		return
	_bloc(cle, options, var_to_bytes(elements))

func _bloc(cle: String, options: Array, donnees: PackedByteArray) -> void:
	var id: String = options[0] + "/" + cle
	if _index.has(id):
		push_error("Entrée en double • " + id)
		_valide = false
		return
	var bloc := donnees.compress(FileAccess.COMPRESSION_ZSTD)
	var entree := PackedInt64Array([_sortie.get_position(), bloc.size(), donnees.size(), hash(bloc)])
	_index[id] = [P.signature(cle, options), entree]
	_sortie.store_buffer(bloc)
