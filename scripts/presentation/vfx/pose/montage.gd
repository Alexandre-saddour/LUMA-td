extends Node2D
## Décor transitoire de la pose. On déplace les sprites du combat dans le
## repère de la tour pour garder les miroirs et l'ordre du dessin d'origine.
const COURBE := preload("res://scripts/presentation/vfx/assembly_motion.gd")
const PLAN := preload("res://scripts/presentation/vfx/pose/plan.gdshader")
const DEMARRAGE := preload("res://scripts/presentation/vfx/pose/demarrage.gd")
const OR := Color("ffdb39")
const CYAN := Color("4df6ff")
const Piece := preload("res://scripts/presentation/vfx/pose/piece.gd")
const Famille := preload("res://scripts/presentation/vfx/pose/famille.gd")
const REFLET := preload("res://scripts/presentation/vfx/pose/reflet.gdshader")
# Seules les familles avec une chorégraphie dédiée sont enregistrées ici.
const COLLECTIONS := {
	"A": preload("res://scripts/presentation/vfx/pose/veilleurs.gd"),
	"E": preload("res://scripts/presentation/vfx/pose/tisseurs.gd"),
	"I": preload("res://scripts/presentation/vfx/pose/plis.gd"),
	"C": preload("res://scripts/presentation/vfx/pose/jardin.gd"),
	"J": preload("res://scripts/presentation/vfx/pose/ilots.gd"),
	"H": preload("res://scripts/presentation/vfx/pose/fanfare.gd")
}
var _scene: Famille
var _verrou := .49
var _fin := .90
var temps := 0.
var _id: String
var _style: TowerSkin
var _rig: TowerSkin.Rig
var _pieces: Array[Piece] = []
var _vue := 0
var _source := Vector2.ZERO
var _plan := Node2D.new()
var _matiere := ShaderMaterial.new()
var _tir := false


func _init(id: String, style: TowerSkin, rig: TowerSkin.Rig) -> void:
	name = "Montage"
	_id = id
	_style = style
	_rig = rig
	var famille := style.code.rstrip("0123456789")
	if famille in COLLECTIONS:
		_scene = COLLECTIONS[famille].new()
		_verrou = .59
		_fin = .99
		_matiere.shader = REFLET
		_matiere.set_shader_parameter("teinte", _scene.teinte)
		_matiere.set_shader_parameter("axe", _scene.axe)
	else:
		_matiere.shader = PLAN
		_matiere.set_shader_parameter("teinte", style.color)
	_plan.material = _matiere
	_plan.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_plan.show_behind_parent = true
	_plan.draw.connect(_dessiner_plan)
	add_child(_plan)


func orienter(sprites: Dictionary, vue: int) -> void:
	_vue = vue
	_source = (_style.origins[vue] - TowerSkin.FOOT) * _style.base_rect(0).size / TowerSkin.CELL
	var miroir := -1. if _rig.mirrors[vue] else 1.
	# Une nouvelle cible peut retourner le canon en plein vol. Le décor
	# conserve le sens initial pour ne pas retourner la vague ou l'éventail.
	if _scene and _pieces.is_empty():
		_scene.sens = miroir
	_pieces.clear()
	for image: AtlasTexture in _rig.poses[vue]:
		if image.resource_name == "emission":
			continue
		var p := Piece.new()
		p.sprite = sprites[image.resource_name]
		p.installer(image, miroir, _id)
		_pieces.append(p)
	_plan.queue_redraw()


func _dessiner_plan() -> void:
	var cadre := _style.base_rect(0)
	if _rig.mirrors[_vue]:
		cadre.size.x *= -1.
	for p in _pieces:
		if not (_tir and p.couche == "mobile"):
			_plan.draw_texture_rect(p.sprite.texture, cadre, false)


func retablir() -> void:
	if temps >= _verrou:
		return
	for p in _pieces:
		p.sprite.transform = p.repos
		p.sprite.modulate.a = 1.


func avancer(delta: float, tir: bool) -> bool:
	# Si une cible est déjà à portée, le canon tire à sa position exacte
	# pendant que le châssis finit de se monter à vitesse accélérée.
	if tir and not _tir:
		_tir = true
		temps = maxf(temps, .105)
		_matiere.set_shader_parameter("combat", true)
		_plan.queue_redraw()
	temps += delta * (2.1 if _tir and temps < _verrou else 1.)
	if temps >= _fin:
		return true
	if temps < _verrou:
		for p in _pieces:
			if _tir and p.couche == "mobile":
				continue
			if _scene:
				_scene.poser(p, temps)
			else:
				p.poser(temps)
	_plan.visible = (temps > .46 and temps < .81) if _scene else temps < .68
	_matiere.set_shader_parameter("temps", temps)
	queue_redraw()
	return false


