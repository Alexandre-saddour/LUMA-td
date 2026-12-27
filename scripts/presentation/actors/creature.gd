extends Node2D
## Le pied de l’image reste le point de tri en profondeur.

const PERLE := preload("res://assets/bestiaire/perle.webp")
const CHAMP := preload("res://assets/bestiaire/bouclier.webp")
const LIEN := preload("res://assets/bestiaire/lien.webp")
const FANIONS := preload("res://assets/bestiaire/fanions.webp")
const TRAINEE := preload("res://assets/bestiaire/trainee.webp")
const Bloc := preload("res://scripts/presentation/vfx/rank_five/ice_block.gd")
const Motif := preload("res://scripts/presentation/vfx/motif.gd")
const Soin := preload("res://scripts/presentation/vfx/soin.gd")

# Un lot par acteur pour conserver le tri en profondeur, y compris au croisement de deux voies.
static var _jauge := Motif.new()

@onready var corps: Sprite2D = $Corps
@onready var ombre: Sprite2D = $Ombre
@onready var flocon: Sprite2D = $Flocon

var _style: CreatureSkin
var _mob: MobState
var _temps := 0.0
var _barre := Vector2.ZERO
var _facteur := 1.0
var _projection := 0.8
var _bloc: Bloc
var _soin: Soin
var _lueur: Texture2D
var _police: Font

func configure(style: CreatureSkin, skin: GameSkin, lueur: Texture2D, projection := 0.8) -> void:
	_style = style
	_lueur = lueur
	_police = skin.font
	ombre.texture = skin.images.ombre
	flocon.texture = skin.images.flocon
	_projection = projection
	corps.centered = false

func _recevoir_soin(montant: int, reduit: bool, temps: float) -> void:
	if not _soin:
		_soin = Soin.new()
	_soin.ajouter(montant, reduit, temps)

func actualiser(m: MobState, temps: float, longueur: float, soins: Array) -> void:
	if _mob != m:
		if _mob:
			_mob.healed.disconnect(_recevoir_soin)
		_mob = m
		_mob.healed.connect(_recevoir_soin)
		_soin = null
	_temps = temps
	if _soin and _soin.termine(temps):
		_soin = null
	position = m.position
	var gauche := cos(m.angle) < -0.09
	var touche := temps - m.last_hit < 0.055
	var onde := temps * m.species.speed * 0.096 + m.id * 4
	var gele := m.is_frozen(temps)
	var immobile := gele or m.is_stunned(temps) or m.is_blocking(temps) or m.phase in ["buried", "signal"] or m.species.id == "bourgeon"
	var saut := CreatureSkin.FLIGHT_HEIGHT + sin(onde * 0.24) * 9.0 if _style.flying else absf(sin(onde)) * 5.3
	saut = m.jump_height if immobile else saut + m.jump_height
	if gele:
		saut = m.jump_height + (CreatureSkin.FLIGHT_HEIGHT if _style.flying else 0.0)
	var reste := m.distance if m.returning else longueur - m.distance
	if m.species.id in ["chapardeur", "fourgon"] and not m.returning:
		reste = longueur
	_facteur = clampf(minf((temps - m.spawned_at) * 6.4, reste / 54.0), 0.001, 1.0)
	if m.twin or m.species.id == "wagon":
		_facteur = minf(_facteur, m.distance / 50.0)
	visible = _facteur > 0.001
	if not visible:
		return
	var w := _style.width * _facteur
	corps.texture = _style.frame(m, temps, touche)
	if gauche and _style.left and not (touche and _style.hit):
		corps.texture = _style.left
	var taille := corps.texture.get_size()
	var pivot := _style.pivot if _style.pivot != Vector2.ZERO else taille * 0.5
	var echelle := w / taille.x
	corps.offset = -pivot
	corps.scale = Vector2(-1 if gauche and not _style.left else 1, 1) * echelle
	corps.rotation = 0.0 if immobile else cos(onde) * 0.061
	corps.position = Vector2(0, -saut - (taille.y - pivot.y) * echelle + 3.0)
	ombre.scale = Vector2.ONE * w / ombre.texture.get_width() * (0.75 if _style.flying else 1.0)
	ombre.modulate.a = 1.0 - m.jump_height / 170.0
	flocon.visible = not gele and m.slow > 0
	flocon.position = Vector2(w * 0.38, -16 - saut)
	corps.self_modulate = Color(0.71, 0.95, 1.2) if flocon.visible else Color.WHITE
	if m.shield:
		corps.self_modulate = Color(0.78, 1.15, 1.32)
	if touche and not _style.hit:
		corps.self_modulate = Color(1.38, 1.13, 1.0)
	if m.phase == "ghost":
		corps.self_modulate.a = 0.37
	_barre = Vector2(0, -saut - taille.y * echelle - 7)
	if gele and not _bloc:
		_bloc = Bloc.new()
		add_child(_bloc)
	if _bloc:
		var cadre := Vector2(w * 1.36, maxf(w * 1.26, taille.y * echelle * 1.18))
		_bloc.afficher(temps, m.leader.marks if m.twin else m.marks, cadre, saut)
		if gele:
			_barre.y = -saut - cadre.y - 12
	if _soin and _facteur >= .8 and not m.twin:
		_soin.placer(position + _barre, soins)
	queue_redraw()

