extends "res://atelier_luma/commun/visionneuse.gd"

var bouton_pause: Button


func _ready() -> void:
	_installer(preload("observatoire.tscn"), preload("reference.png"), "Nacre  •  L’observatoire")
	# Conserver le ciel au-dessus du fond, puis la comparaison au-dessus des socles.
	plan.z_index = 2
	masque.z_index = 5
	separateur.z_index = 6
	get_viewport().texture_mipmap_bias = -.68


func _entete() -> void:
	_texte("LUMA   /   NACRE", Rect2(7, 12, 144, 24), 16, MENTHE)
	_texte("Observatoire", Rect2(7, 35, 136, 40), 19, CLAIR)
	bouton_pause = _bouton("Pause", 145, 128, "P   •   Figer ou relancer les animations", _basculer)


func _activer(mode: Vue) -> void:
	super(mode)
	bouton_pause.disabled = not plan.visible
	if plan.visible:
		indication.text += "          P   •   Pause"


func _basculer() -> void:
	plan.en_pause = not plan.en_pause
	bouton_pause.text = "Reprendre" if plan.en_pause else "Pause"


func _origine() -> void:
	super()
	plan.placer(0.)
	if plan.en_pause:
		_basculer()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and plan.visible:
		if e.keycode == KEY_P:
			_basculer()
	super(e)
