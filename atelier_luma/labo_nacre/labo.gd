extends "res://atelier_luma/commun/visionneuse.gd"

var bouton_pause: Button


func _ready() -> void:
	_installer(preload("nacre.tscn"), preload("reference.png"), "Laboratoire de Nacre")


func _entete() -> void:
	_texte("LUMA    /    LABO", Rect2(7, 12, 144, 24), 16, MENTHE)
	_texte("Nacre", Rect2(7, 35, 136, 40), 26, CLAIR)
	bouton_pause = _bouton("Pause", 145, 128, "P   •   Figer ou relancer le courant", _basculer)


func _activer(mode: Vue) -> void:
	super(mode)
	bouton_pause.disabled = not plan.visible
	if plan.visible:
		indication.text += "          P   •   Pause"


func _basculer() -> void:
	plan.courant.en_pause = not plan.courant.en_pause
	bouton_pause.text = "Reprendre" if plan.courant.en_pause else "Pause"


func _origine() -> void:
	super()
	plan.courant.placer(0.)
	if plan.courant.en_pause:
		_basculer()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and plan.visible:
		if e.keycode == KEY_P:
			_basculer()
	super(e)
