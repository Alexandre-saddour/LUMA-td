extends Node2D
## Le pied de l’image reste le point de tri en profondeur.

@onready var corps: Sprite2D = $Corps
@onready var ombre: Sprite2D = $Ombre
@onready var flocon: Sprite2D = $Flocon
var _barre := Vector2.ZERO
var _proportion := 1.0
var _largeur := 68.0

var _style: CreatureSkin

func configure(style: CreatureSkin, shadow: Texture2D, frost: Texture2D) -> void:
	_style = style
	ombre.texture = shadow
	flocon.texture = frost

func actualiser(m: MobState, temps: float, longueur: float) -> void:
	position = m.position
	var gauche := cos(m.angle) < -0.09
	var touche := temps - m.last_hit < 0.037
	var onde := temps * m.species.speed * 0.096 + m.id * 4
	var saut := 22.0 + sin(onde * 0.24) * 9.0 if _style.flying else absf(sin(onde)) * 5.3
	var facteur := clampf(minf((temps - m.spawned_at) * 6.4, (longueur - m.distance) / 54.0), 0.001, 1.0)
	var w := _style.width * facteur
	corps.texture = _style.left if gauche and _style.left else _style.right
	corps.flip_h = not _style.left and gauche
	if touche and _style.hit:
		corps.texture = _style.hit
	elif m.charging and _style.charge:
		corps.texture = _style.charge
		corps.flip_h = gauche
	corps.scale = Vector2.ONE * w / corps.texture.get_width()
	corps.rotation = cos(onde) * 0.061
	var h := corps.texture.get_height() * corps.scale.y
	corps.position = Vector2(0, -saut - h * 0.44)
	ombre.scale = Vector2.ONE * w / ombre.texture.get_width() * (0.75 if _style.flying else 1.0)
	flocon.visible = m.slow > 0
	flocon.position = Vector2(w * 0.38, -16 - saut)
	corps.self_modulate = Color(0.71, 0.95, 1.2) if flocon.visible else Color.WHITE
	if touche and not _style.hit:
		corps.self_modulate = Color(1.25, 1.1, 1.0)
	_largeur = _style.bar_width
	_barre = Vector2(0, -saut - h - 6)
	_proportion = clampf(float(m.hp) / m.max_hp, 0.0, 1.0) if facteur >= 0.8 else 1.0
	queue_redraw()

func _draw() -> void:
	if _proportion >= 1.0:
		return
	var a := _barre - Vector2(_largeur * 0.5 - 4.5, 0)
	var b := _barre + Vector2(_largeur * 0.5 - 4.5, 0)
	_trait(a, b, Color("391a4b"), 15)
	_trait(a, a.lerp(b, _proportion), Color("ff8979") if _proportion < 0.28 else Color("94ed77"), 9)

func _trait(a: Vector2, b: Vector2, couleur: Color, epaisseur: float) -> void:
	draw_line(a, b, couleur, epaisseur, true)
	draw_circle(a, epaisseur / 2.0, couleur, true, -1, true)
	draw_circle(b, epaisseur / 2.0, couleur, true, -1, true)

