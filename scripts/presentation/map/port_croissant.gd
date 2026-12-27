@tool
extends Node2D
## Le ciel réagit à la présence du Roi Pom. Aucune attente ni action
## supplémentaire n'est introduite dans la simulation.
const HORIZON := preload("res://assets/atlas/nacre/croissant/horizon.png")
const AURORE := preload("res://scripts/presentation/map/aurore_royale.gdshader")
const REFLETS := [
	Vector3(765, 834, 17), Vector3(967, 846, 19), Vector3(995, 892, 26),
	Vector3(1050, 871, 16), Vector3(1222, 851, 27), Vector3(1311, 889, 16),
	Vector3(1691, 711, 17), Vector3(1608, 794, 10), Vector3(375, 482, 7),
	Vector3(367, 498, 6), Vector3(751, 424, 10),
	Vector3(720, 536, 12), Vector3(795, 553, 13), Vector3(823, 635, 17),
	Vector3(867, 691, 15), Vector3(1114, 420, 10), Vector3(1148, 382, 12)
]

## Les deux sources et la chute du port partagent les repères du dessin.
## Chaque entrée donne le centre, le haut, le pied et la largeur du rideau.
@export_storage var cascades: PackedVector4Array
## Chutes entre les deux coquilles et le lac inférieur.
@export_storage var deversoirs: PackedVector4Array
@onready var _pierres: Array[Sprite2D] = [$Pierre, $Gauche, $Droite]
@onready var _perles: Array[Node] = find_children("Perles_*", "Sprite2D", false)
@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _tete := $Visiere as Sprite2D
@onready var _plume := $Plumet as Sprite2D
@onready var _cor := $Trompette as Sprite2D
@onready var _bras := $Manche as Sprite2D
var _sommets := PackedVector2Array()
var _partie: Simulation
var _ciel := ShaderMaterial.new()
var _joyaux := ShaderMaterial.new()
var _temps := 0.0
var _salve := 0.0
var _ouverts := 1
var _regne := 0.0
var _etoile := PackedVector2Array([
	Vector2.UP, Vector2(0.19, -0.21), Vector2(0.76, 0), Vector2(0.19, 0.21),
	Vector2.DOWN, Vector2(-0.19, 0.21), Vector2(-0.76, 0), Vector2(-0.19, -0.21)
])


func _ready() -> void:
	_ciel.shader = AURORE
	_joyaux.shader = AURORE
	_joyaux.set_shader_parameter("facettes", true)
	for pierre in _pierres:
		_sommets.append(pierre.position)
		pierre.material = _joyaux
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()
	_animer()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = HORIZON if visible else load(ExtendedSky.NACRE)
	_ile.material = _ciel if visible else null
	_ile.get_node("CielEst").visible = visible
	_ile.get_node("CielOuest").visible = visible


func installer(partie: Simulation) -> void:
	_partie = partie
	_ouverts = partie.open_portals
	_regne = float(_roi_present())
	_salve = 0.0
	_temps = 0.0
	_animer()


func _roi_present() -> bool:
	# La garde peut précéder le roi ou continuer après sa défaite.
	# La liste restaurée fait foi aussi lors d'un chargement en pleine vague.
	if not _partie or not _partie.current_wave or not _partie.current_wave.boss:
		return false
	for mob in _partie.mobs:
		if mob.hp > 0 and mob.species.id == "roi":
			return true
	return false


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if not is_visible_in_tree():
		return
	var ouverts := _partie.open_portals if _partie else 1
	if delta <= 0.0 and ouverts == _ouverts:
		return
	_ouverts = ouverts
	_temps += delta
	_regne = move_toward(_regne, float(_roi_present()), delta * 0.81)
	_animer(delta)


func _animer(delta: float = 0.0) -> void:
	var force := smoothstep(0.0, 1.0, _regne)
	_ciel.set_shader_parameter("regne", force)
	_joyaux.set_shader_parameter("regne", force)
	for i in _pierres.size():
		var active := i < _ouverts
		var point: Vector2 = _sommets[i]
		var hauteur := 2.4 + 2.8 * force if i == 0 else 1.9
		_pierres[i].position = point + Vector2.UP * hauteur * sin(2.4 * _temps + i) if active else point
		_pierres[i].self_modulate = Color.WHITE if active else Color("69507e")
	# Les fils se balancent depuis la branche. Les plus longs ont une
	# période plus lente, tous suivent la même brise et la pause du jeu.
	for i in _perles.size():
		var fil := _perles[i] as Sprite2D
		var longueur := fil.region_rect.size.y * fil.scale.y
		var phase := _temps * sqrt(560.0 / longueur) - i * 0.53
		fil.rotation = 0.045 * sin(phase) + 0.018 * sin(_temps * 1.26)
	_heraut(force, delta)
	queue_redraw()


