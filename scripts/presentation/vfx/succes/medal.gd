extends RefCounted
## Même illustration dans la collection et pendant le vol. Les trois premiers
## portraits gardent leurs pièces et leurs pivots d'origine.
const FX := preload("sparkle.gd")
const Portraits := preload("portraits.gd")
const INSET := Vector2(16, 0)
const SCENES := {
	"campagne": preload("campaign.gd"),
	"combat": preload("combat.gd"),
	"arsenal": preload("arsenal.gd"),
	"archipel": preload("archipelago.gd"),
	"science": preload("science.gd"),
	"collection": preload("collection.gd"),
}
const TIMING := {"bronze": Vector2(.31, .75), "argent": Vector2(.42, .94), "or": Vector2(.471, .784)}


## Renvoie true si le succès a son illustration dédiée.
static func draw(
	c: HudCanvas, id: String, p: Vector2, r: float, t: float, turn := 1., tilt := 0., reveal := false, dock := 0.
) -> bool:
	if r < 1.:
		return false
	var info: Dictionary = Achievements.CATALOG[id]
	var times: Vector2 = TIMING.get(info.tier, TIMING.bronze)
	var progress := FX.phase(t, times.x, times.y) if reveal else 1.
	var anchor := p + INSET * dock
	var fit := lerpf(1., .89, dock) if reveal else .86
	var scale := Vector2(maxf(.07, absf(turn)), 1.) * r * fit / 48.
	var frame := Transform2D(tilt, scale, 0., anchor)
	if Portraits.draw(c, id, frame, t, progress):
		return true
	var scene: GDScript = SCENES.get(info.category)
	if scene and scene.new(c, frame, t, progress).paint(id):
		c.local_draw_transform(Vector2.ZERO)
		return true
	# Un nouveau succès peut être publié avant de recevoir son illustration.
	AchievementBadge.draw_medallion(c, anchor, r, info.category, info.tier, true)
	return false

