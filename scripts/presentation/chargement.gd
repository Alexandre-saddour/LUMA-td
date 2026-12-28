extends Control
## Port-Croissant. Chaque pièce garde sa profondeur pendant le chantier.

const BackgroundLoad := preload("res://scripts/presentation/background_load.gd")
const Piece := preload("res://scripts/presentation/vfx/piece_port.gd")
const Phare := preload("res://ville/archipel/chantier/phare.gd")
# Les scripts du HUD et de la carte doivent être compilés sur le thread principal.
# Garder leurs scènes de base en cache pendant le décodage des cartes en arrière-plan.
const SCENES_COMMUNES := [
	preload("res://scenes/niveau.tscn"),
	preload("res://scenes/ile.tscn"),
]
const POLICE := preload("res://assets/hud/nacre/Nunito-Black.woff2")
const FORMAT := Vector2(3840, 2160)
const DUREE := 2.8

@onready var port: Node2D = $Port
var _pieces: Array[Piece] = []
var _phare := Phare.new()
var progression := 0.0
var cible := 0.0
var chemin := ""
var temps := 0.0


func _ready() -> void:
	for sprite in port.find_children("*", "Sprite2D"):
		if sprite is Piece:
			_pieces.append(sprite)
	# Seuls les effets lumineux du chantier de l'île sont nécessaires ici.
	_phare.installer_lueur()
	_phare.limites = Rect2(65, 16, 70, 170)
	_phare.echelle_signal = 0.53
	var arriere := $Port/Phare/Arriere
	var avant := $Port/Phare/Avant
	arriere.draw.connect(_phare.tracer.bind(arriere, _phare.derriere))
	avant.draw.connect(_phare.tracer.bind(avant, _phare.acteurs))
	resized.connect(_adapter)
	_adapter()
	_actualiser()


func _adapter() -> void:
	var facteur := minf(size.x / FORMAT.x, size.y / FORMAT.y)
	port.scale = Vector2.ONE * facteur
	# Le pied du phare et les cerisiers partagent le bord inférieur gauche.
	port.position = Vector2(0, size.y - FORMAT.y * facteur)
	var surface := size / facteur
	$Port/Ciel.position.y = FORMAT.y - surface.y
	$Port/Ciel.scale = surface / FORMAT
	$Port/Nuages.scale.x = surface.x / FORMAT.x
	$Port/Branche.position.y = FORMAT.y - surface.y
	queue_redraw()


func charger(jardin: String, run: Dictionary) -> Node:
	# Afficher le socle avant le premier décodage, même si le niveau est en cache.
	await get_tree().process_frame
	var scene := await _charger_scene(jardin)
	if not scene:
		return null
	var niveau := scene.instantiate()
	var reprise: String = niveau.chemin_reprise(run)
	if not reprise.is_empty():
		var carte := await _charger_scene(reprise)
		if carte:
			var sauvegarde: Node = niveau.niveau_repris(run)
			if sauvegarde:
				niveau.free()
				niveau = sauvegarde
	cible = 1.0
	while progression < 1.0:
		await get_tree().process_frame
	# Laisser le dernier état de la construction être rendu avant le changement.
	await get_tree().process_frame
	return niveau


func _charger_scene(fichier: String) -> PackedScene:
	if ResourceLoader.load_threaded_request(fichier, "PackedScene") != OK:
		return null
	chemin = fichier
	var scene := await BackgroundLoad.finish(get_tree(), fichier) as PackedScene
	chemin = ""
	return scene


func _process(delta: float) -> void:
	temps += delta
	if not chemin.is_empty():
		var avance := []
		ResourceLoader.load_threaded_get_status(chemin, avance)
		if not avance.is_empty():
			cible = maxf(cible, avance[0] * 0.85)
	# Lisser les paliers du chargeur et réserver la finition à la scène prête.
	progression = move_toward(progression, cible, delta / DUREE)
	_actualiser()
	queue_redraw()


func _actualiser() -> void:
	$Port/Luma.position.y = 176 + $Port/Ciel.position.y * 0.5 + 15 * sin(temps * 1.6)
	for piece in _pieces:
		piece.poser(progression)
	# Les raccords du relief s'effacent sous les façades une fois posées.
	$Port/Ville/Terrasses.modulate.a = smoothstep(0.26, 0.39, progression)
	$Port/Ville/Jardins.modulate.a = smoothstep(0.30, 0.40, progression)
	$Port/Ville/Bosquet.modulate.a = smoothstep(0.43, 0.50, progression)
	$Port/Ville/Quai.modulate.a = smoothstep(0.45, 0.52, progression)
	$Port/Ville/Lumieres.modulate.a = smoothstep(0.47, 0.56, progression)
	$Port/Ville/Lampes.modulate.a = smoothstep(0.54, 0.61, progression)
	_phare.temps = (progression - 0.40) * DUREE
	$Port/Phare/Arriere.queue_redraw()
	$Port/Phare/Avant.queue_redraw()
	$Port/Phare/Halo.modulate.a = smoothstep(0.73, 0.79, progression) * (0.9 + 0.1 * sin(temps * 4))
	var envol := smoothstep(0.85, 0.99, progression)
	$Port/Navette.position = Vector2(-285, 65) * (1.0 - envol) + Vector2(12 * sin(temps), 9 * sin(temps * 2))
	$Port/Navette/Propulseurs.modulate.a = smoothstep(0.85, 0.91, progression)
	$Port/Navette/Sillage.modulate.a = envol


func _draw() -> void:
	if not is_node_ready():
		return
	draw_set_transform((size - FORMAT * port.scale) * 0.5, 0.0, port.scale)
	var piste := Rect2(2490, 1444, 1080, 64)
	var ligne := piste.position - Vector2(0, 74)
	var turquoise := Color("71f6df")
	draw_string(POLICE, ligne, "Chargement en cours",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 82, Color.WHITE)
	draw_string(POLICE, ligne, "%d %%" % floori(progression * 100),
		HORIZONTAL_ALIGNMENT_RIGHT, piste.size.x, 70, turquoise)
	var fond := StyleBoxFlat.new()
	fond.bg_color = Color("12266b")
	fond.set_corner_radius_all(32)
	fond.set_border_width_all(4)
	fond.border_color = Color("89b6ff")
	draw_style_box(fond, piste)
	var remplissage := piste.grow(-10)
	remplissage.size.x *= progression
	if remplissage.size.x > 0:
		var barre := StyleBoxFlat.new()
		barre.bg_color = turquoise
		barre.set_corner_radius_all(22)
		draw_style_box(barre, remplissage)
