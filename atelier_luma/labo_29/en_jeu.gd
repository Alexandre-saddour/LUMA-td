extends "res://tests/cartographie.gd"
## Variante des parcours et du décor sur la copie de test de Cartographie.
## Les mesures et le combat de contrôle passent sur cette même instance.
const Emprise := preload("res://atelier_luma/commun/emprise.gd")


func _initialize() -> void:
	var niveaux := []
	for arg in OS.get_cmdline_user_args():
		if arg.is_valid_int():
			niveaux.append(arg.to_int())
	if niveaux != [29]:
		_erreur("Indiquer uniquement le niveau 29 après --")
		quit(1)
		return
	# Configurer la copie avant le _ready du niveau et la création de Simulation.
	node_added.connect(_preparer)
	super._initialize()


func _preparer(n: Node) -> void:
	if n is MapView and n.scene_file_path == "res://scenes/sceau.tscn":
		preload("dessin/parcours.gd").appliquer(n)


func _mesurer(carte: MapView, niveau: LevelDefinition) -> Dictionary:
	if carte.scene_file_path != "res://scenes/sceau.tscn":
		_erreur("La carte 29 ne pointe plus vers Le sceau de braise")
	else:
		var etude := preload("sceau.gd").new()
		carte.add_child(etude)
		etude.monter(carte)
		if not etude.a_jour():
			_erreur("Recalcul nécessaire avant la comparaison en jeu")
	return super._mesurer(carte, niveau)


func _capturer(vue: SubViewport, jeu: Node, numero: int) -> void:
	var plateau := (jeu.carte as MapView).layout()
	for i in plateau.routes.size():
		if plateau.routes[i].geometry_hash != jeu.session.game.board.routes[i].geometry_hash:
			_erreur("Tracé différent entre combat et rendu")
	if plateau.slots != jeu.session.game.board.slots:
		_erreur("Socles différents entre combat et rendu")
	var dossier: String = options.captures
	var bilan := Emprise.mesurer(jeu.carte)
	if Emprise.enregistrer(dossier, numero, bilan) != OK:
		_erreur("Rapport d’emprise inaccessible")
	if not bilan.a_verifier_pres_interface.is_empty():
		_erreur("Revoir les marges du HUD • %s" % [bilan.a_verifier_pres_interface])
	for zone in bilan.trajets_dans_les_bandes_px:
		if bilan.trajets_dans_les_bandes_px[zone] < 20:
			_erreur("Lacet absent ou trop court dans la zone " + zone)
	for mode in ["carte", "combat"]:
		options.captures = dossier.path_join("preparation" if mode == "carte" else "combat")
		if DirAccess.make_dir_recursive_absolute(options.captures) != OK:
			_erreur("Dossier inaccessible")
			return
		options.mode = mode
		await super._capturer(vue, jeu, numero)
	options.captures = dossier
