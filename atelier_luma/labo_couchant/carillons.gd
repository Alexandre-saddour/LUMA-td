extends "res://atelier_luma/labo_couchant/jardin.gd"
## Les Carillons d’automne. Chaque mobile est suspendu à un point du bois.
var _feuilles: Array[Node2D] = []
var _cloches: Array[Node2D] = []
var _papiers: Array[Node2D] = []
var _inclinaisons := PackedFloat32Array()
var _lueur: Sprite2D


func _ready() -> void:
	var p := _ouvrir_jardin("carillons")
	var decor := _groupe("Details")
	for nom in ["pins", "erable", "lointains"]:
		_calque(decor, nom)
	for cloche in p.cloches:
		_suspendre(decor, cloche)
	for f in p.feuilles:
		var feuille := _motif(decor, f[0], [f[1], f[2]], f[4])
		_feuilles.append(feuille)
		_repos.append(feuille.position)
		_angles.append(deg_to_rad(f[3]))
	_calque(_groupe("Sol"), "parois")
	var relief := _groupe("Terrasses")
	_calque(relief, "plateau")
	_calque(relief, "terrasses")
	_calque(relief, "corniche").z_index = 2
	_calque(decor, "jardins").z_index = 1
	var pagode := _motif(decor, "pagode", p.pagode)
	pagode.z_index = 1
	_lueur = _calque(pagode, "halo")
	_lueur.position.y -= 68.
	_calque(decor, "surplomb").z_index = 2
	_calque(decor, "avant").z_index = 3
	_calque(_groupe("Piste"), "piste")
	_installer_acces(p, .668)
	# Le col est plus éloigné. Appliquer le raccourci à la pierre et à son ombre.
	for i in _supports.size():
		var k := float(p.socles[i][2])
		_supports[i].scale = Vector2.ONE * k
		_ombres[i].scale *= k / .668
	_placer_socles(p.socles.map(_point))


func _placer_socles(positions: Array) -> void:
	super(positions)
	for i in _ombres.size():
		_ombres[i].position = positions[i] + _cadre_ombre.position * (_supports[i].scale.x / .668)


func _suspendre(parent: Node2D, params: Array) -> void:
	var pivot := Node2D.new()
	pivot.position = Vector2(params[1], params[2])
	parent.add_child(pivot)
	_cloches.append(pivot)
	_inclinaisons.append(params[5])
	var longueur := float(params[3])
	var k := float(params[4])
	var fil := _motif(pivot, "fil", [0, 0])
	fil.scale = Vector2(k, longueur / 90.)
	var verre := _motif(pivot, params[0], [0, longueur], k)
	var papier := _motif(verre, "papier", [-2, 73 if params[0] == "ambre" else 67])
	papier.scale = Vector2(params[6], params[7])
	var brise := ShaderMaterial.new()
	brise.shader = preload("papier.gdshader")
	papier.material = brise
	(papier.get_child(0) as Sprite2D).use_parent_material = true
	verre.get_child(0).move_to_front()
	_papiers.append(papier)


func placer(instant: float) -> void:
	secondes = instant
	var brise := sin(instant * 1.92)
	for i in _cloches.size():
		var phase := i * .63
		var souffle := sin(instant * 2.26 + phase) - sin(phase)
		_cloches[i].rotation = _inclinaisons[i] + .041 * brise + .018 * souffle
		_papiers[i].material.set_shader_parameter("vent", .62 * brise + .38 * souffle)
	for i in _feuilles.size():
		var phase := i * 1.9
		var t := instant * (.79 + .088 * i)
		var deplacement := sin(t + phase) - sin(phase)
		var hauteur := cos(t * 1.35 + phase) - cos(phase)
		_feuilles[i].position = _repos[i] + Vector2(deplacement * 13., hauteur * 5.)
		_feuilles[i].rotation = _angles[i] + .28 * hauteur + .15 * brise
	_lueur.modulate.a = .72 + .26 * sin(instant * 2.5)