func _heraut(force: float, delta: float) -> void:
	var t := fposmod(_temps, 7.6)
	var appel := smoothstep(1.0, 1.68, t) - smoothstep(3.43, 4.12, t)
	if _partie and _partie.current_wave and _partie.current_wave.boss:
		# Interrompre les répétitions pendant le défilé de la garde.
		appel = move_toward(_salve, 0.0, 2.0 * delta)
	_salve = maxf(appel, force)
	_tete.rotation = lerpf(0.1, -0.15, _salve) + 0.034 * sin(2.95 * _temps)
	# Les pivots du casque et de l'instrument sont en pixels de dessin.
	_plume.position = _tete.position + Vector2(-4, -56).rotated(_tete.rotation)
	_plume.rotation = _tete.rotation + 0.12 * sin(3.9 * _temps)
	_cor.position = _tete.position + Vector2(26, -17).rotated(_tete.rotation)
	_cor.rotation = lerpf(0.47, -0.31, _salve) + 0.028 * sin(5.5 * _temps)
	var gant := _cor.position + Vector2(35, 5).rotated(_cor.rotation)
	var manche := gant - _bras.position
	_bras.rotation = manche.angle()
	_bras.scale.x = manche.length() / 64.0


func _eclat(centre: Vector2, taille: float, teinte: Color) -> void:
	if taille < 0.15:
		return
	draw_set_transform(centre, 0.0, Vector2.ONE * taille)
	draw_colored_polygon(_etoile, teinte)
	draw_set_transform(Vector2.ZERO)


func _fanfares() -> void:
	if _salve < 0.8:
		return
	var pavillon := _cor.position + Vector2(91, 0).rotated(_cor.rotation)
	for i in 4:
		var u := fposmod(_temps * 1.54 + i / 4.0, 1.0)
		var point := pavillon + Vector2(12 + u * 44, -u * (31 + i * 7))
		var eclat := sin(PI * u) * smoothstep(0.8, 1.0, _salve)
		_eclat(point, 7.3 * eclat, Color("fff094", eclat))


func _cascade(chute: Vector4) -> void:
	var pied := Vector2(chute.x, chute.z)
	for i in 5:
		var u := fposmod(_temps * (1.25 + 0.18 * (i % 3)) + i * 0.38, 1.0)
		var x := chute.x + (i - 2) * chute.w * 0.17
		var point := Vector2(x, lerpf(chute.y + 6.0, chute.z - 10.0, u * u))
		draw_line(point, point + Vector2.DOWN * (4 + 8 * u), Color("efffff", 0.83 * sin(PI * u)), 2.4, true)
	for i in 7:
		var u := fposmod(_temps * 1.7 + i * 0.39, 1.0)
		var cote := 1.0 if i % 2 else -1.0
		var arc := Vector2(cote * (0.25 + 0.41 * u), -sin(u * PI) * (0.23 + i * 0.015))
		draw_circle(pied + arc * chute.w, (1.2 + i * 0.34) * sin(PI * u), Color("ecffff"), true, -1.0, true)


func _port() -> void:
	for chute in cascades:
		_cascade(chute)
	for chute in deversoirs:
		_cascade(chute)
	for i in REFLETS.size():
		var p: Vector3 = REFLETS[i]
		var phase := _temps * 1.47 + i * 2.31
		var centre := Vector2(p.x + sin(phase) * 5.0, p.y)
		var rayon := Vector2(p.z * (0.66 + 0.26 * cos(phase)), 0)
		draw_line(centre - rayon, centre + rayon, Color("b0fff9", 0.64 + 0.24 * sin(phase)), 3.2, true)


func _draw() -> void:
	if not is_node_ready():
		return
	_port()
	_fanfares()
	for i in 16:
		var u := fposmod(_temps * 0.26 + 0.39 * i, 1.0)
		var x := _sommets[0].x + (1 if i % 2 else -1) * (152 + 12 * i + 35 * u)
		var y := 216 - u * (105 + 7 * (i % 4))
		_eclat(Vector2(x, y), (2.7 + 7.1 * _regne) * sin(PI * u), Color("fff0a5", (0.4 + 0.6 * _regne) * sin(PI * u)))
	for i in _ouverts:
		var rayon := 1.0 + 0.12 * sin(_temps * 2.6 + i)
		var point := _pierres[i].position
		var teinte := Color("71fffe").lerp(Color("ff682e"), _regne)
		for j in 4:
			draw_circle(point, (37 - j * 6) * rayon * _pierres[i].scale.x * 4.2, Color(teinte, 0.13), true, -1.0, true)
	if _regne > 0.0:
		# Des rayons d'or apparaissent derrière le croissant pendant le siège.
		var centre := Vector2(_sommets[0].x, 200)
		for i in 23:
			# L'ellipse reste sous le compteur de vagues, même en 21/9.
			var axe := Vector2.UP.rotated((i - 11) * 0.125)
			var rayon := axe * Vector2(159.0, 63.0) * (1.0 + 0.055 * sin(_temps * 2.5 + i))
			draw_line(centre + rayon * 0.67, centre + rayon * 0.93, Color("ffe189", 0.63 * _regne), 2.6, true)
			_eclat(centre + rayon, _regne * (5 if i % 2 else 3), Color("fff7a4"))
