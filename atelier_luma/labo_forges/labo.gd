extends "res://atelier_luma/commun/visionneuse.gd"

var bouton_pause: Button


func _ready() -> void:
	_installer(preload("forges.tscn"), preload("reference.png"), "Laboratoire des Forges")


func _entete() -> void:
	_texte("LUMA    /    LABO", Rect2(7, 12, 144, 24), 16, MENTHE)
	_texte("Forges", Rect2(7, 35, 136, 40), 26, CLAIR)
	bouton_pause = _bouton("Pause", 145, 128, "P   •   Figer ou relancer les six roues", _basculer)


func _activer(mode: Vue) -> void:
	super(mode)
	bouton_pause.disabled = not plan.visible
	if plan.visible:
		indication.text += "          P   •   Pause          G   •   Roues"


func _basculer() -> void:
	plan.rouages.en_pause = not plan.rouages.en_pause
	bouton_pause.text = "Reprendre" if plan.rouages.en_pause else "Pause"


func _origine() -> void:
	super()
	plan.rouages.show()
	plan.rouages.placer(0.)
	if plan.rouages.en_pause:
		_basculer()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and plan.visible:
		if e.keycode == KEY_P:
			_basculer()
		if e.keycode == KEY_G:
			plan.rouages.visible = not plan.rouages.visible
	super(e)
