@tool
extends "res://scripts/niveau_bis.gd"

@onready var _sacre := $Couronne/Sacre
var _zoom_initial := 0.0
var _ancre := Vector2.ZERO


func _ready() -> void:
	super._ready()
	if not Engine.is_editor_hint() and hud.camera:
		$Interface.visibility_changed.connect(_cadrer)


func _apply_audio() -> void:
	super._apply_audio()
	_sacre.son(session.sound_volume, session.mute_in_background and (not _window_focused or _overlay_active))


func _resize_display() -> void:
	super._resize_display()
	_cadrer()


func _cadrer() -> void:
	# La boucle sud descend jusqu'au pixel 835. La dégager du nuage des
	# tours, puis retrouver la composition 1J-F entière avec la touche I.
	var camera := hud.camera
	var centre := TerrainCamera.ECRAN * 0.5
	var ancre := carte.to_local(centre)
	var k := minf(1.0, 0.86 + hud.layout.margin.y / 540.0) if $Interface.visible else 1.0
	var origine := Vector2(centre.x, 322.0) * (1.0 - k)
	camera.cadrage = Transform2D(0.0, Vector2.ONE * k, 0.0, origine)
	camera.agrandir(camera.zoom, centre, ancre)


func actualiser(dt: float) -> void:
	hud.differer_avis = _sacre.en_cours and session.modal.is_empty()
	super.actualiser(dt)
	if not _sacre.en_cours or session.modal != "":
		_zoom_initial = 0.0
		return
	# Le regard revient des tours vers l'ensemble des boucles avant le vol.
	if _zoom_initial == 0.0:
		_zoom_initial = hud.camera.zoom
		_ancre = carte.to_local(TerrainCamera.ECRAN * 0.5)
	if _sacre.temps < 0.72 and _zoom_initial > TerrainCamera.INITIAL:
		var k := smoothstep(0.0, 0.61, _sacre.temps)
		hud.camera.agrandir(lerpf(_zoom_initial, TerrainCamera.INITIAL, k), TerrainCamera.ECRAN * 0.5, _ancre)


func _avancer_partie(dt: float) -> void:
	# Lancer pendant la transformation réserve la vague. Le premier
	# ennemi attend le raccord à la serre, même à vitesse accélérée.
	if not _sacre.en_cours or session.game.state != "wave":
		super._avancer_partie(dt)
