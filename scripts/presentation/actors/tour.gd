extends Node2D
## La pose de repos vient du socle. Le domaine fournit uniquement la visée sur le sol.

const Montage := preload("res://scripts/presentation/vfx/pose/montage.gd")
const SpecializationFX := preload("res://scripts/presentation/vfx/specialization.gd")

@onready var base: Sprite2D = $Base
@onready var tete: Sprite2D = $Tete
@onready var emission: Sprite2D = $Emission
@onready var rang: Node2D = $Etoiles
var _montage: Montage
var _style: TowerSkin
var _rig: TowerSkin.Rig
var _sprites: Dictionary[String, Sprite2D]
var _vue := -1
var _niveau := -1
var _orientation: int
var _echelle := 1.0
var _temps := 0.0
var _modification := -INF
var _visee := Vector2.ZERO
var _eclat := 0.0
var _specialisation := ""
var _harmonie: Node2D
var _etoiles: Array[Sprite2D] = []
var _niveau_harmonie := 0
var _aura: SpecializationFX.Auras

func _ready() -> void:
	_sprites = {"socle": base, "mobile": tete, "emission": emission}
	for calque in ["affut", "detail", "avant"]:
		var sprite := Sprite2D.new()
		sprite.name = calque.capitalize()
		sprite.texture_filter = base.texture_filter
		add_child(sprite)
		_sprites[calque] = sprite
	_harmonie = Node2D.new()
	_harmonie.name = "Harmonie"
	_harmonie.hide()
	add_child(_harmonie)
	for i in 5:
		var etoile := Sprite2D.new()
		_etoiles.append(etoile)
		_harmonie.add_child(etoile)

func configure(style: TowerSkin, orientation: int, star: Texture2D, echelle := 1.0) -> void:
	_terminer_montage()
	_style = style
	_echelle = echelle
	_orientation = orientation
	_rig = style.combat_rig()
	_vue = -1
	_niveau = -1
	for sprite in _sprites.values():
		sprite.texture = null
		sprite.visible = false
	tete.material = null
	tete.self_modulate = Color.WHITE
	for sprite in rang.get_children():
		sprite.texture = star
	for sprite in _etoiles:
		sprite.texture = star
		sprite.scale = Vector2.ONE * (17.0 / star.get_size().x)
	queue_redraw()

func construire(id: String) -> void:
	if _rig:
		_montage = Montage.new(id, _style, _rig)
		add_child(_montage)

func _terminer_montage() -> void:
	if _montage:
		_montage.retablir()
		_montage.hide()
		_montage.queue_free()
		_montage = null
		queue_redraw()

func actualiser(t: TowerState, temps: float, masque: bool, harmonie := 0, delta := 0.0) -> void:
	if _montage:
		if t.level > 0:
			_terminer_montage()
		else:
			_montage.retablir()
	position = t.position
	var eclat := 0.0 if t.specialization == TowerRank.FIRE_RING else maxf(0.0, TowerSkin.FLASH_TIME - (temps - t.last_shot))
	# La prochaine cible peut déjà avoir changé pendant l'éclat du tir.
	var visee := t.shot_aim if eclat > 0.0 and t.shot_aim != Vector2.ZERO else t.aim
	# Entre deux pas, seul le montage avance avec le temps de présentation.
	# Le masque change le dessin de l'aura. configure() invalide le rang au changement de skin.
	if not _montage and temps == _temps and _niveau == t.level and _modification == t.changed_at \
			and _specialisation == t.specialization and _niveau_harmonie == harmonie \
			and _visee == visee and _eclat == eclat and masque == (modulate.a < 1.0):
		return
	modulate.a = 0.69 if masque else 1.0
	_temps = temps
	_modification = t.changed_at
	_visee = visee
	_eclat = eclat
	var duree := 0.3 if t.level == 0 else 0.32
	var entree := clampf((duree - (temps - t.changed_at)) / 0.32, 0.0, 1.0)
	if _rig and t.level == 0:
		scale = Vector2.ONE * _echelle
	else:
		scale = Vector2(1.0 - 0.09 * entree, 1.0 + sin(entree * 5.0) * 0.24 * entree) * _echelle
	var direction := _style.direction(visee, _orientation) if _style.tracks_target() else 0
	if _rig:
		if _vue != direction or _niveau != t.level:
			_assembler(direction, t.level)
			if _montage:
				_montage.orienter(_sprites, direction)
		if _eclat > 0.0 or emission.visible:
			tete.transform = base.transform.translated(_style.recoil_vector(direction, t.level) * _eclat)
			emission.visible = _eclat > 0.0 and emission.texture != null
			if emission.visible:
				emission.transform = tete.transform
				emission.self_modulate.a = .83 * _eclat / TowerSkin.FLASH_TIME
		if _montage and _montage.avancer(delta, t.last_shot > -INF):
			_terminer_montage()
	else:
		_sprites_separes(direction, t.level)
	if _niveau != t.level:
		_actualiser_rang(t.level)
	_specialisation = t.specialization
	if harmonie != _niveau_harmonie:
		_niveau_harmonie = harmonie
		_harmonie.visible = harmonie > 0
		for i in _etoiles.size():
			_etoiles[i].modulate = Color("fff3b1") if i < harmonie else Color("7092b866")
	if harmonie > 0:
		var largeur := _style.width + _style.growth * t.level
		for i in _etoiles.size():
			var angle := temps * .8 + i * TAU / 5
			_etoiles[i].position = Vector2(cos(angle) * largeur * .62, -26 + sin(angle) * 29)
	if _montage or _style.sparkles or _specialisation:
		queue_redraw()

