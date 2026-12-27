extends "res://atelier_luma/commun/ile.gd"
## Motifs communs aux maquettes animées de la Citadelle.
const DOSSIER := "res://atelier_luma/labo_citadelle/"
const CROIX := preload("calques/chaines/socle.png")
const BASE := .68
var en_pause := false
var secondes := 0.
var _positions := PackedVector2Array()
var _vol: Array[Node2D] = []
var _lampes: Array[Sprite2D] = []


func _ajouter_vol_et_lueurs(decor: Node2D, p: Dictionary) -> void:
	for f in p.vol:
		_vol.append(_motif(decor, "vol", f))
		_positions.append(_point(f))
	for a in p.lampes:
		var pied := _motif(decor, "lueur", a)
		_lampes.append(pied.get_child(0))


func _installer_acces_et_socles(p: Dictionary) -> void:
	var acces := _groupe("Acces")
	_motif(acces, "serre", p.serre)
	_motif(acces, "portail", p.portail)
	_installer_socles_du_plan(p)


func _installer_socles_du_plan(p: Dictionary) -> void:
	_installer_socles(p.socles.map(_point), CROIX, BASE, Rect2(-52, -14, 104, 50))
	for i in _supports.size():
		var k: float = p.socles[i][2]
		_supports[i].scale = Vector2.ONE * k
		_ombres[i].scale *= k / BASE
	_placer_socles(p.socles.map(_point))
	placer(0.)


func _point(p: Array) -> Vector2:
	return Vector2(p[0], p[1])


func _motif(parent: Node2D, nom: String, p: Array) -> Node2D:
	var pivot := Node2D.new()
	pivot.position = _point(p)
	pivot.name = nom.capitalize()
	parent.add_child(pivot, true)
	_calque(pivot, nom)
	if p.size() > 2:
		pivot.scale = Vector2.ONE * float(p[2])
	return pivot


func _placer_socles(positions: Array) -> void:
	super(positions)
	for i in _ombres.size():
		_ombres[i].position = positions[i] + _cadre_ombre.position * (_supports[i].scale.x / BASE)


func placer(instant: float) -> void:
	secondes = instant
	for i in _vol.size():
		var t := instant * (1.1 + i * .29)
		var deplacement := sin(t + i) - sin(float(i))
		_vol[i].position = _positions[i] + Vector2(13. * deplacement, sin(t * 2.63) * 4.3)
		_vol[i].rotation = sin(t * 2.) * .16
		_vol[i].get_child(0).scale.y = .5 + sin(instant * (9.5 + 2. * i)) * .105
	for i in _lampes.size():
		_lampes[i].modulate.a = .61 + .29 * sin(instant * 2.45 + i * 1.83) + .09 * sin(instant * 5.25)


func _process(delta: float) -> void:
	if not en_pause and is_visible_in_tree():
		placer(secondes + delta)
