extends Node2D
## Animation facultative du décor du jardin.

@export var premier_plan: Node2D
@onready var etoiles := $Scintillement.get_children()
var _flottants: Array = []

func _ready() -> void:
	for decor in [self, premier_plan]:
		for sprite in decor.get_children():
			if sprite is Sprite2D and not sprite.name.begins_with("Rive"):
				_flottants.append([sprite, sprite.position.y])

func actualiser(t: float, dt: float, cible: Vector2) -> void:
	var poids := minf(1, dt * 6.0)
	position = position.lerp(cible * 0.60, poids)
	premier_plan.position = premier_plan.position.lerp(cible * 1.65, poids)
	for i in _flottants.size():
		var paire: Array = _flottants[i]
		paire[0].position.y = paire[1] + sin(t * 0.6 + i * 1.3) * (4 + i % 3)
	for i in etoiles.size():
		etoiles[i].scale = Vector2.ONE * (10.0 + 5.2 * sin(t * 1.2 + i * 3.0)) / 148.0
