extends Sprite2D
## Seule la planète flotte. Les repères du terrain restent fixes sous le pointeur.

@onready var origine := position
var _decalage := Vector2.ZERO

func actualiser(temps: float, delta: float, cible: Vector2) -> void:
	_decalage = _decalage.lerp(cible, minf(delta * 6.0, 1.0))
	position = origine + _decalage + Vector2(0, sin(temps * 0.65) * 4.0)