func _actualiser_rang(niveau: int) -> void:
	_niveau = niveau
	rang.visible = niveau > 0
	if not rang.visible:
		return
	while rang.get_child_count() <= niveau:
		rang.add_child(rang.get_child(0).duplicate())
	for i in rang.get_child_count():
		var etoile := rang.get_child(i) as Sprite2D
		etoile.visible = i <= niveau
		etoile.position.x = (i - niveau * 0.5) * minf(20, 100.0 / niveau)

## Réordonner uniquement lors des changements de pose. L'ordre entre tours
## reste celui du terrain, y compris si le socle passe devant le canon.
func _assembler(direction: int, niveau: int) -> void:
	_vue = direction
	var cadre := _style.base_rect(niveau)
	var echelle := cadre.size / TowerSkin.CELL
	if _rig.mirrors[direction]:
		echelle.x *= -1
	for sprite in _sprites.values():
		sprite.visible = false
		sprite.texture = null
	var index := 0
	for image: AtlasTexture in _rig.poses[direction]:
		var sprite := _sprites[image.resource_name]
		sprite.texture = image
		sprite.visible = sprite != emission
		sprite.transform = Transform2D(0, echelle, 0, cadre.get_center())
		move_child(sprite, index)
		index += 1
	move_child(rang, -1)
	move_child(_harmonie, -1)

func _sprites_separes(direction: int, niveau: int) -> void:
	base.visible = true
	_poser(base, _style.base(niveau), _style.base_rect(niveau))
	tete.visible = not _style.heads.is_empty()
	if tete.visible:
		if tete.texture != _style.heads[direction]:
			tete.material = _style.material_for(direction)
			if tete.material:
				tete.set_instance_shader_parameter("lens_center", _style.head_lenses[direction])
		_poser(tete, _style.heads[direction], _style.head_rect(niveau, direction, _eclat))
		tete.self_modulate = Color(1.0 + _eclat, 1.0 + _eclat, 1.0 + _eclat)

func _poser(sprite: Sprite2D, image: Texture2D, rect: Rect2) -> void:
	sprite.texture = image
	sprite.scale = rect.size / image.get_size()
	sprite.position = rect.get_center()

func _draw() -> void:
	if _montage:
		_montage.fixations(self)
	if _specialisation:
		if (not _aura or _aura.choix != _specialisation) and _specialisation in SpecializationFX.Auras.SIGNES:
			_aura = SpecializationFX.prepare_atlas(preload("res://assets/auras.png"), _specialisation)
		SpecializationFX.aura(self, _specialisation, _temps, _eclat, _aura)
	if not _style or not _style.sparkles:
		return
	for j in 4:
		var cycle := fposmod(_temps * 0.48 + j * 0.25, 1.0)
		var p := Vector2(sin(j * 5.0 + 1.0) * 54.0, -62 - cycle * 76)
		draw_circle(p, sin(cycle * PI) * (3.4 + _eclat * 8.0), Color("cefbff"), true, -1, true)
