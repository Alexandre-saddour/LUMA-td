extends Node2D
## Indications sur le sol, sous les personnages.
@export var indication := Color("fff9e8")
var partie: Simulation
var skin: GameSkin
var index := -1
var type := ""
var rang := 0

func actualiser(g: Simulation, choix: int, survol: int, achat: String) -> void:
	partie = g
	index = choix if choix >= 0 else survol
	if achat != "" and survol >= 0:
		index = survol
	type = ""
	rang = 0
	if index >= 0:
		var tour = partie.towers[index]
		if tour != null:
			type = tour.definition.id
			rang = tour.level
		else:
			type = achat
	queue_redraw()

func _draw() -> void:
	if not partie:
		return
	var actif: bool = partie.state == "wave"
	var piste: float = maxf(1, partie.board.route.length - 110)
	var nombre := clampi(roundi(piste / 323.0), 12, 27) if get_parent().zoom_enabled else 12
	for i in (3 if actif else nombre):
		var s: float = i * 39 if actif else fposmod(i * piste / nombre + partie.time * 54, piste)
		var p := partie.board.route.sample(65 + s)
		draw_set_transform(p.origin, p.get_rotation())
		var encre := Color(indication, 0.42 if actif else 0.76)
		draw_polyline(PackedVector2Array([Vector2(-6, -9), Vector2(4, 0), Vector2(-6, 9)]), encre, 5.5, true)
	if index < 0 or type.is_empty():
		return
	var r := partie.tower_radius(type, rang)
	var couleur := skin.towers[type].color
	draw_set_transform(partie.board.slots[index], 0, Vector2(1.0, partie.board.route.y_scale))
	draw_circle(Vector2.ZERO, r, Color(couleur, 0.17))
	var segments := maxi(1, roundi(TAU * r / 25.0))
	var pas := TAU / segments
	for i in segments:
		var debut: float = i * pas + partie.time * 14.0 / r
		draw_arc(Vector2.ZERO, r, debut, debut + pas * 0.56, 4, couleur, 4, true)