func _draw() -> void:
	if not _mob or not visible:
		return
	var m := _mob
	if m.twin or m.species.id == "wagon":
		var delta := m.link_position - position
		var fil := LIEN if m.twin else FANIONS
		var marge := 19.0 if m.twin else 32.0
		draw_set_transform(Vector2(0, -32), delta.angle())
		draw_texture_rect(fil, Rect2(marge, -11, maxf(0, delta.length() - 2 * marge), 22), false)
		draw_set_transform(Vector2.ZERO)
	if m.species.id in ["boreole", "floe", "umbro"] and m.field_active(_temps):
		var rayon := MobState.FIELD_RADIUS * Vector2(1, _projection)
		draw_texture_rect(CHAMP, Rect2(-rayon - Vector2(0, 25), rayon * 2), false, Color(1, 1, 1, 0.75))
	if m.boosted:
		draw_arc(Vector2(0, -22), 43, 0, TAU, 48, Color("ffe67a"), 3.0, true)
	if m.phase == "ring":
		Soin.preparer(self, _lueur, corps.position, _style.width, m.phase_end - _temps)
	if m.glide > 0.1:
		draw_set_transform(Vector2.ZERO, m.angle)
		var longueur := m.glide * 104.0
		draw_texture_rect(TRAINEE, Rect2(-longueur - 7, -21, longueur, 23), false)
		draw_set_transform(Vector2.ZERO)
	if m.species.id == "noctin":
		for i in m.charges:
			var p := -Vector2.from_angle(m.angle) * (51 + 36 * i) - Vector2(0, 27)
			draw_texture_rect(_style.variants.noctin_ombre, Rect2(p - Vector2(19, 17), Vector2(38, 34)), false)
	var barre := _barre
	if m.species.id == "perline" and m.charges > 0:
		for i in m.charges:
			var p := barre + Vector2(14 * (i - 2), 1.6 * (i - 2) * (i - 2))
			draw_texture_rect(PERLE, Rect2(p - Vector2(7, 7), Vector2(14, 14)), false)
		barre.y -= 19
	if m.twin or (m.hp >= m.max_hp and not _soin) or _facteur < 0.8:
		return
	var proportion := float(m.hp) / m.max_hp
	var a := barre - Vector2(_style.bar_width * 0.5 - 4.5, 0)
	var b := barre + Vector2(_style.bar_width * 0.5 - 4.5, 0)
	_trait(a, b, Color("391a4b"), 15)
	_trait(a, a.lerp(b, proportion), Color("ff8979") if proportion < 0.28 else Color("94ed77"), 9)
	_jauge.dessiner(self)
	if _soin:
		_soin.dessiner(self, _lueur, _police, _temps, corps.position, _style.width, barre, a.lerp(b, proportion))

func _trait(a: Vector2, b: Vector2, couleur: Color, epaisseur: float) -> void:
	_jauge.segment(a, b, epaisseur, couleur)
	_jauge.disque(a, epaisseur * .5, couleur)
	_jauge.disque(b, epaisseur * .5, couleur)
