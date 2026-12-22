extends "res://atelier_luma/commun/visionneuse.gd"
var bouton_variante: Button


func _entete_variante(titre: String, aide: String) -> void:
	_texte("LUMA    /    " + titre, Rect2(7, 7, 276, 28), 20, MENTHE)
	bouton_variante = _bouton("Variante du tracé    V", 6, 250,
			"V   •   " + aide, _varier, true)
	bouton_variante.toggle_mode = true
	bouton_variante.position.y = 42
	bouton_variante.size.y = 45


func _varier() -> void:
	plan.choisir(not plan.variante)
	bouton_variante.set_pressed_no_signal(plan.variante)
	_activer(Vue.CARTE if choix == Vue.MODELE else choix)


func _legende() -> String:
	return "Variante" if plan.variante else "Reconstruction"


func _origine() -> void:
	if plan.variante:
		_varier()
	super._origine()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and not e.echo and e.pressed and e.keycode == KEY_V:
		_varier()
		get_viewport().set_input_as_handled()
		return
	super._input(e)
