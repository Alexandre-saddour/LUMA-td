extends RefCounted
## Les trois mises en scène respectent la même réservation du HUD et le même
## instant d'ouverture. Le choix reste fixe entre le déblocage et la relecture.
const Banner := preload("banner.gd")
enum Style { AURORA, PRISM, WHALES }
const ACTIVE := Style.AURORA
const SHOWS := [preload("aurora.gd"), preload("prism.gd"), preload("whales.gd")]


static func draw(
	c: HudCanvas, id: String, t: float, age: float, remaining: float, count: String, replay: bool, style := ACTIVE
) -> void:
	var show: GDScript = SHOWS[style]
	show.reveal(c, t)
	Banner.draw(c, Achievements.CATALOG[id], age, remaining, count, replay)
	show.deliver(c, id, t)

