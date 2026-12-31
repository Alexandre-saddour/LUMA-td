extends Node2D
## Les trois courbes restent en place. Au repos, seuls les sprites de
## l'état courant sont dessinés, y compris après la reprise d'une partie.

## Les portails, la caméra, les particules et les shaders partagent les
## repères de la chorégraphie originale. Le carillon suit la durée réelle.
const FIN_CHOREGRAPHIE := 5.85
const DUREE := 11.7
const TEMPO := FIN_CHOREGRAPHIE / DUREE
const PISTES := [
	preload("res://assets/atlas/nacre/couronne/piste_vagues.png"),
	preload("res://assets/atlas/nacre/couronne/piste_boss.png")]
const SOCLES := [
	preload("res://assets/atlas/nacre/couronne/socles_vagues.png"),
	preload("res://assets/atlas/nacre/couronne/socles_boss.png")]
const SERRES := [
	preload("res://assets/atlas/nacre/couronne/serre_vagues.png"),
	preload("res://assets/atlas/nacre/couronne/serre_boss.png")]
const PORTES := [
	[preload("res://assets/atlas/nacre/couronne/portail_A_vagues.png"),
		preload("res://assets/atlas/nacre/couronne/portail_A_boss.png")],
	[preload("res://assets/atlas/nacre/couronne/portail_B_vagues.png"),
		preload("res://assets/atlas/nacre/couronne/portail_B_boss.png")],
	[preload("res://assets/atlas/nacre/couronne/portail_Boss_vagues.png"),
		preload("res://assets/atlas/nacre/couronne/portail_Boss_boss.png")]]
@onready var _portes: Array[Sprite2D] = [
	$"../Acces/Entree/Portail_01", $"../Acces/Entree2/Portail_02", $"../Acces/Entree3/Portail_03"]
@onready var _chemin := $"../Chemin"
@onready var _eclats := preload("res://scripts/presentation/vfx/couronne.gd").new()
var _iris: Array[ShaderMaterial] = []
var _piste := ShaderMaterial.new()
var _onde := ShaderMaterial.new()
var _partie: Simulation
var _carillon := AudioStreamPlayer.new()
var temps := 0.0
var royal := false
var en_cours := false


func _ready() -> void:
	hide()
	_carillon.stream = preload("res://assets/audio/combat/couronne.mp3")
	add_child(_carillon)
	_piste.shader = preload("couronne_piste.gdshader")
	_piste.set_shader_parameter("royale", PISTES[1])
	_piste.set_shader_parameter("flux", preload("res://assets/atlas/nacre/couronne/flux.png"))
	for i in _portes.size():
		var iris := ShaderMaterial.new()
		iris.shader = preload("couronne_iris.gdshader")
		iris.set_shader_parameter("finale", PORTES[i][1])
		iris.set_shader_parameter("royal", i == 2)
		_iris.append(iris)
	_onde.shader = preload("couronne_onde.gdshader")
	_onde.set_shader_parameter("explosion", _eclats.EXPLOSION)
	var ecran := Sprite2D.new()
	ecran.texture = $"../Decor/Ile".texture
	ecran.centered = false
	ecran.offset = $"../Decor/Ile".offset
	ecran.material = _onde
	add_child(ecran)
	add_child(_eclats)
	_eclats.preparer(_chemin.courbes(), $"../Effets".lueur)


func son(volume: float, muet: bool) -> void:
	_carillon.volume_db = -80.0 if muet else preload("res://scripts/presentation/audio.gd").level_to_db(volume)


func lier(partie: Simulation) -> void:
	if _partie:
		_partie.events.cleared.disconnect(_vague_terminee)
	_partie = partie
	_poser(partie.first_portal == 2)
	partie.events.cleared.connect(_vague_terminee)


func _vague_terminee(_numero: int, _prime: int) -> void:
	if _partie.first_portal == 2:
		jouer()


func _contacts(etat: int) -> void:
	$"../Acces/Sortie/Serre_01".texture = SERRES[etat]
	for socle in $"../Socles".get_children():
		socle.get_node("Support").texture = SOCLES[etat]


func _poser(boss: bool) -> void:
	_carillon.stop()
	royal = boss
	en_cours = false
	temps = FIN_CHOREGRAPHIE if boss else 0.0
	hide()
	var etat := int(boss)
	_chemin.material = null
	_chemin.illustration = PISTES[etat]
	_contacts(etat)
	for i in _portes.size():
		_portes[i].material = null
		_portes[i].texture = PORTES[i][etat]


func jouer() -> void:
	_poser(false)
	en_cours = true
	_chemin.material = _piste
	for i in _portes.size():
		_portes[i].material = _iris[i]
	_animer()
	show()
	_carillon.stream_paused = false
	_carillon.play()


func actualiser(_t: float, delta: float, _cible: Vector2) -> void:
	if not en_cours:
		return
	_carillon.stream_paused = delta <= 0.0
	if delta <= 0.0:
		return
	var avant := temps
	temps += minf(delta, 0.1) * TEMPO
	if avant < 1.4 and temps >= 1.4:
		_contacts(1)
	if temps >= FIN_CHOREGRAPHIE or is_equal_approx(temps, FIN_CHOREGRAPHIE):
		_poser(true)
	else:
		_animer()


func _animer() -> void:
	var nuit := smoothstep(0.0, 0.75, temps) * (1.0 - smoothstep(4.72, 5.76, temps))
	var retrait := lerpf(1.09, -0.09, _glisse(0.01, 1.43))
	var avance := lerpf(-0.06, 1.12, _glisse(2.84, 5.33))
	_piste.set_shader_parameter("retrait", retrait)
	_piste.set_shader_parameter("avance", avance)
	for i in 2:
		_iris[i].set_shader_parameter("phase", smoothstep(1.12, 1.55, temps))
	_iris[2].set_shader_parameter("phase", smoothstep(2.51, 3.17, temps))
	_onde.set_shader_parameter("temps", temps)
	_onde.set_shader_parameter("intensite", nuit)
	var secousse := _tremblement()
	_onde.set_shader_parameter("secousse", secousse)
	_eclats.position = secousse
	_eclats.dessiner(temps, retrait, avance, nuit)


func _tremblement() -> Vector2:
	# Les secousses accompagnent le vol des comètes jusqu'au départ de l'onde.
	var force := smoothstep(0.0, 0.09, temps) * smoothstep(0.0, 0.03, _eclats.EXPLOSION - temps)
	if force == 0.0:
		return Vector2.ZERO
	var phase := TAU * temps
	return force * Vector2(
		1.3 * sin(11.4 * phase) + 0.55 * sin(16.9 * phase),
		1.7 * sin(13.7 * phase + 0.8) + 0.65 * sin(19.1 * phase))


func _glisse(debut: float, fin: float) -> float:
	var t := clampf(inverse_lerp(debut, fin, temps), 0.0, 1.0)
	return lerpf(t, smoothstep(0.0, 1.0, t), 0.42)
