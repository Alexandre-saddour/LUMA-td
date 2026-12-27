extends "res://atelier_luma/labo_citadelle/maquette.gd"
## Maquette autonome du Port des ombres. Le point local (0, 0) du
## dirigeable est le piton sous la nacelle, y compris pendant le roulis.
var _nacelle: Node2D
var _helice: Node2D
var _repos: Vector2
var _borne: Vector2
var _cable: Line2D
var _filet: Line2D
var _chute: Sprite2D


func _ready() -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DOSSIER + "dessin/port/plan.json"))
	_preparer_calques(DOSSIER + "calques/port/")
	var horizon := _groupe("Ile")
	_calque(horizon, "ciel")
	_poser(horizon, preload("res://assets/atlas/citadelle/planete.svg"), Rect2(836, 20, 150, 110))
	# Les trois étages de pierre restent isolables de la piste. Le quai
	# masque les pieds des piles et les racines des plantes des balcons.
	var relief := _groupe("Terrasses")
	var decor := _groupe("Details")
	_calque(relief, "haut")
	_calque(decor, "balcons")
	_calque(relief, "viaduc").z_index = 1
	var quai := Node2D.new()
	quai.name = "Quai"
	relief.add_child(quai)
	quai.z_index = 1
	_calque(quai, "quai")
	_chute = _calque(quai, "lave")
	_calque(quai, "retours").z_index = 3
	var avant := Node2D.new()
	avant.name = "Avant"
	decor.add_child(avant)
	avant.z_index = 2
	_calque(avant, "jardin")
	_borne = _point(p.amarrage)
	_cable = _fil(avant, Color("2a123b"), 4.3)
	_filet = _fil(avant, Color("ffa232"), 1.65)
	_calque(avant, "amarres")
	_nacelle = _motif(avant, "dirigeable", p.nacelle)
	_repos = _nacelle.position
	_helice = _motif(_nacelle, "helice", p.helice)
	_helice.position -= _repos
	_calque(_groupe("Piste"), "piste").z_index = 3
	_preparer_calques(DOSSIER + "calques/chaines/")
	_ajouter_vol_et_lueurs(avant, p)
	_installer_acces_et_socles(p)
	couches.Acces.z_index = 5
	couches.Socles.z_index = 5


func _fil(parent: Node2D, teinte: Color, epaisseur: float) -> Line2D:
	var fil := Line2D.new()
	fil.default_color = teinte
	# Dégrader le bord sur un pixel, y compris au niveau du coude lorsque
	# la fenêtre ne demande pas de multi-échantillonnage.
	var fondu := Gradient.new()
	fondu.offsets = PackedFloat32Array([0., .3, .7, 1.])
	var clair := Color(1., 1., 1., 0.)
	fondu.colors = PackedColorArray([clair, Color.WHITE, Color.WHITE, clair])
	var bande := GradientTexture2D.new()
	bande.width = 2
	bande.height = 32
	bande.fill_to = Vector2.DOWN
	bande.gradient = fondu
	fil.width = epaisseur + 2.
	fil.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	fil.texture = bande
	parent.add_child(fil)
	return fil


func placer(instant: float) -> void:
	super(instant)
	_nacelle.position = _repos + Vector2(4. * sin(.83 * instant), 5. * sin(1.47 * instant))
	_nacelle.rotation = .013 * sin(1.14 * instant)
	# L'axe est horizontal. La palette décrit une ellipse étroite vue de profil.
	_helice.scale.y = cos(instant * 5.7)
	_helice.rotation = .105 * sin(instant * 5.7)
	_chute.modulate = Color(1., 1. + .057 * sin(instant * 3.2), 1., 1.)
	var a := _nacelle.position
	var c := Vector2(lerpf(a.x, _borne.x, .42), _borne.y)
	var points := PackedVector2Array()
	for i in 33:
		var t := i / 32.
		points.append(a.lerp(c, t).lerp(c.lerp(_borne, t), t))
	_cable.points = points
	_filet.points = points
	_filet.position = Vector2(0, -1.65)
