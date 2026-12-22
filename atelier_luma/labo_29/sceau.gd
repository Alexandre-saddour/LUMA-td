extends "res://atelier_luma/commun/ile.gd"
## Décor de travail. Le plateau, les courbes et les BuildSlot appartiennent
## à une instance de la carte. Aucun enregistrement de scène de campagne.
# Vue panoramique de La Fracture, du ciel à la lèvre sous les chaînes.
# Le repère de la carte et les calques gardent leurs coordonnées de campagne.
const CADRE := Rect2i(0, 8, 1920, 919)
const DOSSIER := "res://atelier_luma/labo_29/calques/"
const GEOMETRIE := preload("dessin/extraire.gd")
var carte: MapView
var pics := {}
var ancrages: Dictionary


func _enter_tree() -> void:
	if has_node("Decoupe"):
		preload("dessin/parcours.gd").appliquer($Decoupe/Champ/Sceau)


func _ready() -> void:
	if not has_node("Decoupe"):
		return # Le test en jeu monte seulement le décor sur la carte déjà chargée.
	$Decoupe.size = Vector2(CADRE.size)
	$Decoupe/Champ.position = -Vector2(CADRE.position)
	var plateau := $Decoupe/Champ/Sceau as MapView
	plateau._installer_portails(plateau.layout())
	for portail in plateau._portails:
		portail.reinitialiser(true)
	monter(plateau)


func _ajouter(parent: Node, nom: String) -> Node2D:
	var groupe := Node2D.new()
	groupe.name = nom
	parent.add_child(groupe)
	return groupe


func _placer_pic(s: BuildSlot, pic: Sprite2D, cadre: Rect2) -> void:
	var decalage := cadre.position * .51
	pic.position = pic.get_parent().to_local(s.global_position) + decalage


func _suspendre(id: String, support: Node2D, modele: String) -> void:
	var s := carte.socle_par_id(id)
	var pic := _calque(support, modele)
	pic.name = id + "_Pic"
	var cadre := Rect2(pic.position, pic.scale * pic.texture.get_size())
	pic.scale *= .51
	var placer := _placer_pic.bind(s, pic, cadre)
	placer.call()
	s.fondation_deplacee.connect(placer)
	pics[id] = pic


func _attacher(parent: Node2D, nom: String) -> void:
	var piece := _calque(parent, nom)
	var k: Vector2 = carte.get_node("Decor").scale / parent.scale.abs()
	piece.scale *= k
	piece.position *= k
	piece.show_behind_parent = true


func monter(plateau: MapView) -> void:
	carte = plateau
	_dossier = DOSSIER
	_cadres = JSON.parse_string(FileAccess.get_file_as_string(DOSSIER + "cadres.json"))
	ancrages = JSON.parse_string(FileAccess.get_file_as_string(DOSSIER + "ancrages.json"))
	if not a_jour():
		push_warning("La carte a changé depuis le précalcul du Sceau. Revoir les portées et les rives.")
	var decor := carte.get_node("Decor")
	var ciel := decor.get_node("Ile")
	var couleurs := ShaderMaterial.new()
	couleurs.shader = preload("res://atelier_luma/commun/palette.gdshader")
	ciel.material = couleurs
	var nuit := _calque(decor, "nuit29")
	decor.move_child(nuit, 1)
	for nom in ["Details", "Terrasse_01", "Terrasse_02", "Brise"]:
		decor.get_node(nom).hide()
	var relief := _ajouter(decor, "Falaises")
	for nom in ["aile_ouest", "forteresse29", "aile_est"]:
		_calque(relief, nom)
	var accents := _ajouter(decor, "Ornements")
	_calque(accents, "attaches")
	# Libérer le coude entre le deuxième portail et la traversée.
	decor.get_node("Guetteur_02").position = Vector2(1584, 561)
	decor.get_node("Fanion_des_ombres_03").position = Vector2(335, 561)
	for nom in ["Source_de_braise_01", "Guetteur_02", "Fanion_des_ombres_03"]:
		decor.get_node(nom).reparent(accents)
	for s in carte.get_node("Socles").get_children():
		_attacher(s, "contact")
	for entree in carte.get_node("Acces").get_children():
		if entree.has_node("Portail_01"):
			_attacher(entree, "reflet")
	var chemin := carte.get_node("Chemin")
	_calque(chemin, "arches").show_behind_parent = true
	_calque(chemin, "parapets")
	if not ancrages.mobiles.is_empty():
		var supports := _ajouter(carte, "Ilots")
		supports.transform = decor.transform
		carte.move_child(supports, carte.get_node("Socles").get_index())
		relief.visibility_changed.connect(func(): supports.visible = relief.visible)
		for i in ancrages.mobiles.size():
			_suspendre(ancrages.mobiles[i], supports, "pic" if i % 2 == 0 else "aiguille")
	couches = {"Terrasses": relief, "Socles": carte.get_node("Socles"), "Piste": chemin,
		"Acces": carte.get_node("Acces"), "Details": accents}


func a_jour() -> bool:
	# Le lecteur JSON restitue aussi les entiers sous forme de flottants.
	return JSON.parse_string(JSON.stringify(GEOMETRIE.plan(carte))) == ancrages.plan
