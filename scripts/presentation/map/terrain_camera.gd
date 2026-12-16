class_name TerrainCamera
extends RefCounted
## La simulation garde ses coordonnées de carte, même pendant le déplacement.
## Seule la carte change d’échelle. Le HUD reste dans son CanvasLayer.

const CARTE := Vector2(3200, 1800)
const ECRAN := Vector2(1920, 1080)
const TERRAIN := Rect2(0, 108, 1920, 778)
const ECHELLE := ECRAN.x / CARTE.x
const PAS := 0.25
const MAXIMUM := 2.5

var zoom := 1.0
var _jardin: MapView
var _curseur := Vector2.ZERO


func _init(jardin: MapView) -> void:
	_jardin = jardin


func ensemble() -> void:
	zoom = 1.0
	_jardin.scale = Vector2.ONE * ECHELLE
	deplacer(Vector2.ZERO)


func deplacer(origine: Vector2) -> void:
	# Le fond couvre toujours l’écran, y compris derrière les commandes.
	_jardin.position = origine.clamp(ECRAN * (1.0 - zoom), Vector2.ZERO)
	_parallaxe()


func agrandir(facteur: float, point_ecran: Vector2, point_carte: Vector2) -> void:
	# Conserve le même point sous la molette ou entre les deux doigts.
	zoom = clampf(facteur, 1.0, MAXIMUM)
	_jardin.scale = Vector2.ONE * ECHELLE * zoom
	deplacer(point_ecran - point_carte * _jardin.scale)


func suivre(point_carte: Vector2) -> void:
	# Laisse la tête de la tour en vue en parcourant les socles au clavier.
	if zoom > 1:
		var point: Vector2 = _jardin.to_global(point_carte)
		var haut := Vector2(120, 115 + 150 * _jardin.scale.y)
		deplacer(_jardin.position + point.clamp(haut, Vector2(1720, 790)) - point)


func pointer(point_ecran := ECRAN * 0.5) -> void:
	_curseur = (Vector2.ONE - point_ecran / (ECRAN * 0.5)).clampf(-1.0, 1.0)
	_parallaxe()


func _parallaxe() -> void:
	# Décalages en pixels du monde, indépendants du format de fenêtre.
	var centre: Vector2 = _jardin.to_local(ECRAN * 0.5)
	var mouvement := (Vector2.ONE - centre / (CARTE * 0.5)) / (1.0 - 1.0 / MAXIMUM)
	_jardin.cible = (_curseur + mouvement) * Vector2(5, 3)
