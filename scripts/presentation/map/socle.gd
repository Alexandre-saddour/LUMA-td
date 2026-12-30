@tool
class_name BuildSlot
extends Marker2D
## Le déplacement du repère déplace aussi sa zone interactive et sa tour.
signal fondation_deplacee
## Conserver l'ancien identifiant si le nœud change de nom.
@export var identifiant := ""
var id: String:
	get:
		return identifiant if identifiant else str(name)
## Dessin optionnel sous le socle, conservé lorsqu'une tour est installée.
@export var fondation: Texture2D:
	set(value):
		fondation = value
		queue_redraw()

## La première option de Départ laisse ce socle libre.
@export var depart: String = "libre":
	set(value):
		depart = value
		queue_redraw()

@export var cassee := false:
	set(value):
		cassee = value
		queue_redraw()

var tour: String:
	get:
		return "" if depart == "libre" else depart

@export_enum("Est", "Sud-est", "Sud", "Sud-ouest", "Ouest", "Nord-ouest", "Nord", "Nord-est")
var orientation := 1:
	set(value):
		orientation = value
		queue_redraw()

var texture: Texture2D
var taille_socle := 1.0
var taille_tour := 1.0
var skin: GameSkin:
	set(value):
		skin = value
		notify_property_list_changed()
		queue_redraw()

func _ready() -> void:
	set_notify_local_transform(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		fondation_deplacee.emit()

func _validate_property(property: Dictionary) -> void:
	if property.name == "depart" and skin:
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = "libre," + ",".join(skin.towers.keys())

var _occupe := false
var _surbrillance := 0
var _fantome := ""
var _planche: TowerSkin.Rig
## Un support illustré garde son ombre et son assise sous la tour.
@onready var _croix := get_node_or_null("Support/Croix") as Sprite2D

func actualiser(occupe: bool, surbrillance: int, fantome: String) -> void:
	if _occupe == occupe and _surbrillance == surbrillance and _fantome == fantome:
		return
	_occupe = occupe
	_surbrillance = surbrillance
	_fantome = fantome
	queue_redraw()

func _draw() -> void:
	if not _fantome and not (Engine.is_editor_hint() and tour):
		_planche = null
	if not skin or not skin.images.get("ombre") or not skin.images.get("socle_plus"):
		return
	if fondation:
		draw_texture(fondation, -fondation.get_size() * 0.5)
	var avec_tour := _occupe or _fantome != "" or (Engine.is_editor_hint() and tour != "")
	if _croix:
		_croix.visible = not avec_tour
	var taille := taille_tour if avec_tour else taille_socle
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * taille)
	if not _croix and (not texture or avec_tour):
		draw_texture_rect(skin.images.ombre, Rect2(-76, -23, 158, 55), false)
	if Engine.is_editor_hint() and tour != "":
		if cassee:
			var style: TowerSkin = skin.towers.get(tour)
			if style and style.is_valid():
				style.draw_broken(self, orientation)
		else:
			_icone(tour, 1.0)
		return
	if _surbrillance:
		draw_set_transform(Vector2(0, -3) * taille, 0, Vector2(1, 0.58) * taille)
		var teinte := skin.slot_selected if _surbrillance == 2 else skin.slot_hover
		draw_circle(Vector2.ZERO, 68, Color(teinte, 0.26))
		draw_arc(Vector2.ZERO, 67, 0, TAU, 80, teinte, 6 if _surbrillance == 2 else 3, true)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * taille)
	if _occupe or (_croix and _fantome.is_empty()):
		return
	if _fantome != "":
		_icone(_fantome, 0.73)
	elif texture:
		# Le pivot du dessin de l’atlas est au centre du +, ombre comprise.
		var k := 1.09 if _surbrillance == 2 else 1.0
		draw_texture_rect(texture, Rect2(Vector2(-70, -35) * k, Vector2(148, 88) * k), false)
	else:
		var s := Vector2(116, 71.58) * (1.09 if _surbrillance == 2 else 1.0)
		draw_texture_rect(skin.images.socle_plus, Rect2(-s * Vector2(0.5, 0.56), s), false)

func _icone(nom: String, alpha: float) -> void:
	var style: TowerSkin = skin.towers.get(nom)
	if not style or not style.is_valid():
		return
	_planche = style.draw_preview(self, orientation, Color(1, 1, 1, alpha))
