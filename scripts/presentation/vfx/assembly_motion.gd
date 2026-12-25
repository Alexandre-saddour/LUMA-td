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
