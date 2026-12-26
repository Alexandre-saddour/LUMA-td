extends Node2D
## La lumière et les étincelles suivent le portail, y compris sur les cartes en miroir.

const PERIODE := 8.0
const CENTRE := Vector2(186, 152)
const RAYONS := Vector2(57, 103)
const INCLINAISON := 0.137
const POLICE := preload("res://assets/Nunito.ttf")
const Plan := preload("res://scripts/presentation/vfx/plan_atlas.gd")
const Formes := preload("res://scripts/presentation/vfx/formes.gd")

var _surface := ShaderMaterial.new()
var _lueur: Texture2D
var _etoile: Texture2D
var _plan: Plan
var _motif: int
var _phase := 0.0
var _repos := 1.0
var _ouverture: int
var _ouvert := false

func _init(lueur: Texture2D, etoile: Texture2D, ouverture: int) -> void:
	_ouverture = ouverture
	_lueur = lueur
	_etoile = etoile
	# Un thème personnalisé peut fournir sa propre étoile hors de la planche.
	var style := Formes.SOURCES.find(etoile.resource_path)
	if style >= 0:
		_plan = Plan.new(preload("res://assets/particules.png"), Formes.regions)
		_motif = Formes.ETOILE + style
	_surface.shader = preload("res://scripts/presentation/map/portail.gdshader")
	_surface.set_shader_parameter("centre", CENTRE)
	_surface.set_shader_parameter("rayons", RAYONS)
	_surface.set_shader_parameter("inclinaison", INCLINAISON)

func _ready() -> void:
	var porte := get_parent() as Sprite2D
	position = porte.get_rect().position + CENTRE
	porte.material = _surface

func reinitialiser(ouvert: bool) -> void:
	_phase = 0.0
	_repos = 1.0
	_activer(ouvert)
	_eclairer()

func _activer(ouvert: bool) -> void:
	_ouvert = ouvert
	# Les étoiles originales et les disques n'étaient pas préfiltrés à petite taille.
	texture_filter = TEXTURE_FILTER_LINEAR if ouvert and _plan else TEXTURE_FILTER_PARENT_NODE
	# Le numéro de vague reste lisible devant les canons des tours voisines.
	z_index = 0 if ouvert else 1
	_surface.set_shader_parameter("ouvert", ouvert)
	$"../../Halo".visible = ouvert
	queue_redraw()

func actualiser(delta: float, attente: bool, ouvert: bool) -> void:
	if ouvert != _ouvert:
		_activer(ouvert)
	if not ouvert or delta <= 0.0:
		return
	# Le rythme est indépendant de la vitesse de combat. Un menu fige aussi le shader.
	_phase = fposmod(_phase + TAU * delta / PERIODE, TAU)
	_repos = move_toward(_repos, 1.0 if attente else 0.0, delta * 1.6)
	_eclairer()

func _eclairer() -> void:
	_surface.set_shader_parameter("phase", _phase)
	_surface.set_shader_parameter("repos", _repos)
	queue_redraw()

func _orbite(angle: float, rayon: float) -> Vector2:
	var p := Vector2.from_angle(angle) * RAYONS * rayon
	p.x -= p.y * INCLINAISON
	return p

func _halo(p: Vector2, rayon: Vector2, teinte: Color) -> void:
	if _plan:
		_plan.quad(Formes.LUEUR, p, rayon, teinte)
	else:
		draw_texture_rect(_lueur, Rect2(p - rayon, rayon * 2.0), false, teinte)

func _etincelle(p: Vector2, r: float, intensite: float, disque := -1) -> void:
	_halo(p, Vector2.ONE * r * 3.4, Color("ffb64b", 0.55 * intensite))
	if disque < 0:
		var taille := Vector2(1.0, 1.24) * r
		var teinte := Color(1.3, 1.23, 1.42, intensite)
		if _plan:
			_plan.quad(_motif, p, taille, teinte)
		else:
			draw_texture_rect(_etoile, Rect2(p - taille, taille * 2.0), false, teinte)
	elif _plan:
		_plan.quad(disque, p, Vector2.ONE * (r + Formes.MARGE), Color("fffbd1", intensite))
	else:
		draw_circle(p, r, Color("fffbd1", intensite), true, -1, true)

func _draw() -> void:
	if not _ouvert:
		# L’étiquette reste lisible sur une entrée orientée vers la gauche.
		draw_set_transform(Vector2.ZERO, 0, Vector2(-1 if global_transform.x.x < 0 else 1, 1) * 1.22)
		for rayon in [47, 42]:
			var couleur := Color("95deff") if rayon == 47 else Color("09234b")
			draw_line(Vector2(-56, 0), Vector2(56, 0), couleur, 2 * rayon, true)
			for cote in [-1, 1]:
				draw_circle(Vector2(cote * 56, 0), rayon, couleur, true, -1, true)
		draw_string(POLICE, Vector2(-80, 21), "V. %d" % _ouverture, HORIZONTAL_ALIGNMENT_CENTER, 160, 62, Color.WHITE)
		return
	var souffle := 0.5 + 0.5 * sin(_phase * 2.0)
	var force := 0.32 + 0.68 * _repos
	_halo(Vector2(50, 105), Vector2(132, 38), Color("ffb55e", force * (0.32 + 0.19 * souffle)))
	_halo(Vector2(-12, 0), Vector2(160, 201), Color("ff7181", force * (0.10 + 0.07 * souffle)))
	# Deux éclats accompagnent les reflets qui parcourent la monture.
	for i in 2:
		var angle := _phase + i * PI - 0.84
		var p := _orbite(angle, 1.12)
		var eclat := 0.5 + 0.5 * sin(5.0 * _phase + i * PI)
		_etincelle(p, 8.0 + eclat * 9.0, force * (0.75 + eclat * 0.25))
	# Poussière aspirée en spirale, puis quelques braises au-dessus des pierres.
	for i in 11:
		var age := fposmod(_phase / TAU * 2.0 + i / 11.0, 1.0)
		var p := _orbite(i * 2.4 + age * 5.5, 1.0 - age * 0.87)
		_etincelle(p, Formes.RAYONS[i % 3], sin(age * PI) * force, i % 3)
	for i in 17:
		var age := fposmod(_phase / TAU * (2 + i % 3) + i * 0.618, 1.0)
		var x := (64.0 + i % 5 * 12.0) * (-1 if i % 2 else 1) + 16.0 * sin(i + TAU * age)
		var p := Vector2(x, 100 - age * (227 + i % 4 * 32))
		var eclat := sin(age * PI) * (0.72 + 0.28 * cos(15.0 * age + i))
		var etoile := i % 7 == 2 or i % 7 == 5
		var taille: float = (5.0 + 8.0 * eclat) if etoile else Formes.RAYONS[3 + i % 3]
		_etincelle(p, taille, eclat * force, -1 if etoile else 3 + i % 3)
	if _plan:
		_plan.dessiner(self)
