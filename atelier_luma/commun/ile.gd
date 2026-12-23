extends Node2D
## Maquette visuelle autonome. Les coordonnées sont en pixels du dessin.
## Aucun chargement de la référence, de la campagne ou de la sauvegarde.
const TAILLE := Vector2(1672, 941)
const SOCLE := preload("res://assets/atlas/citadelle/socle.svg")
var _dossier: String
var couches := {}
var _cadres: Dictionary
var _supports: Array[BuildSlot] = []
var _ombres: Array[Sprite2D] = []
var _cadre_ombre: Rect2


func _preparer_calques(dossier: String) -> void:
	_dossier = dossier
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cadres = JSON.parse_string(FileAccess.get_file_as_string(_dossier + "cadres.json"))


func _installer_ile(dossier: String, cadre := TAILLE, horizon := 0.) -> void:
	_preparer_calques(dossier)
	var ile := _groupe("Ile")
	_poser(ile, preload("res://assets/atlas/citadelle/ile.png"), Rect2(Vector2.ZERO, cadre))
	var ciel := ile.get_child(0) as Sprite2D
	if horizon > 0.:
		# Conserver seulement le ciel et le château sur les cartes ajourées.
		ciel.region_enabled = true
		ciel.region_rect = Rect2(0, 0, ciel.texture.get_width(), horizon / ciel.scale.y)
	ciel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var couleurs := ShaderMaterial.new()
	couleurs.shader = preload("palette.gdshader")
	ciel.material = couleurs
	_poser(ile, preload("res://assets/atlas/citadelle/planete.svg"), Rect2(17, 86, 191, 140))


func _acces() -> void:
	var acces := _groupe("Acces")
	_poser(acces, preload("res://assets/atlas/portail_ombre.svg"), Rect2(108, 343, 198, 180))
	_poser(acces, preload("res://assets/portail.webp"), Rect2(155, 369, 121, 139))
	_poser(acces, preload("res://assets/atlas/serre_ombre.svg"), Rect2(1325, 437, 259, 73))
	_poser(acces, preload("res://assets/skins/serres/classique.png"), Rect2(1343, 317, 212, 178))
	_calque(acces, "portail")
	_calque(acces, "serre")


func _groupe(nom: String) -> Node2D:
	var groupe := Node2D.new()
	groupe.name = nom
	couches[nom] = groupe
	add_child(groupe)
	return groupe


func _poser(parent: Node2D, texture: Texture2D, cadre: Rect2) -> Sprite2D:
	var element := Sprite2D.new()
	element.texture = texture
	element.name = texture.resource_path.get_file().get_basename().capitalize().replace(" ", "")
	element.centered = false
	element.position = cadre.position
	element.scale = cadre.size / texture.get_size()
	parent.add_child(element, true)
	return element


func _calque(groupe: Node2D, nom: String) -> Sprite2D:
	assert(_cadres.has(nom), "Calque manquant dans " + _dossier + nom)
	var cadre: Array = _cadres[nom]
	return _poser(groupe, load(_dossier + nom + ".png"), Rect2(cadre[0], cadre[1], cadre[2], cadre[3]))


func _installer_socles(positions: Array, dessin: Texture2D = SOCLE, echelle := .66,
		cadre_ombre := Rect2(-54, -18, 114, 52)) -> void:
	_cadre_ombre = cadre_ombre
	var socles := _groupe("Socles")
	var style := GameSkin.new()
	style.images["ombre"] = preload("res://assets/ombre.webp")
	style.images["socle_plus"] = preload("res://assets/socle_plus.webp")
	var ombre := load(_dossier + "ombre.png")
	for i in positions.size():
		_ombres.append(_poser(socles, ombre, cadre_ombre))
		var support := BuildSlot.new()
		support.name = "Socle_%02d" % (i + 1)
		support.scale = Vector2.ONE * echelle
		support.texture = dessin
		support.skin = style
		socles.add_child(support)
		_supports.append(support)
	_placer_socles(positions)


func _placer_socles(positions: Array) -> void:
	assert(positions.size() == _supports.size())
	for i in positions.size():
		var p: Vector2 = positions[i]
		_supports[i].position = p
		_ombres[i].position = p + _cadre_ombre.position
