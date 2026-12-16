extends Node2D
## Chaque luciotte décrit une boucle autour de sa position dans la clairière.

var _origines := PackedVector2Array()

func _ready() -> void:
	for insecte in get_children():
		_origines.append(insecte.position)

func actualiser(temps: float, delta: float, cible: Vector2) -> void:
	position = position.lerp(cible, minf(delta * 6.0, 1.0))
	for i in _origines.size():
		var insecte := get_child(i) as Sprite2D
		var phase := temps * (0.73 + 0.06 * i) + 2.4 * i
		insecte.position = _origines[i] + Vector2(17 * sin(phase), 9 * sin(2 * phase))
		insecte.rotation = 0.17 * cos(phase)
		insecte.modulate.a = 0.82 + 0.18 * cos(phase * 2.5)
