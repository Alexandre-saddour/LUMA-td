extends RefCounted
## Courbe commune aux pièces des tours et des bâtiments, sur une durée normalisée.
const IMPACT := 0.70
const OVERSHOOT := 0.12

static func sample(progress: float) -> float:
	if progress <= IMPACT:
		return (1.0 + OVERSHOOT) * pow(progress / IMPACT, 3.0)
	# Le choc dépasse légèrement la cible avant que la pièce se stabilise.
	var settle := (progress - IMPACT) / (1.0 - IMPACT)
	return 1.0 + OVERSHOOT * pow(1.0 - settle, 2.0)


static func draw_sparks(canvas: CanvasItem, center: Vector2, progress: float, cyan: Color, yellow: Color) -> void:
	if progress < 0.0 or progress >= 1.0:
		return
	for i in 6:
		var direction := Vector2.from_angle(i * TAU / 6.0 + 0.35)
		var p := center + direction * lerpf(9.0, 37.0, progress)
		var ink := cyan if i % 2 else yellow
		ink.a = 1.0 - progress
		canvas.draw_line(p, p + direction * lerpf(10.0, 2.0, progress), ink, 3.0, true)
