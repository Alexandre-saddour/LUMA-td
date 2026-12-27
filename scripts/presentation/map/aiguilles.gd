@tool
extends Node2D
## Les aiguilles d’or. Les mouvements suivent le temps du plateau et restent
## indépendants de la simulation. Les trois portails mettent le vent en éveil.
const HORIZON := preload("res://assets/atlas/desert/aiguilles/horizon.png")
const DESERT := "res://assets/atlas/desert/ile.png"
const SOLEIL := Vector2(960, 211)
const SABLE := Color("fff6a0")
const LUEURS := [Vector2(388, 114), Vector2(1597, 119), Vector2(231, 642), Vector2(273, 169),
		Vector2(1630, 131), Vector2(1712, 568)]

## Axe, départ vertical, poussière au pied et largeur du voile de sable.
@export_storage var chute: Vector4

@onready var _ile := get_node_or_null("../Ile") as Sprite2D
@onready var _chemin := get_node_or_null("../../Chemin") as Path2D
@onready var _tete := $Tete as Sprite2D
@onready var _huppe := $Huppe as Sprite2D
@onready var _yeux := $Yeux as Sprite2D
@onready var _paupieres := $Paupieres as Sprite2D
@onready var _joyau := $Joyau as Sprite2D
@onready var _aile := $Aile as Sprite2D
@onready var _corps := $Corps as Sprite2D
@onready var _queue := $Queue as Sprite2D
@onready var _repos := _tete.position
@onready var _attache := _huppe.position - _repos
var _rocs: Array[Sprite2D] = []
var _hauteurs := PackedFloat32Array()
var _partie: Simulation
var _temps := 0.0
var _vent := 0.0
var _etoile := PackedVector2Array([
	Vector2.UP, Vector2(0.13, -0.15), Vector2(0.68, 0), Vector2(0.13, 0.15),
	Vector2.DOWN, Vector2(-0.13, 0.15), Vector2(-0.68, 0), Vector2(-0.13, -0.15)
])


func _ready() -> void:
	for enfant in get_children():
		if enfant is Sprite2D and enfant.name.begins_with("Roc"):
			_rocs.append(enfant)
			_hauteurs.append(enfant.position.y)
	if _chemin and _ile:
		_chemin.geometrie_changee.connect(_suivre)
		_suivre()
	_animer()


func _suivre() -> void:
	var relief: Resource = _chemin.relief_precalcule
	visible = _chemin.relief_actif and relief != null and relief.valable(_chemin)
	_ile.texture = HORIZON if visible else load(DESERT)
	_ile.get_node("CielOuest").visible = visible
	_ile.get_node("CielEst").visible = visible


func installer(partie: Simulation) -> void:
	_partie = partie
	_temps = 0.0
	_vent = float(partie.open_portals == 3)
	_animer()


func actualiser(_instant: float, delta: float, _cible: Vector2) -> void:
	if delta <= 0.0 or not is_visible_in_tree():
		return
	_temps += delta
	var cible := _partie != null and _partie.open_portals == 3
	_vent = move_toward(_vent, float(cible), delta * 0.86)
	_animer()


func _animer() -> void:
	var souffle := sin(2.2 * _temps)
	var brise := sin(1.7 * _temps + 0.41 * souffle)
	var forte := smoothstep(0.0, 1.0, _vent)
	_joyau.modulate.a = forte * (0.91 + 0.09 * souffle)
	for i in _rocs.size():
		var amplitude := 4.0 + 1.4 * (i % 3) + forte * 2.4
		_rocs[i].position.y = _hauteurs[i] + amplitude * sin(_temps * (1.3 + i * 0.06) + i * 2.3)
	# Le regard, la huppe et la tête restent solidaires lorsque l'oiseau
	# se redresse. Les serres gardent leur point d'appui sur le rocher.
	var phase := fposmod(_temps, 5.3)
	var regard := 1.0 - smoothstep(4.99, 5.12, phase) + smoothstep(5.15, 5.30, phase)
	_corps.scale.y = 0.5 + 0.009 * souffle
	_tete.position = _repos + Vector2(0.8 * brise, -1.6 * souffle - 2.3 * forte)
	_tete.rotation = 0.035 * sin(1.48 * _temps) - 0.088 * forte
	_yeux.transform = _tete.transform
	_yeux.scale.y = maxf(regard, 0.31) * 0.5
	_yeux.visible = regard > 0.35
	_paupieres.transform = _tete.transform
	_paupieres.visible = not _yeux.visible
	_huppe.position = _tete.position + _attache.rotated(_tete.rotation)
	_huppe.rotation = _tete.rotation + 0.043 * brise + 0.23 * forte
	_aile.rotation = 0.04 * souffle - 0.016 * brise
	_queue.rotation = 0.04 * sin(1.77 * _temps - 0.52) + 0.014 * brise
	queue_redraw()


func _sable() -> void:
	var rayon := chute.w * 0.5
	var pied := Vector2(chute.x, chute.z)
	for i in 30:
		var u := fposmod(_temps * (0.65 + 0.082 * sin(i)) + 0.618 * i, 1.0)
		var vitesse := u * u
		var x := chute.x + rayon * sin(4.43 * i) * (0.86 + vitesse * 0.28)
		var p := Vector2(x, lerpf(chute.y - 17.0, chute.z, vitesse))
		var teinte := Color(SABLE, sin(PI * u) * 0.9)
		if i % 3 == 0:
			draw_line(p, p + Vector2.DOWN * (4.0 + vitesse * 21), teinte, 1.9, true)
		else:
			draw_circle(p, 0.9 + 1.2 * u, teinte, true, -1.0, true)
	for i in 15:
		var u := fposmod(_temps * 0.69 + i * 0.39, 1.0)
		var ecart := Vector2((rayon + 52 * u) * cos(4.7 * i), -u * (94 + 33 * sin(i)))
		draw_circle(pied + ecart, 1.0 + u * 1.6, Color(SABLE, sin(PI * u)), true, -1.0, true)


func _draw() -> void:
	if not is_node_ready():
		return
	_sable()
	for i in LUEURS.size():
		var intensite := pow(maxf(0.0, cos(1.51 * _temps + 2.37 * i)), 16)
		if intensite > 0.025:
			draw_set_transform(LUEURS[i], 0.12 * sin(_temps), Vector2.ONE * (10 + i) * intensite)
			draw_colored_polygon(_etoile, Color.WHITE)
	if _vent > 0.0:
		# La couronne du soleil tourne très lentement à l'ouverture du losange.
		for i in 18:
			var angle := TAU * i / 18 + 0.095 * _temps
			var rayon := 70 + 18 * _vent
			var p := SOLEIL + Vector2.from_angle(angle) * rayon
			var taille := (5.0 + 2.8 * cos(_temps * 2.0 + i * 2.1)) * _vent
			draw_set_transform(p, angle + PI * 0.5, Vector2.ONE * taille)
			draw_colored_polygon(_etoile, Color("fffce7", _vent))