func _draw() -> void:
	if _scene:
		if not _tir:
			_scene.dessus(self, temps)
			draw_set_transform(Vector2.ZERO)
	elif not _tir:
		for p in _pieces:
			var u := (temps - p.debut) / Piece.DUREE
			if u > .14 and u < COURBE.IMPACT:
				_trainee(p, u)
			var age := (temps - p.debut - COURBE.IMPACT * Piece.DUREE) / .205
			if age > 0. and age < 1.:
				if p.couche == "socle":
					_etincelles(Vector2(-35, -6), age, -1.)
					_etincelles(Vector2(35, -6), age, 1.)
				else:
					_etincelles(p.impact, age, signf(p.entree.x))
	if temps > _verrou:
		var u := (temps - _verrou) / (_fin - _verrou)
		DEMARRAGE.dessiner(self, _id, _style.color, _source, u, _tir)


func fixations(sol: CanvasItem) -> void:
	if _scene:
		_scene.dessous(sol, temps)
		# Laisser l'arme et le projectile au premier plan dès le premier tir.
		if _tir:
			_scene.dessus(sol, temps)
		sol.draw_set_transform(Vector2.ZERO)
		return
	var a := 1. - smoothstep(.31, .55, temps)
	if a <= 0.:
		return
	# Trois griffes se referment à plat autour du pied.
	var r := 59. + 21. * (1. - COURBE.sample(minf(temps / .20, 1.)))
	sol.draw_set_transform(Vector2(0, -3), 0., Vector2(1., .42))
	for i in 3:
		var angle := TAU * i / 3. + .53 + 1.57 * smoothstep(0., .5, temps)
		sol.draw_arc(Vector2.ZERO, r, angle, angle + 1.3, 18, Color("063694", a * .72), 10., true)
		sol.draw_arc(Vector2.ZERO, r, angle, angle + 1.3, 18, Color(CYAN, a), 5., true)
		sol.draw_arc(Vector2.ZERO, r, angle, angle + .42, 9, Color(Color.WHITE, a), 5., true)
		sol.draw_circle(Vector2.from_angle(angle + .67) * r, 5., Color(OR, a), true, -1, true)
	sol.draw_set_transform(Vector2.ZERO)


func _trainee(p: Piece, u: float) -> void:
	var pos := p.sprite.transform * (p.repos.affine_inverse() * p.centre)
	var n := p.entree.normalized()
	var a := sin(PI * (u - .14) / (COURBE.IMPACT - .14))
	if p.couche == "detail":
		# La capsule s'ouvre juste avant que le pilote rejoigne son poste.
		var rayon := 16. + 5. * a
		draw_circle(pos, rayon, Color(CYAN, .15 * a), true, -1, true)
		draw_arc(pos, rayon, 0., TAU, 30, Color(CYAN, a * .86), 2.8, true)
		draw_arc(pos, rayon - 2., -2.83, -1.72, 10, Color(Color.WHITE, a), 2.9, true)
		draw_circle(pos + Vector2(12., -9.), 2.3, Color(Color.WHITE, a), true, -1, true)
	for s: float in [-1., 1.]:
		var depart := pos + n.orthogonal() * s * 10. + n * (18. if p.couche == "detail" else 9.)
		var fin := depart + n * a * (22. + s * 6.)
		draw_line(depart, fin, Color(CYAN, a * .85), 4., true)
		draw_line(depart, fin, Color(Color.WHITE, a), 1.8, true)


func _etincelles(pos: Vector2, u: float, sens: float) -> void:
	for i in 5:
		var angle := lerpf(-2.87, -.27, i / 4.) + .42 * sens
		var d := Vector2.from_angle(angle)
		var rayon := (1. - (1. - u) ** 2) * (42. if i % 2 else 29.)
		var p := pos + d * rayon + Vector2(0, 24. * u * u)
		var c := Color(OR if i % 2 else CYAN, 1. - u * u)
		draw_line(p, p + d * (1. - u) * 11., c, 4. - u * 2., true)
		draw_circle(p, 2.4 * (1. - u), Color.WHITE, true, -1, true)
