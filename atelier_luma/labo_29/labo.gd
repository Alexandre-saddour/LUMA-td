extends "res://atelier_luma/commun/visionneuse.gd"

const CADRE := preload("sceau.gd").CADRE
const AVANT := preload("fracture.png")
const CAMPAGNE := preload("reference.png")


func _ready() -> void:
	_installer(preload("sceau.tscn"), AVANT, "29   ·   La Fracture")
	# Seule la campagne conserve son format 16:9 sur disque.
	cible.region_rect = Rect2(CADRE)
	taille_carte = Vector2(CADRE.size)
	_recentrer()
	get_viewport().texture_mipmap_bias = -.48


func _entete() -> void:
	_texte("LUMA    /    CARTE 29", Rect2(7, 9, 260, 28), 21, MENTHE)
	_texte("La Fracture", Rect2(7, 39, 268, 35), 23, CLAIR)


func _commandes() -> void:
	super._commandes()
	modes[0].text = "Tracé étendu"


func _legende() -> String:
	return "Tracé étendu"


func _activer(mode: Vue) -> void:
	super._activer(mode)
	var avant := cible.texture == AVANT
	cible.region_enabled = not avant
	var nom := "Tracé initial" if avant else "Campagne"
	modes[2].text = nom
	modes[2].tooltip_text = "3   •   " + ("La Fracture avant extension des voies" if avant else "Carte de campagne")
	indication.text = indication.text.replace("Image fournie", nom).replace(
			"Référence", nom).replace("Reconstruction", modes[0].text)
	indication.text += "          V   •   Comparer avec " + ("la campagne" if avant else "le tracé initial")


func _input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo and e.pressed and e.keycode == KEY_V:
		cible.texture = CAMPAGNE if cible.texture == AVANT else AVANT
		_activer(Vue.DOUBLE if choix == Vue.CARTE else choix)
		get_viewport().set_input_as_handled()
		return
	super._input(e)


func _origine() -> void:
	cible.texture = AVANT
	super._origine()
