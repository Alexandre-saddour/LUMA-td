class_name TerrainCamera
extends RefCounted
## La simulation garde ses coordonnées de carte, même pendant le déplacement.
## Seule la carte change d’échelle. Le HUD reste dans son CanvasLayer.

const ECRAN := Vector2(1920, 1080)
const TERRAIN := BoardLayout.TERRAIN
# Zone à garder entière entre les commandes, en pixels de l’illustration.
# Le cadre s’étend sous les socles de devant pour laisser voir le pied de l’île.
const CADRE_ILE := Rect2(30, 150, 1860, 724)
const PAS := 0.25
const MINIMUM := 0.50
const INITIAL := 0.95
const MAXIMUM := 2.5
const PANEL_SCALE := 0.95

var cadrage := Transform2D.IDENTITY
var zoom := INITIAL
var _jardin: MapView
var _echelle_initiale: float
var _curseur := Vector2.ZERO
var _panel_open := false
var _before_panel := Transform2D.IDENTITY
var _margin := Vector2.ZERO


func _init(jardin: MapView) -> void:
	_jardin = jardin
	_echelle_initiale = jardin.scale.x


func ensemble() -> void:
	panel_mode(false)
	agrandir(INITIAL, Vector2.ZERO, Vector2.ZERO)


func palier(pas: float) -> float:
	# La molette et le clavier s’arrêtent sur la vue de départ dans les deux sens.
	var cible := zoom + pas
	if (zoom < INITIAL and cible > INITIAL) or (zoom > INITIAL and cible < INITIAL):
		return INITIAL
	return cible


func deplacer(origine: Vector2) -> void:
	# Le cadrage contient déjà le zoom de départ.
	var rapport := zoom / INITIAL
	if zoom <= INITIAL:
		# En reculant, garder l’île centrée entre les deux bandeaux.
		_jardin.position = cadrage.origin.lerp(terrain_area().get_center(), 1.0 - rapport)
		_parallaxe()
		return
	# Le zoom parcourt la partie de l’illustration visible en vue d’ensemble.
	var visible := Rect2(-_margin, ECRAN + _margin * 2.0)
	var limites := visible.intersection(cadrage * Rect2(Vector2.ZERO, ECRAN))
	var coin := cadrage.origin * rapport
	_jardin.position = origine.clamp(coin + limites.end * (1.0 - rapport), coin + limites.position * (1.0 - rapport))
	_parallaxe()


func agrandir(facteur: float, point_ecran: Vector2, point_carte: Vector2) -> void:
	# En agrandissant la vue de départ, conserver le point sous la molette ou entre les deux doigts.
	# Un panorama plein cadre n'a pas d'île détourée à révéler au recul.
	zoom = clampf(facteur, INITIAL if _jardin.cadrage_integral else MINIMUM, MAXIMUM)
	_jardin.scale = cadrage.get_scale() * _echelle_initiale * (zoom / INITIAL)
	deplacer(point_ecran - point_carte * _jardin.scale)


func suivre(point_carte: Vector2) -> void:
	# Laisse la tête de la tour en vue en parcourant les socles au clavier.
	if zoom > INITIAL:
		var point: Vector2 = _jardin.to_global(point_carte)
		var haut := Vector2(120, 115 + 150 * _jardin.taille_tours * _jardin.scale.y)
		deplacer(_jardin.position + point.clamp(haut, Vector2(1720, 790)) - point)


func pointer(point_ecran := ECRAN * 0.5) -> void:
	_curseur = (Vector2.ONE - point_ecran / (ECRAN * 0.5)).clampf(-1.0, 1.0)
	_parallaxe()


func _parallaxe() -> void:
	# Décalages en pixels du monde, indépendants du format de fenêtre.
	var centre: Vector2 = _jardin.to_local(ECRAN * 0.5)
	var mouvement := (Vector2.ONE - centre / (ECRAN * 0.5 / _echelle_initiale)) / (1.0 - 1.0 / MAXIMUM)
	_jardin.cible = (_curseur + mouvement) * Vector2(5, 3)

# Le volet passe devant le terrain. Le point observé reste au centre,
# même après un zoom ou un déplacement sur le bord de la carte.
func panel_mode(open: bool) -> void:
	if _panel_open == open:
		return
	_panel_open = open
	if open:
		_before_panel = _jardin.transform
		var center := ECRAN * 0.5
		var view := _before_panel.scaled(Vector2.ONE * PANEL_SCALE)
		view.origin += center * (1.0 - PANEL_SCALE)
		_jardin.transform = view
	else:
		_jardin.transform = _before_panel
		_parallaxe()

func resize_display(margin: Vector2) -> void:
	var panneau := _panel_open
	panel_mode(false)
	var centre := ECRAN * 0.5
	var ancre := _jardin.to_local(centre)
	_margin = margin
	var zone := terrain_area()
	var rapport := zone.size / CADRE_ILE.size
	var facteur := minf(rapport.x, rapport.y) * INITIAL
	var origine := zone.get_center() - CADRE_ILE.get_center() * facteur
	cadrage = Transform2D.IDENTITY if _jardin.cadrage_integral else Transform2D(0.0, Vector2.ONE * facteur, 0.0, origine)
	agrandir(zoom, centre, ancre)
	panel_mode(panneau)

func terrain_area() -> Rect2:
	return Rect2(TERRAIN.position - _margin, TERRAIN.size + _margin * 2.0)
