extends Node2D
## Indications sur le sol, sous les personnages.
@export var indication := Color("fff9e8")
## Montre dans quel ordre les créatures traversent les croisements.
@export var guider_avant_depart := false
## Le guidage tactique reste indépendant de la matière de la piste.
@export var surligner_passages := false
const FLECHE := [Vector2(-6, -9), Vector2(4, 0), Vector2(-6, 9)]
const CHEVRON := [Vector2(-8, -12), Vector2(6, 0), Vector2(-8, 12)]
var _fleche := PackedVector2Array(FLECHE)
var _chevron := PackedVector2Array(CHEVRON)
var _ouverts := 0
var _en_vague := false
var _couleur := Color.WHITE
@onready var _pointilles := preload("anneau_portee.gd").new()
@onready var _traces := Node2D.new()
var partie: Simulation
var skin: GameSkin
var index := -1
var type := ""
var rang := 0
var _rayon := 0.0
var _guide := -1.0
var _passages: Array[PackedVector2Array] = []

func _ready() -> void:
	_pointilles.name = "Pointilles"
	_pointilles.hide()
	add_child(_pointilles)
	_traces.name = "Passages"
	_traces.draw.connect(_dessiner_passages)
	add_child(_traces)

func actualiser(g: Simulation, choix: int, survol: int, achat: String) -> void:
	var precedent := index
	var nouvelle_carte := partie != g
	partie = g
	index = choix if choix >= 0 else survol
	if achat != "" and survol >= 0:
		index = survol
	type = ""
	rang = 0
	if index >= 0:
		var tour := partie.towers[index]
		var ruine := partie.broken_tower(index)
		if tour:
			type = tour.definition.id
			rang = tour.level
		elif ruine:
			type = ruine.id
		elif achat:
			type = achat
		elif choix >= 0 and surligner_passages and g.level.tower("luciole"):
			# Sur un + sélectionné seul, prendre la tour disponible dès le départ.
			type = "luciole"
	var rayon := 0.0
	if type:
		var tour := partie.towers[index]
		rayon = tour.radius if tour else partie.tower_radius(type, rang)
	var distance := -1.0
	if guider_avant_depart and g.wave == 0 and rayon <= 0.0:
		distance = g.time * 390.0
	var ouverts := g.open_portals
	var changement := _ouverts != ouverts and g.board.exclusive_portal >= 0
	var en_vague := g.state == "wave"
	if _guide != distance or _ouverts != ouverts or _en_vague != en_vague or (not surligner_passages and not en_vague):
		_ouverts = ouverts
		_en_vague = en_vague
		_guide = distance
		queue_redraw()
	var couleur := skin.towers[type].color if type else Color.WHITE
	if nouvelle_carte or changement or precedent != index or rayon != _rayon or couleur != _couleur:
		_couleur = couleur
		_rayon = rayon
		_passages.clear()
		if (surligner_passages or is_inf(_rayon)) and _rayon > 0.0:
			for route in (partie.open_routes if partie.board.exclusive_portal >= 0 else partie.board.routes):
				_reperer_passages(route, partie.board.slots[index])
		_traces.queue_redraw()
		_pointilles.visible = _rayon > 0.0 and is_finite(_rayon)
		if _pointilles.visible:
			_pointilles.configurer(_rayon, Color.WHITE if surligner_passages else couleur)
		queue_redraw()
	if _pointilles.visible:
		var pose := Transform2D(partie.time * 14.0 / _rayon, Vector2.ZERO)
		pose = pose.scaled(Vector2(1.0, partie.board.route.y_scale))
		pose.origin = partie.board.slots[index]
		_pointilles.transform = pose

func _reperer_passages(route: GroundPath, centre: Vector2) -> void:
	# La trajectoire et la distance sont celles du combat, bonus d’usine compris.
	var troncon := PackedVector2Array()
	for distance in range(0, ceili(route.length) + 4, 4):
		var point := route.sample(minf(distance, route.length)).origin
		if route.distance(centre, point) <= _rayon:
			troncon.append(point)
		elif not troncon.is_empty():
			if troncon.size() > 1:
				_passages.append(troncon)
			troncon = PackedVector2Array()
	if troncon.size() > 1:
		_passages.append(troncon)

func _fleches(route: GroundPath) -> void:
	var actif := _en_vague
	var piste: float = maxf(1, route.length - 110)
	var nombre := clampi(roundi(piste / 323.0), 12, 27) if get_parent().zoom_enabled else 12
	for i in (3 if actif else nombre):
		var s: float = i * 39 if actif else fposmod(i * piste / nombre + partie.time * 54, piste)
		var p := route.sample(65 + s)
		draw_set_transform(p.origin, p.get_rotation())
		var encre := Color(indication, 0.42 if actif else 0.76)
		draw_polyline(_fleche, encre, 5.5, true)

func _guider(route: GroundPath) -> void:
	var guide := fposmod(_guide, route.length + 144.0)
	for i in 3:
		var s := guide - i * 36.0
		var opacite := smoothstep(0, 80, minf(s, route.length - s)) * (1.0 - i * 0.25)
		if opacite <= 0.0:
			continue
		var pose := route.sample(s)
		draw_set_transform(pose.origin, pose.get_rotation())
		draw_polyline(_chevron, Color("15396b", opacite), 13.0, true)
		draw_polyline(_chevron, Color("fff190", opacite), 7.0, true)

func _draw() -> void:
	if not partie:
		return
	for i in _ouverts:
		if _guide >= 0.0:
			_guider(partie.board.routes[partie.first_portal + i])
		elif not surligner_passages:
			_fleches(partie.board.routes[partie.first_portal + i])
	if _pointilles.visible:
		draw_set_transform(partie.board.slots[index], 0, Vector2(1.0, partie.board.route.y_scale))
		draw_circle(Vector2.ZERO, _rayon, Color("0b75d142") if surligner_passages else Color(_couleur, 0.17))

func _dessiner_passages() -> void:
	for troncon in _passages:
		_traces.draw_polyline(troncon, Color("061f5899"), 16.0, true)
		_traces.draw_polyline(troncon, Color("ffed70"), 9.0, true)
