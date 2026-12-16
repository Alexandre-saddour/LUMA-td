extends Node2D
## La pose de repos vient du socle. Le domaine fournit uniquement la visée sur le sol.

@onready var base: Sprite2D = $Base
@onready var tete: Sprite2D = $Tete
@onready var rang: Node2D = $Etoiles
var _style: TowerSkin
var _orientation: int
var _temps := 0.0
var _eclat := 0.0

func configure(style: TowerSkin, orientation: int, star: Texture2D) -> void:
	_style = style
	_orientation = orientation
	for sprite in rang.get_children():
		sprite.texture = star
	queue_redraw()

func actualiser(t: TowerState, temps: float, masque: bool) -> void:
	position = t.position
	modulate.a = 0.69 if masque else 1.0
	_temps = temps
	_eclat = maxf(0.0, 0.18 - (temps - t.last_shot))
	var duree := 0.3 if t.level == 0 else 0.32
	var entree := clampf((duree - (temps - t.changed_at)) / 0.32, 0.0, 1.0)
	scale = Vector2(1.0 - 0.09 * entree, 1.0 + sin(entree * 5.0) * 0.24 * entree)
	_poser(base, _style.base(t.level), _style.base_rect(t.level))
	tete.visible = not _style.heads.is_empty()
	var flash := Color(1.0 + _eclat, 1.0 + _eclat, 1.0 + _eclat)
	base.self_modulate = flash if _style.fixed_lens != Vector2.ZERO else Color.WHITE
	if tete.visible:
		var direction := _style.direction(t.aim, _orientation)
		_poser(tete, _style.heads[direction], _style.head_rect(t.level, direction, _eclat))
		tete.self_modulate = flash
	rang.visible = t.level > 0
	if rang.visible:
		while rang.get_child_count() <= t.level:
			rang.add_child(rang.get_child(0).duplicate())
		for i in rang.get_child_count():
			var etoile := rang.get_child(i) as Sprite2D
			etoile.visible = i <= t.level
			etoile.position.x = (i - t.level * 0.5) * minf(20, 100.0 / t.level)
	if _style.sparkles:
		queue_redraw()

func _poser(sprite: Sprite2D, image: Texture2D, rect: Rect2) -> void:
	sprite.texture = image
	sprite.scale = rect.size / image.get_size()
	sprite.position = rect.get_center()

func _draw() -> void:
	if not _style or not _style.sparkles:
		return
	for j in 4:
		var cycle := fposmod(_temps * 0.48 + j * 0.25, 1.0)
		var p := Vector2(sin(j * 5.0 + 1.0) * 54.0, -62 - cycle * 76)
		draw_circle(p, sin(cycle * PI) * (3.4 + _eclat * 8.0), Color("cefbff"), true, -1, true)
