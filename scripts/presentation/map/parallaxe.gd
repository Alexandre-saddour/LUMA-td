extends Node2D
## Animation facultative du décor du jardin.

@export var premier_plan: Node2D
@onready var etoiles := $Scintillement.get_children()
@onready var horizon := get_node_or_null("../Horizon") as Node2D
@onready var reliefs := get_node_or_null("../Reliefs") as Node2D
@onready var ilots := get_node_or_null("../Ilots") as Node2D
var _flottants: Array = []

func _ready() -> void:
	for decor in [self, ilots, premier_plan]:
		if not decor:
			continue
		for sprite in decor.get_children():
			if sprite is Sprite2D and not sprite.name.begins_with("Rive"):
				_flottants.append([sprite, sprite.position.y])

func actualiser(t: float, dt: float, cible: Vector2) -> void:
	var poids := minf(1, dt * 6.0)
	if horizon and reliefs and ilots:
		position = position.lerp(cible * -5.0, poids)
		horizon.position = horizon.position.lerp(cible * -3.2, poids)
		reliefs.position = reliefs.position.lerp(cible * -1.35, poids)
		ilots.position = ilots.position.lerp(cible * 2.3, poids)
		premier_plan.position = premier_plan.position.lerp(cible * 5.2, poids)
	else:
		position = position.lerp(cible * 0.60, poids)
		premier_plan.position = premier_plan.position.lerp(cible * 1.65, poids)
	for i in _flottants.size():
		var paire: Array = _flottants[i]
		paire[0].position.y = paire[1] + sin(t * 0.6 + i * 1.3) * (4 + i % 3)
	for i in etoiles.size():
		var taille := 16.0 + 6.0 * sin(t * 1.2 + i * 3.0) if horizon else 10.0 + 5.2 * sin(t * 1.2 + i * 3.0)
		etoiles[i].scale = Vector2.ONE * taille / 148.0
