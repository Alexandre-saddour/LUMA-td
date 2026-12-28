extends Sprite2D
## La position dans la scène correspond à la pièce emboîtée. Le mouvement est
## piloté par la jauge, y compris si le chargement marque une pause.

const AssemblyMotion := preload("res://scripts/presentation/vfx/assembly_motion.gd")
const DUREE_POSE := 0.09
const DUREE_ECLAT := 0.065

@export_range(0, 1, 0.001) var debut := 0.0
@export var entree := Vector2.ZERO
@export var taille_initiale := 0.8
@export_range(-180, 180, 0.1, "radians_as_degrees") var angle_initial := 0.0
@export var etincelles := true

@onready var repos := position
var _eclat := -1.0


func poser(progression: float) -> void:
	var age := progression - debut
	visible = age > 0.0
	if not visible:
		return
	var phase := minf(age / DUREE_POSE, 1.0)
	var mouvement := AssemblyMotion.sample(phase)
	position = repos + entree * (1.0 - mouvement)
	rotation = angle_initial * (1.0 - mouvement)
	scale = Vector2.ONE * lerpf(taille_initiale, 1.0, mouvement)
	modulate.a = minf(phase * 4.0, 1.0)
	if etincelles:
		var contact := DUREE_POSE * AssemblyMotion.IMPACT
		var eclat := clampf((age - contact) / DUREE_ECLAT, -1.0, 1.0)
		if eclat != _eclat:
			_eclat = eclat
			queue_redraw()


func _draw() -> void:
	if _eclat < 0.0 or _eclat >= 1.0:
		return
	var facteur := clampf(get_rect().size.x / 94.0, 1.35, 3.8)
	draw_set_transform(get_rect().get_center(), 0.0, Vector2.ONE * facteur)
	AssemblyMotion.draw_sparks(self, Vector2.ZERO, _eclat, HudCanvas.CYAN, HudCanvas.YELLOW)
